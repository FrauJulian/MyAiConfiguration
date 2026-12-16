# Security Baseline

Apply this language- and framework-independent baseline to changes to or reviews of code, scripts, hooks, tests, infrastructure, integrations, and executable configuration. Use the platform's established controls to implement it. Load focused security rules only for boundaries affected by the task; triggers are listed in the global instructions.

* Prioritize confidentiality, integrity, and availability. When security and performance conflict, preserve the security control and find a more efficient implementation; explain unavoidable cost.
* Identify trust boundaries and likely abuse paths. Treat external input as untrusted; validate it before use and enforce authorization at the resource or operation boundary.
* Default to deny, least privilege, and fail-closed behavior. Keep protections consistent across alternate paths, background work, caches, and administrative operations.
* Bound attacker-controlled work: input and output sizes, computation, memory, concurrency, retries, and time. Use timeouts, quotas, and rate limits where needed to prevent resource exhaustion and denial of service.
* Protect secrets and sensitive data throughout their lifecycle. Minimize collection and retention; never hardcode, commit, log, expose, or send them to unauthorized destinations.
* Use maintained platform mechanisms for authentication, authorization, cryptography, serialization, and transport security. Do not invent cryptography or bypass validation, certificate checks, or other controls.
* Handle errors, timeouts, and unexpected states explicitly: roll back partial changes, and never let an exception or missing value skip an authorization, validation, or integrity check.
* Never pass untrusted input to `eval`, dynamic code generation, template compilation, or expression evaluators.
* Keep dependencies and privileges minimal. Return safe errors and diagnostics without exposing secrets or internal details.

## Focused Security Rules

Load only the topic rules that match the affected boundary.

| Topic | Rule |
| --- | --- |
| Authentication, authorization, sessions, tokens, permissions, and tenants | `references/auth.md` |
| Inbound HTTP endpoints, webhooks, request handling, and API (de)serialization | `references/api.md` |
| Browsers, cookies, redirects, XSS, and CSRF | `references/web.md` |
| Databases, queries, persistence, and sensitive data | `references/data.md` |
| Files, uploads, archives, paths, processes, IPC, XML parsing, and deserialization | `references/files.md` |
| Unsafe code, pointers, manual memory management, buffer pooling, and native interop (memory safety) | `references/memory.md` |
| Outbound HTTP calls, URL fetching, proxies, TLS, and SSRF | `references/network.md` |
| Cryptography, secrets, keys, and credentials | `references/crypto.md` |
| Dependencies, packages, plugins, builds, containers, infrastructure as code, deployment, and CI | `references/supply-chain.md` |
| LLM calls, prompts, agents, tools, and retrieval (RAG) | `references/ai.md` |
| Security logging, audit trails, and monitoring | `references/logging.md` |
| Desktop and mobile client apps | `references/clients.md` |
| Active security testing and exploit validation | `references/testing.md` |
