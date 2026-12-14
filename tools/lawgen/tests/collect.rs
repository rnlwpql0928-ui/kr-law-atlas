mod common;
use common::Temp;
use lawgen::{
    Result, atomic_write,
    collect::{Clock, Collector, Outcome, Request, Response, Transport, verify},
};
use std::{cell::RefCell, collections::VecDeque, fs, rc::Rc, time::Duration};

#[derive(Clone, Default)]
struct FakeClock {
    now: Rc<RefCell<Duration>>,
    sleeps: Vec<Duration>,
}
impl Clock for FakeClock {
    fn monotonic(&self) -> Duration {
        *self.now.borrow()
    }
    fn timestamp(&self) -> Result<String> {
        Ok("2026-12-10T23:00:00+09:00".into())
    }
    fn sleep(&mut self, d: Duration) {
        self.sleeps.push(d);
        *self.now.borrow_mut() += d;
    }
}
struct FakeHttp {
    now: Rc<RefCell<Duration>>,
    responses: VecDeque<std::result::Result<Response, &'static str>>,
    starts: Vec<Duration>,
}
impl Transport for FakeHttp {
    fn request(&mut self, _: &Request, _: u64) -> Result<Response> {
        self.starts.push(*self.now.borrow());
        *self.now.borrow_mut() += Duration::from_millis(100);
        self.responses
            .pop_front()
            .expect("unexpected request")
            .map_err(Into::into)
    }
}
fn http(
    clock: &FakeClock,
    responses: Vec<std::result::Result<Response, &'static str>>,
) -> FakeHttp {
    FakeHttp {
        now: clock.now.clone(),
        responses: responses.into(),
        starts: vec![],
    }
}
fn response(status: u16, text: &str) -> std::result::Result<Response, &'static str> {
    Ok(Response {
        status,
        body: text.as_bytes().to_vec(),
    })
}
const VALID: &str = r#"<input id="lsId" value="00123"/><div class="lawcon"><p class="pty1_p4">제1조(목적) 글</p></div>"#;
fn request(n: u32) -> Request {
    Request::web(&n.to_string(), "20261210").unwrap()
}
#[test]
fn pace_and_retry() {
    let t = Temp::new("pace");
    let clock = FakeClock::default();
    let h = http(
        &clock,
        vec![
            Err("timeout"),
            response(503, "temporary"),
            Err("reset"),
            response(200, VALID),
            response(200, VALID),
        ],
    );
    let mut c = Collector::new(t.path(), 1100, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Data(_)));
    assert!(matches!(c.call(&request(2)).unwrap(), Outcome::Data(_)));
    let (h, clock) = c.into_parts();
    assert_eq!(
        h.starts.iter().map(Duration::as_millis).collect::<Vec<_>>(),
        [0, 5100, 20200, 65300, 66400]
    );
    assert_eq!(
        clock
            .sleeps
            .iter()
            .map(Duration::as_millis)
            .collect::<Vec<_>>(),
        [5000, 15000, 45000, 1000]
    );
    let ledger = fs::read_to_string(t.path().join("ledger.jsonl")).unwrap();
    assert_eq!(ledger.lines().count(), 5);
    assert_eq!(ledger.matches("\"outcome\":\"retry\"").count(), 3);
}
#[test]
fn blocked_and_invalid() {
    for (status, body) in [(403, VALID), (429, VALID), (200, "<html>captcha</html>")] {
        let t = Temp::new("blocked");
        let clock = FakeClock::default();
        let h = http(&clock, vec![response(status, body)]);
        let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
        assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Stopped));
        let state = fs::read_to_string(t.path().join("state.json")).unwrap();
        assert!(state.contains("stopped"));
        let (h, _) = c.into_parts();
        assert_eq!(h.starts.len(), 1);
    }
    let t = Temp::new("invalid");
    let clock = FakeClock::default();
    let h = http(&clock, vec![response(200, "invalid"), response(200, VALID)]);
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Failed));
    assert!(!t.path().join("web/1_20261210.html").exists());
    assert!(matches!(c.call(&request(2)).unwrap(), Outcome::Data(_)));
    assert!(
        fs::read_to_string(t.path().join("ledger.jsonl"))
            .unwrap()
            .contains("\"outcome\":\"invalid\"")
    );
}
#[test]
fn streak_and_retry_exhausted() {
    let t = Temp::new("streak");
    let clock = FakeClock::default();
    let h = http(
        &clock,
        vec![
            response(500, "err"),
            response(500, "err"),
            response(500, "err"),
            response(500, "err"),
            response(404, "err"),
            response(404, "err"),
        ],
    );
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Failed));
    assert!(matches!(c.call(&request(2)).unwrap(), Outcome::Failed));
    assert!(matches!(c.call(&request(3)).unwrap(), Outcome::Stopped));
    assert_eq!(c.into_parts().0.starts.len(), 6);
}
#[test]
fn resume_verify_and_refetch() {
    let t = Temp::new("resume");
    let clock = FakeClock::default();
    let h = http(&clock, vec![response(200, VALID)]);
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Data(_)));
    drop(c);
    fs::write(
        t.path().join("laws.jsonl"),
        r#"{"mst":"1","ef_yd":"20261210","법령구분":"대통령령"}"#,
    )
    .unwrap();
    assert_eq!(verify(t.path()).unwrap(), 0);
    let clock = FakeClock::default();
    let h = http(&clock, vec![]);
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Data(_)));
    assert_eq!(c.into_parts().0.starts.len(), 0);
    fs::write(t.path().join("web/1_20261210.html"), "corrupt").unwrap();
    assert_eq!(verify(t.path()).unwrap(), 1);
    let clock = FakeClock::default();
    let h = http(&clock, vec![response(200, VALID)]);
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Data(_)));
    assert_eq!(c.into_parts().0.starts.len(), 1);
    assert_eq!(verify(t.path()).unwrap(), 0);
}
#[test]
fn atomic_failure_and_delay_rejection() {
    let t = Temp::new("atomic");
    let dir = t.path().join("web/1_20261210.html");
    fs::create_dir_all(&dir).unwrap();
    assert!(atomic_write(&dir, b"half").is_err());
    assert!(dir.is_dir());
    assert_eq!(fs::read_dir(dir.parent().unwrap()).unwrap().count(), 1);
    let clock = FakeClock::default();
    let h = http(&clock, vec![]);
    assert!(Collector::new(t.path(), 999, h, clock).is_err());
}

#[test]
fn list_pagination_merge_exclusion_and_hierarchy() {
    use lawgen::collect::{fetch, list};
    use serde_json::{Value, json};
    let t = Temp::new("listing");
    let envelope = |total: usize, rows: Vec<Value>| {
        let payload = json!({"총건수":total,"법령목록":rows});
        response(
            200,
            &json!({"jsonrpc":"2.0","id":1,"result":{"content":[{"text":payload.to_string()}]}})
                .to_string(),
        )
    };
    let law = |mst: &str, ef: &str, kind: &str| json!({"mst":mst,"ef_yd":ef,"법령명":"시험법","법령구분":kind});
    let a = law("2", "20261210", "법률");
    let b = law("2", "20261211", "법률");
    let excluded = law("3", "20261210", "대법원규칙");
    let decree = law("10", "20261210", "대통령령");
    let clock = FakeClock::default();
    let h = http(
        &clock,
        vec![
            envelope(3, vec![a.clone(), excluded]),
            envelope(3, vec![b.clone()]),
            envelope(2, vec![a, decree]),
        ],
    );
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert_eq!(list(&mut c, &["법".into(), "령".into()]).unwrap(), 0);
    assert_eq!(c.into_parts().0.starts.len(), 3);
    let rows: Vec<Value> = fs::read_to_string(t.path().join("laws.jsonl"))
        .unwrap()
        .lines()
        .map(|l| serde_json::from_str(l).unwrap())
        .collect();
    assert_eq!(rows.len(), 3);
    assert_eq!(rows[0]["mst"], "2");
    assert_eq!(rows[0]["queries"], json!(["법", "령"]));
    assert_eq!(rows[1]["ef_yd"], "20261211");
    assert_eq!(rows[2]["mst"], "10");
    assert_eq!(
        fs::read_to_string(t.path().join("laws_excluded.jsonl"))
            .unwrap()
            .lines()
            .count(),
        1
    );
    assert!(
        fs::read_to_string(t.path().join("list_diagnostics.jsonl"))
            .unwrap()
            .contains("mst_multiple_effective_dates")
    );
    let clock = FakeClock::default();
    let h=http(&clock,vec![response(200,&json!({"jsonrpc":"2.0","id":4,"result":{"content":[{"text":json!({"법령명":"시험법","체계도":[]}).to_string()}]}}).to_string())]);
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert_eq!(
        fetch(&mut c, &t.path().join("laws.jsonl"), "hier", None).unwrap(),
        0
    );
    assert_eq!(c.into_parts().0.starts.len(), 1);
    assert!(t.path().join("hierarchy/2.json").is_file());
}

#[test]
fn interrupted_commit_recovered_without_network() {
    use serde_json::json;
    let t = Temp::new("crash-recovery");
    let r = request(1);
    let raw = VALID.as_bytes();
    let path = t.path().join(&r.path);
    atomic_write(&path, raw).unwrap();
    let e = json!({"request_id":1,"kind":"web","target":r.target,"path":"web/1_20261210.html","outcome":"ok","bytes":raw.len(),"sha256":lawgen::sha256(raw),"attempt":1,"ts":"2026-12-10T23:00:00+09:00","http":200,"elapsed_ms":100,"error":null});
    lawgen::write_json(
        &t.path().join("state.json"),
        &json!({"status":"committing","target":r.target,"pending":e,"sequence":1}),
    )
    .unwrap();
    let leftover = t.path().join("web/.lawgen-999999-1.tmp");
    fs::write(&leftover, b"unfinished").unwrap();
    let clock = FakeClock::default();
    let h = http(&clock, vec![]);
    let mut c = Collector::new(t.path(), 1000, h, clock).unwrap();
    assert!(matches!(c.call(&r).unwrap(), Outcome::Data(_)));
    assert!(!leftover.exists());
    assert_eq!(c.into_parts().0.starts.len(), 0);
    assert_eq!(
        fs::read_to_string(t.path().join("ledger.jsonl"))
            .unwrap()
            .lines()
            .count(),
        1
    );
}

/// 법령 글에 「접근 차단」 같은 말이 있어도 바른 법령 화면이면 멈추지 않는다(2026-12-11 실제 화면, MST 153871).
/// 조문이 없는 법령 화면(신원만 맞고 `lawcon`이 없음, MST 31205)도 받는다.
#[test]
fn real_law_pages_with_block_words_or_no_articles_are_data() {
    let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/fixtures/web_extra");
    for (mst, ef) in [("153871", "20140810"), ("31205", "19521004")] {
        let body = fs::read(format!("{dir}/{mst}_{ef}.html")).unwrap();
        let t = Temp::new("realpage");
        let clock = FakeClock::default();
        let h = http(&clock, vec![Ok(Response { status: 200, body })]);
        let mut c = Collector::new(t.path(), 1100, h, clock).unwrap();
        let r = Request::web(mst, ef).unwrap();
        assert!(matches!(c.call(&r).unwrap(), Outcome::Data(_)), "{mst}");
        assert!(t.path().join(format!("web/{mst}_{ef}.html")).exists());
    }
    // 차단 글자만 있고 법령 화면이 아닌 몸체는 여전히 멈춘다.
    let t = Temp::new("blockpage");
    let clock = FakeClock::default();
    let h = http(&clock, vec![response(200, "<html>접근 차단 안내</html>")]);
    let mut c = Collector::new(t.path(), 1100, h, clock).unwrap();
    assert!(matches!(c.call(&request(1)).unwrap(), Outcome::Stopped));
}
