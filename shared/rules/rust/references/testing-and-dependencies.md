# Rust Testing and Dependencies

Apply these rules when changing tests, dependencies, Cargo configuration, CI, or lints. Supply-chain policy follows `rules/security/references/supply-chain.md`.

* Run `cargo fmt --check`, `cargo clippy --all-targets --all-features --locked -- -D warnings`, and `cargo test --locked` (or `cargo nextest run` plus doctests, which nextest skips) in CI.
* Add `proptest` for invariants, `cargo-fuzz` for parsers of untrusted input, `insta` for snapshot output, and `cargo-mutants` to find untested logic.
* Commit `Cargo.lock`, build with `--locked`, and pin the toolchain in `rust-toolchain.toml`.
* Declare `rust-version` and test it in a CI job with that exact toolchain; keep resolver `"3"` (the edition 2024 default) so dependency updates respect it.
* Run `cargo deny check` (advisories, licenses, bans, sources) or `cargo audit` in CI, and use `cargo vet` where the organization shares audits.
* Delay new dependency releases with Cargo's `global-min-publish-age` (Rust 1.100), and keep the `unused_dependencies` warning on and act on it.
* Review `build.rs` scripts and procedural macros of new dependencies before adoption, because they run arbitrary code at build time.
* Prefer the standard library and existing dependencies; add a crate only when it is maintained, widely used, and free of open RustSec advisories.
