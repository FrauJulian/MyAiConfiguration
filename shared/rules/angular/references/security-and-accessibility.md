# Angular Security and Accessibility

Apply these rules when Angular code renders untrusted content, binds HTML or URLs, configures HTTP security, handles tokens, or builds interactive UI. Load `rules-security-web` for the general browser rules and `rules-ui-ux-visual-and-accessibility` for general accessibility; this file adds only Angular specifics.

## Security

* Use `bypassSecurityTrust*` only as the shared web security rule allows: compile-time constants, developer-controlled values, or output of a maintained sanitizer, with the reason in a comment.
* `[innerHTML]` is sanitized, but `ElementRef.nativeElement.innerHTML` and `Renderer2.setProperty(el, 'innerHTML', ...)` bypass sanitization; never use them with untrusted content.
* Never build templates from user data or compile templates at runtime.
* Angular's `HttpClient` sends the XSRF token (configured with `withXsrfConfiguration`) only on mutating requests to relative or same-origin URLs. APIs on another origin that use cookie authentication need their own CSRF protection.
* Prefer `autoCsp` (build option, inline scripts only, not with SSR) or a nonce through `ngCspNonce` or `CSP_NONCE` over relaxing the Content Security Policy.
* Never place server secrets in the Angular application. Handle session tokens as the shared web security rule defines: prefer `HttpOnly` cookies or a backend-for-frontend; tokens the app must hold stay in memory, and refresh tokens never go into `localStorage` or `sessionStorage`.
* Route guards and hidden UI are navigation aids, not authorization; enforce authorization on the backend.

## Accessibility

* Bind ARIA attributes with `[attr.aria-*]`, and keep accessible names and states synchronized with signal or component state.
* Use Angular CDK accessibility utilities (`FocusTrap`, `LiveAnnouncer`, `FocusMonitor`) instead of hand-written focus management, or `@angular/aria` where the project uses it.
* After router navigation, move focus to the main content or heading and update the page title (`Title` service or route `title`).
* Do not replace buttons or links with clickable `div` elements.
