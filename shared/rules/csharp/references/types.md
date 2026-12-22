# C# Types

Apply these rules when choosing a type for a value, field, parameter, return value, or collection, especially on hot paths. Check `TargetFramework` and `LangVersion` against the "Since" column before using a type. The memory safety and security rules apply to every type marked unsafe or security-relevant.

* Declare locals with `var` wherever the compiler can infer the type (see the coding style rule); the table decides the type of the expression on the right.
* Pick the first row whose "Use when" matches the requirement. Where a row says "avoid", use the named replacement.
* "Since" names the first C# version for language types and the first .NET release for library types; "NuGet" means the type needs a package on that target.

## Integers

| Type | Since | Use when |
| --- | --- | --- |
| `int` | C# 1 | Default integer for counts, indexes, and loop variables; overflow wraps silently, so use `checked` for quantities and money. |
| `long` | C# 1 | Values beyond ±2.1 billion: IDs, ticks, file sizes. Reads and writes are not atomic on 32-bit processes; use `Interlocked` for shared values. |
| `short` | C# 1 | Only for binary formats or very large arrays where halving memory matters; arithmetic promotes to `int`. |
| `ushort` | C# 1 | Ports and 16-bit protocol fields; results of arithmetic need a cast back. |
| `byte` | C# 1 | Raw bytes and buffers, processed as `Span<byte>` instead of copied `byte[]`. |
| `sbyte` | C# 1 | Only when a format mandates signed 8-bit values; not CLS-compliant. |
| `uint` | C# 1 | Bit masks and packed ARGB colors; `a - b` with `b > a` wraps around instead of going negative. |
| `ulong` | C# 1 | 64-bit hashes and bitboards; keep it apart from `long`, because mixing forces casts that hide sign errors. |
| `nint` | C# 9 | Native offsets and handles in interop; 4 or 8 bytes depending on the process. |
| `nuint` | C# 9 | `size_t` in P/Invoke signatures only, never in business logic. |
| `Int128` | .NET 7 | Signed 128-bit arithmetic without heap allocation, such as fixed-point values with a huge range. |
| `UInt128` | .NET 7 | 128-bit identifiers and hashes held as a struct instead of `BigInteger`. |
| `BigInteger` | .NET Framework 4.0 | Unbounded integers (combinatorics, cryptographic math); every operation allocates, so never on hot paths with bounded values. |

## Floating point and decimal

| Type | Since | Use when |
| --- | --- | --- |
| `double` | C# 1 | Default for measurements and science: about 15 to 17 significant digits, hardware-accelerated. |
| `float` | C# 1 | Graphics and games where memory bandwidth matters and about 7 digits suffice; never for money, compare with a tolerance instead of `==`. |
| `decimal` | C# 1 | Money and other base-10 exact values: 28 to 29 digits in 16 bytes, computed in software and much slower than `double`. |
| `Half` | .NET 5 | 16-bit storage for GPU and ML data with about 3 digits; convert to `float` to compute. |
| `BFloat16` | .NET 11 | ML weights that need the range of `float` with only 2 to 3 digits; never for final results. |
| `Decimal32` | .NET 11 | IEEE 754 decimal with 7 digits in 4 bytes, for compact exact values in interop formats. |
| `Decimal64` | .NET 11 | IEEE 754 decimal with 16 digits, for exchange with `DECFLOAT(16)` columns. |
| `Decimal128` | .NET 11 | IEEE 754 decimal with 34 digits and NaN and infinity, for BSON `Decimal128` and `DECFLOAT(34)`. |
| `Complex` | .NET Framework 4.0 | Complex numbers at `double` precision: FFT, electrical engineering. |
| `Complex<T>` | .NET 11 | Complex numbers over `float` or `Half` to halve memory for signal data. |

## SIMD

| Type | Since | Use when |
| --- | --- | --- |
| `Vector<T>` | .NET Core 1.0 (.NET Framework 4.6 via NuGet) | First choice for portable SIMD; its width adapts to the CPU. |
| `Vector128<T>` | .NET Core 3.0 | Fixed 128-bit paths that are accelerated on practically every x64 and Arm64 CPU. |
| `Vector256<T>` | .NET Core 3.0 | AVX2 hot paths on x64; not accelerated on Arm64, so pair it with a `Vector128<T>` path. |
| `Vector512<T>` | .NET 8 | AVX-512 paths only after checking `Vector512.IsHardwareAccelerated`. |
| `Vector64<T>` | .NET Core 3.0 | 64-bit Arm NEON paths; not accelerated on x64. |

## Geometry

| Type | Since | Use when |
| --- | --- | --- |
| `Vector2` | .NET Framework 4.6 | 2D positions and directions as a SIMD-accelerated struct. |
| `Vector3` | .NET Framework 4.6 | 3D positions and physics; 12 bytes, so arrays of it stay cache-friendly. |
| `Vector4` | .NET Framework 4.6 | RGBA colors and homogeneous coordinates; fills one 128-bit register. |
| `Matrix3x2` | .NET Framework 4.6 | 2D transforms for UI and sprites, cheaper than `Matrix4x4`. |
| `Matrix4x4` | .NET Framework 4.6 | 3D transforms and projections; 64 bytes, so pass it with `in`. |
| `Quaternion` | .NET Framework 4.6 | Rotations without gimbal lock; normalize after many multiplications to stop drift. |

## Text

| Type | Since | Use when |
| --- | --- | --- |
| `string` | C# 1 | Default text; immutable and thread-safe, but every modification allocates a new instance. |
| `char` | C# 1 | One UTF-16 code unit; it splits emoji and other surrogate pairs, so use `Rune` for code points. |
| `Rune` | .NET Core 3.0 | Correct per-code-point logic: emoji, CJK, and Unicode validation. |
| `ReadOnlySpan<char>` | C# 7.2 / .NET Core 2.1 | Parsing and slicing without `Substring` allocations. |
| `"..."u8` (`ReadOnlySpan<byte>`) | C# 11 | UTF-8 constants encoded at compile time instead of at run time. |
| `StringBuilder` | .NET Framework 1.0 | Building text in loops; pass the expected capacity to avoid regrowth. |
| `CompositeFormat` | .NET 8 | A format string used many times: parse it once, then format with it. |
| `SearchValues<T>` | .NET 8 | Precomputed sets for `IndexOfAny` and `ContainsAny`, SIMD-accelerated; hold them in `static readonly` fields. |
| `StringComparer` | .NET Framework 2.0 | Comparers for dictionaries and sorting; `Ordinal` or `OrdinalIgnoreCase` for keys, because culture-aware comparison is slower and breaks on the Turkish i. |
| `StringComparison` | .NET Framework 2.0 | Always pass it to `StartsWith`, `EndsWith`, and `IndexOf(string)`, which are culture-aware by default; `Ordinal` for paths and tokens. |
| `CultureInfo` | .NET Framework 1.0 | Parse and format machine data with `InvariantCulture`; otherwise "1,5" becomes 15 on some servers. |
| `Encoding` | .NET Framework 1.0 | Converting bytes and text; validate with `new UTF8Encoding(false, true)`, because the default replaces invalid bytes with U+FFFD silently. |
| `Regex` | .NET Framework 1.0 | Pattern matching with `[GeneratedRegex]`, plus `RegexOptions.NonBacktracking` or a timeout for untrusted input (ReDoS). |
| `StringValues` | .NET Core 1.0 (NuGet) | ASP.NET Core header and query values: zero, one, or many strings without an array; check for multiple values in security decisions. |

## Base types

| Type | Since | Use when |
| --- | --- | --- |
| `bool` | C# 1 | A single truth value; replace many `bool` fields in one type with a `[Flags] enum`. |
| `object` | C# 1 | Only when the type is genuinely unknown; value types box and allocate. |
| `void` | C# 1 | No return value; `async void` only for event handlers, because its exceptions can end the process. |
| `dynamic` | C# 4 | Only for COM and Office interop: no compile-time checks and slow dispatch through the DLR. |
| `Array` | .NET Framework 1.0 | Base type of all arrays; return `[]` or `Array.Empty<T>()` instead of `new T[0]`. |
| `Attribute` | .NET Framework 1.0 | Metadata on code; seal custom attributes and cache their reflection lookup. |
| `Exception` | .NET Framework 1.0 | Genuine failures only; throwing still costs microseconds even after the .NET 9 rewrite made it 2 to 4 times faster. Never send `ex.ToString()` to clients. |
| `Guid` | .NET Framework 1.0 | Identifiers without central allocation. For database keys use `Guid.CreateVersion7()` (.NET 9) on PostgreSQL; on SQL Server use EF Core's default sequential generator or `NEWSEQUENTIALID()`, because SQL Server sorts the random last bytes first. |
| `IPAddress` | .NET Framework 1.0 | Typed IP addresses; `Parse` accepts `127.1`, octal, and hex forms, so check SSRF rules against the parsed address, never the input string. |
| `Random` | .NET Framework 1.0 | Simulations, games, and tests, with the thread-safe `Random.Shared`; predictable, so never for tokens or passwords (`RandomNumberGenerator`). |
| `Type` | .NET Framework 1.0 | Run-time type information; reflection is slow and breaks trimming and AOT, so prefer source generators. |
| `Uri` | .NET Framework 1.0 | Validated URLs instead of concatenated strings. |
| `Version` | .NET Framework 1.0 | Numeric version comparison; as strings, "1.10" sorts before "1.9". |
| `HashCode` | .NET Core 2.1 | Combining fields in `GetHashCode`; randomized per process, so never persist or transmit the result. |
| `Index` | C# 8 | `^1` for the last element without `Length - 1` off-by-one errors. |
| `Range` | C# 8 | Slicing with `a..b`; copies on arrays and strings, free on spans. |

## Time

| Type | Since | Use when |
| --- | --- | --- |
| `DateTimeOffset` | .NET Framework 3.5 | Points in time for logs, databases, and APIs; unambiguous across time zones. |
| `DateTime` | .NET Framework 1.0 | UTC only (`UtcNow`); `Kind.Unspecified` values cause time zone bugs. |
| `DateOnly` | .NET 6 | Calendar dates without a time, so no time zone shift changes the day. |
| `TimeOnly` | .NET 6 | Times of day without a date, with arithmetic that wraps over midnight. |
| `TimeSpan` | .NET Framework 1.0 | Durations and timeouts instead of `int` milliseconds. |
| `TimeZoneInfo` | .NET Framework 3.5 | Conversions including daylight saving time, with IANA IDs so the code runs on every OS. |
| `TimeProvider` | .NET 8 | Injectable time for deterministic tests of timeouts and expiry. |
| `Stopwatch` | .NET Framework 2.0 | Elapsed-time measurement; use `Stopwatch.GetTimestamp()` with `Stopwatch.GetElapsedTime` (.NET 7) to avoid allocating, never `DateTime.Now`. |

## Kinds of types

| Type | Since | Use when |
| --- | --- | --- |
| `sealed class` | C# 1 | Default for every class not designed for inheritance; the JIT devirtualizes calls and type checks get faster. |
| `class` | C# 1 | Identity plus mutable state; heap-allocated, so many short-lived instances raise GC pressure. |
| `abstract class` | C# 1 | Shared implementation for a family of types; one base class only. |
| `static class` | C# 2 | Stateless helpers and extension members; static mutable state is a thread-safety risk. |
| `interface` | C# 1 | Contracts for substitution, DI, and tests; calls through it are virtual. |
| `struct` | C# 1 | Small values (under 16 bytes) without heap allocation; larger structs copy on every pass. |
| `readonly struct` | C# 7.2 | Immutable values; the compiler skips defensive copies. |
| `ref struct` | C# 7.2 | Stack-only parsers and span wrappers; cannot be boxed and cannot live across `await`. |
| `readonly ref struct` | C# 7.2 | Stack-only, immutable read views over buffers. |
| `record class` | C# 9 | DTOs and events with value equality; `with` copies shallowly, so nested collections are shared. |
| `readonly record struct` | C# 10 | Value objects (money, coordinates): immutable, value equality, no heap. |
| `record struct` | C# 10 | Small value objects that must stay mutable; prefer `readonly record struct`. |
| `enum` | C# 1 | Named constants; any integer casts into it, so validate input with `Enum.IsDefined`. |
| `[Flags] enum` | C# 1 | Combinable options in one integer, with power-of-two values. |
| `delegate` | C# 1 | Callback signatures with `ref` or `out` parameters that `Func` cannot express. |
| `file class` | C# 11 | Helper types visible in one file only, avoiding name clashes in source generators. |
| `union` | C# 15 | Exactly one of n case types (result or error) with exhaustive `switch`; the generated struct boxes value-type cases into `object?`, so on hot paths write a custom `[Union]` type with `TryGetValue`, and handle `null` for a default union. |
| `closed` class | C# 15 | Hierarchies whose subclasses all live in the declaring assembly; implicitly abstract, and `switch` is exhaustive without `default`. |

## Delegates and expressions

| Type | Since | Use when |
| --- | --- | --- |
| `Func<...>` | .NET Framework 3.5 | Callbacks with a return value: factories and strategies. |
| `Action<...>` | .NET Framework 2.0 | Callbacks without a return value; capturing lambdas allocate, so mark non-capturing ones `static`. |
| `Predicate<T>` | .NET Framework 2.0 | Only where older APIs require it (`List<T>.Find`, `RemoveAll`); otherwise `Func<T, bool>`. |
| `Comparison<T>` | .NET Framework 2.0 | Inline sort logic for `List<T>.Sort` without a comparer class. |
| `EventHandler<T>` | .NET Framework 2.0 | Events; unsubscribe, or the publisher keeps the subscriber alive. |
| `Expression<TDelegate>` | .NET Framework 3.5 | Code as data for EF Core and LINQ providers; `Compile()` is expensive, so cache the result. |

## Composite values

| Type | Since | Use when |
| --- | --- | --- |
| `Nullable<T>` (`T?`) | C# 2 | Optional value types; read them with pattern matching, because `.Value` throws when empty. |
| `ValueTuple` (`(int, string)`) | C# 7 | Several return values from private or internal methods without allocation; use a `record` in public APIs. |
| `KeyValuePair<TKey, TValue>` | .NET Framework 2.0 | Dictionary enumeration items as a struct. |
| Anonymous types | C# 3 | LINQ projections inside one method; they cannot be returned with a static type. |
| `Lazy<T>` | .NET Framework 4.0 | Thread-safe one-time initialization; by default it caches an exception from the factory. |
| `WeakReference<T>` | .NET Framework 4.5 | Caches the GC may clear; the target can disappear at any moment. |
| `ConditionalWeakTable<TKey, TValue>` | .NET Framework 4.0 | Attaching data to objects you do not own without extending their lifetime. |
| `ExpandoObject` | .NET Framework 4.0 | Scripting and quick prototypes only: a dictionary underneath, slow and unchecked. |

## JSON

| Type | Since | Use when |
| --- | --- | --- |
| `Utf8JsonReader` | .NET Core 3.0 | Fastest forward-only, allocation-free reading (ref struct); keep `MaxDepth` bounded against deeply nested input. |
| `Utf8JsonWriter` | .NET Core 3.0 | Writing JSON directly to a stream or buffer; keep the default encoder, which escapes HTML-sensitive characters. |
| `JsonDocument` | .NET Core 3.0 | Fast read-only DOM over pooled memory; always dispose it. |
| `JsonElement` | .NET Core 3.0 | A view into a `JsonDocument` that becomes invalid after disposal; `Clone()` to keep it. |
| `JsonNode` | .NET 6 | Mutable JSON trees; allocates more than `JsonDocument`. |
| `JsonObject` | .NET 6 | Building or patching JSON objects without a DTO. |
| `JsonArray` | .NET 6 | Building JSON arrays dynamically. |
| `JsonValue` | .NET 6 | A primitive inside a `JsonNode` tree; `GetValue<T>` throws on a type mismatch, so prefer `TryGetValue`. |

## XML

| Type | Since | Use when |
| --- | --- | --- |
| `XmlReader` | .NET Framework 1.0 | Streaming large XML forward with minimal memory; never relax `DtdProcessing.Prohibit` (XXE). |
| `XDocument` | .NET Framework 3.5 | Convenient XML with LINQ for documents that fit in memory. |
| `XElement` | .NET Framework 3.5 | Building XML fragments with automatic escaping instead of string concatenation. |
| `XmlDocument` | .NET Framework 1.0 | Legacy code or XPath and XSLT only; heavier than `XDocument`. |

## Arrays and memory

| Type | Since | Use when |
| --- | --- | --- |
| `T[]` | C# 1 | Fixed size with the fastest indexed access; bounds checks prevent memory errors. |
| `T[][]` | C# 1 | Rows of different length; usually faster than `T[,]`, with one allocation per row. |
| `T[,]` | C# 1 | Rectangular matrices where clarity beats speed; a flat `T[]` with computed indexes is faster. |
| `Span<T>` | C# 7.2 / .NET Core 2.1 | A slice of an array, stack memory, or native memory without copying; synchronous code only. |
| `ReadOnlySpan<T>` | C# 7.2 / .NET Core 2.1 | The universal read-only parameter type: accepts arrays, strings, and `stackalloc`. |
| `Memory<T>` | .NET Core 2.1 | Like `Span<T>` but storable in fields and usable across `await`. |
| `ReadOnlyMemory<T>` | .NET Core 2.1 | Read-only buffers for async APIs such as `Stream.WriteAsync`. |
| `[InlineArray(n)]` | C# 12 / .NET 8 | Fixed-size buffers inside a struct without `unsafe`, bounds-checked and usable as a span. |
| `ArrayPool<T>` | .NET Core 1.0 | Renting large temporary buffers; the array may be larger and contain old data. |
| `MemoryPool<T>` | .NET Core 2.1 | Pooled `Memory<T>` buffers for async pipelines, returned as `IMemoryOwner<T>`. |
| `IMemoryOwner<T>` | .NET Core 2.1 | Ownership of rented memory; never touch it after `Dispose`. |
| `ObjectPool<T>` | .NET Core 1.0 (NuGet) | Reusing expensive objects such as `StringBuilder`; reset them before returning, or data leaks into the next request. |
| `ReadOnlySequence<T>` | .NET Core 2.1 | Chained buffer segments from pipelines, for protocols without copying. |
| `SequenceReader<T>` | .NET Core 3.0 | Parsing across the segment boundaries of a `ReadOnlySequence<T>` without copying. |
| `IBufferWriter<T>` | .NET Core 2.1 | Writing without intermediate arrays; call `Advance` with exactly the written length. |
| `ArrayBufferWriter<T>` | .NET Core 3.0 | A growable `IBufferWriter<T>` over an array; set the initial capacity, because growth copies. |
| `ArraySegment<T>` | .NET Framework 2.0 | Only for older APIs such as sockets; otherwise `Memory<T>`. |
| `T*` | C# 1 | Native interop and measured hot loops without bounds checks; `unsafe`, under the memory safety rule. |
| `delegate*<...>` | C# 9 | Function pointers for native callbacks without delegate allocation; `unsafe`. |

## Streams and pipelines

| Type | Since | Use when |
| --- | --- | --- |
| `Stream` | .NET Framework 1.0 | Parameter type for I/O; read external input only up to a size limit. |
| `FileStream` | .NET Framework 1.0 | Files, with `FileOptions.Asynchronous` for true async I/O and paths checked under the file rule. |
| `MemoryStream` | .NET Framework 1.0 | Producing stream data in memory; `ToArray()` copies, so read it with `TryGetBuffer`. |
| `ReadOnlyMemoryStream` | .NET 11 | Exposing an existing `ReadOnlyMemory<byte>` as a read-only stream without copying. |
| `WritableMemoryStream` | .NET 11 | Writing into a fixed buffer, for example one rented from `ArrayPool<byte>`; the stream never grows. |
| `ReadOnlySequenceStream` | .NET 11 | Exposing segmented pipeline data (`System.Buffers`) as a stream without joining it. |
| `StringStream` | .NET 11 | Exposing a `string` as an encoded stream instead of `GetBytes` plus `MemoryStream`. |
| `PipeReader` | .NET Core 2.1 | Parsing network and HTTP bodies with pooled buffers; call `AdvanceTo` correctly, or memory grows. |
| `PipeWriter` | .NET Core 2.1 | Writing responses without intermediate arrays (`Response.BodyWriter`); `FlushAsync` applies backpressure. |

## Lists and bits

| Type | Since | Use when |
| --- | --- | --- |
| `List<T>` | .NET Framework 2.0 | Default list; set the capacity when known, and never share it between threads without a lock. |
| `LinkedList<T>` | .NET Framework 2.0 | O(1) insertion at a known node (LRU caches); poor cache locality otherwise. |
| `Collection<T>` | .NET Framework 2.0 | Base class for custom lists that validate in `InsertItem` and `SetItem`. |
| `ObservableCollection<T>` | .NET Framework 3.0 | UI binding; modify it on the UI thread or after `BindingOperations.EnableCollectionSynchronization`, and expect one event per added item. |
| `BindingList<T>` | .NET Framework 2.0 | WinForms data binding; set `RaiseListChangedEvents = false` during bulk changes. |
| `BitVector32` | .NET Framework 1.0 | Exactly 32 flags in one struct without allocation. |
| `BitArray` | .NET Framework 1.0 | Any number of bits at one bit each, as a heap object. |

## Dictionaries and lookups

| Type | Since | Use when |
| --- | --- | --- |
| `Dictionary<TKey, TValue>` | .NET Framework 2.0 | Default O(1) map; set the capacity when known and an explicit `StringComparer` for string keys. |
| `FrozenDictionary<TKey, TValue>` | .NET 8 | Built once, then read many times (routing tables, startup configuration); slower to build, fastest to read. |
| `OrderedDictionary<TKey, TValue>` | .NET 9 | Insertion order plus index access; removal is O(n). |
| `SortedDictionary<TKey, TValue>` | .NET Framework 2.0 | Sorted keys with frequent inserts: a tree with O(log n) and one allocation per node. |
| `SortedList<TKey, TValue>` | .NET Framework 2.0 | Sorted keys with rare changes: compact arrays and index access, but O(n) inserts. |
| `KeyedCollection<TKey, TItem>` | .NET Framework 2.0 | A list with lookup where the key is part of the item and never changes. |
| `Lookup<TKey, TElement>` | .NET Framework 3.5 | An eagerly built one-to-many index from `ToLookup()`; a missing key yields an empty sequence. |
| `ILookup<TKey, TElement>` | .NET Framework 3.5 | Return type for one-to-many data, independent of the implementation. |
| `IGrouping<TKey, TElement>` | .NET Framework 3.5 | An element of `GroupBy`; enumerating the query again recomputes it. |

## Sets

| Type | Since | Use when |
| --- | --- | --- |
| `HashSet<T>` | .NET Framework 3.5 | Uniqueness and O(1) `Contains`; set operations modify the set in place. |
| `FrozenSet<T>` | .NET 8 | Fixed allowlists and keywords; faster `Contains` than `HashSet<T>`. |
| `SortedSet<T>` | .NET Framework 4.0 | Sorted unique values with `GetViewBetween` and O(log n) `Min` and `Max`. |

## Queues and stacks

| Type | Since | Use when |
| --- | --- | --- |
| `Queue<T>` | .NET Framework 2.0 | FIFO ring buffer with O(1) operations for single-threaded work. |
| `Stack<T>` | .NET Framework 2.0 | LIFO with O(1) operations; replaces deep recursion to avoid stack overflow. |
| `PriorityQueue<TElement, TPriority>` | .NET 6 | Min-heap for Dijkstra and schedulers; equal priorities have no stable order, and updating a priority needs `Remove` (.NET 9, O(n)) plus `Enqueue`. |

## Read-only wrappers

| Type | Since | Use when |
| --- | --- | --- |
| `ReadOnlyCollection<T>` | .NET Framework 2.0 | Exposing a list as read-only without copying; changes to the source stay visible. |
| `ReadOnlyDictionary<TKey, TValue>` | .NET Framework 4.5 | Exposing a dictionary as read-only; it adds no thread safety. |
| `ReadOnlySet<T>` | .NET 9 | Exposing a set as read-only; a wrapper, not a snapshot. |
| `ReadOnlyObservableCollection<T>` | .NET Framework 3.0 | A view model exposing a list to the UI while changing it only internally. |

## Immutable collections

| Type | Since | Use when |
| --- | --- | --- |
| `ImmutableArray<T>` | .NET Framework 4.5 (NuGet) | Read as fast as `T[]`, changed rarely; every change copies, and a `default` instance throws. |
| `ImmutableList<T>` | .NET Framework 4.5 (NuGet) | Many small versioned changes (undo, snapshots); an AVL tree with O(log n) index access. |
| `ImmutableDictionary<TKey, TValue>` | .NET Framework 4.5 (NuGet) | Thread-safe snapshot state; lookups are much slower than `Dictionary<TKey, TValue>`. |
| `ImmutableSortedDictionary<TKey, TValue>` | .NET Framework 4.5 (NuGet) | Sorted snapshots enumerated in key order. |
| `ImmutableHashSet<T>` | .NET Framework 4.5 (NuGet) | Sets shared between threads and changed rarely. |
| `ImmutableSortedSet<T>` | .NET Framework 4.5 (NuGet) | Sorted, versioned sets with index access. |
| `ImmutableQueue<T>` | .NET Framework 4.5 (NuGet) | Persistent FIFO in actor or reducer state. |
| `ImmutableStack<T>` | .NET Framework 4.5 (NuGet) | Persistent stack with O(1) push and shared structure, such as undo history. |

## Concurrent collections

| Type | Since | Use when |
| --- | --- | --- |
| `ConcurrentDictionary<TKey, TValue>` | .NET Framework 4.0 | Multi-threaded caches; the `GetOrAdd` factory can run more than once, so store `Lazy<T>` values when it must run once. |
| `ConcurrentQueue<T>` | .NET Framework 4.0 | Lock-free FIFO for multiple producers and consumers. |
| `ConcurrentStack<T>` | .NET Framework 4.0 | Lock-free LIFO, with `PushRange` and `TryPopRange` for batches. |
| `ConcurrentBag<T>` | .NET Framework 4.0 | Unordered items where each thread mostly takes back what it added. |
| `Channel<T>` | .NET Core 3.0 | Async producer and consumer with backpressure through `Channel.CreateBounded`. |
| `BlockingCollection<T>` | .NET Framework 4.0 | Synchronous producer and consumer with a bound; it blocks threads, so never in async code. |

## Async

| Type | Since | Use when |
| --- | --- | --- |
| `Task` | .NET Framework 4.0 | Default return type of async methods; never block on `.Result` or `.Wait()`. |
| `Task<T>` | .NET Framework 4.0 | Async results; cache frequent completed results in `static readonly` fields. |
| `ValueTask<T>` | .NET Core 2.0 | Measured hot paths that usually complete synchronously (cache hits); await exactly once and never store it. |
| `ValueTask` | .NET Core 2.1 | Like `ValueTask<T>` without a result, for example `DisposeAsync`. |
| `TaskCompletionSource<T>` | .NET Framework 4.0 | Turning callbacks and events into tasks; always pass `TaskCreationOptions.RunContinuationsAsynchronously`. |
| `CancellationToken` | .NET Framework 4.0 | Pass it through every async chain; without it, requests cannot be cancelled and hang. |
| `CancellationTokenSource` | .NET Framework 4.0 | Timeouts with `CancelAfter`; dispose it, especially linked sources. |
| `PeriodicTimer` | .NET 6 | Async loops on a fixed interval without the overlapping callbacks of `System.Threading.Timer`. |

## Threading and synchronization

| Type | Since | Use when |
| --- | --- | --- |
| `Interlocked` | .NET Framework 1.0 | Atomic counters and flags (`Increment`, `CompareExchange`): the cheapest synchronization for a single value. |
| `Lock` | .NET 9 | The object for every synchronous `lock` statement: clearer intent than locking on `object`, and marginally cheaper. |
| `SemaphoreSlim` | .NET Framework 4.0 | Async mutual exclusion (`WaitAsync`) and concurrency limits; release in `finally`. |
| `ReaderWriterLockSlim` | .NET Framework 3.5 | Many readers and rare writers with long read sections; not async-compatible, release in `finally`. |
| `AsyncLocal<T>` | .NET Framework 4.6 | Context that flows across `await` (correlation ID, tenant); every set copies the execution context, so keep it off hot paths. |
| `ThreadLocal<T>` | .NET Framework 4.0 | Lock-free per-thread caches; it does not flow across `await`, and it must be disposed. |

## Interfaces

| Type | Since | Use when |
| --- | --- | --- |
| `IEnumerable<T>` | .NET Framework 2.0 | The least capable input parameter; enumerating twice can run a query twice. |
| `IReadOnlyCollection<T>` | .NET Framework 4.5 | Return values that need `Count` but no index access. |
| `IReadOnlyList<T>` | .NET Framework 4.5 | Return values with index access; callers can cast back to `List<T>`, so wrap mutable internals. |
| `IReadOnlyDictionary<TKey, TValue>` | .NET Framework 4.5 | Lookups returned without write access. |
| `IReadOnlySet<T>` | .NET 5 | Sets returned with `Contains` but without write access. |
| `ICollection<T>` | .NET Framework 2.0 | Parameters that need `Count` plus `Add` and `Remove`. |
| `IList<T>` | .NET Framework 2.0 | Parameters that write by index. |
| `IDictionary<TKey, TValue>` | .NET Framework 2.0 | Replaceable map implementations; calls through the interface block inlining. |
| `ISet<T>` | .NET Framework 4.0 | Parameters for mutable sets with set operations. |
| `IQueryable<T>` | .NET Framework 3.5 | Queries translated to SQL; after `AsEnumerable()` everything runs in memory. |
| `IAsyncEnumerable<T>` | .NET Core 3.0 | Async streaming, with cancellation through `[EnumeratorCancellation]`. |
| `IDisposable` | .NET Framework 1.0 | Deterministic release of native resources, always through `using`. |
| `IAsyncDisposable` | .NET Core 3.0 | Async cleanup (streams, connections) through `await using`. |
| `IEquatable<T>` | .NET Framework 2.0 | Implement on structs for `Equals` without boxing and fast dictionary keys. |
| `IEqualityComparer<T>` | .NET Framework 2.0 | Custom key equality for dictionaries and sets; `GetHashCode` must agree with `Equals`. |
| `IComparable<T>` | .NET Framework 2.0 | The natural sort order of your own types without the boxing of non-generic `IComparable`. |
| `IComparer<T>` | .NET Framework 2.0 | Alternative sort orders, created with `Comparer<T>.Create`. |

## Legacy types to avoid

None of these may appear in new code. Only `BinaryFormatter` is marked `[Obsolete]`; the others are discouraged in Microsoft's guidance (DE0006 for non-generic collections, DE0001 for `SecureString`) or are superseded.

| Type | Since | Use instead |
| --- | --- | --- |
| `BinaryFormatter` | .NET Framework 1.0 | `System.Text.Json`. `[Obsolete]` (SYSLIB0011), throws `PlatformNotSupportedException` since .NET 9, and enables remote code execution on untrusted data. |
| `ArrayList` | .NET Framework 1.0 | `List<T>`: no boxing, compile-time type safety. |
| `Hashtable` | .NET Framework 1.0 | `Dictionary<TKey, TValue>`: type errors surface at compile time instead of at the cast. |
| `Queue` (non-generic) | .NET Framework 1.0 | `Queue<T>`. |
| `Stack` (non-generic) | .NET Framework 1.0 | `Stack<T>`. |
| `SortedList` (non-generic) | .NET Framework 1.0 | `SortedList<TKey, TValue>`. |
| `OrderedDictionary` (non-generic) | .NET Framework 2.0 | `OrderedDictionary<TKey, TValue>` (.NET 9). |
| `CollectionBase` | .NET Framework 1.0 | `Collection<T>`. |
| `ReadOnlyCollectionBase` | .NET Framework 1.0 | `ReadOnlyCollection<T>`. |
| `DictionaryBase` | .NET Framework 1.0 | A custom `IDictionary<TKey, TValue>` implementation. |
| `ListDictionary` | .NET Framework 1.0 | `Dictionary<TKey, TValue>`: `ListDictionary` searches linearly. |
| `HybridDictionary` | .NET Framework 1.0 | `Dictionary<TKey, TValue>`: no internal switching, no boxing. |
| `NameValueCollection` | .NET Framework 1.0 | `Dictionary<string, List<string>>`; read it only where older APIs return it. |
| `StringCollection` | .NET Framework 1.0 | `List<string>`. |
| `StringDictionary` | .NET Framework 1.0 | `Dictionary<string, string>`: `StringDictionary` lowercases keys silently. |
| `WeakReference` (non-generic) | .NET Framework 1.0 | `WeakReference<T>`: avoids the race between `IsAlive` and `Target`. |
| `DataSet` | .NET Framework 1.0 | DTOs with EF Core or Dapper; deserializing untrusted `DataSet` data is unsafe. |
| `DataTable` | .NET Framework 1.0 | `List<T>` of records: typed, no boxing per cell. |
| `SecureString` | .NET Framework 2.0 | Short-lived secrets in cleared byte arrays, or an OS or vault secret store; it gives little protection outside Windows. |
| `Tuple<...>` | .NET Framework 4.0 | `ValueTuple` or a `record`: no heap allocation, meaningful names instead of `Item1`. |
