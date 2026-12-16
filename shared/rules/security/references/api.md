# API security

Apply these rules when adding or changing inbound HTTP endpoints, webhooks, request handling, or API (de)serialization.

* Authenticate protected endpoints and validate every request payload and identifier. Enforce object-level authorization on every read and write, using the authenticated principal and resource ownership at the operation that accesses the data.
* Bind only explicitly permitted request fields. Do not allow mass assignment of ownership, role, state, or other privileged properties.
* Bound request and response sizes, pagination, query results, and expensive operations.
* Apply rate limits and quotas to authentication, search, uploads, expensive operations, and other abuse-prone endpoints. Keep administrative routes separately protected.
* Define safe retry and idempotency behavior for state-changing requests. Protect against replay and duplicate side effects where relevant.
* Return only authorized fields. Do not expose stack traces, internal models, secrets, or implementation details in API responses or errors.
* Prefer explicit DTOs and schemas; reject unknown or ambiguous fields when accepting them could alter privileged state.
* Deserialize request bodies into explicit types. Never let the payload choose the runtime type (polymorphic type names, class names, or default typing) unless the allowed subtypes are registered explicitly; bound body size and nesting depth. Parse XML with external entities and DTDs disabled.
* Keep authorization, validation, serialization, and error responses consistent with the published schema and supported clients.
* For inbound webhooks, verify the sender's signature (for example an HMAC over the raw body) with a constant-time comparison before parsing or acting on the payload, reject stale timestamps and repeated event IDs to stop replay, process events idempotently, and keep signing secrets per sender and rotatable.
* For credentialed CORS, allow only an explicit allowlist of origins, never reflect an arbitrary `Origin` or allow `null` with `Access-Control-Allow-Credentials: true`, and send `Vary: Origin`.
* Treat responses from third-party APIs and webhooks you call as untrusted input: validate them, bound their size and time, and do not follow their redirects blindly.
* Test malformed, oversized, unauthenticated, unauthorized, cross-user, cross-tenant, and duplicate requests within the user's requested scope.
