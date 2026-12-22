# Rust Security

Apply these rules when implementing or reviewing security-sensitive Rust code. The shared security rules decide what to protect: load `rules/security/index.md` and the topic rule for each affected boundary. This file only names the Rust crates and APIs that implement them; where the two differ, the shared rule wins. Cryptography follows `references/cryptography.md`.

## Data (`rules/security/references/data.md`)

* Bind parameters with `sqlx` (`query!`, `query_as!`, or `query(...).bind(...)`; `sqlx` 0.9 rejects non-literal SQL unless wrapped in `AssertSqlSafe`) or the `diesel` query builder; never build SQL with `format!`, and never use `AssertSqlSafe` or `sql_query` on strings containing input.

## Files, processes, and deserialization (`rules/security/references/files.md`)

* Start processes with `std::process::Command` and separate `arg` calls on Rust 1.77.2 or later, which rejects batch-file arguments it cannot escape (CVE-2024-24576); never pass untrusted input through `CommandExt::raw_arg` or a shell.
* Resolve untrusted paths inside a capability root with `cap-std` `Dir`; a check with `fs::canonicalize` alone is a snapshot open to symlink races.
* Deserialize untrusted data with `serde` into explicit types, keep `serde_json`'s default recursion limit (do not enable `unbounded_depth`), bound the input size before parsing, and never use `bincode` (unmaintained since 2026); use `postcard` or `rkyv` with validation for binary formats.
* Parse untrusted XML with `quick-xml` using only its default `PredefinedEntityResolver`, or with `Reader` without expanding `Event::GeneralRef` yourself; never resolve DTD-declared or external entities, and bound the input size and nesting depth.
* Compile only trusted regular expressions; for user-supplied patterns, limit the pattern length and set `RegexBuilder::size_limit`. Use the `regex` crate (linear time), never `fancy-regex` on untrusted input, because it backtracks.

## Network and web (`rules/security/references/network.md`, `rules/security/references/web.md`, `rules/security/references/api.md`)

* Make HTTP calls with `reqwest` and its default rustls backend, set explicit connect and request timeouts (there is no default timeout), and set `redirect::Policy::none()` or a custom policy where the SSRF rule requires revalidating each redirect.
* Never install a `rustls` certificate verifier that accepts every certificate, and never call `danger_accept_invalid_certs(true)`.
* In `axum`, bound every body with `tower_http::limit::RequestBodyLimitLayer`, because `DefaultBodyLimit` (2 MB) covers only `Bytes`-based extractors; `axum` and `actix-web` have no built-in CSRF protection, so apply the shared CSRF rule explicitly.

## Logging (`rules/security/references/logging.md`)

* Wrap secrets in `secrecy::SecretBox` or `SecretString` so `Debug` output and `tracing` fields stay redacted; `tracing` has no built-in redaction.

## Memory safety (`rules/security/references/memory.md`)

* Unsafe code and FFI follow `references/unsafe-and-ffi.md`; crates that need no unsafe code set `unsafe_code = "forbid"`.

## Supply chain (`rules/security/references/supply-chain.md`)

* Run `cargo deny check` or `cargo audit` against the RustSec database in CI, build with `--locked`, and delay new releases with `global-min-publish-age`.
* Treat `build.rs` and procedural macros as code that runs on every developer machine: in 2026 a compromised crate's `build.rs` ran its payload on `cargo check` and rust-analyzer alone. Review them before adding or updating a dependency.
* Publish your own crates through crates.io trusted publishing and enable the trusted-publishing-only mode, which disables API tokens.
