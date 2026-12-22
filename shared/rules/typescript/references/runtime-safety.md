# TypeScript Runtime Safety

Apply these rules when handling API payloads, user input, browser data, or other values outside the type system.

* Treat external values as `unknown` until validated. TypeScript annotations and assertions do not validate runtime data.
* Validate untrusted data at system boundaries before storing it, using it for authorization, or passing it to sensitive operations. Use schema validation when external contracts are complex.
* Handle `null` and `undefined` intentionally, and narrow values before use. Avoid implicit coercion and unsafe dynamic property access.
* Prefer allowlists for security-sensitive input. Prevent prototype pollution when merging untrusted objects; avoid unsafe recursive merges and dynamic writes to ordinary object prototypes.
* Treat URL, path, header, query, and redirect destinations as untrusted; server-side fetches follow the shared network security rule.
* Use framework-safe text binding and automatic output encoding. Avoid `innerHTML`, `dangerouslySetInnerHTML`, and equivalent escape hatches unless sanitized content is required and a maintained sanitizer is applied.
* For cookie-based authentication, preserve secure cookie attributes and the application's CSRF protections. Handle session tokens as the shared web security rule defines: prefer `HttpOnly` cookies or a backend-for-frontend, keep tokens the app must hold in memory, and never store refresh tokens in `localStorage` or `sessionStorage`.
* Never expose secrets or sensitive data in output, logs, or errors. Client-side validation and route guards do not replace server-side authentication, authorization, or validation.
* Bound input size, nesting, parsing work, and response size before processing untrusted JSON or other structured data.
* Throw only `Error` objects, never strings or plain objects, and chain the original error with `{ cause }` when wrapping it. Keep `useUnknownInCatchVariables` (part of `strict`) and narrow caught values before use. Use one error model per layer, exceptions or result types, and never swallow errors silently.
* Do not use binary floating point for money or other exact decimals; use integer minor units or a decimal library. Exchange dates as ISO 8601 in UTC, and format numbers, dates, and currencies for users with `Intl`.
* Assign `JSON.parse` results to `unknown`, because they are typed `any`, and compare URLs by parsed `origin` and `protocol` (`URL.parse`), never by string prefix.
