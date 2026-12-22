# Angular Security and Accessibility

Apply these rules when Angular code renders untrusted content, binds HTML or URLs, configures HTTP security, handles tokens, or builds interactive UI. The shared security rules decide what to protect: load `rules/security/index.md` and the topic rule for each affected boundary, and `rules/ui-ux/references/visual-and-accessibility.md` for general accessibility. This file only names the Angular APIs that implement them; where the two differ, the shared rule wins.

## Cross-site scripting (`rules/security/references/web.md`)

* Bypass sanitization with `bypassSecurityTrustHtml`, `bypassSecurityTrustUrl`, `bypassSecurityTrustResourceUrl`, `bypassSecurityTrustScript`, or `bypassSecurityTrustStyle` only under the shared web rule's conditions, with the reason in a comment. Sanitize programmatically with `DomSanitizer.sanitize(SecurityContext.HTML, value)`.
* `[innerHTML]` is sanitized, but `ElementRef.nativeElement.innerHTML` and `Renderer2.setProperty(el, 'innerHTML', ...)` are not; never use them with untrusted content.
* Never build templates from user data or compile templates at run time.
* Under Trusted Types, allow only the `angular` policy; add `angular#unsafe-bypass` only where `bypassSecurityTrust*` is used, and never allow `angular#unsafe-jit` in production.
* Generate the Content Security Policy with `autoCsp` (build option, inline scripts only, not with SSR) or pass a nonce through `ngCspNonce` or `CSP_NONCE`.

## Requests and sessions (`rules/security/references/web.md`, `rules/security/references/auth.md`)

* `HttpClient` sends the XSRF token (configured with `withXsrfConfiguration`) only on mutating requests to relative or same-origin URLs; cross-origin APIs with cookie authentication follow the shared CSRF rule.
* Token storage, server secrets, and authorization follow the shared rules; route guards and hidden UI are navigation aids, never authorization.

## Accessibility

* Bind ARIA attributes with `[attr.aria-*]`, and keep accessible names and states synchronized with signal or component state.
* Use Angular CDK accessibility utilities (`FocusTrap`, `LiveAnnouncer`, `FocusMonitor`) instead of hand-written focus management, or `@angular/aria` where the project uses it.
* After router navigation, move focus to the main content or heading and update the page title (`Title` service or route `title`).
* Do not replace buttons or links with clickable `div` elements.
