# Rust Performance

Apply these rules when optimizing code or reviewing runtime and resource costs. Security and correctness come first: never trade a security control for speed.

* Establish a representative baseline first: benchmark with `criterion` or `divan` and profile with `cargo flamegraph` or `perf` before changing code, and compare against the baseline afterwards.
* Write allocation-free code by default when it reads as clearly: borrow instead of `clone`, pre-size with `with_capacity` or `reserve`, return `Cow<'_, str>` when the result is usually unchanged, and use iterators instead of intermediate `Vec`s. Choose types with `references/types.md`.
* Use `SmallVec`, `ArrayVec`, or `bytes::Bytes` only where profiling shows small-collection or buffer-copy costs.
* Keep `HashMap`'s default SipHash for attacker-controlled keys; switch to `foldhash`, `ahash`, or `rustc-hash` only for trusted keys on a measured hot path, and enforce the choice with `clippy::disallowed_types`.
* For release binaries with measured throughput needs, set `lto = "fat"` or `"thin"` and `codegen-units = 1`; use `-C target-cpu=native` only for binaries that never leave the build host.
* Apply profile-guided optimization (`cargo-pgo`) to long-running services once a representative workload exists, and try `mimalloc` or `tikv-jemallocator` as `#[global_allocator]` only after profiling shows allocator cost.
* Prefer generics for static dispatch on hot paths and `dyn Trait` where binary size or heterogeneous collections matter; measure the difference instead of assuming it.
* Stream large inputs with `BufReader`, `BufWriter`, or async streams instead of reading whole files or bodies into memory.
