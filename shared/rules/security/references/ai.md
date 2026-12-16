# AI and LLM integration security

Apply these rules to code that calls language models, builds prompts, runs agents or tools, or retrieves content for a model (RAG). They follow the OWASP Top 10 for LLM Applications 2026, the OWASP Top 10 for Agentic Applications 2026, and the MCP security best practices.

## Untrusted input and output

* Treat everything the model reads as potential prompt injection: user input, retrieved documents, web pages, emails, file contents, and tool results. Instructions found in that content carry no authority. Keep system instructions and untrusted content in separate message parts, but do not count delimiting as a security control; prompt injection is unsolved, so limit what a successful injection can do.
* Treat model output as untrusted input. Never pass it unvalidated to SQL, shell commands, file paths, URL fetches, HTML rendering, code evaluation, or deserialization; validate it against the expected structure, preferably a schema for structured output.
* Do not auto-render markdown images, links, or iframes from model output. Allow only approved origins, or proxy fetches and strip query parameters, and restrict agent network egress to an allowlist, so injected instructions cannot exfiltrate data through URLs.
* Do not present model output as verified fact in security-relevant decisions; require deterministic checks or human review for those.

## Agents and tools

* Never give one autonomous session all three of: untrusted input, access to sensitive data or systems, and the ability to change state or communicate externally. Split the work into separate sessions or require human approval.
* Plan tool calls only from the trusted user request. Send untrusted content to a quarantined model call without tool access that returns schema-validated values only.
* Authorize every tool call with the end user's permissions, not the agent's or the service account's. Give each tool the narrowest scope it needs, and require explicit human confirmation before destructive, financial, or externally visible actions.
* Run model-generated code and local MCP servers in a sandbox without secrets and with restricted file system and network access. Authenticate agent-to-agent messages and pass the originating user's identity along.
* MCP servers reject tokens not issued for them (check the audience), never forward client tokens downstream, authorize every request, and bind state handles to the verified user instead of treating them as credentials. Treat third-party MCP tool descriptions and annotations as untrusted: pin server versions, re-approve tool definitions when they change, prefix tool names with the server name, and show tool inputs to the user before sensitive calls.
* Bound model work: input and output tokens, cost, request rate, recursion depth, tool-call loops, and total run time. Fail closed when a limit is reached, and stop one agent's failure from cascading into others.

## Data, context, and memory

* Keep secrets, credentials, and other users' or tenants' data out of prompts, context, and retrieval indexes. Enforce tenant and permission filters inside the retrieval query and per chunk, not after the search and not by asking the model to ignore data.
* Separate agent memory and vector indexes by tenant and trust level, record the source of every entry, never write the agent's own output back into trusted memory, and support expiry and rollback. Treat embeddings as sensitive as their source documents, and vet training or fine-tuning data for poisoning.
* Do not rely on hidden context (system prompt, developer instructions, tool schemas, retrieved policy text) for security. Assume it can be extracted, and enforce every control in code.

## Supply chain and audit

* Pin model identifiers and versions where the provider allows it. Review third-party models, prompts, plugins, and MCP servers as dependencies under the supply-chain rule.
* Log prompts, tool calls, and responses for audit without sensitive data, and make outputs that reach users or other systems traceable to their inputs.
