# Cryptography and secrets security

Apply these rules when using cryptography or handling secrets, keys, or credentials. They follow NIST's post-quantum standards (FIPS 203, 204, 205), NIST IR 8547 (final October 2026), and CNSA 2.0; check for newer guidance when starting a project. The language rules name the APIs.

## Algorithms

* Choose post-quantum or hybrid algorithms for all new designs. RSA and elliptic-curve schemes (RSA, ECDSA, EdDSA, ECDH, X25519) are breakable by a quantum computer: NIST deprecates them after 2030 and disallows them after 2035, whatever their key size. Use them only inside a hybrid construction or for interoperability with a peer that lacks post-quantum support, and record a migration plan for that case. Data encrypted today can be stored and decrypted later, so key establishment migrates first.
* Never implement cryptographic primitives yourself. Never use MD5, SHA-1, DES, 3DES, RC4, ECB mode, unauthenticated CBC, RSA PKCS#1 v1.5 padding, or RSA keys under 3072 bits.
* Key establishment:
  * In TLS, use TLS 1.3 with hybrid `X25519MLKEM768` key exchange (RFC 10024), or `SecP384r1MLKEM1024` where the highest security level is required. Allow TLS 1.2 only for legacy peers, and never disable certificate or hostname validation.
  * At application level, use ML-KEM (FIPS 203): ML-KEM-768 by default, ML-KEM-1024 for the highest level (CNSA 2.0). Combine it with X25519 in a hybrid KEM while peers or policy require a classical component.
* Signatures: use ML-DSA (FIPS 204), ML-DSA-65 by default and ML-DSA-87 for the highest level. Use SLH-DSA (FIPS 205) for long-lived roots of trust where its larger and slower signatures are acceptable, and stateful LMS or XMSS for firmware only where signing-state reuse is prevented. Where verifiers still need a classical signature, use an RFC 10073 composite ML-DSA signature (for example `id-MLDSA65-Ed25519-SHA512`; ML-DSA-87 pairs with Ed448 or ECDSA P-384/P-521) instead of a classical one alone.
* Symmetric encryption: AES-256-GCM, with a unique 96-bit nonce per key and message, never reused, and at most 2^32 encryptions per key with random nonces. Use ChaCha20-Poly1305 where the hardware lacks AES acceleration. When nonce uniqueness cannot be guaranteed across instances, use counter-based nonces, AES-256-GCM-SIV, or XChaCha20-Poly1305. AES-256 stays secure against quantum attacks; AES-128 does not meet CNSA 2.0.
* Hashing, MACs, and key derivation: SHA-384, SHA-512, or SHA-3; HMAC and HKDF over SHA-384 or stronger. SHA-256 is acceptable only where a protocol or interoperability requires it. Password hashing follows the authentication rule.
* Weigh performance by measurement on the target hardware: ML-KEM is computationally cheap but adds about 1 KB per handshake, ML-DSA signatures are several kilobytes, and SLH-DSA signs slowly. Prefer hardware-accelerated AES and the platform's native cryptography provider over portable implementations.
* Keep algorithms replaceable through configuration and key rotation (crypto agility), and fix the expected algorithm, key, and parameters on the verifying side; never select them from attacker-controlled input or silently fall back to a weaker algorithm.
* Generate keys, nonces, salts, tokens, and identifiers that must be unguessable only with the platform's cryptographically secure random generator; never use general-purpose random APIs or predictable seeds.

## Keys and secrets

* Derive purpose-specific subkeys from high-entropy secrets with HKDF and a distinct context label per purpose.
* Prefer envelope encryption: encrypt data with a data key and wrap it with a key-encryption key held in a KMS or HSM that application code never reads. Keep key generation, storage, access, rotation, revocation, and backup separate from application data where practical, and restrict each key to its intended purpose.
* Treat tokens, private keys, connection strings, and credentials as secrets; keep them out of source, URLs, command lines, logs, fixtures, and error messages. Keep server-side credentials out of frontend code; browser handling of user session tokens follows the web security rule.
* Use environment-appropriate secret storage, separate environments, and rotate compromised or overexposed credentials. Do not silently fall back to a weaker key when configuration is missing.
* Compare secret-derived values with constant-time comparison when the comparison is security-sensitive.
* Do not log plaintext or retain decrypted sensitive data longer than required; the memory safety rule covers secrets held in memory.
