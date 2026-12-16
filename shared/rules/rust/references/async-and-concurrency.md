# Rust Async and Concurrency

Apply these rules when adding or changing async code, threads, locks, channels, or background tasks.

* Never block a Tokio worker thread: move blocking I/O to `spawn_blocking` and CPU-heavy work to `rayon` or a bounded pool. `spawn_blocking` work cannot be aborted once started, so keep it short.
* Use `std::sync::Mutex` (or `parking_lot`) for plain data and never hold its guard across `.await`; use `tokio::sync::Mutex` only for resources such as connections that must stay locked across `.await`. Enable `clippy::await_holding_lock`.
* In `tokio::select!`, use only cancellation-safe futures (`mpsc::Receiver::recv`, `accept`) or pin the future outside the loop; `read_exact`, `write_all`, and `Mutex::lock` lose data or queue position when cancelled.
* Use bounded channels (`mpsc::channel(n)`, `sync_channel(n)`) for backpressure; use an unbounded channel only where the producer is provably bounded.
* Track spawned tasks in a `JoinSet` or `TaskTracker` and propagate shutdown with `CancellationToken`; never detach tasks whose errors matter.
* Wrap every network or external wait in `tokio::time::timeout`, and limit concurrent work with `Semaphore`.
* Return `impl Future<Output = T> + Send` from public async functions and trait methods whose futures callers spawn.
* Choose atomic orderings deliberately: `Relaxed` only for standalone counters, `Release` and `Acquire` to publish data, and a lock when several values must change together.
