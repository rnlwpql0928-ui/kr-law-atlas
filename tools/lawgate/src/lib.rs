pub mod bind;
pub mod fields;
pub mod lean;
pub mod model;
pub mod numbers;
pub mod progress;
pub mod spans_cmp;

pub type InputResult<T> = Result<T, String>;

#[derive(Default, Debug)]
pub struct Report {
    pub lines: Vec<String>,
    pub errors: usize,
}

impl Report {
    pub fn error(&mut self, message: impl Into<String>) {
        self.errors += 1;
        self.lines.push(format!("ERROR {}", message.into()));
    }

    pub fn warn(&mut self, message: impl Into<String>) {
        self.lines.push(format!("WARN {}", message.into()));
    }

    pub fn text(&self) -> String {
        self.lines.join("\n") + "\n"
    }
}
