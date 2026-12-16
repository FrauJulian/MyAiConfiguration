# Rust Unsafe Code and FFI

Apply these rules when writing or reviewing `unsafe` code, raw pointers, uninitialized memory, or foreign function interfaces. The shared memory safety rule (`rules/security/references/memory.md`) decides when unsafe code is allowed; this file names the Rust mechanics.

* Precede every `unsafe` block with a `// SAFETY:` comment that states the invariants it relies on, and enforce it with `clippy::undocumented_unsafe_blocks` and `clippy::multiple_unsafe_ops_per_block`.
* Document each `unsafe fn` with a `# Safety` section, and wrap its operations in explicit `unsafe {}` blocks, as `unsafe_op_in_unsafe_fn` requires in edition 2024.
* Declare foreign items in `unsafe extern "C"` blocks and mark verified items `safe`; write `#[unsafe(no_mangle)]` and `#[unsafe(export_name = "...")]`.
* Give every type that crosses FFI `#[repr(C)]` or `#[repr(transparent)]`, and generate bindings with `bindgen`, or `cxx` for C++, instead of writing them by hand.
* Use `MaybeUninit<T>` for uninitialized memory, never `mem::uninitialized`, and never `mem::zeroed` for types without a valid all-zero value (references, `NonNull`, most enums).
* Never create aliasing `&mut` references or `&T` to concurrently mutated data; take raw pointers to places with `&raw const` and `&raw mut`, and replace `static mut` with atomics, `Mutex`, or `OnceLock`.
* Run the tests of unsafe code under Miri (`cargo +nightly miri test`) and under AddressSanitizer or ThreadSanitizer (`RUSTFLAGS=-Zsanitizer=address cargo +nightly test -Zbuild-std --target <triple>`); Miri sees only executed paths and cannot run FFI.
* Fuzz every parser of untrusted input that touches unsafe code with `cargo-fuzz`, and review unsafe code in dependencies, using `cargo-geiger` counts as a starting point, not a verdict.
