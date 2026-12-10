use lawfetch::runner::{Clock, Config, Paced, Stats, Transport};
use lawfetch::{
    Info, Number, Planner, Request, Response, Result, kst_timestamp, next_streak, remaining_delay,
};
use serde_json::{Value, json};
use std::{cell::Cell, rc::Rc, time::Duration};

#[test]
fn parses_article_and_attached_branches() {
    assert_eq!(
        Number::article("제173조의2").unwrap(),
        Number {
            no: 173,
            branch: Some(2)
        }
    );
    assert_eq!(Number::form("별표 1의2").unwrap().stem(), "1_2");
    for bad in ["제0조", "제1조의0", "제1조의2의3", "제1조/../"] {
        assert!(Number::article(bad).is_err());
    }
}

#[test]
fn kst_calendar_and_leap_day() {
    assert_eq!(kst_timestamp(0).unwrap(), "1970-01-01T09:00:00+09:00");
    assert_eq!(
        kst_timestamp(1709218800).unwrap(),
        "2024-03-01T00:00:00+09:00"
    );
}

fn info() -> Info {
    let request = Request::info("010513");
    let bytes =
        include_bytes!("../../../slice/fixtures/lawgokr/010513/289411_20261209/law_info.json");
    Info::parse("010513", &Response::decode(bytes, &request).unwrap()).unwrap()
}

fn body(v: Value) -> Response {
    Response {
        body: v,
        is_error: false,
        server_version: None,
    }
}

#[test]
fn pagination_progress_and_duplicate_rejection() {
    let mut p = Planner::new(info());
    let page = (1..=100)
        .map(|i| json!({"조문":format!("제{i}조")}))
        .collect::<Vec<_>>();
    p.advance(&body(json!({"조문수":102,"offset":0,"조문목록":page})))
        .unwrap();
    assert_eq!(p.next().unwrap().arguments["offset"], 100);
    assert!(
        p.advance(&body(
            json!({"조문수":102,"offset":100,"조문목록":[{"조문":"제101조"},{"조문":"제100조"}]})
        ))
        .is_err()
    );
    p.advance(&body(
        json!({"조문수":102,"offset":100,"조문목록":[{"조문":"제101조"},{"조문":"제102조"}]}),
    ))
    .unwrap();
    assert_eq!(p.next().unwrap().tool, "get_structure");
}

#[test]
fn pagination_rejects_stalled_or_changed_total() {
    let mut p = Planner::new(info());
    assert!(
        p.advance(&body(json!({"조문수":2,"offset":0,"조문목록":[]})))
            .is_err()
    );
    p.advance(&body(
        json!({"조문수":2,"offset":0,"조문목록":[{"조문":"제1조"}]}),
    ))
    .unwrap();
    assert!(
        p.advance(&body(
            json!({"조문수":3,"offset":1,"조문목록":[{"조문":"제2조"}]})
        ))
        .is_err()
    );
}

#[test]
fn consecutive_failure_counter_resets() {
    assert_eq!(next_streak(4, true), 5);
    assert_eq!(next_streak(4, false), 0);
}

struct FakeClock(Rc<Cell<Duration>>);
impl Clock for FakeClock {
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
struct FakeTransport {
    clock: Rc<Cell<Duration>>,
    starts: Vec<Duration>,
}
impl Transport for FakeTransport {
    fn post(&mut self, _endpoint: &str, _body: &[u8]) -> Result<Vec<u8>> {
        self.starts.push(self.clock.get());
        self.clock.set(self.clock.get() + Duration::from_millis(7));
        Ok(Vec::new())
    }
}

#[test]
fn injected_clock_enforces_delay_between_request_end_and_start() {
    let time = Rc::new(Cell::new(Duration::ZERO));
    let mut clock = FakeClock(Rc::clone(&time));
    let mut transport = FakeTransport {
        clock: Rc::clone(&time),
        starts: Vec::new(),
    };
    let config = Config {
        law_id: "010513".into(),
        out: "unused".into(),
        endpoint: "unused".into(),
        delay_ms: 1000,
        timeout_s: 30,
        max_calls: Some(3),
    };
    let mut stats = Stats::default();
    let mut paced = Paced::new(&config, &mut transport, &mut clock);
    let req = Request::info("010513");
    assert!(paced.call(&req, &mut stats).unwrap().is_some());
    time.set(time.get() + Duration::from_millis(200));
    assert!(paced.call(&req, &mut stats).unwrap().is_some());
    assert!(paced.call(&req, &mut stats).unwrap().is_some());
    assert!(paced.call(&req, &mut stats).unwrap().is_none());
    assert_eq!(
        transport.starts,
        vec![
            Duration::ZERO,
            Duration::from_millis(1007),
            Duration::from_millis(2014)
        ]
    );
    assert_eq!(stats.calls, 3);
    assert_eq!(
        remaining_delay(
            Some(Duration::ZERO),
            Duration::from_secs(2),
            Duration::from_secs(1)
        ),
        Duration::ZERO
    );
}
