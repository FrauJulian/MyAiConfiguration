# Rust Coding Style

Apply these rules when editing Rust syntax, module structure, and everyday code organization.

* Follow the style already used in the crate and `rustfmt`. Before using newer syntax, check `edition` and `rust-version` in `Cargo.toml`: let chains need edition 2024 (Rust 1.88), and raising either value needs approval.
* Bind locals with `let` and inference. Annotate only where inference fails or picks the wrong type (numeric literals, `collect`, `parse`), preferring a turbofish or a literal suffix.
* Configure lints in the `[lints]` or `[workspace.lints]` table, not in crate attributes. Enable `clippy::pedantic` at warn and allow its noisy members (such as `module_name_repetitions`) with a reason.
* Silence a lint with `#[expect(lint, reason = "...")]`, not `#[allow]`, so stale suppressions fail; enforce reasons with `clippy::allow_attributes_without_reason`.
* Set `unsafe_code = "forbid"` in `[lints.rust]` for every crate that does not need unsafe code; the unsafe and FFI rule covers the others.
* Take `&str`, `&[T]`, `&Path`, or `impl AsRef<...>` parameters instead of owned values, `&String`, or `&Vec<T>`.
* Prefer iterator adapters, `match`, `if let`, let-else, and `?` over index loops and nested conditions.
* Keep modules and functions focused, make visibility as narrow as possible (`pub(crate)` before `pub`), and mark public enums and structs that may grow `#[non_exhaustive]`.
