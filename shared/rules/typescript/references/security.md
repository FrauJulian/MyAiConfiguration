# TypeScript Security

Apply these rules when implementing or reviewing security-sensitive TypeScript or JavaScript code. The shared security rules decide what to protect: load `rules/security/index.md` and the topic rule for each affected boundary. This file only names the JavaScript and Node APIs that implement them; where the two differ, the shared rule wins. Runtime validation lives in the runtime-safety rule.

## Data (`rules/security/references/data.md`)

* Bind parameters with the driver's placeholders or a tagged-template API (postgres.js `` sql`...` ``, Prisma `` $queryRaw`...` ``); never use `$queryRawUnsafe`, `sql.unsafe`, or SQL built from template literals or concatenation.

## Files, processes, and deserialization (`rules/security/references/files.md`)

* Run processes with `execFile` or `spawn` and an argument array; never use `exec` or `shell: true` with interpolated input. Node's `spawn` refuses `.bat` and `.cmd` targets without `shell: true`; never add the shell to work around it.
* In Node, resolve file paths with `path.resolve(root, input)` and require the result to start with `root + path.sep`, compared case-insensitively on Windows; use `fs.realpath` when symlinks matter.
* Use `Map` or `Object.create(null)` for untrusted keys, and reject `__proto__`, `constructor`, and `prototype` when merging untrusted objects (prototype pollution).
* `node:vm` is not a sandbox; never run untrusted code in it.

## Cryptography (`rules/security/references/crypto.md`)

* Use `crypto.randomUUID()` or `crypto.getRandomValues()` for tokens and security-sensitive identifiers, never `Math.random()`.
* Compare secrets with `crypto.timingSafeEqual` in Node; it throws on unequal lengths, so compare fixed-length digests (HMAC or SHA-256 output).

## Network (`rules/security/references/network.md`)

* Never set `rejectUnauthorized: false` or `NODE_TLS_REJECT_UNAUTHORIZED=0`. Use `fetch` with `redirect: 'manual'` where the SSRF rule requires revalidating each redirect.
* JavaScript regular expressions have no timeout: bound input length and avoid nested quantifiers on untrusted input, or use a linear-time engine such as RE2.

## Web (`rules/security/references/web.md`)

* Bypass framework sanitization (Angular `bypassSecurityTrust*`, React `dangerouslySetInnerHTML`) only under the shared web rule's conditions, with the reason in a comment at the call site. Code sinks, Trusted Types, and CSP follow the shared web rule.

## Memory and supply chain (`rules/security/references/memory.md`, `rules/security/references/supply-chain.md`)

* In Node, allocate with `Buffer.alloc`, not `Buffer.allocUnsafe`, unless every byte is overwritten before it is read.
* Package-manager settings for the supply-chain controls live in the modules and dependencies rule.
