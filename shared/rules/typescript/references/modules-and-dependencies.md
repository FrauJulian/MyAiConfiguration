# TypeScript Modules and Dependencies

Apply these rules when changing package dependencies, module structure, imports, or public exports.

* Follow the project's existing module system and `tsconfig` consistently. For new configuration, use `module`/`moduleResolution` `nodenext` for code that Node runs directly (with explicit file extensions in relative imports) and `bundler` for bundled applications; `node`/`node10` resolution is deprecated since TypeScript 6.0. TypeScript 7.0 ships the native compiler as `tsc` and stops supporting options deprecated in 6.0, such as `target` `ES5`, `module` `AMD` or `System`, and `moduleResolution` `classic`; it also rejects `moduleResolution` `node`/`node10`, `baseUrl`, `esModuleInterop: false`, `downlevelIteration`, and `outFile`, and its default `types: []` requires listing ambient packages such as `"types": ["node"]`. TypeScript 7.0 ships no programmatic API, so tools that embed TypeScript (Angular template checking, typed lint) stay on 6.0 through `@typescript/typescript6`; check framework support before upgrading, because Angular 22, for example, requires TypeScript 6.0.
* Enable `verbatimModuleSyntax` in new configuration and use `import type` for type-only imports.
* When code runs through Node's built-in type stripping (on by default since Node 22.18 and 23.6, stable since 24.12), enable `erasableSyntaxOnly` (TypeScript 5.8+): enums, namespaces with runtime code, parameter properties, and `import =` aliases fail there.
* Avoid mixing ESM and CommonJS without a compatibility need. `require()` of ES modules works on every maintained Node line (22, 24, and 26).
* Keep modules focused and boundaries intentional. Avoid circular dependencies and unnecessary public exports.
* Separate transport models from domain logic where that boundary exists. Do not leak implementation details through public APIs.
* Prefer built-in platform APIs or installed packages before adding a dependency. Keep dependencies minimal, supported, and compatible with the lockfile.
* Review package identity, maintenance, transitive dependencies, permissions, lifecycle scripts, and update behavior before adopting a package. Pin or constrain versions according to project policy and commit the package manager's lockfile.
* Avoid broad dependency upgrades unrelated to the task. Do not hand-edit generated lockfile content; regenerate it with the intended package manager and verify the resulting diff.
* Do not treat bundled frontend configuration as secret storage. Anything shipped to a browser is observable by users.
* Remove unused imports and exports, and keep path and export conventions consistent with the surrounding code.
* Apply the supply-chain rule's install controls with the package manager's settings: `npm ci`, `pnpm install --frozen-lockfile`, or `yarn install --immutable`; allow install scripts only for reviewed packages (npm `allowScripts` with `strict-allow-scripts`, pnpm `allowBuilds`, Yarn `enableScripts: false`); and set a release cooldown (npm `min-release-age` in days, pnpm `minimumReleaseAge` in minutes, Yarn `npmMinimalAgeGate`).
* Load rarely used heavy modules with dynamic `import()`, and avoid application-internal barrel files, which defeat tree shaking and slow startup and tests.
