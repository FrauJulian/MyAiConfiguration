# Angular RxJS

Apply these rules when writing or changing RxJS streams, subscriptions, or signal and observable interop in Angular.

## RxJS

* Use RxJS for asynchronous streams, events and complex reactive flows.
* Do not use RxJS when simple synchronous signals are sufficient.
* Prefer declarative observable pipelines.
* Avoid nested `subscribe`.
* Avoid manual subscriptions where `async`, signals or framework helpers are sufficient.
* Bind every manual subscription's lifetime with `takeUntilDestroyed` or equivalent Angular lifecycle integration to avoid leaks.
* Choose the flattening operator for its semantics; `switchMap`, `mergeMap`, `concatMap`, and `exhaustMap` are not interchangeable.
* Avoid unnecessary `Subject` usage.
* Prefer exposing observables instead of exposing mutable subjects.
* Prefer `BehaviorSubject` only when a current value is actually required.
* Avoid excessive observable chains for simple state.
* Avoid converting repeatedly between signals and observables without need.
* Share one HTTP stream between several consumers with `shareReplay({ bufferSize: 1, refCount: true })` so it does not request again per subscriber, and use `firstValueFrom` or `lastValueFrom` instead of the removed `toPromise()`.
