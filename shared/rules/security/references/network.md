# Network and SSRF security

Apply these rules when making outbound HTTP calls, fetching URLs, configuring proxies or TLS, or guarding against SSRF.

* Use HTTPS and never disable certificate or TLS validation.
* Restrict inbound and outbound access to required ports, interfaces, hosts, and protocols.
* Treat user-controlled URLs as dangerous. Allowlist schemes and destinations, reject loopback, link-local, private, and cloud metadata ranges unless explicitly needed, and validate the resolved destination. Canonicalize addresses with a vetted parser before checking them, including IPv4-mapped (`::ffff:0:0/96`), NAT64 (`64:ff9b::/96`), and decimal, octal, or hex encodings; reject URLs whose host different parsers read differently, and require IMDSv2 with IMDSv1 disabled where cloud metadata is reachable.
* Resolve the host once, reject it if any A or AAAA answer is disallowed, and connect to that validated IP while keeping the hostname for Host, SNI, and certificate checks, so DNS rebinding cannot swap the target. Disable automatic redirects or revalidate each redirect target the same way.
* Set connection and overall timeouts, response-size limits, bounded concurrency, bounded retries, and cancellation for remote operations.
* Avoid forwarding ambient credentials, cookies, or authorization headers to a new host or redirect target.
* Use controlled egress where possible and avoid exposing internal error details or response bodies from remote services.
