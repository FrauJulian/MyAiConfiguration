# Rust Safety and Error Handling

Apply these rules when handling external input, failures, panics, integer arithmetic, or logging.

* Return `Result` for recoverable errors and propagate with `?`; reserve panics for bugs and broken invariants.
* Define library errors as enums with `thiserror`, mark them `#[non_exhaustive]`, and keep causes with `#[source]` or `#[from]`. Use `anyhow::Result` with `.context(...)` in binaries only, never in a library's public API.
* Deny `clippy::unwrap_used` outside tests, and use `expect("...")` only with a message that states why failure is impossible.
* Set `overflow-checks = true` in `[profile.release]` for code handling money, sizes, or untrusted lengths, or use `checked_*` and `strict_*` arithmetic explicitly; release builds otherwise wrap silently.
* Choose `panic = "abort"` only when no code relies on `catch_unwind`, including thread-pool and per-request isolation in servers.
* Recover from `Mutex` poisoning deliberately with `PoisonError::into_inner`, and never rely on poisoning for soundness.
* Validate size, range, format, and allowed values at system boundaries before expensive parsing or allocation, and bound every attacker-controlled amount of work under the security baseline.
* Log with `tracing` structured fields, never with secrets, tokens, or personal data in fields or `Debug` output, following the shared logging rule.
