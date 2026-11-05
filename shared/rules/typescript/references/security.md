# TypeScript Security

Apply these rules when implementing or reviewing security-sensitive TypeScript or JavaScript code. Load the shared security rule for each affected boundary (API, auth, web, data, files, network, crypto, supply chain, AI); this file adds only TypeScript and JavaScript specifics. Runtime validation lives in the runtime-safety rule.

* A type, generic parameter, or assertion is not validation; construct trusted values only after a runtime check.
* Use `crypto.randomUUID()` or `crypto.getRandomValues()` (Node: `node:crypto`) for tokens and security-sensitive identifiers, never `Math.random()`. Compare secrets with `crypto.timingSafeEqual` in Node.
* Run processes with `execFile` or `spawn` and an argument array; never use `exec` or `shell: true` with interpolated input.
* Never pass untrusted strings to `eval`, `new Function`, or the string forms of `setTimeout` and `setInterval`.
* Use `Map` or `Object.create(null)` for untrusted keys, and reject `__proto__`, `constructor`, and `prototype` when merging untrusted objects.
* Use Trusted Types where the Content Security Policy enforces them, instead of disabling the policy.
* In Node, resolve file paths with `path.resolve(root, input)` and require the result to start with `root + path.sep`; use `fs.realpath` when symlinks matter.
* Use the database driver's parameter binding or a query builder's parameterized API; never build SQL with template literals.
