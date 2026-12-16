# Authentication and authorization security

Apply these rules when changing authentication, authorization, sessions, tokens, permissions, or tenant isolation.

## Authorization

* Enforce authorization server-side, deny by default, and check it on every request and sensitive operation, including background jobs and alternate API paths. Verify resource ownership and tenant boundaries on every object access, and do not trust role, identity, or object identifiers supplied by clients.
* Use least-privilege roles, short-lived sessions or tokens, secure renewal and revocation, and invalidate credentials after password, recovery, or privilege changes. Require step-up authentication for sensitive actions, and keep reauthentication timeouts within the assurance level (NIST AAL2: at most 24 hours overall and 1 hour of inactivity).

## Passwords and authenticators

* Use established authentication standards; never store plaintext or reversibly encrypted passwords.
* Follow NIST SP 800-63B-4 for passwords: at least 15 characters when the password is the only factor and at least 8 with MFA, accept at least 64 characters, never truncate, check against a list of common and breached passwords, allow paste and password managers, and impose no composition rules, periodic rotation, hints, or security questions.
* Hash passwords with Argon2id (at least m=19 MiB, t=2, p=1); if unavailable, scrypt (N=2^17, r=8, p=1), bcrypt (cost 10 or higher), or PBKDF2-HMAC-SHA256 with at least 600,000 iterations where FIPS compliance requires it (OWASP Password Storage Cheat Sheet). bcrypt ignores input beyond 72 bytes: reject longer passwords, or pre-hash only as base64(HMAC-SHA384 with a pepper kept outside the database). Never reduce work factors to improve latency; rehash on login when parameters are raised.
* Offer at least one phishing-resistant authenticator (WebAuthn passkeys) and check the WebAuthn user-verification flag. Treat SMS, one-time codes, and push approvals as weaker factors; rate-limit push prompts, use number matching, and alert on repeated denials to block MFA fatigue.
* Make account recovery and MFA reset at least as strong as login: single-use, short-lived recovery tokens, notification through a known channel, and no weaker path through support or self-service flows.
* Protect login, recovery, reset, MFA, and privileged actions against brute force, enumeration, replay, CSRF, and privilege escalation.

## Sessions and tokens

* Store session identifiers securely; rotate them after authentication or privilege changes and invalidate them on logout or account recovery.
* As an OAuth or OpenID Connect client, use the authorization code flow with PKCE (`S256`), never the implicit or password grants, register exact redirect URIs, bind `state` or `nonce` to the user agent, and validate `iss` (RFC 9207) when more than one authorization server is used (RFC 9700, OAuth 2.0 Security Best Current Practice).
* Prefer sender-constrained tokens (DPoP, RFC 9449, or mTLS, RFC 8705). Public clients rotate or sender-constrain refresh tokens, and resource servers reject tokens issued for another audience.
* Validate JWTs as RFC 8725 and its successor draft-ietf-oauth-rfc8725bis recommend:
  * Fix the accepted algorithms on the server, bind each key to exactly one algorithm, and never take the algorithm from the token header. Compare `alg` case-sensitively and reject `none` unless explicitly opted in.
  * Validate signature, issuer, audience, expiry, and not-before, with bounded clock skew. Use explicit typing (`typ`, for example `at+jwt`) or distinct audiences to prevent substituting one token kind for another, such as an ID token for an access token.
  * Resolve the `kid` header only against a trusted key set, and treat it as untrusted input. Never fetch keys from token-supplied `jku`, `x5u`, or `jwk` headers.
  * For encrypted tokens (JWE), successful decryption is not signature validation; cap the PBES2 iteration count (`p2c`) and the decompressed size.
  * Signed JWT payloads are readable by anyone; keep sensitive data out of them.

## Testing

* Test unauthenticated, unauthorized, cross-user, cross-tenant, expired-token, revoked-session, and recovery-flow paths.
