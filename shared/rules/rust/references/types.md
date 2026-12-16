# Rust Types

Apply these rules when choosing a type for a value, field, parameter, return value, or collection, especially on hot paths and at security boundaries. Check `rust-version` and `edition` in `Cargo.toml` against the "Since" column. Rows marked unsafe follow `references/unsafe-and-ffi.md`; cryptography rows follow `references/cryptography.md`.

* Bind locals with `let` and inference (see the coding style rule); the table decides the type of the expression.
* Pick the first row whose "Use when" matches the requirement. Where a row says "avoid", use the named replacement.
* "Since" names the first stable Rust release for language and standard library types, and the crate version for crates.

## Integers

| Type | Since | Use when |
| --- | --- | --- |
| `i32` | 1.0 | Default signed integer; overflow panics in debug and wraps in release unless `overflow-checks = true`. |
| `i64` | 1.0 | Values beyond ±2.1 billion: timestamps, IDs, file offsets. |
| `u8` | 1.0 | Bytes and buffers, processed as `&[u8]`. |
| `u32` | 1.0 | Non-negative counts and protocol fields; `a - b` with `b > a` panics in debug and wraps in release. |
| `u64` | 1.0 | Hashes, sizes, and counters that cannot be negative. |
| `usize` | 1.0 | Indexes and lengths only; its width depends on the target, so never serialize it. |
| `isize` | 1.0 | Pointer offsets only, never business logic. |
| `i128` / `u128` | 1.26 | 128-bit IDs and wide arithmetic without a bignum crate. |
| `checked_*` / `strict_*` methods | 1.0 / 1.91 | Arithmetic on untrusted sizes and money: `checked_*` returns `None`, `strict_*` panics on overflow in every build. |
| `Wrapping<T>` | 1.0 | Hashes and checksums where wraparound is the intent. |
| `Saturating<T>` | 1.74 | Counters and gauges that must clamp at their bounds. |
| `NonZero<T>` | 1.79 | Values that are never zero, such as IDs and divisors; `Option<NonZero<T>>` takes no extra space. |

## Floating point and decimal

| Type | Since | Use when |
| --- | --- | --- |
| `f64` | 1.0 | Default for measurements; only `PartialOrd`, so sort with `total_cmp`. |
| `f32` | 1.0 | Graphics and ML data where memory bandwidth matters; never for money. |
| `rust_decimal::Decimal` | rust_decimal 1 | Money and other exact base-10 values. |

## Text and paths

| Type | Since | Use when |
| --- | --- | --- |
| `&str` | 1.0 | The default text parameter; always valid UTF-8. |
| `String` | 1.0 | Owned, growable text, pre-sized with `with_capacity` in loops. |
| `char` | 1.0 | One Unicode scalar value (4 bytes); use a segmentation crate for user-perceived characters. |
| `Cow<'a, str>` | 1.0 | Results that are usually borrowed and only sometimes modified (escaping, normalization). |
| `Box<str>` | 1.0 | Immutable owned text stored in large numbers, saving the capacity word. |
| `Arc<str>` | 1.21 | Immutable text shared across threads without copying. |
| `Rc<str>` | 1.21 | Immutable text shared within one thread without copying. |
| `OsString` / `&OsStr` | 1.0 | Environment variables and arguments that may not be UTF-8. |
| `PathBuf` / `&Path` | 1.0 | File paths, never built with `format!`; untrusted paths follow the security rule. |
| `CString` / `&CStr` | 1.0 | NUL-terminated strings at FFI, with `c"..."` literals (1.77). |

## Sequences

| Type | Since | Use when |
| --- | --- | --- |
| `Vec<T>` | 1.0 | The default growable list, pre-sized when the length is known. |
| `[T; N]` | 1.0 | A size fixed at compile time, stored inline. |
| `&[T]` / `&mut [T]` | 1.0 | The universal parameter type for contiguous data. |
| `Box<[T]>` | 1.0 | Fixed-length owned buffers that never grow, without spare capacity. |
| `VecDeque<T>` | 1.0 | FIFO queues and ring buffers with O(1) push and pop at both ends. |
| `SmallVec<[T; N]>` | smallvec 1 | Measured hot paths where most lists fit in N inline elements. |
| `ArrayVec<T, N>` | arrayvec 0.7 | A hard capacity bound without any heap allocation; pushing beyond N fails. |
| `bytes::Bytes` | bytes 1 | Network buffers shared and sliced without copying (Tokio, hyper). |

## Maps and sets

| Type | Since | Use when |
| --- | --- | --- |
| `HashMap<K, V>` | 1.0 | The default map; its randomly seeded SipHash 1-3 resists HashDoS, so keep it for untrusted keys. |
| `HashSet<T>` | 1.0 | Uniqueness and O(1) `contains`. |
| `BTreeMap<K, V>` | 1.0 | Sorted keys, range queries, or deterministic iteration order. |
| `BTreeSet<T>` | 1.0 | Sorted unique values with range queries. |
| `BinaryHeap<T>` | 1.0 | Max-heap priority queues; wrap items in `Reverse` for a min-heap. |
| `FxHashMap` / `foldhash::HashMap` | rustc-hash 2 / foldhash 0.2 | Trusted keys on a measured hot path only; not HashDoS-resistant. |

## Option, Result, and control flow

| Type | Since | Use when |
| --- | --- | --- |
| `Option<T>` | 1.0 | Absence of a value, never sentinel values such as `-1`. |
| `Result<T, E>` | 1.0 | Every recoverable failure; it is `#[must_use]`. |
| `!` | 1.100 | Functions that never return, and infallible results (`Result<T, !>`). |
| `ControlFlow<B, C>` | 1.55 | Early exit from `try_fold` and visitors without abusing `Err`. |

## Ownership and sharing

| Type | Since | Use when |
| --- | --- | --- |
| `Box<T>` | 1.0 | One heap-allocated value: recursive types, large values, trait objects. |
| `Rc<T>` | 1.0 | Shared ownership within one thread; not `Send`. |
| `Arc<T>` | 1.0 | Shared ownership across threads, cloned with `Arc::clone(&x)` to show the cheap reference count increment. |
| `Weak<T>` | 1.4 | Back-references in trees and graphs that break `Rc` or `Arc` cycles. |
| `Cell<T>` | 1.0 | Interior mutability of `Copy` values in one thread without runtime checks. |
| `RefCell<T>` | 1.0 | Interior mutability with runtime borrow checks; a double borrow panics, so keep borrows short. |
| `OnceCell<T>` | 1.70 | One-time initialization within one thread. |
| `OnceLock<T>` | 1.70 | Thread-safe one-time initialization whose initializer depends on the caller. |
| `LazyCell<T>` | 1.80 | A lazy value with a fixed initializer within one thread. |
| `LazyLock<T>` | 1.80 | Lazy `static` values; a panicking initializer poisons it permanently. |

## Synchronization and channels

| Type | Since | Use when |
| --- | --- | --- |
| `std::sync::Mutex<T>` | 1.0 | The default lock for data, also in async code when the guard is never held across `.await`. |
| `std::sync::RwLock<T>` | 1.0 | Many readers with long read sections; writer fairness depends on the OS. |
| `parking_lot::Mutex<T>` | parking_lot 0.12 | Locks that need no poisoning, `const` construction, or fair unlocking, after measuring. |
| `AtomicBool` / `AtomicUsize` | 1.0 | Flags and counters; `Relaxed` only for standalone counts, `Release` and `Acquire` to publish data. |
| `AtomicU64` | 1.34 | 64-bit counters; unavailable on some 32-bit targets, so check `target_has_atomic = "64"`. |
| `std::sync::mpsc` | 1.0 | Synchronous single-consumer channels between threads, bounded with `sync_channel(n)`. |
| `crossbeam_channel` | crossbeam-channel 0.5 | Synchronous multi-consumer channels or `select!` across channels. |
| `tokio::sync::mpsc` | tokio 1 | Async producer and consumer with backpressure through a bounded `channel(n)`. |
| `tokio::sync::oneshot` | tokio 1 | A single async reply, such as a response from an actor. |
| `tokio::sync::broadcast` | tokio 1 | Fan-out to many receivers; slow receivers get `Lagged` and lose messages. |
| `tokio::sync::watch` | tokio 1 | Latest-value state such as configuration or shutdown signals. |
| `tokio::sync::Mutex<T>` | tokio 1 | Only I/O resources held across `.await`; `lock` is not cancellation-safe. |
| `tokio::sync::Semaphore` | tokio 1 | Limiting concurrent tasks or connections. |

## Async

| Type | Since | Use when |
| --- | --- | --- |
| `impl Future<Output = T>` | 1.36 | The return type of async APIs, with `+ Send` for futures that callers spawn. |
| `Pin<Box<dyn Future<Output = T> + Send>>` | 1.33 | Storing heterogeneous futures or recursive async; it allocates once per future. |
| Async closures (`AsyncFn` bounds) | 1.85 | Callbacks that borrow from their captures, instead of returning boxed futures. |
| `tokio::task::JoinHandle<T>` | tokio 1 | A spawned task; dropping it detaches the task, so await it or call `abort()`. |
| `tokio::task::JoinSet<T>` | tokio 1 | Groups of spawned tasks; dropping the set aborts all of them. |

## Time

| Type | Since | Use when |
| --- | --- | --- |
| `Duration` | 1.3 | Timeouts and intervals instead of integer milliseconds. |
| `Instant` | 1.8 | Measuring elapsed time: monotonic and never serialized. |
| `SystemTime` | 1.8 | Wall-clock timestamps; the clock can go backwards, so handle `duration_since` errors. |
| `jiff::Timestamp` / `jiff::Zoned` | jiff 1 | Time-zone-aware dates and DST-safe arithmetic with IANA zones. |

## Cryptography and secrets

| Type | Since | Use when |
| --- | --- | --- |
| `rustls::ClientConfig` / `ServerConfig` | rustls 0.23.48 | TLS with the default `aws-lc-rs` provider, which prefers `X25519MLKEM768`. |
| `rustls::crypto::CryptoProvider` | rustls 0.23.49 | A custom group order that adds `SECP384R1MLKEM1024` for the highest level, or the `fips` provider. |
| `aws_lc_rs::kem::DecapsulationKey` | aws-lc-rs 1.12 | Application-level ML-KEM with `ML_KEM_768`, or `ML_KEM_1024` for the highest level; FIPS-validated. |
| `aws_lc_rs::signature::PqdsaKeyPair` | aws-lc-rs 1.18 | ML-DSA signing with `ML_DSA_65_SIGNING`, or `ML_DSA_87_SIGNING` for the highest level. |
| `slh_dsa::SigningKey` | slh-dsa 0.2 | SLH-DSA for long-lived roots of trust only; unaudited, so record the risk. |
| `x_wing::DecapsulationKey` | x-wing 0.1 | Application-level hybrid X25519 plus ML-KEM-768 (draft-06, unaudited), never a self-built combiner. |
| `aws_lc_rs::aead::RandomizedNonceKey` | aws-lc-rs 1.14 | AES-256-GCM or AES-256-GCM-SIV where the library must generate nonces. |
| `aes_gcm::Aes256Gcm` | aes-gcm 0.11 | Pure-Rust AES-256-GCM with `Nonce::generate()` per message and at most 2^32 messages per key. |
| `aes_gcm_siv::Aes256GcmSiv` | aes-gcm-siv 0.12 | Encryption where nonce uniqueness cannot be guaranteed across instances. |
| `chacha20poly1305::XChaCha20Poly1305` | chacha20poly1305 0.11 | Hardware without AES acceleration, with random 192-bit nonces. |
| `sha2::Sha384` | sha2 0.11 | The default hash; `Sha256` only where a protocol requires it. |
| `hmac::Hmac<Sha384>` | hmac 0.13 | MACs, verified with the constant-time `verify_slice`. |
| `hkdf::Hkdf<Sha384>` | hkdf 0.13 | Subkey derivation with one `info` label per purpose. |
| `argon2::Argon2` | argon2 0.6 | Password hashing with Argon2id; raise memory above the OWASP-minimum default where the budget allows. |
| `rand::rngs::SysRng` | rand 0.10 | Keys, salts, and tokens straight from the OS. |
| `rand::rng()` (`ThreadRng`) | rand 0.9 | Fast cryptographically secure values on rand 0.10.1+ or 0.9.3+ (RUSTSEC-2026-0097). |
| `getrandom::fill` | getrandom 0.4 | Raw OS random bytes without depending on `rand`. |
| `subtle::ConstantTimeEq` | subtle 2.6 | Comparing MACs, tokens, and other secret-derived bytes. |
| `zeroize::Zeroizing<T>` | zeroize 1.9 | Key buffers that must be wiped on drop. |
| `secrecy::SecretBox<T>` / `SecretString` | secrecy 0.10 | Secrets in structs and configuration: redacted `Debug`, access only through `expose_secret()`. |

## Low-level and unsafe

| Type | Since | Use when |
| --- | --- | --- |
| `PhantomData<T>` | 1.0 | Marking ownership, variance, or a lifetime for a type parameter that holds no value. |
| `MaybeUninit<T>` | 1.36 | Uninitialized buffers and out-parameters at FFI; unsafe, read only after full initialization. |
| `ManuallyDrop<T>` | 1.20 | Suppressing drop to hand ownership to FFI or to control drop order; unsafe to drop twice. |
| `mem::DropGuard` | 1.100 | Running cleanup on scope exit, dismissed on success. |
| `*const T` / `*mut T` | 1.0 | FFI and intrusive data structures only, created with `&raw const` and `&raw mut` (1.82). |
| `NonNull<T>` | 1.25 | Non-null raw pointers inside owning wrappers; `Option<NonNull<T>>` is pointer-sized. |

## Kinds of types

| Type | Since | Use when |
| --- | --- | --- |
| `struct` | 1.0 | The default product type, deriving only the traits callers need. |
| Newtype (`struct UserId(u64)`) | 1.0 | Distinct domain values (IDs, units, validated input) that must not mix; zero-cost. |
| `enum` | 1.0 | A closed set of variants with exhaustive `match`, instead of trait objects when all cases are known. |
| `#[non_exhaustive]` | 1.40 | Public enums and structs that may gain variants or fields without a breaking change. |
| Generics (`<T: Trait>`) | 1.0 | Static dispatch on hot paths; monomorphization grows binary size. |
| `impl Trait` | 1.26 | Hiding a concrete type without naming it; one concrete type per return position. |
| `dyn Trait` | 1.27 | Open sets of types or heterogeneous collections, at the cost of a virtual call and usually a `Box`. |
| `#[repr(C)]` | 1.0 | Structs crossing FFI or needing a defined layout; the default Rust layout is unspecified. |
| `#[repr(transparent)]` | 1.28 | Newtypes that must have exactly the ABI of their single field. |

## Legacy to avoid

| Type | Since | Use instead |
| --- | --- | --- |
| `lazy_static!` | crate | `LazyLock` (1.80). |
| `once_cell` | crate | `OnceLock` and `OnceCell` (1.70), `LazyLock` and `LazyCell` (1.80), unless the MSRV is lower. |
| `failure` / `error-chain` | crate | `thiserror` for libraries, `anyhow` for applications. |
| `mem::uninitialized` | 1.0 | `MaybeUninit<T>`; it is deprecated and undefined behavior for most types. |
| `try!` | 1.0 | The `?` operator. |
| `extern crate` | 1.0 | Plain `use`, except for `alloc` in `no_std` crates. |
| `addr_of!` / `addr_of_mut!` | 1.51 | `&raw const` and `&raw mut` (1.82). |
| `static mut` | 1.0 | Atomics, `Mutex`, or `OnceLock`; references to it are denied in edition 2024. |
| `#[no_mangle]` | 1.0 | `#[unsafe(no_mangle)]`, required in edition 2024. |
| `Infallible` | 1.34 | `!` (1.100); `Infallible` is now an alias. |
| `NonZeroU32` and the other `NonZero*` aliases | 1.28 | `NonZero<u32>` (1.79). |
| `async-trait` crate | crate | Native `async fn` in traits (1.75), unless `dyn` dispatch is needed. |
| `fxhash` | crate | `rustc-hash`. |
| `chrono` for time-zone arithmetic | crate | `jiff`; `chrono` remains acceptable for plain UTC timestamps. |
| `bincode` | crate | `postcard` or `rkyv` with validation; `bincode` is unmaintained (RUSTSEC-2025-0141). |
| `ring` and `rustls::crypto::ring::default_provider()` | crate | `aws-lc-rs`; `ring` has no post-quantum algorithms. |
| `rust-crypto` | crate | `aws-lc-rs` or current RustCrypto crates; unmaintained (RUSTSEC-2016-0005). |
| `openssl` | crate | `aws-lc-rs` and `rustls`, except for interoperability nothing else provides. |
| `rand::thread_rng`, `OsRng`, `from_os_rng` | rand 0.8 | `rand::rng()` and `SysRng` (rand 0.10). |
| `SmallRng` / Xoshiro for security values | rand | `SysRng` or `rand::rng()`; `SmallRng` is predictable. |
