# TypeScript Modules and Dependencies

Apply these rules when changing package dependencies, module structure, imports, or public exports.

* Follow the project's existing module system and `tsconfig` consistently. For new configuration, use `module`/`moduleResolution` `nodenext` for code that Node runs directly (with explicit file extensions in relative imports) and `bundler` for bundled applications; `node`/`node10` resolution is deprecated since TypeScript 6.0. TypeScript 7.0 ships the native compiler as `tsc` and stops supporting options deprecated in 6.0, such as `target` `ES5`, `module` `AMD` or `System`, and `moduleResolution` `classic`; check that frameworks support TypeScript 7 before upgrading, because Angular 22, for example, requires TypeScript 6.0.
* Enable `verbatimModuleSyntax` in new configuration and use `import type` for type-only imports.
* When code runs through Node's built-in type stripping (on by default since Node 22.18 and 23.6, stable since 24.12), enable `erasableSyntaxOnly` (TypeScript 5.8+): enums, namespaces with runtime code, parameter properties, and `import =` aliases fail there.
* Avoid mixing ESM and CommonJS without a compatibility need. `require()` of ES modules works by default from Node 20.19 and 22.12; on older runtimes, CommonJS cannot `require` an ES module.
* Keep modules focused and boundaries intentional. Avoid circular dependencies and unnecessary public exports.
* Separate transport models from domain logic where that boundary exists. Do not leak implementation details through public APIs.
* Prefer built-in platform APIs or installed packages before adding a dependency. Keep dependencies minimal, supported, and compatible with the lockfile.
* Review package identity, maintenance, transitive dependencies, permissions, lifecycle scripts, and update behavior before adopting a package. Pin or constrain versions according to project policy and commit the package manager's lockfile.
* Avoid broad dependency upgrades unrelated to the task. Do not hand-edit generated lockfile content; regenerate it with the intended package manager and verify the resulting diff.
* Do not treat bundled frontend configuration as secret storage. Anything shipped to a browser is observable by users.
* Remove unused imports and exports, and keep path and export conventions consistent with the surrounding code.
