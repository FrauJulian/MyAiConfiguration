# C# Types and Collections

Apply these rules when designing type contracts, choosing collection shapes, or exposing data through APIs.

* Prefer strongly typed models over `object`, `dynamic`, loosely typed dictionaries, or string-based contracts.
* Write null-safe code: enable nullable reference types where supported, model nullability accurately, and check nullable values before dereferencing them. Avoid null-forgiving operators unless a nearby invariant proves the value cannot be null.
* Prefer concrete collection types for internal parameters, properties, and local APIs when the contract does not need abstraction.
* At public boundaries, return read-only shapes (`IReadOnlyList<T>`, `IReadOnlyDictionary<TKey, TValue>`, or `ReadOnlyCollection<T>`) and accept the least capable interface the method needs (`IEnumerable<T>` or `IReadOnlyCollection<T>`). Expose mutable interfaces such as `IList<T>` or `IDictionary<TKey, TValue>` only when callers must mutate. Consider `FrozenDictionary` or `FrozenSet` (.NET 8+) for read-mostly lookups.
* Choose every type with `references/types.md`, which gives each built-in and BCL type its decision and cost. Choose collection types based on lookup, ordering, mutation, and iteration needs. Pre-size collections only when expected capacity is known and material.
* Avoid large mutable structs and direct exposure of mutable internal collections.
* Prefer immutable data and readonly state where practical, while preserving established API and serialization contracts.
* Pass `StringComparison` explicitly (CA1307, CA1309): `Ordinal` or `OrdinalIgnoreCase` for identifiers, keys, paths, and protocol values; culture-aware comparison only for text shown to users.
* Parse and format machine-readable numbers and dates with `CultureInfo.InvariantCulture`, and user-facing values with the user's culture. Never rely on the thread's current culture for data exchanged with files, APIs, or databases.
* Store and compute times in UTC or as `DateTimeOffset`, and convert to local time only for display. Read the clock through `TimeProvider` where tests need control.
