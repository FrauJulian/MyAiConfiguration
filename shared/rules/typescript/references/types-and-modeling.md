# TypeScript Types and Modeling

Apply these rules when defining TypeScript types, public function contracts, or domain data models.

* Keep `strict` enabled (the default since TypeScript 6.0; set it explicitly on older versions) and never weaken it to make code compile. Enable `noUncheckedIndexedAccess` and `exactOptionalPropertyTypes` for new projects where the codebase allows it.
* Use precise types and `unknown` for values whose shape has not been validated. Avoid `any`, broad assertions, and non-null assertions that hide uncertainty. Use `satisfies` to check a literal against a type without widening it.
* Model variants with discriminated unions and use literal unions for constrained values. Make invalid states difficult to represent.
* Prefer `readonly` and immutable data when mutation is unnecessary. Use interfaces for implementation contracts or declaration merging; use type aliases for unions and compositions.
* Give exported APIs, callbacks, and non-trivial functions explicit contracts; rely on inference for simple local values where it keeps code clearer.
* Derive types from trusted existing contracts or generated sources instead of duplicating backend schemas manually. Regenerate generated contracts from their source rather than hand-editing them.
* Keep generic constraints meaningful and types readable. Avoid deep conditional or mapped types when a simpler model expresses the contract.
* Keep compile-time types aligned with runtime schemas. If a schema changes, update its inferred types and tests so the two do not silently drift.
* Avoid representing authorization state, validation success, or trusted input using a type assertion alone. Construct trusted values only after the required checks succeed.
* Choose every type with `references/types.md`, which gives each language and runtime type its decision and cost.
* Use `as const` objects with literal unions instead of `enum` and runtime `namespace`, and `#private` fields for run-time privacy; TypeScript `private` is compile-time only.
