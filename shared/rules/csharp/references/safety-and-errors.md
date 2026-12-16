# C# Safety and Error Handling

Apply these rules when handling external input, failures, logs, or sensitive information.

* Treat external data as untrusted and validate it at system boundaries. Do not rely on static types to validate runtime input.
* Validate size, range, format, and allowed values before expensive parsing or allocation. Keep validation consistent with downstream business and security constraints.
* Fail fast for invalid arguments or impossible state. Do not use exceptions for routine control flow or swallow unexpected exceptions.
* Preserve useful exception context without exposing secrets, personal data, or internal details in logs, APIs, or user-facing errors.
* Use structured logging with message templates and named placeholders, not string interpolation (CA2254); use `[LoggerMessage]` source-generated methods in hot paths. Never log credentials, tokens, or sensitive payloads.
* Dispose owned resources with `using` or `await using` (for `IAsyncDisposable`), including on failure paths. Do not dispose dependencies injected by the container.
* In ASP.NET Core, return errors as `ProblemDetails` (`AddProblemDetails`) without internal details, and validate options at startup with `ValidateDataAnnotations` or a validator plus `ValidateOnStart()` so invalid configuration fails before the first request.
* Use narrow exception handling around the operation that can fail. Do not catch broadly merely to retry, continue with partial state, or convert failures into success.
* Avoid returning different error detail to unauthenticated callers when it would disclose whether protected accounts, records, or resources exist.
* Treat resource limits as part of safe error handling: cap request bodies, page sizes, query complexity, decompressed data, collection sizes, parser depth, and other attacker-controlled work.
* On .NET 10+, follow CA1873: do not compute expensive log arguments when the log level is disabled.
