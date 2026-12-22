# C# Security

Apply these rules when implementing or reviewing security-sensitive .NET code. The shared security rules decide what to protect: load `rules/security/index.md` and the topic rule for each affected boundary. This file only names the .NET APIs that implement them; where the two differ, the shared rule wins.

## Data (`rules/security/references/data.md`)

* Bind parameters with ADO.NET (`SqlParameter`) and EF Core (`FromSql`, `SqlQuery`, `ExecuteSql`, or `FromSqlInterpolated` before EF Core 7); never concatenate into `FromSqlRaw`, `SqlQueryRaw`, or `ExecuteSqlRaw`.

## Files and processes (`rules/security/references/files.md`)

* Resolve paths with `Path.GetFullPath(Path.Combine(root, input))` and require the result to start with the root plus a trailing directory separator, compared with `StringComparison.OrdinalIgnoreCase` on Windows.
* Start processes with `ProcessStartInfo.UseShellExecute = false` set explicitly (its default is `true` on .NET Framework) and arguments in `ArgumentList` (.NET Core 2.1+). On .NET Framework, build `Arguments` with correct Windows argument escaping. Never pass untrusted arguments to `.bat` or `.cmd` targets, because `cmd.exe` re-parses them.
* Deserialize into explicit DTOs with `System.Text.Json`, and allow polymorphism only through registered `[JsonDerivedType]` types. Never use `BinaryFormatter` (it throws since .NET 9; do not restore it through the unsupported compatibility package), `NetDataContractSerializer`, `SoapFormatter`, `LosFormatter`, or Newtonsoft.Json `TypeNameHandling` other than `None`.
* For regular expressions on untrusted input on .NET 7+, use `RegexOptions.NonBacktracking` when the pattern needs no backreferences or lookarounds; otherwise pass an explicit match timeout, because there is none by default.

## Cryptography and secrets (`rules/security/references/crypto.md`)

* Use `RandomNumberGenerator` for security values and `CryptographicOperations.FixedTimeEquals` for comparing secrets.
* Never return `true` unconditionally from `ServerCertificateCustomValidationCallback` or `RemoteCertificateValidationCallback`.
* Keep secrets in user secrets during development and in a secret store such as Azure Key Vault in deployed environments; use ASP.NET Core Data Protection for application-level protection of payloads.

## Web output (`rules/security/references/web.md`)

* Rely on Razor's automatic encoding and the `System.Text.Encodings.Web` encoders; never pass untrusted content to `Html.Raw` or `MarkupString`.

## Memory safety (`rules/security/references/memory.md`)

* Keep `AllowUnsafeBlocks` off unless required, and mark each `unsafe` block's invariant with a `// SAFETY:` comment. Avoid `[SkipLocalsInit]`, `Unsafe`, and `MemoryMarshal` without a measured need.
* Assign `stackalloc` only to `Span<T>`, reject negative lengths, cap attacker-influenced lengths (Microsoft's example is about 1 KB) with a heap fallback, and never `stackalloc` in loops. Use `checked` arithmetic for sizes from untrusted input.
* Use only the requested length of an `ArrayPool<T>.Rent` array, never use it after `Return` or return it twice, and pass `clearArray: true` when it held sensitive data.
* For native interop, prefer `[LibraryImport]`, match `bool` width, use `CLong` for C `long`, set string marshalling explicitly, and wrap handles in `SafeHandle`. Do not use `SecureString` in new code; clear secret byte arrays with `CryptographicOperations.ZeroMemory`. Fuzz unsafe parsers, for example with SharpFuzz.

## Analyzers and deployment

* Keep the .NET security analyzers enabled (CA2100, CA3001 to CA3012, CA5350 to CA5403) and treat their findings as errors in security-sensitive projects.
* For multi-instance or container deployments, persist the Data Protection key ring to shared storage (`PersistKeysTo*`) and encrypt it at rest (`ProtectKeysWith*`), following the crypto rule.
