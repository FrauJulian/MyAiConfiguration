# Supply-chain security

Apply these rules when changing dependencies, packages, plugins, builds, containers, infrastructure as code, deployment, or CI.

* Keep dependencies minimal, maintained, and from verified sources; respect lockfiles and review identity and compatibility before adding or upgrading packages.
* Verify package identity, source, maintainer, release history, transitive dependencies, and install-time behavior. Treat typosquats and unexpected ownership changes as risks.
* Pin or constrain versions according to project policy, commit lockfiles, and remove unused dependencies. Review lockfile changes instead of hand-editing generated entries.
* Review dependency and build-tool updates for breaking behavior and security advisories; upgrade deliberately and verify the resulting artifact.
* Treat plugins, build scripts, CI actions, compiler plugins, generated artifacts, and caches as part of the attack surface. Pin CI actions to reviewed immutable revisions where supported.
* Use least-privilege build and deployment identities. Separate untrusted pull-request jobs from secret-bearing jobs and protect release credentials from untrusted code.
* Never expose credentials in pipelines, logs, caches, artifacts, command output, or generated packages. Limit secret lifetime and scope.
* Verify artifact provenance and integrity before release or installation; avoid downloading and executing unverified content dynamically.
* Build containers from minimal, pinned base images, run them as a non-root user with a read-only filesystem where possible, and never bake secrets into image layers or build arguments.
* Keep infrastructure as code reviewed and least privilege: no public storage, open ports, or wildcard IAM permissions by default, encryption enabled, and security-relevant settings checked in review or by policy tooling.
* Install from the committed lockfile in frozen mode, and block dependency install and build scripts by default, allowing them only for reviewed packages; the language rules name the package-manager settings.
* Delay adoption of new dependency releases with a cooldown period, and exempt urgent security fixes deliberately. Publish your own packages through trusted publishing (OIDC) with provenance and phishing-resistant 2FA, and disallow long-lived publish tokens.
