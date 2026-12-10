use lawfetch::sha256;
use serde_json::{Value, json};
use std::{
    collections::BTreeMap,
    fs,
    io::{BufRead, BufReader, Write},
    net::TcpListener,
    path::{Path, PathBuf},
    process::{Command, Output},
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, AtomicU64, Ordering},
    },
    thread::{self, JoinHandle},
    time::Duration,
};

const PDF: &[u8] = b"%PDF-1.7\nraw bytes\0";
const HWP: &[u8] = b"\xd0\xcf\x11\xe0raw";
const ZIP: &[u8] = b"PK\x03\x04raw";

#[derive(Clone)]
struct Reply {
    status: u16,
    body: Vec<u8>,
    length: Option<usize>,
    location: Option<String>,
    hold: Option<Arc<AtomicBool>>,
}
impl Reply {
    fn new(status: u16, bytes: &[u8]) -> Self {
        Self {
            status,
            body: bytes.to_vec(),
            length: Some(bytes.len()),
            location: None,
            hold: None,
        }
    }
}

struct Server {
    origin: String,
    replies: Arc<Mutex<BTreeMap<String, Reply>>>,
    calls: Arc<Mutex<Vec<String>>>,
    stop: Arc<AtomicBool>,
    worker: Option<JoinHandle<()>>,
}
impl Server {
    fn new() -> Self {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let origin = format!("http://{}", listener.local_addr().unwrap());
        listener.set_nonblocking(true).unwrap();
        let replies = Arc::new(Mutex::new(BTreeMap::<String, Reply>::new()));
        let calls = Arc::new(Mutex::new(Vec::new()));
        let stop = Arc::new(AtomicBool::new(false));
        let (map, log, done) = (replies.clone(), calls.clone(), stop.clone());
        let worker = thread::spawn(move || {
            while !done.load(Ordering::Relaxed) {
                match listener.accept() {
                    Ok((mut stream, _)) => {
                        stream.set_nonblocking(false).unwrap();
                        stream
                            .set_read_timeout(Some(Duration::from_secs(3)))
                            .unwrap();
                        stream
                            .set_write_timeout(Some(Duration::from_secs(3)))
                            .unwrap();
                        let mut reader = BufReader::new(&mut stream);
                        let mut line = String::new();
                        reader.read_line(&mut line).unwrap();
                        let parts: Vec<_> = line.split_whitespace().collect();
                        assert_eq!(parts[0], "GET");
                        let path = parts[1].to_owned();
                        loop {
                            line.clear();
                            assert_ne!(reader.read_line(&mut line).unwrap(), 0);
                            if line.trim().is_empty() {
                                break;
                            }
                        }
                        log.lock().unwrap().push(path.clone());
                        let reply = map
                            .lock()
                            .unwrap()
                            .get(&path)
                            .cloned()
                            .unwrap_or_else(|| Reply::new(404, b"not found"));
                        if let Some(gate) = reply.hold {
                            let start = std::time::Instant::now();
                            while !gate.load(Ordering::Relaxed)
                                && !done.load(Ordering::Relaxed)
                                && start.elapsed() < Duration::from_secs(10)
                            {
                                thread::sleep(Duration::from_millis(1));
                            }
                        }
                        let location = reply
                            .location
                            .map_or(String::new(), |v| format!("Location: {v}\r\n"));
                        let length = reply
                            .length
                            .map_or(String::new(), |n| format!("Content-Length: {n}\r\n"));
                        let header = format!(
                            "HTTP/1.1 {} Test\r\n{length}Content-Type: application/octet-stream\r\nContent-Disposition: attachment; filename=\"original.bin\"\r\n{location}Connection: close\r\n\r\n",
                            reply.status
                        );
                        // A client enforcing its size limit may close before the body is sent.
                        let _ = stream
                            .write_all(header.as_bytes())
                            .and_then(|()| stream.write_all(&reply.body));
                    }
                    Err(e) if e.kind() == std::io::ErrorKind::WouldBlock => {
                        thread::sleep(Duration::from_millis(1))
                    }
                    Err(e) => panic!("accept: {e}"),
                }
            }
        });
        Self {
            origin,
            replies,
            calls,
            stop,
            worker: Some(worker),
        }
    }
    fn set(&self, path: &str, reply: Reply) {
        self.replies.lock().unwrap().insert(path.into(), reply);
    }
    fn url(&self, path: &str) -> String {
        format!("{}{path}", self.origin)
    }
    fn calls(&self) -> Vec<String> {
        self.calls.lock().unwrap().clone()
    }
}
impl Drop for Server {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::Relaxed);
        if let Some(worker) = self.worker.take() {
            let result = worker.join();
            if !thread::panicking() {
                result.unwrap();
            }
        }
    }
}

static SERIAL: AtomicU64 = AtomicU64::new(0);
struct Fixture {
    root: PathBuf,
    dir: PathBuf,
    files: PathBuf,
}
impl Fixture {
    fn new(targets: &[(&str, String)]) -> Self {
        let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("target/test-data")
            .join(format!(
                "files 한글 {}-{}",
                std::process::id(),
                SERIAL.fetch_add(1, Ordering::Relaxed)
            ));
        let dir = root.join("292487_20261209");
        let files = root.join("292487_20261209.files");
        fs::create_dir_all(&dir).unwrap();
        let missing = targets.iter().map(|(no,url)| json!({
            "tool":"get_attached_form","arguments":{"mst":"292487","ef_yd":"20261209","no":no},
            "reason":"partial 1/2","pdf":url
        })).collect::<Vec<_>>();
        let manifest = json!({
            "schema":"law-atlas.upstream.v1","endpoint":"https://www.law.go.kr/lawmcp",
            "law_id":"010817","law_name":"test","kind_name":"대통령령","mst":"292487",
            "ef_yd":"20261209","promulgated":"20261209","promulgation_no":"1",
            "started_at":"2026-12-09T00:00:00+09:00","finished_at":"2026-12-09T00:00:00+09:00",
            "delay_ms":1000,"files":[],"missing":missing,"complete":false
        });
        fs::write(
            dir.join("manifest.json"),
            serde_json::to_vec_pretty(&manifest).unwrap(),
        )
        .unwrap();
        Self { root, dir, files }
    }
    fn command(&self, origin: Option<&str>, extra: &[&str]) -> Output {
        let mut cmd = Command::new(env!("CARGO_BIN_EXE_lawfetch"));
        cmd.args(["files", "--dir"])
            .arg(&self.dir)
            .args(["--delay-ms", "0", "--timeout-s", "3"]);
        if let Some(origin) = origin {
            cmd.args(["--allow-origin", origin]);
        }
        cmd.args(extra).output().unwrap()
    }
    fn verify(&self) -> Output {
        Command::new(env!("CARGO_BIN_EXE_lawfetch"))
            .args(["verify", "--dir"])
            .arg(&self.files)
            .output()
            .unwrap()
    }
    fn manifest(&self) -> Value {
        serde_json::from_slice(&fs::read(self.files.join("manifest.json")).unwrap()).unwrap()
    }
    fn source(&self) -> Vec<u8> {
        fs::read(self.dir.join("manifest.json")).unwrap()
    }
}
impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.root);
    }
}
fn exit(output: Output, expected: i32) {
    assert_eq!(
        output.status.code(),
        Some(expected),
        "stdout={} stderr={}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
fn snapshot(dir: &Path) -> BTreeMap<String, Vec<u8>> {
    fs::read_dir(dir)
        .unwrap()
        .map(|e| {
            let e = e.unwrap();
            (
                e.file_name().into_string().unwrap(),
                fs::read(e.path()).unwrap(),
            )
        })
        .collect()
}

#[test]
fn pdf_hwp_exact_bytes_and_source_unchanged() {
    let s = Server::new();
    s.set("/pdf", Reply::new(200, PDF));
    s.set("/hwp", Reply::new(200, HWP));
    let f = Fixture::new(&[("1", s.url("/pdf")), ("1의2", s.url("/hwp"))]);
    let before = f.source();
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(before, f.source());
    assert_eq!(s.calls(), ["/pdf", "/hwp"]);
    let m = f.manifest();
    assert_eq!(m["source_manifest_sha256"], sha256(&before));
    assert_eq!(m["schema"], "lawfetch-files-1");
    assert_eq!(m["files"].as_array().unwrap().len(), 2);
    assert!(m["failed"].as_array().unwrap().is_empty());
    for (entry, name, bytes, kind) in [
        (&m["files"][0], "attached_1.pdf", PDF, "pdf"),
        (&m["files"][1], "attached_1_2.hwp", HWP, "hwp"),
    ] {
        assert_eq!(entry["path"], name);
        assert_eq!(entry["kind"], kind);
        assert_eq!(entry["bytes"], bytes.len());
        assert_eq!(entry["sha256"], sha256(bytes));
        assert_eq!(entry["status"], 200);
        assert_eq!(entry["content_type"], "application/octet-stream");
        assert_eq!(
            entry["content_disposition"],
            "attachment; filename=\"original.bin\""
        );
        assert_eq!(fs::read(f.files.join(name)).unwrap(), bytes);
    }
    assert!(m["finished_at"].as_str().unwrap().ends_with("+09:00"));
    assert_eq!(fs::read_dir(&f.dir).unwrap().count(), 1);
}

#[test]
fn html_200_rejected() {
    let s = Server::new();
    s.set("/html", Reply::new(200, b"<html>error</html>"));
    let f = Fixture::new(&[("1", s.url("/html"))]);
    exit(f.command(Some(&s.origin), &[]), 1);
    assert_eq!(f.manifest()["failed"].as_array().unwrap().len(), 1);
    assert_eq!(snapshot(&f.files).len(), 1);
    assert_eq!(s.calls(), ["/html"]);
}

#[test]
fn http_empty_truncated_and_oversized_rejected() {
    let s = Server::new();
    s.set("/404", Reply::new(404, PDF));
    s.set("/empty", Reply::new(200, b""));
    let mut truncated = Reply::new(200, PDF);
    truncated.length = Some(PDF.len() + 5);
    s.set("/short", truncated);
    s.set("/big", Reply::new(200, &[b'x'; 64]));
    let f = Fixture::new(&[
        ("1", s.url("/404")),
        ("2", s.url("/empty")),
        ("3", s.url("/short")),
        ("4", s.url("/big")),
    ]);
    exit(f.command(Some(&s.origin), &["--max-bytes", "32"]), 1);
    let m = f.manifest();
    assert_eq!(m["failed"].as_array().unwrap().len(), 4);
    assert_eq!(m["failed"][0]["status"], 404);
    assert_eq!(m["failed"][1]["status"], 200);
    assert_eq!(m["failed"][2]["status"], 200);
    assert_eq!(m["failed"][3]["status"], 200);
    assert_eq!(snapshot(&f.files).len(), 1);
    assert_eq!(s.calls(), ["/404", "/empty", "/short", "/big"]);
}

#[test]
fn disallowed_origin_sends_no_request() {
    let s = Server::new();
    let f = Fixture::new(&[("1", s.url("/bad"))]);
    exit(f.command(None, &[]), 1);
    assert!(s.calls().is_empty());
    assert_eq!(f.manifest()["failed"].as_array().unwrap().len(), 1);
}

#[test]
fn cross_origin_redirect_is_not_followed() {
    let s = Server::new();
    let destination = Server::new();
    let mut reply = Reply::new(302, b"");
    let location = destination.url("/redirected");
    reply.location = Some(location.clone());
    s.set("/redirect", reply);
    let f = Fixture::new(&[("1", s.url("/redirect"))]);
    exit(f.command(Some(&s.origin), &[]), 1);
    assert_eq!(s.calls(), ["/redirect"]);
    assert!(destination.calls().is_empty());
    let m = f.manifest();
    assert_eq!(m["failed"][0]["status"], 302);
    assert!(
        m["failed"][0]["reason"]
            .as_str()
            .unwrap()
            .contains(&location)
    );
}

#[test]
fn resume_retries_only_failed_then_skips_all() {
    let s = Server::new();
    s.set("/first", Reply::new(200, PDF));
    s.set("/second", Reply::new(404, b""));
    let f = Fixture::new(&[("1", s.url("/first")), ("2", s.url("/second"))]);
    exit(f.command(Some(&s.origin), &[]), 1);
    s.set("/second", Reply::new(200, ZIP));
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(s.calls(), ["/first", "/second", "/second"]);
    assert_eq!(f.manifest()["files"].as_array().unwrap().len(), 2);
    assert!(f.manifest()["failed"].as_array().unwrap().is_empty());
    assert_eq!(fs::read(f.files.join("attached_2.zip")).unwrap(), ZIP);
    let before = snapshot(&f.files);
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(s.calls().len(), 3);
    assert_eq!(before, snapshot(&f.files));
}

#[test]
fn changed_source_manifest_rejected_without_mutation() {
    let s = Server::new();
    s.set("/pdf", Reply::new(200, PDF));
    let f = Fixture::new(&[("1", s.url("/pdf"))]);
    exit(f.command(Some(&s.origin), &[]), 0);
    let before = snapshot(&f.files);
    let mut source = f.source();
    source.push(b'\n');
    fs::write(f.dir.join("manifest.json"), source).unwrap();
    exit(f.command(Some(&s.origin), &[]), 2);
    assert_eq!(before, snapshot(&f.files));
    assert_eq!(s.calls().len(), 1);
}

#[test]
fn verify_files_detects_corruption_and_unlisted_file() {
    let s = Server::new();
    s.set("/pdf", Reply::new(200, PDF));
    let f = Fixture::new(&[("1", s.url("/pdf"))]);
    exit(f.command(Some(&s.origin), &[]), 0);
    exit(f.verify(), 0);
    let path = f.files.join("attached_1.pdf");
    let mut changed = PDF.to_vec();
    changed[5] ^= 1;
    fs::write(&path, changed).unwrap();
    exit(f.verify(), 1);
    fs::write(&path, PDF).unwrap();
    fs::write(f.files.join("unlisted.pdf"), PDF).unwrap();
    exit(f.verify(), 1);
}

#[test]
fn no_targets_creates_no_sibling_and_unfinished_is_input_error() {
    let f = Fixture::new(&[]);
    exit(f.command(None, &[]), 0);
    assert!(!f.files.exists());
    let mut m: Value = serde_json::from_slice(&f.source()).unwrap();
    m["finished_at"] = Value::Null;
    fs::write(f.dir.join("manifest.json"), serde_json::to_vec(&m).unwrap()).unwrap();
    exit(f.command(None, &[]), 2);
    assert!(!f.files.exists());
}

#[test]
fn files_uses_existing_lock_and_releases_it() {
    let s = Server::new();
    s.set("/pdf", Reply::new(200, PDF));
    let f = Fixture::new(&[("1", s.url("/pdf"))]);
    let lock = fs::OpenOptions::new()
        .read(true)
        .write(true)
        .create_new(true)
        .open(f.root.join(".lawfetch.lock"))
        .unwrap();
    lock.try_lock().unwrap();
    exit(f.command(Some(&s.origin), &[]), 1);
    assert!(s.calls().is_empty());
    drop(lock);
    exit(f.command(Some(&s.origin), &[]), 0);
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(s.calls().len(), 1);
}

#[test]
fn no_length_stream_is_capped_and_exact_limit_is_accepted() {
    let s = Server::new();
    let mut oversized = Reply::new(200, b"%PDF-123456789");
    oversized.length = None;
    s.set("/big", oversized);
    let mut exact = Reply::new(200, b"%PDF-123");
    exact.length = None;
    s.set("/exact", exact);
    let f = Fixture::new(&[("1", s.url("/big")), ("2", s.url("/exact"))]);
    exit(f.command(Some(&s.origin), &["--max-bytes", "8"]), 1);
    let m = f.manifest();
    assert_eq!(m["failed"][0]["reason"], "body exceeds max-bytes (8)");
    assert_eq!(m["files"][0]["bytes"], 8);
    assert!(!f.files.join("attached_1.pdf").exists());
    assert_eq!(
        fs::read(f.files.join("attached_2.pdf")).unwrap(),
        b"%PDF-123"
    );
    assert_eq!(s.calls(), ["/big", "/exact"]);
}

#[test]
fn corrupt_cache_and_orphans_recover_without_extra_requests() {
    let s = Server::new();
    s.set("/first", Reply::new(200, PDF));
    s.set("/second", Reply::new(404, b""));
    let f = Fixture::new(&[("1", s.url("/first")), ("2", s.url("/second"))]);
    exit(f.command(Some(&s.origin), &[]), 1);
    fs::write(f.files.join("attached_1.pdf"), b"broken").unwrap();
    fs::write(f.files.join("attached_2.hwp"), HWP).unwrap();
    fs::write(f.files.join(".lawfetch-123-4.tmp"), b"partial").unwrap();
    s.set("/first", Reply::new(200, HWP));
    s.set("/second", Reply::new(200, ZIP));
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(s.calls(), ["/first", "/second", "/first", "/second"]);
    assert_eq!(fs::read(f.files.join("attached_1.hwp")).unwrap(), HWP);
    assert_eq!(fs::read(f.files.join("attached_2.zip")).unwrap(), ZIP);
    assert_eq!(snapshot(&f.files).len(), 3);
    exit(f.verify(), 0);
}

#[test]
fn verify_signature_independently_of_hash_and_size() {
    let s = Server::new();
    s.set("/pdf", Reply::new(200, PDF));
    let f = Fixture::new(&[("1", s.url("/pdf"))]);
    exit(f.command(Some(&s.origin), &[]), 0);
    let wrong = b"<html>invalid</html>";
    let mut m = f.manifest();
    m["files"][0]["sha256"] = json!(sha256(wrong));
    m["files"][0]["bytes"] = json!(wrong.len());
    fs::write(f.files.join("attached_1.pdf"), wrong).unwrap();
    fs::write(
        f.files.join("manifest.json"),
        serde_json::to_vec(&m).unwrap(),
    )
    .unwrap();
    exit(f.verify(), 1);
}

#[test]
fn legacy_pdf_key_and_non_download_missing_are_supported() {
    let s = Server::new();
    s.set("/pdf", Reply::new(200, PDF));
    let f = Fixture::new(&[("1", s.url("/pdf"))]);
    let mut m: Value = serde_json::from_slice(&f.source()).unwrap();
    let target = m["missing"][0].as_object_mut().unwrap();
    let url = target.remove("pdf").unwrap();
    target.insert("원문PDF".into(), url);
    m["missing"].as_array_mut().unwrap().push(json!({
        "tool":"get_article","arguments":{},"reason":"unavailable"
    }));
    fs::write(f.dir.join("manifest.json"), serde_json::to_vec(&m).unwrap()).unwrap();
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(s.calls(), ["/pdf"]);
    assert_eq!(f.manifest()["files"].as_array().unwrap().len(), 1);
}

#[test]
fn injected_clock_enforces_files_delay_even_after_failure() {
    use lawfetch::{
        Result,
        files::{Download, Failure},
        kst_timestamp,
        runner::{Clock, FileTransport, FilesConfig, files},
    };
    use std::{cell::Cell, rc::Rc};
    struct TestClock(Rc<Cell<Duration>>);
    impl Clock for TestClock {
        fn monotonic(&self) -> Duration {
            self.0.get()
        }
        fn timestamp(&self) -> Result<String> {
            kst_timestamp(0)
        }
        fn sleep(&mut self, duration: Duration) {
            self.0.set(self.0.get() + duration);
        }
    }
    struct TestTransport {
        time: Rc<Cell<Duration>>,
        starts: Vec<Duration>,
    }
    impl FileTransport for TestTransport {
        fn get(&mut self, _: &str, _: u64) -> std::result::Result<Download, Failure> {
            self.starts.push(self.time.get());
            self.time.set(self.time.get() + Duration::from_millis(7));
            if self.starts.len() == 1 {
                return Err(Failure::new("HTTP 404", Some(404)));
            }
            Ok(Download {
                bytes: PDF.to_vec(),
                length: Some(PDF.len() as u64),
                content_type: None,
                content_disposition: None,
            })
        }
    }
    let origin = "http://127.0.0.1:12345";
    let f = Fixture::new(&[
        ("1", format!("{origin}/first")),
        ("2", "http://127.0.0.1:12346/forbidden".into()),
        ("3", format!("{origin}/second")),
        ("4", format!("{origin}/third")),
    ]);
    let config = FilesConfig {
        dir: f.dir.clone(),
        delay_ms: 1000,
        timeout_s: 3,
        max_bytes: 1000,
        allow_origin: Some(origin.into()),
    };
    let time = Rc::new(Cell::new(Duration::ZERO));
    let mut transport = TestTransport {
        time: time.clone(),
        starts: Vec::new(),
    };
    let stats = files(&config, &mut transport, &mut TestClock(time)).unwrap();
    assert_eq!((stats.ok, stats.failed, stats.skipped), (2, 2, 0));
    assert_eq!(transport.starts, [0, 1007, 2014].map(Duration::from_millis));
}

#[test]
fn origin_validation_uses_exact_authority() {
    use lawfetch::files::{check_allow_origin, check_url};
    assert!(check_url("https://www.law.go.kr/LSW/flDownload.do?flSeq=1", None).is_ok());
    for url in [
        "https://www.law.go.kr.evil.invalid/a",
        "https://www.law.go.kr@127.0.0.1/a",
        "https://www.law.go.kr:443/a",
        "https://www.law.go.kr\\@127.0.0.1/a",
        "http://www.law.go.kr/a",
        "https://www.law.go.kr/a#fragment",
    ] {
        assert!(check_url(url, None).is_err(), "{url}");
    }
    let allowed = "http://127.0.0.1:12345";
    assert!(check_allow_origin(allowed).is_ok());
    assert!(check_url(&format!("{allowed}/a"), Some(allowed)).is_ok());
    assert!(check_url("http://127.0.0.1:12346/a", Some(allowed)).is_err());
    for origin in [
        "http://127.0.0.1:12345/",
        "http://127.0.0.1:12345?a=1",
        "http://127.0.0.1:99999",
        "http://127.0.0.1:",
    ] {
        assert!(check_allow_origin(origin).is_err(), "{origin}");
    }
}

#[test]
fn killed_process_preserves_first_record_and_releases_lock() {
    use std::{process::Child, time::Instant};
    struct ChildGuard(Child);
    impl Drop for ChildGuard {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    let s = Server::new();
    s.set("/first", Reply::new(200, PDF));
    let gate = Arc::new(AtomicBool::new(false));
    let mut second = Reply::new(200, HWP);
    second.hold = Some(gate.clone());
    s.set("/second", second);
    let f = Fixture::new(&[("1", s.url("/first")), ("2", s.url("/second"))]);
    let mut child = ChildGuard(
        Command::new(env!("CARGO_BIN_EXE_lawfetch"))
            .args(["files", "--dir"])
            .arg(&f.dir)
            .args([
                "--delay-ms",
                "0",
                "--timeout-s",
                "10",
                "--allow-origin",
                &s.origin,
            ])
            .spawn()
            .unwrap(),
    );
    let start = Instant::now();
    while s.calls().len() < 2 && start.elapsed() < Duration::from_secs(5) {
        thread::sleep(Duration::from_millis(10));
    }
    assert_eq!(s.calls(), ["/first", "/second"]);
    let partial = f.manifest();
    assert_eq!(partial["files"].as_array().unwrap().len(), 1);
    assert!(partial["finished_at"].is_null());
    child.0.kill().unwrap();
    assert!(!child.0.wait().unwrap().success());
    gate.store(true, Ordering::Relaxed);
    exit(f.command(Some(&s.origin), &[]), 0);
    assert_eq!(s.calls(), ["/first", "/second", "/second"]);
    exit(f.verify(), 0);
}
