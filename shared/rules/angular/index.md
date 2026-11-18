# Angular Rules

For Angular work, check the Angular version in `package.json` first, then open the focused topic rule that matches the change. Angular code is TypeScript: load the matching TypeScript topic rules (`rules/typescript/index.md` / `rules-typescript`) as well. Load the security and accessibility rule when the change renders untrusted content, binds HTML or URLs, configures HTTP security or tokens, or builds interactive controls.

| Topic | Codex rule | Claude skill |
| --- | --- | --- |
| Components, change detection, signals, and DOM access | `references/components-and-state.md` | `rules-angular-components-and-state` |
| Templates and styling | `references/templates-and-styling.md` | `rules-angular-templates-and-styling` |
| RxJS | `references/rxjs.md` | `rules-angular-rxjs` |
| Dependency injection, services, and HTTP | `references/services-and-http.md` | `rules-angular-services-and-http` |
| Forms and routing | `references/forms-and-routing.md` | `rules-angular-forms-and-routing` |
| Security and accessibility | `references/security-and-accessibility.md` | `rules-angular-security-and-accessibility` |
| Performance | `references/performance.md` | `rules-angular-performance` |
| Testing, architecture, and package versions | `references/testing-and-architecture.md` | `rules-angular-testing-and-architecture` |
