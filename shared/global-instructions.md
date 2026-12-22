# Global Instructions

For credentials, run the child command through `~/.my-ai-configuration/bin/with-credential.__SCRIPT_EXTENSION__` with the client and credential key. Never expose credentials in commands, output, logs, or files.

## Loading rules

Load rules just in time. First identify the changed area, languages, frameworks, tools, and security or workflow concerns from the task and nearby files. Then load only rules whose triggers match; never preload or recursively read the complete rules tree.

For Codex, read the listed rule path directly. For Claude, invoke the matching `rules-*` skill by its exact name. A rule directory is one Claude skill: load its index skill/file first, then read only the topic files under its `references/` that match the work. For Claude, a topic path `rules/<directory>/references/<topic>.md` is the file `references/<topic>.md` in the `rules-<directory>` skill's directory. Load cross-cutting rules independently when their stated trigger applies. If a needed rule is not listed or installed, continue with applicable rules and repository conventions.

Changes to or reviews of code, scripts, hooks, tests, infrastructure, integrations, or executable configuration: `rules/security/index.md` / `rules-security`. Skip it for prose-only changes.

Focused security (topic files under `rules/security/references/`): authentication, authorization, sessions, tokens, permissions, tenants => `auth.md`; inbound HTTP endpoints, webhooks, request handling, API (de)serialization => `api.md`; browser, cookies, redirects, XSS, CSRF => `web.md`; databases, queries, persistence, sensitive data => `data.md`; files, uploads, archives, paths, processes, IPC, XML parsing, deserialization => `files.md`; unsafe code, pointers, manual memory management, buffer pooling, native interop (memory safety) => `memory.md`; outbound HTTP calls, URL fetching, proxies, TLS, SSRF => `network.md`; cryptography, secrets, keys, credentials => `crypto.md`; dependencies, packages, plugins, builds, containers, IaC, deployment, CI => `supply-chain.md`; LLM calls, prompts, agents, tools, retrieval/RAG => `ai.md`; logging, audit, monitoring => `logging.md`; desktop or mobile client apps => `clients.md`; active security testing => `testing.md`.

Technology indexes: Angular => `rules/angular/index.md` / `rules-angular`; C#/.NET, Blazor, MAUI => `rules/csharp/index.md` / `rules-csharp`; Rust => `rules/rust/index.md` / `rules-rust`; TypeScript/ECMAScript => `rules/typescript/index.md` / `rules-typescript`; UI/UX => `rules/ui-ux/index.md` / `rules-ui-ux`; WPF/XAML/MVVM => `rules/wpf/index.md` / `rules-wpf`.

Cross-cutting: unclear requirements or significant choices => `rules/decision-rule.md` / `rules-decision-rule`; completion or review readiness => `rules/definition-of-done.md` / `rules-definition-of-done`; Git operations => `rules/git.md` / `rules-git`; Azure DevOps, Teams, Microsoft 365, SharePoint, SQL Server, Confluence, Grafana, or other connected remote systems => `rules/microsoft.md` / `rules-microsoft`; delegation or long-running work => `rules/orchestration.md` / `rules-orchestration`; behavior-preserving refactors => `rules/refactoring.md` / `rules-refactoring`.

## Tools and delegation

Use the `mcporter` CLI for MCP servers this configuration registers there, especially when the same server must work across Claude and Codex. Use a selected native plugin's MCP tools directly even when MCPorter is active; do not route them through an extra CLI hop or register the same server through both paths. Prefer native Codex plugin packaging when it provides the needed MCP server and skills together. Keep MCPorter where it provides a concrete shared benefit such as credential handling, discovery, or cross-client portability. If the selected route is unavailable, report the limitation instead of silently switching routes.

The main agent owns state and decisions. Delegate non-trivial, separable work to subagents and pick each one's model by task difficulty (see `rules/orchestration.md` / `rules-orchestration`); use one implementer for contained work. Subagents do not spawn agents; pass minimal context and verify handoffs.
