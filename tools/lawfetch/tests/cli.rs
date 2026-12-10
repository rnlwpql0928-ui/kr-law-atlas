use lawfetch::{Manifest, sha256};
use serde_json::{Value, json};
use std::{
    fs,
    io::{BufRead, BufReader, Read, Write},
    net::{TcpListener, TcpStream},
    path::PathBuf,
    process::{Command, Output},
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, AtomicU64, Ordering},
    },
    thread::{self, JoinHandle},
    time::Duration,
};

const ACT_INFO: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/010513/289411_20261209/law_info.json");
const DECREE_INFO: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/010817/292487_20261209/law_info.json");
const ARTICLE: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/010513/289411_20261209/articles/172.json");
const STRUCTURE: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/samples/structure_010513.json");
const TIER: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/010513/289411_20261209/three_tier/172.json");
const TIER_BRANCH: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/010513/289411_20261209/three_tier/173_2.json");
const HIERARCHY: &[u8] =
    include_bytes!("../../../slice/fixtures/lawgokr/010513/289411_20261209/hierarchy.json");

#[derive(Clone, Copy, PartialEq, Eq)]
enum Mode {
    Good,
    Http500,
    WrongDate,
    Warning,
    MissingForm,
    Decree,
    Circuit,
    NotFound,
    InvalidJson,
    RpcError,
    NoText,
    PartialForm,
    EmptyList,
}

fn envelope(body: Value, error: bool) -> Vec<u8> {
    // Keep a deliberately unusual amount of whitespace, and preserve the full envelope.
    format!(
        "  {}\n",
        json!({"jsonrpc":"2.0","id":1,
        "result":{"content":[{"type":"text","text":body.to_string()}],"isError":error}})
    )
    .into_bytes()
}

fn response(request: &Value, mode: Mode) -> (u16, Vec<u8>) {
    let tool = request["params"]["name"].as_str().unwrap();
    let a = &request["params"]["arguments"];
    let decree = mode == Mode::Decree;
    let body = match tool {
        "get_law_info" => {
            assert_eq!(a["law_id"], if decree { "010817" } else { "010513" });
            return (200, if decree { DECREE_INFO } else { ACT_INFO }.to_vec());
        }
        "get_article_list" => {
            assert_eq!(a["limit"], 100);
            assert_eq!(a["offset"], 0);
            json!({"조문수":3,"offset":0,"시행일자":"20261209",
                "조문목록":[{"조문":"제172조"},{"조문":"제173조의2"},{"조문":"제174조","삭제":true}]})
        }
        "get_structure" => return (200, STRUCTURE.to_vec()),
        "get_article" => {
            let no = a["no"].as_u64().unwrap();
            if no == 172 && !decree {
                assert!(a.get("branch").is_none());
                return (200, ARTICLE.to_vec());
            }
            if no == 173 {
                assert_eq!(a["branch"], "2");
                match mode {
                    Mode::Http500 => return (500, b"failure".to_vec()),
                    Mode::InvalidJson => return (200, b"not JSON".to_vec()),
                    Mode::RpcError => return (200, br#"{"jsonrpc":"2.0","id":1,"error":{"code":-1,"message":"fail"}}"#.to_vec()),
                    Mode::NoText => return (200, br#"{"jsonrpc":"2.0","id":1,"result":{"content":[]}}"#.to_vec()),
                    Mode::NotFound => return (200, include_bytes!("../../../slice/fixtures/lawgokr/samples/article_not_found_010820_999.json").to_vec()),
                    _ => {}
                }
            }
            let mut b = json!({"법령_시행일자":if mode == Mode::WrongDate && no == 173 {"20260101"} else {"20261209"},
                "조문번호":no.to_string(),"가지번호":if no == 173 {"2"} else {""},"본문":"시험"});
            if mode == Mode::Warning && no == 173 {
                b["법령명_주의"] = json!("주의");
            }
            b
        }
        "get_three_tier_comparison" => {
            assert!(a.get("ef_yd").is_none());
            match a["no"].as_str().unwrap() {
                "172" => return (200, TIER.to_vec()),
                "173의2" => return (200, TIER_BRANCH.to_vec()),
                "174" => json!({"결과":"연결 없음"}),
                _ => panic!("unexpected tier number"),
            }
        }
        "get_law_hierarchy" => {
            assert!(a.get("ef_yd").is_none());
            return (200, HIERARCHY.to_vec());
        }
        "get_attached_form" if a.get("no").is_none() => {
            if mode == Mode::Circuit {
                json!({"별표목록":(1..=6).map(|n| json!({"별표":format!("별표 {n}")})).collect::<Vec<_>>()})
            } else if mode == Mode::EmptyList {
                return (
                    200,
                    include_bytes!(
                        "../../../slice/fixtures/lawgokr/samples/attached_010820_list.json"
                    )
                    .to_vec(),
                );
            } else {
                json!({"별표목록":[{"별표":"별표 1"},{"별표":"별표 1의2"},{"별표":"별표 3","삭제":true}]})
            }
        }
        "get_attached_form" => {
            let no = a["no"].as_str().unwrap();
            if (mode == Mode::MissingForm && no == "1") || mode == Mode::Circuit {
                return (200, envelope(json!({"안내":"tool failed"}), true));
            }
            if mode == Mode::PartialForm && no == "1" {
                return (
                    200,
                    include_bytes!(
                        "../../../slice/fixtures/lawgokr/samples/attached_010817_1.json"
                    )
                    .to_vec(),
                );
            }
            json!({"별표":[{"별표":format!("별표 {no}"),"전체줄수":1,"실린줄수":1}]})
        }
        _ => panic!("unknown tool {tool}"),
    };
    (200, envelope(body, false))
}

#[derive(Clone)]
struct Call {
    request: Value,
    bytes: Vec<u8>,
}

struct Server {
    url: String,
    calls: Arc<Mutex<Vec<Call>>>,
    stop: Arc<AtomicBool>,
    worker: Option<JoinHandle<()>>,
}

impl Server {
    fn new(mode: Mode) -> Self {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let url = format!("http://{}", listener.local_addr().unwrap());
        listener.set_nonblocking(true).unwrap();
        let calls = Arc::new(Mutex::new(Vec::new()));
        let stop = Arc::new(AtomicBool::new(false));
        let log = Arc::clone(&calls);
        let done = Arc::clone(&stop);
        let worker = thread::spawn(move || {
            while !done.load(Ordering::Relaxed) {
                match listener.accept() {
                    Ok((stream, _)) => serve(stream, mode, &log),
                    Err(e) if e.kind() == std::io::ErrorKind::WouldBlock => {
                        thread::sleep(Duration::from_millis(1))
                    }
                    Err(e) => panic!("accept: {e}"),
                }
            }
        });
        Self {
            url,
            calls,
            stop,
            worker: Some(worker),
        }
    }

    fn snapshot(&self) -> Vec<Call> {
        self.calls.lock().unwrap().clone()
    }
}

impl Drop for Server {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::Relaxed);
        if let Some(worker) = self.worker.take() {
            if !thread::panicking() {
                worker.join().unwrap();
            } else {
                let _ = worker.join();
            }
        }
    }
}

fn serve(mut stream: TcpStream, mode: Mode, log: &Mutex<Vec<Call>>) {
    // Windows accept inherits the listener's nonblocking mode.
    stream.set_nonblocking(false).unwrap();
    stream
        .set_read_timeout(Some(Duration::from_secs(5)))
        .unwrap();
    stream
        .set_write_timeout(Some(Duration::from_secs(5)))
        .unwrap();
    let mut reader = BufReader::new(&mut stream);
    let mut line = String::new();
    reader.read_line(&mut line).unwrap();
    assert!(line.starts_with("POST "));
    let mut length = None;
    let mut accept = false;
    let mut content_type = false;
    loop {
        line.clear();
        assert_ne!(reader.read_line(&mut line).unwrap(), 0);
        if line.trim().is_empty() {
            break;
        }
        let (key, value) = line.trim().split_once(':').unwrap();
        match key.to_ascii_lowercase().as_str() {
            "content-length" => length = Some(value.trim().parse::<usize>().unwrap()),
            "accept" => accept = value.trim() == "application/json, text/event-stream",
            "content-type" => content_type = value.trim() == "application/json",
            _ => {}
        }
    }
    assert!(accept && content_type);
    let mut body = vec![0; length.unwrap()];
    reader.read_exact(&mut body).unwrap();
    let request: Value = serde_json::from_slice(&body).unwrap();
    assert_eq!(request["jsonrpc"], "2.0");
    assert_eq!(request["method"], "tools/call");
    assert!(request["id"].is_u64());
    let tool = request["params"]["name"].as_str().unwrap();
    if !matches!(
        tool,
        "get_law_info" | "get_three_tier_comparison" | "get_law_hierarchy"
    ) {
        assert_eq!(request["params"]["arguments"]["ef_yd"], "20261209");
    }
    if tool != "get_law_info" {
        assert_eq!(
            request["params"]["arguments"]["mst"],
            if mode == Mode::Decree {
                "292487"
            } else {
                "289411"
            }
        );
    }
    let (status, bytes) = response(&request, mode);
    log.lock().unwrap().push(Call {
        request,
        bytes: bytes.clone(),
    });
    write!(stream, "HTTP/1.1 {status} Test\r\nContent-Length: {}\r\nContent-Type: application/json\r\nConnection: close\r\n\r\n", bytes.len()).unwrap();
    stream.write_all(&bytes).unwrap();
}

static SERIAL: AtomicU64 = AtomicU64::new(0);
struct Fixture {
    root: PathBuf,
    law: &'static str,
    version: &'static str,
}
impl Fixture {
    fn new(decree: bool) -> Self {
        let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("target")
            .join("test-data")
            .join(format!(
                "한글 path {}-{}",
                std::process::id(),
                SERIAL.fetch_add(1, Ordering::Relaxed)
            ));
        fs::create_dir_all(&root).unwrap();
        Self {
            root,
            law: if decree { "010817" } else { "010513" },
            version: if decree {
                "292487_20261209"
            } else {
                "289411_20261209"
            },
        }
    }
    fn dir(&self) -> PathBuf {
        self.root.join(self.law).join(self.version)
    }
    fn manifest(&self) -> Manifest {
        serde_json::from_slice(&fs::read(self.dir().join("manifest.json")).unwrap()).unwrap()
    }
    fn fetch(&self, server: &Server, max: Option<u64>) -> Output {
        let mut cmd = Command::new(env!("CARGO_BIN_EXE_lawfetch"));
        cmd.args(["fetch", "--law-id", self.law, "--out"])
            .arg(&self.root)
            .args([
                "--endpoint",
                &server.url,
                "--delay-ms",
                "0",
                "--timeout-s",
                "3",
            ]);
        if let Some(max) = max {
            cmd.args(["--max-calls", &max.to_string()]);
        }
        cmd.output().unwrap()
    }
    fn verify(&self) -> Output {
        Command::new(env!("CARGO_BIN_EXE_lawfetch"))
            .args(["verify", "--dir"])
            .arg(self.dir())
            .output()
            .unwrap()
    }
}
impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.root);
    }
}

fn success(output: &Output) {
    assert!(
        output.status.success(),
        "stdout={} stderr={}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
fn failure(output: &Output) {
    assert_eq!(output.status.code(), Some(1), "{output:?}");
}
fn assert_bytes(f: &Fixture, calls: &[Call]) {
    let manifest = f.manifest();
    for entry in &manifest.files {
        let call = calls
            .iter()
            .find(|c| {
                c.request["params"]["name"] == entry.tool
                    && c.request["params"]["arguments"] == entry.arguments
            })
            .unwrap();
        let bytes = fs::read(f.dir().join(&entry.path)).unwrap();
        assert_eq!(bytes, call.bytes, "{}", entry.path);
        assert_eq!(entry.sha256, sha256(&bytes));
        assert_eq!(entry.bytes, bytes.len() as u64);
    }
}

#[test]
fn fetch_all_and_preserve_exact_bytes() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    success(&f.fetch(&s, None));
    let m = f.manifest();
    assert!(m.complete && m.missing.is_empty());
    assert_eq!(m.article_count, Some(3));
    assert_eq!(m.files.len(), 13);
    assert_eq!(
        m.files.iter().map(|e| e.path.as_str()).collect::<Vec<_>>(),
        vec![
            "law_info.json",
            "article_list_0.json",
            "structure.json",
            "articles/172.json",
            "articles/173_2.json",
            "articles/174.json",
            "three_tier/172.json",
            "three_tier/173_2.json",
            "three_tier/174.json",
            "hierarchy.json",
            "attached/list.json",
            "attached/1.json",
            "attached/1_2.json"
        ]
    );
    assert!(m.finished_at.as_ref().unwrap().ends_with("+09:00"));
    assert_bytes(&f, &s.snapshot());
    success(&f.verify());
}

#[test]
fn resume_completed_skips_all_articles_and_preserves_manifest() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    success(&f.fetch(&s, None));
    let before = s.snapshot().len();
    let manifest = fs::read(f.dir().join("manifest.json")).unwrap();
    success(&f.fetch(&s, None));
    let calls = s.snapshot();
    assert_eq!(
        calls[before..]
            .iter()
            .filter(|c| c.request["params"]["name"] == "get_article")
            .count(),
        0
    );
    assert_eq!(calls.len(), before + 1);
    assert_eq!(manifest, fs::read(f.dir().join("manifest.json")).unwrap());
}

#[test]
fn max_calls_resume_only_remaining_requests() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    success(&f.fetch(&s, Some(4)));
    assert_eq!(s.snapshot().len(), 4);
    assert!(!f.manifest().complete);
    success(&f.fetch(&s, Some(1)));
    assert_eq!(s.snapshot().len(), 5);
    success(&f.fetch(&s, None));
    assert!(f.manifest().complete);
    assert_eq!(s.snapshot().len(), 13);
    assert_bytes(&f, &s.snapshot());
}

#[test]
fn resume_ignores_files_sibling() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    success(&f.fetch(&s, Some(4)));
    let sibling = f.root.join(f.law).join(format!("{}.files", f.version));
    fs::create_dir_all(&sibling).unwrap();
    let marker = b"{\"schema\":\"lawfetch-files-1\"}";
    fs::write(sibling.join("manifest.json"), marker).unwrap();
    success(&f.fetch(&s, None));
    assert_eq!(s.snapshot().len(), 13);
    assert!(f.manifest().complete);
    assert_eq!(fs::read(sibling.join("manifest.json")).unwrap(), marker);
}

#[test]
fn exact_max_calls_leaves_completion_for_resume() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    success(&f.fetch(&s, Some(13)));
    assert_eq!(s.snapshot().len(), 13);
    assert!(!f.manifest().complete);
    assert!(f.manifest().finished_at.is_none());
    success(&f.fetch(&s, None));
    assert_eq!(s.snapshot().len(), 13);
    assert!(f.manifest().complete);
}

#[test]
fn concurrent_law_lock_rejects_second_collector_and_releases() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    let root = f.root.join(f.law);
    fs::create_dir_all(&root).unwrap();
    let lock = fs::OpenOptions::new()
        .read(true)
        .write(true)
        .create_new(true)
        .open(root.join(".lawfetch.lock"))
        .unwrap();
    lock.try_lock().unwrap();
    failure(&f.fetch(&s, None));
    assert!(s.snapshot().is_empty());
    drop(lock);
    success(&f.fetch(&s, None));
    assert!(f.manifest().complete);
}

fn assert_article_failure(mode: Mode) {
    let f = Fixture::new(false);
    let s = Server::new(mode);
    failure(&f.fetch(&s, None));
    let m = f.manifest();
    assert!(!m.complete);
    assert_eq!(m.files.len(), 4);
    assert_eq!(s.snapshot().len(), 5);
    assert!(!f.dir().join("articles/173_2.json").exists());
    success(&f.verify());
    assert_bytes(&f, &s.snapshot());
}

#[test]
fn http_500_preserves_previous_manifest() {
    assert_article_failure(Mode::Http500);
}
#[test]
fn article_wrong_effective_date_rejected() {
    assert_article_failure(Mode::WrongDate);
}
#[test]
fn article_law_name_warning_rejected() {
    assert_article_failure(Mode::Warning);
}
#[test]
fn article_not_found_rejected() {
    assert_article_failure(Mode::NotFound);
}
#[test]
fn invalid_json_rejected() {
    assert_article_failure(Mode::InvalidJson);
}
#[test]
fn json_rpc_error_rejected() {
    assert_article_failure(Mode::RpcError);
}
#[test]
fn missing_content_text_rejected() {
    assert_article_failure(Mode::NoText);
}

#[test]
fn attached_is_error_recorded_other_forms_continue() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::MissingForm);
    success(&f.fetch(&s, None));
    let m = f.manifest();
    assert!(!m.complete);
    assert_eq!(m.missing.len(), 1);
    assert_eq!(m.missing[0].arguments["no"], "1");
    assert_eq!(m.missing[0].reason, "tool failed");
    assert!(f.dir().join("attached/1_2.json").exists());
    assert_bytes(&f, &s.snapshot());
}

#[test]
fn partial_form_records_counts_and_pdf() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::PartialForm);
    success(&f.fetch(&s, None));
    let m = f.manifest();
    assert!(!m.complete);
    assert_eq!(m.missing.len(), 1);
    assert_eq!(m.missing[0].reason, "partial 203/315");
    assert!(
        m.missing[0]
            .pdf
            .as_ref()
            .unwrap()
            .starts_with("https://www.law.go.kr/")
    );
    assert_bytes(&f, &s.snapshot());
}

#[test]
fn five_consecutive_errors_stop_after_recording_fifth() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Circuit);
    failure(&f.fetch(&s, None));
    let m = f.manifest();
    assert_eq!(m.missing.len(), 5);
    assert!(!m.complete);
    assert!(f.dir().join("attached/5.json").exists());
    assert!(!f.dir().join("attached/6.json").exists());
    success(&f.verify());
}

#[test]
fn empty_attached_list_is_not_missing() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::EmptyList);
    success(&f.fetch(&s, None));
    assert!(f.manifest().complete);
    assert_eq!(f.manifest().files.len(), 11);
}

#[test]
fn verify_detects_same_size_corruption_and_refetch_repairs() {
    let f = Fixture::new(false);
    let s = Server::new(Mode::Good);
    success(&f.fetch(&s, None));
    let path = f.dir().join("articles/172.json");
    let mut bytes = fs::read(&path).unwrap();
    bytes[0] ^= 1;
    fs::write(&path, bytes).unwrap();
    let output = f.verify();
    failure(&output);
    assert!(String::from_utf8_lossy(&output.stdout).contains("articles/172.json"));
    let n = s.snapshot().len();
    success(&f.fetch(&s, None));
    assert_eq!(s.snapshot().len(), n + 2);
    success(&f.verify());
    assert_eq!(fs::read(path).unwrap(), ARTICLE);
}

#[test]
fn decree_has_no_tier_or_hierarchy_calls() {
    let f = Fixture::new(true);
    let s = Server::new(Mode::Decree);
    success(&f.fetch(&s, None));
    assert!(f.manifest().complete);
    assert_eq!(f.manifest().files.len(), 9);
    assert!(s.snapshot().iter().all(|c| !matches!(
        c.request["params"]["name"].as_str().unwrap(),
        "get_three_tier_comparison" | "get_law_hierarchy"
    )));
}
