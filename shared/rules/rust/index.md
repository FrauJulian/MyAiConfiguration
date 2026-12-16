# Rust Rules

For Rust work, check `edition` and `rust-version` in `Cargo.toml` first, then open only the topic rules relevant to the task. Load the shared security rules (`rules/security/index.md` / `rules-security`) for every security-relevant change; security and cryptography have priority over performance.

| Topic | Rule |
| --- | --- |
| Language style and code organization | `references/coding-style.md` |
| Choosing a specific type for performance and safety | `references/types.md` |
| Errors, panics, and overflow | `references/safety-and-errors.md` |
| Unsafe code and FFI | `references/unsafe-and-ffi.md` |
| Async work and concurrency | `references/async-and-concurrency.md` |
| Performance | `references/performance.md` |
| Security | `references/security.md` |
| Cryptography and secrets | `references/cryptography.md` |
| Tests, dependencies, and tooling | `references/testing-and-dependencies.md` |
