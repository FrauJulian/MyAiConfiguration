# Java Spring Boot and Spring Security

Apply these rules when changing Spring Boot configuration, Spring Security, Spring MVC or WebFlux endpoints, Spring Data repositories, or Actuator exposure. Follow the project's Spring Boot and Spring Security versions; Spring Boot 4 and Spring Framework 7 are current.

* Deny by default: end the `authorizeHttpRequests` chain with `.anyRequest().authenticated()` (or `denyAll()`) and list public routes explicitly with `permitAll`.
* Keep CSRF protection enabled for browser clients that authenticate with cookies or sessions. Disable it only for stateless token-authenticated APIs, and say why in the configuration.
* Expose only `health` and `info` Actuator endpoints publicly. Never expose `env`, `heapdump`, `threaddump`, `configprops`, `loggers`, `mappings`, or `beans` without authentication; `heapdump` and `env` leak secrets. Prefer a separate management port.
* Enforce method security (`@PreAuthorize` with `@EnableMethodSecurity`) on service methods reachable from non-HTTP entry points such as messaging, schedulers, or batch jobs.
* Bind requests to dedicated DTOs, never directly to JPA entities with `@RequestBody` or `@ModelAttribute`, to prevent mass assignment. Validate DTOs with Bean Validation (`@Valid`).
* Use parameter binding in JPQL, HQL, and `@Query` native SQL; never concatenate untrusted input into query strings. Select dynamic sort properties from an allowlist before building `Sort` objects.
* Store passwords through a `DelegatingPasswordEncoder` with an encoder that meets the shared cryptography rule, for example `Argon2PasswordEncoder.defaultsForSpringSecurity_v5_8()`, and upgrade legacy hashes on login.
* Keep secrets out of `application.yml` and profiles in the repository; bind them from environment variables or a secret store.
