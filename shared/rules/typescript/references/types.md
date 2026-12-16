# TypeScript Types

Apply these rules when choosing a type for a value, field, parameter, return value, or collection in TypeScript or JavaScript. Check `target` and `lib` in `tsconfig`, the Node version, and the browser Baseline against the "Since" column before using a runtime type. Security-relevant rows follow the shared security rules.

* Declare locals with `const`, use `let` only when reassigned, and never `var` (see the coding style rule); let inference type locals, and annotate exported functions, public members, and module boundaries.
* Pick the first row whose "Use when" matches the requirement. Where a row says "avoid", use the named replacement.
* "Since" names the TypeScript version for type-system features, or the ECMAScript edition plus Baseline year and Node version for runtime types. "Limited" means not yet Baseline: polyfill it or gate it by feature detection.

## Primitives

| Type | Since | Use when |
| --- | --- | --- |
| `number` | ES1 | Default for counts, indexes, and measurements; integers are exact only up to `Number.MAX_SAFE_INTEGER` (2^53 - 1). |
| `bigint` | ES2020, TS 3.2 | Integers beyond 2^53 (64-bit IDs, nanosecond counters); not JSON-serializable and slower than `number`. |
| `string` | ES1 | Default text; UTF-16 code units, so count user-visible characters with `Intl.Segmenter`. |
| `boolean` | ES1 | One truth value; replace several related flags with a literal union. |
| `symbol` | ES2015 | Collision-free property keys and protocol hooks (`Symbol.iterator`, `Symbol.dispose`). |
| `unique symbol` | TS 2.7 | A `const` symbol used as a typed key or brand. |
| `undefined` | ES1 | "Absent" in your own APIs and optional properties. |
| `null` | ES1 | Only where an external contract (JSON, DOM) uses it, never as a second meaning of absent next to `undefined`. |

## Top, bottom, and object types

| Type | Since | Use when |
| --- | --- | --- |
| `unknown` | TS 3.0 | Every value not yet validated: `JSON.parse` results, `catch` variables, message payloads. |
| `never` | TS 2.0 | Exhaustiveness checks in `switch` defaults and functions that always throw. |
| `void` | TS 1.0 | The return type of callbacks whose result is ignored. |
| `object` | TS 2.2 | Any non-primitive whose shape is irrelevant, such as `WeakMap` keys. |
| `Record<string, unknown>` | TS 2.1 | Plain objects with unknown keys before validation. |
| `any` | TS 1.0 | Avoid; use `unknown`. Allowed only in `.d.ts` shims for untyped libraries, behind a narrowing wrapper. |
| `{}` | TS 1.0 | Avoid: it means any non-nullish value; use `object` or `NonNullable<T>`. |

## Literals and unions

| Type | Since | Use when |
| --- | --- | --- |
| String and number literal types | TS 1.8 / 2.0 | A closed set of allowed values (`'asc' \| 'desc'`). |
| Discriminated union | TS 2.0 | Variants carrying different data (result or error, state machines), switched on a literal `kind` field. |
| Template literal types | TS 4.1 | Constrained string formats (`` `${Entity}:${Action}` ``) checked at compile time. |
| Branded type (`T & { readonly [brand]: 'X' }`) | TS 2.7 | Validated or unit-bearing primitives (`UserId`, `Cents`) created only by a validating function. |

## Constants and enumerations

| Type | Since | Use when |
| --- | --- | --- |
| `as const` object with `(typeof X)[keyof typeof X]` | TS 3.4 | Named constants needed at run time for iteration or lookup; erasable and tree-shakable. |
| `as const` array with `(typeof X)[number]` | TS 3.4 | A value list that also drives validation (`includes`) and yields a literal union. |
| `satisfies` | TS 4.9 | Checking a literal against a type while keeping its narrow inferred type. |
| `enum` | TS 1.0 | Avoid in new code: not erasable (fails under `erasableSyntaxOnly` and Node type stripping), and numeric enums accept any number. |
| `const enum` | TS 1.4 | Avoid: breaks under `isolatedModules` and single-file transpilers. |

## Object contracts

| Type | Since | Use when |
| --- | --- | --- |
| `interface` | TS 1.0 | Object shapes that classes implement or that declaration merging extends (library augmentation). |
| `type` alias | TS 1.0 | Unions, intersections, mapped, conditional, and tuple types: everything that is not an extendable object shape. |
| `readonly` property | TS 2.0 | Every property not reassigned after construction. |
| Optional property (`p?: T`) | TS 2.0 | A field that may be absent; under `exactOptionalPropertyTypes`, declare `undefined` explicitly where it is allowed as a value. |
| Index signature (`[key: string]: T`) | TS 1.0 | Avoid for keys from input; use `Map<string, T>`. |

## Utility types

| Type | Since | Use when |
| --- | --- | --- |
| `Readonly<T>` | TS 2.1 | A shallow immutable view of an object parameter or return value. |
| `Partial<T>` | TS 2.1 | Patch inputs where any subset of fields may be present. |
| `Required<T>` | TS 2.8 | The fully resolved form after defaults are applied. |
| `Pick<T, K>` | TS 2.1 | Output DTOs that expose an allowlisted subset of fields. |
| `Omit<T, K>` | TS 3.5 | Input types without a few internal fields; misspelled keys are not checked, so outputs use `Pick`. |
| `Record<K, V>` | TS 2.1 | Exhaustive maps from a literal union to values, with every key required. |
| `Exclude<T, U>` / `Extract<T, U>` | TS 2.8 | Narrowing a union by its members. |
| `NonNullable<T>` | TS 2.8 | Removing `null` and `undefined` after a check. |
| `ReturnType<F>` / `Parameters<F>` | TS 2.8 / 3.1 | Deriving types from a function you do not own. |
| `Awaited<T>` | TS 4.5 | The resolved type of a promise, including nested promises. |
| `NoInfer<T>` | TS 5.4 | Stopping one argument from widening a generic inferred from another. |

## Classes

| Type | Since | Use when |
| --- | --- | --- |
| `class` | ES2015 | Identity plus encapsulated mutable state or `instanceof` checks; otherwise plain objects and functions. |
| `#private` field | ES2022, TS 3.8 | Data that must stay inaccessible at run time, such as tokens and internal state. |
| `abstract class` | TS 1.6 | Shared implementation for a family of types; one base class only. |
| `private` modifier | TS 1.0 | Avoid for new fields: compile-time only; use `#private`. |
| Parameter properties (`constructor(private x)`) | TS 1.0 | Avoid where Node type stripping runs the code (`erasableSyntaxOnly`); declare fields explicitly. |

## Arrays and tuples

| Type | Since | Use when |
| --- | --- | --- |
| `T[]` | ES1 | The default ordered list that its owner mutates. |
| `readonly T[]` | TS 3.4 | Every array parameter and return value the receiver must not mutate. |
| Tuple (`[a: A, b: B]`) | TS 1.3 (labels 4.0) | Fixed-length positional returns with at most three elements; beyond that, an object. |
| `toSorted` / `toReversed` / `toSpliced` / `with` | ES2023, Baseline 2023, Node 20 | Non-mutating copies instead of `[...a].sort()`. |
| `Array.fromAsync` | ES2026, Baseline 2024, Node 22 | Collecting an async iterable into an array. |

## Binary data

| Type | Since | Use when |
| --- | --- | --- |
| `Uint8Array` | ES2015 | The default byte buffer in cross-platform code. |
| `Buffer` | Node 0.x | Node APIs that require it, allocated with `Buffer.alloc`. |
| `ArrayBuffer` | ES2015 | Raw memory transferred to workers through the `postMessage` transfer list, or resized in place (`resize`, ES2024). |
| `DataView` | ES2015 | Binary formats with mixed widths and explicit endianness. |
| `Int32Array`, `Float64Array`, and other typed arrays | ES2015 | Dense numeric data (audio, geometry) without per-element boxing. |
| `Float16Array` | ES2025, Baseline 2025, Node 24 | Half-precision GPU and ML data; compute in `Float32Array`. |
| `SharedArrayBuffer` | ES2017 | Memory shared between workers with `Atomics`; browsers require cross-origin isolation (COOP and COEP). |
| `Uint8Array.fromBase64` / `toBase64` / `fromHex` / `toHex` | ES2026, Baseline 2025, Node 25 | Binary-to-text encoding; on Node 22 and 24 use `Buffer.from(value, 'base64')`. |

## Keyed collections

| Type | Since | Use when |
| --- | --- | --- |
| `Map<K, V>` | ES2015 | Dynamic or untrusted keys and frequent additions and deletions, free of prototype pollution. |
| `Set<T>` | ES2015 | Uniqueness and O(1) `has`. |
| Set methods (`union`, `intersection`, `difference`, `isSubsetOf`) | ES2025, Baseline 2024, Node 22 | Set algebra instead of filter loops. |
| `Map.prototype.getOrInsertComputed` | ES2026, Baseline 2026, Node 26 | Lazy default insertion in caches and counters. |
| `ReadonlyMap` / `ReadonlySet` | TS 2.x | Exposing a map or set without mutators (compile time only). |
| `Object.groupBy` | ES2024, Baseline 2024, Node 21 | Grouping by string keys into a null-prototype object. |
| `Map.groupBy` | ES2024, Baseline 2024, Node 21 | Grouping by non-string or object keys. |
| Object literal | ES1 | Fixed, known keys such as records and DTOs; never a dictionary for keys from input. |

## Weak references

| Type | Since | Use when |
| --- | --- | --- |
| `WeakMap<K, V>` | ES2015 | Attaching data to objects you do not own without extending their lifetime. |
| `WeakSet<T>` | ES2015 | Marking objects as seen (cycle detection) without retaining them. |
| `WeakRef<T>` | ES2021 | Caches of large, recomputable objects; `deref()` may return `undefined` at any time. |
| `FinalizationRegistry` | ES2021 | Only as a leak backstop for native handles; callbacks may never run, so clean up with `using`. |

## Iteration

| Type | Since | Use when |
| --- | --- | --- |
| Iterator helpers (`map`, `filter`, `take`, `drop`, `toArray`) | ES2025, Baseline 2025, Node 22 | Lazy pipelines over iterables and generators without intermediate arrays. |
| `Iterator.concat` | ES2026, Node 26 | Chaining iterators lazily; check Baseline before browser use. |
| Generator (`function*`) | ES2015 | Lazy, pull-based sequences. |
| `AsyncIterable<T>` with `for await` | ES2018 | Streaming pages, lines, or messages with backpressure. |

## Time

| Type | Since | Use when |
| --- | --- | --- |
| `Temporal.Instant` | ES2027, Limited (Chrome 144, Firefox 139, Node 26; not Safari stable) | Exact timestamps; load `@js-temporal/polyfill` where unsupported. |
| `Temporal.ZonedDateTime` | ES2027, Limited | Wall-clock arithmetic across daylight saving time in an IANA zone. |
| `Temporal.PlainDate` / `Temporal.PlainTime` | ES2027, Limited | Calendar dates or times of day without a zone. |
| `Temporal.Duration` | ES2027, Limited | Durations instead of millisecond numbers. |
| `Date` | ES1 | Only where Temporal is unavailable, and only as a UTC instant exchanged as ISO 8601 with `Z`. |
| `performance.now()` | Baseline 2015, Node 8.5 | Elapsed-time measurement, never `Date.now()` differences. |

## Internationalization

| Type | Since | Use when |
| --- | --- | --- |
| `Intl.NumberFormat` | ECMA-402 1st edition | Numbers, currencies, and units shown to users, from one cached instance. |
| `Intl.DateTimeFormat` | ECMA-402 1st edition | Dates shown to users with an explicit `timeZone`, from one cached instance. |
| `Intl.Collator` | ECMA-402 1st edition | User-visible sorting with `compare` from one cached instance, not `localeCompare` in loops. |
| `Intl.PluralRules` | ECMA-402 4th edition | Choosing plural message forms. |
| `Intl.RelativeTimeFormat` | ECMA-402 7th edition | Relative times such as "3 days ago". |
| `Intl.Segmenter` | Baseline 2024 | Counting or truncating user-perceived characters and words. |
| `Intl.DurationFormat` | Baseline 2025 | Displaying durations. |

## Async and cancellation

| Type | Since | Use when |
| --- | --- | --- |
| `Promise<T>` | ES2015 | Every async result; never leave a rejection unhandled. |
| `Promise.withResolvers` | ES2024, Baseline 2024, Node 22 | Bridging callbacks or events to a promise. |
| `Promise.try` | ES2025, Baseline 2025, Node 23 | Starting a sync-or-async function so synchronous throws become rejections. |
| `Promise.allSettled` | ES2020 | Independent tasks whose failures are handled one by one. |
| `Promise.any` | ES2021 | The first success among redundant sources; it rejects with `AggregateError`. |
| `AbortController` / `AbortSignal` | DOM, Node 15 | Cancelling fetches, streams, listeners, and your own async APIs. |
| `AbortSignal.timeout` / `AbortSignal.any` | Baseline 2022 / 2024, Node 17.3 / 20.3 | Deadlines combined with caller cancellation. |

## Serialization and copying

| Type | Since | Use when |
| --- | --- | --- |
| `JSON.parse` / `JSON.stringify` | ES5 | Wire data: bound the input size, parse into `unknown`, and validate. |
| `JSON.rawJSON` and reviver `context.source` | ES2026, Baseline 2025, Node 21 | Lossless big integers and decimals in JSON. |
| `structuredClone` | Baseline 2022, Node 17 | Deep copies including `Map`, `Set`, `Date`, and cycles; it cannot copy functions, class prototypes, or DOM nodes. |

## Text and URLs

| Type | Since | Use when |
| --- | --- | --- |
| `TextEncoder` | Baseline 2017, Node 11 | String to UTF-8 bytes, with `encodeInto` into existing buffers on hot paths. |
| `TextDecoder` | Baseline 2017, Node 11 | UTF-8 bytes to string, with `{ fatal: true }` to reject invalid input instead of inserting U+FFFD. |
| `RegExp` | ES3 | Pattern matching with the `v` flag (ES2024) and `RegExp.escape` (ES2025, Node 24) for literal input; bound the input length, because there is no timeout. |
| `URL` | Baseline 2016, Node 10 | Building and comparing URLs by `origin` and `protocol`; `URL.parse` (Baseline 2024) returns `null` instead of throwing. |
| `URLSearchParams` | Baseline 2016, Node 10 | Query strings with automatic encoding; check repeated keys with `getAll`. |

## Errors

| Type | Since | Use when |
| --- | --- | --- |
| `Error` with `{ cause }` | ES2022, Node 16.9 | Wrapping a failure while keeping the original. |
| `Error` subclass with a literal `name` | ES2015 | Failures callers must distinguish; `instanceof` fails across realms. |
| `Error.isError` | ES2026, Node 24.3 | Error checks across realms; Safari 18.4 returns `false` for `DOMException`. |
| `AggregateError` | ES2021 | Reporting several independent failures together. |
| Result union (`{ ok: true; value: T } \| { ok: false; error: E }`) | TS 2.0 | Expected domain failures within one layer, never mixed with throwing for the same case. |

## Resource management

| Type | Since | Use when |
| --- | --- | --- |
| `using` with `Symbol.dispose` | ES2027, TS 5.2, Node 24, Chrome 134, Firefox 141; not Safari stable | Scoped cleanup of handles, locks, and subscriptions, compiled down for Safari targets. |
| `await using` with `Symbol.asyncDispose` | As `using` | Async cleanup of files and connections. |
| `DisposableStack` / `AsyncDisposableStack` | As `using` | Cleaning up a variable number of resources, or transferring ownership with `move()`. |
| `try` / `finally` | ES3 | Cleanup on targets without `using` support. |

## Legacy to avoid

| Type | Since | Use instead |
| --- | --- | --- |
| `var` | ES1 | `const`, or `let` when reassigned. |
| `any` | TS 1.0 | `unknown` plus narrowing. |
| `enum`, `const enum` | TS 1.0 / 1.4 | An `as const` object plus a literal union. |
| `namespace` with runtime code | TS 1.5 | ES modules. |
| `String`, `Number`, `Boolean`, `Object`, `Function` types | TS 1.0 | `string`, `number`, `boolean`, `object`, and explicit function signatures. |
| `arguments` | ES1 | Rest parameters. |
| `obj.hasOwnProperty(key)` | ES3 | `Object.hasOwn(obj, key)` (ES2022). |
| `__proto__` | Annex B | `Object.getPrototypeOf` and `Object.create(null)`. |
| `new Buffer()` | Node 0.x | `Buffer.from` and `Buffer.alloc`. |
| `atob` / `btoa` | HTML | `Uint8Array.fromBase64` and `toBase64`, or `Buffer`; `atob` and `btoa` handle only Latin-1. |
| `escape` / `unescape` | ES1 | `encodeURIComponent` and `decodeURIComponent`. |
| `url.parse()`, `querystring` | Node 0.x | `URL` and `URLSearchParams`. |
| `JSON.parse(JSON.stringify(value))` | ES5 | `structuredClone`, which keeps `Date`, `Map`, and cycles. |
| `Date` arithmetic, Moment.js | ES1 | Temporal, or its polyfill, plus `Intl`. |
| `XMLHttpRequest` | Web | `fetch` with an `AbortSignal`. |
| `Math.random()` for tokens | ES1 | `crypto.getRandomValues` or `crypto.randomUUID`. |
| `String.prototype.substr` | Annex B | `slice`. |
| `import x = require()`, `/// <reference path>` | TS 1.x | ES `import`. |
