// Rust syntax showcase: traits, enums, iterators, and error handling
use std::collections::HashMap;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum JobStatus {
    Queued,
    Running { attempt: u32 },
    Done { duration_ms: u64 },
    Failed(String),
}

pub trait Scheduler {
    fn enqueue(&mut self, id: &str) -> Result<usize, String>;
    fn status(&self, id: &str) -> Option<&JobStatus>;
}

pub struct LocalQueue {
    jobs: HashMap<String, JobStatus>,
    capacity: usize,
}

impl LocalQueue {
    pub fn with_capacity(capacity: usize) -> Self {
        Self {
            jobs: HashMap::with_capacity(capacity),
            capacity,
        }
    }

    pub fn completed_count(&self) -> usize {
        self.jobs
            .values()
            .filter(|st| matches!(st, JobStatus::Done { .. }))
            .count()
    }
}

impl Scheduler for LocalQueue {
    fn enqueue(&mut self, id: &str) -> Result<usize, String> {
        if self.jobs.len() >= self.capacity {
            return Err(format!("queue full (limit {})", self.capacity));
        }
        self.jobs.insert(id.to_owned(), JobStatus::Queued);
        Ok(self.jobs.len())
    }

    fn status(&self, id: &str) -> Option<&JobStatus> {
        self.jobs.get(id)
    }
}
