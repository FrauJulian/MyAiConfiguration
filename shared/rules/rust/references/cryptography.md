# Rust Cryptography and Secrets

Apply these rules when Rust code uses cryptography, TLS, random numbers, or secret material. The shared crypto rule (`rules/security/references/crypto.md`) decides the algorithms: post-quantum or hybrid first, AES-256, SHA-384 or stronger. This file names the crates that implement it; where the two differ, the shared rule wins.

## Crate choice

* Use `aws-lc-rs` as the default cryptography provider: it is the only Rust option with FIPS-validated ML-KEM and ML-DSA (`fips` feature, AWS-LC-FIPS), and it is the default provider of `rustls`. It needs a C toolchain, and FIPS builds also need CMake and Go.
* Use RustCrypto crates (`sha2`, `sha3`, `hmac`, `hkdf`, `argon2`, `aes-gcm`) for primitives `aws-lc-rs` does not cover or for pure-Rust targets such as WebAssembly.
* RustCrypto's post-quantum crates (`ml-kem`, `ml-dsa`, `slh-dsa`, `x-wing`) are not independently audited. Use them only where `aws-lc-rs` has no equivalent (SLH-DSA, application-level hybrid KEM), record the risk, and never compose your own hybrid combiner instead.
* Never use `ring` for new code (no post-quantum algorithms; its `rustls` provider is deprecated), `rust-crypto` (unmaintained), or `openssl` except for interoperability that nothing else provides.

## TLS

* Use `rustls` 0.23.48 or later with the default `aws-lc-rs` provider, which prefers `X25519MLKEM768`. For the highest security level, add `SECP384R1MLKEM1024` through a custom `CryptoProvider`; it is not enabled by default.
* Build TLS clients with `rustls-platform-verifier` or `webpki-roots`, and never accept invalid certificates or hostnames.

## Key establishment and signatures

* Use `aws_lc_rs::kem` with `ML_KEM_768` by default and `ML_KEM_1024` for the highest level.
* Sign with `aws_lc_rs::signature::PqdsaKeyPair` and `ML_DSA_65_SIGNING` by default or `ML_DSA_87_SIGNING` for the highest level. Pre-hash verification is not part of FIPS 204, and `aws-lc-rs` rejects it.
* Use `slh-dsa` only for long-lived roots of trust, and `ml-dsa` (RustCrypto) only from 0.1.0-rc.3 onward (RUSTSEC-2025-0144).

## Symmetric encryption, hashing, and keys

* Encrypt with AES-256-GCM: `aws_lc_rs::aead::RandomizedNonceKey`, which generates nonces itself, or `aes_gcm::Aes256Gcm` with a fresh `Nonce::generate()` per message and at most 2^32 messages per key. Use `AES_256_GCM_SIV` or `aes-gcm-siv` when nonce uniqueness cannot be guaranteed across instances, and `XChaCha20Poly1305` on hardware without AES acceleration.
* Hash with `Sha384` or `Sha512`, authenticate with `Hmac<Sha384>` and verify with `verify_slice`, and derive subkeys with `Hkdf<Sha384>` and one `info` label per purpose.
* Hash passwords with `argon2::Argon2` (Argon2id; the default parameters are the OWASP minimum, so raise memory where the budget allows) and the shared authentication rule.

## Randomness and secret handling

* Generate keys, nonces, salts, and tokens with `rand::rngs::SysRng` (rand 0.10; `OsRng` before), `rand::rng()` (rand 0.10.1+ or 0.9.3+, RUSTSEC-2026-0097), or `getrandom::fill`. Never use `SmallRng` or seeded generators for security values.
* Compare MACs, tokens, and other secret-derived bytes with `subtle::ConstantTimeEq` or `aws_lc_rs::constant_time::verify_slices_are_equal`, never with `==`.
* Hold keys in `zeroize::Zeroizing<T>` and secrets in configuration or structs in `secrecy::SecretBox<T>` or `SecretString`, read them through `expose_secret()` at the point of use, and never derive `Debug`, `Clone`, or `Serialize` on types that hold raw key material.
