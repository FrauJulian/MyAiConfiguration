# Web and frontend security

Apply these rules when changing browser code, cookies, redirects, or defenses against XSS and CSRF.

## Cross-site scripting

* Escape or sanitize untrusted content; never inject untrusted HTML. Bypass a framework's sanitization only for compile-time constants, developer-controlled values, or the output of a maintained sanitizer, and state the reason in a comment at the call site.
* Encode output for its exact context (HTML, attributes, JavaScript, CSS, or URL). Prefer text APIs (`textContent`) and framework-safe templates.
* Never pass untrusted data to code-executing or HTML sinks (`eval`, `new Function`, string `setTimeout` or `setInterval`, `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `document.write`), and allow only `http:` and `https:` schemes for URLs assigned to `href`, `src`, or `location`.
* When rich HTML from untrusted sources is required, insert it with `Element.setHTML()` where the browser supports it and fall back to DOMPurify elsewhere (with `RETURN_TRUSTED_TYPE` under Trusted Types). Never use `setHTMLUnsafe` without a sanitizer, and never re-serialize and re-parse sanitized markup, which enables mutation XSS.
* Enforce Trusted Types for new browser code (`require-trusted-types-for 'script'` with an allowlisted `trusted-types` policy list). Start in report-only mode, and keep a default policy only as a temporary migration aid.
* Deploy a strict Content Security Policy based on nonces or hashes with `'strict-dynamic'`, `object-src 'none'`, and `base-uri 'none'` instead of host allowlists. Generate a fresh nonce per response, roll the policy out with `Content-Security-Policy-Report-Only` first, and set `frame-ancestors` against clickjacking. CSP is a second layer, never the only XSS defense; do not weaken it for unsafe inline content without a reviewed design.

## Requests, cookies, and sessions

* Protect state-changing browser requests from CSRF with anti-CSRF tokens or a Fetch Metadata (`Sec-Fetch-Site`) check that falls back to strict `Origin` validation. Treat a missing or `null` Origin as untrusted, use `SameSite` only as defense in depth, and never treat CORS as authorization.
* Set `HttpOnly`, `Secure`, an explicit `SameSite`, and the `__Host-` prefix on session and CSRF cookies; only Chromium defaults to `Lax`. Session rotation follows the authentication rule.
* For user sessions in browser apps, prefer `HttpOnly` cookies or a backend-for-frontend (BFF) that keeps OAuth tokens on the server, with BFF cookies set `Secure`, `HttpOnly`, `SameSite=Strict`, and `__Host-` prefixed. If the browser app must hold tokens, keep access tokens in memory and short-lived, rotate or sender-constrain refresh tokens, and never store refresh tokens in `localStorage` or `sessionStorage` (RFC 10017, OAuth 2.0 for Browser-Based Applications). This is the single rule for browser token handling; language and framework rules defer to it.
* Validate redirect targets against an allowlist. Avoid sensitive data in URLs, referrers, browser history, analytics, and error reports.
* Protect state-changing operations against unintended form submissions; require explicit confirmation for high-impact actions.

## Browser code

* Treat frontend code, source maps, and browser storage as visible, and never rely on client-side checks for authorization.
* Never place server secrets (API keys, client secrets, signing or encryption keys, connection strings) in frontend code, bundles, public runtime configuration, or browser storage.
* For `postMessage`, always send with an explicit target origin, check `event.origin` against exact full origins on receipt (no substring matches, never trust `"null"`), validate the message shape, and treat the payload as data only.
* Keep dependencies and third-party scripts minimal. Apply integrity and origin controls to externally hosted resources where supported.
