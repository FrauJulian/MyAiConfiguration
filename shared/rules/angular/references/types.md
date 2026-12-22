# Angular Types

Apply these rules when choosing an Angular or RxJS type for state, component APIs, dependency injection, forms, routing, HTTP, or DOM access. Language and runtime types follow `rules/typescript/references/types.md`. Check `@angular/core` and `rxjs` in `package.json` against the "Since" column before using a type.

* Pick the first row whose "Use when" matches the requirement. Where a row says "avoid", use the named replacement.
* "Since" gives the first Angular version with the API; "(preview, stable N)" marks a developer preview or experimental API that became stable in major N. Use preview APIs only where the project already accepts them.

## Signals

| Type | Since | Use when |
| --- | --- | --- |
| `signal` / `WritableSignal<T>` | 16 (preview, stable 17) | Local synchronous state owned by one component or service; expose it with `asReadonly()`. |
| `computed` | 16 (preview, stable 17) | Values derived from other signals: lazy, memoized, and free of side effects. |
| `linkedSignal` | 19 (preview, stable 20) | Writable state that resets when a source signal changes, such as a selection reset when its list changes. |
| `effect` | 16 (preview, stable 20) | Syncing signal state to non-signal APIs (storage, logging, third-party widgets); never for writing other signals. |
| `afterRenderEffect` | 19 (preview, stable 20) | Signal-driven DOM reads and writes after rendering; it runs only in the browser, so it is safe under SSR. |
| `untracked` | 16 (preview, stable 17) | Reading a signal inside `computed` or `effect` without making it a dependency. |
| `resource` / `ResourceRef<T>` | 19 (experimental, stable 22) | Promise-based async reads driven by signal parameters, with built-in cancellation; reads only, never mutations. |
| `rxResource` | 19 (experimental, stable 22) | The same contract as `resource` when the loader returns an Observable. |
| `httpResource` / `HttpResourceRef<T>` | 19.2 (experimental, stable 22) | Reactive GET-style reads through `HttpClient` and its interceptors; check `hasValue()` before reading `value()`. |

## Component inputs, outputs, and queries

| Type | Since | Use when |
| --- | --- | --- |
| `input()` / `InputSignal<T>` | 17.1 (preview, stable 19) | Optional inputs with a default, read as signals so they work in `computed`. |
| `input.required()` | 17.1 (preview, stable 19) | Inputs the parent must bind; a missing binding fails at compile time. |
| `model()` / `ModelSignal<T>` | 17.2 (preview, stable 19) | Intended two-way bindings (`[(value)]`) only. |
| `output()` / `OutputEmitterRef<T>` | 17.3 (preview, stable 19) | Child-to-parent events; neither a signal nor an Observable. |
| `outputFromObservable` | 17.3 (preview, stable 19) | Exposing an existing Observable as an output without a manual subscription. |
| `viewChild` / `viewChildren` | 17.2 (preview, stable 19) | Signal queries for elements of the component's own template; `viewChild.required` when the element always exists. |
| `contentChild` / `contentChildren` | 17.2 (preview, stable 19) | Signal queries for projected content. |

## Dependency injection

| Type | Since | Use when |
| --- | --- | --- |
| `inject()` | 14 | The default way to obtain dependencies in an injection context: fields, constructors, factories, and functional guards. |
| `@Service()` | 22 | Root singletons on 22+; `@Injectable` remains for non-root scopes and `useClass`-style providers. |
| `injectAsync()` | 22 | Loading a heavy, rarely used auto-provided service on first use. |
| `InjectionToken<T>` | 4 | Configuration values and abstractions without a runtime class; give it a `factory` for the default. |
| `Injector` | 2 | Running code later through `runInInjectionContext` or creating components; never as a service locator in business logic. |
| `EnvironmentInjector` | 14 | Environment-scoped providers (route or application level) and dynamic components with their own providers. |
| `EnvironmentProviders` / `makeEnvironmentProviders` | 15 | Library `provideX()` functions that must not be used in component `providers`. |
| `DestroyRef` | 16 | Registering cleanup with `onDestroy` from services, directives, or functions without `ngOnDestroy`. |
| `Provider` (`useClass`, `useValue`, `useFactory`, `useExisting`) | 2 | Overriding or aliasing tokens; `useExisting` for aliases, because `useClass` creates a second instance. |

## Forms

| Type | Since | Use when |
| --- | --- | --- |
| `form()` / `FormField` (`[formField]`) | 21 (experimental, stable 22) | New forms on 22+ in projects that have adopted Signal Forms: a model signal with schema validation. |
| `FormControl<T>` | 14 | One typed reactive value; set `nonNullable: true` so `reset()` restores the initial value instead of `null`. |
| `FormGroup<T>` | 14 | A fixed set of named controls with a typed `value`; `getRawValue()` also includes disabled controls. |
| `FormArray<T>` | 14 | A variable-length list of controls of one type. |
| `FormRecord<T>` | 14 | Dynamic keys that all share one control type. |
| `NonNullableFormBuilder` | 14 | Building typed forms where every control is non-nullable, through `inject(FormBuilder).nonNullable`. |

## Routing

| Type | Since | Use when |
| --- | --- | --- |
| `Routes` | 2 | The typed route array for `provideRouter`; lazy-load with `loadComponent` and `loadChildren`. |
| `CanMatchFn` | 14.2 | Guards that must also stop the lazy chunk from downloading; navigation aids, never authorization. |
| `CanActivateFn` | 14.2 | Guards on routes whose code is already loaded; navigation aids, never authorization. |
| `ResolveFn<T>` | 14.2 | Prefetching small, critical data before activation; heavy data belongs in a resource in the component. |
| `withComponentInputBinding()` | 16 | Binding route parameters, query parameters, and data directly to component inputs. |

## HTTP

| Type | Since | Use when |
| --- | --- | --- |
| `HttpClient` | 4.3 | Imperative requests and all mutations; it uses fetch by default since 22, and its type parameter is not validation. |
| `HttpInterceptorFn` | 15 | Cross-cutting request concerns (auth header, correlation ID) registered with `withInterceptors`. |
| `HttpContext` / `HttpContextToken<T>` | 12 | Per-request flags for interceptors, such as skipping auth or caching, instead of fake headers. |

## DOM and rendering

| Type | Since | Use when |
| --- | --- | --- |
| `ChangeDetectionStrategy` | 2 | Leave it unset on 22+ (OnPush is the default); set `OnPush` explicitly below 22; `Eager` (21.2+) only with a documented reason. |
| `TemplateRef<C>` | 2 | Passing reusable template fragments to directives or `ngTemplateOutlet`. |
| `ViewContainerRef` | 2 | Creating components or embedded views dynamically, passing the component class to `createComponent`. |
| `Renderer2` | 4 | DOM changes that must work across renderers; `setProperty(el, 'innerHTML', ...)` is unsanitized. |
| `ElementRef<T>` | 2 | Last resort for direct DOM access, in the browser only; its `innerHTML` bypasses sanitization. |

## Security

| Type | Since | Use when |
| --- | --- | --- |
| `DomSanitizer` | 2 | Programmatic sanitization with `sanitize(SecurityContext.X, value)`; `bypassSecurityTrust*` only for constants or sanitizer output. |
| `SafeHtml` / `SafeUrl` / `SafeResourceUrl` | 2 | Marker types for a reviewed bypass; never created from untrusted input. |

## RxJS and interop

| Type | Since | Use when |
| --- | --- | --- |
| `Observable<T>` | RxJS 5 | Event streams, cancellation, and multi-step async flows. |
| `Subject<T>` | RxJS 5 | Multicasting imperative events inside a class, exposed with `asObservable()`. |
| `BehaviorSubject<T>` | RxJS 5 | Stream state with a current and initial value outside components; inside components use `signal`. |
| `ReplaySubject<T>` | RxJS 5 | Late subscribers that must receive the last n values, always with a bounded buffer size. |
| `AsyncSubject<T>` | RxJS 5 | Only the final value at completion matters; usually `firstValueFrom` or `lastValueFrom` (RxJS 7) reads more clearly. |
| `toSignal` | 16 (preview, stable 20) | Reading an Observable in a template or `computed`, called in an injection context with `initialValue` or `requireSync`. |
| `toObservable` | 16 (preview, stable 20) | Feeding a signal into RxJS operators such as `debounceTime` or `switchMap`. |
| `takeUntilDestroyed` | 16 (preview, stable 19) | Ending manual subscriptions with the component or service; pass a `DestroyRef` outside injection contexts. |

## Legacy to avoid

| Type | Since | Use instead |
| --- | --- | --- |
| `NgModule` (new code) | 2 | Standalone components and `provide*()` functions. |
| `*ngIf` / `*ngFor` / `*ngSwitch` | 2 | `@if`, `@for` with `track`, and `@switch`; the directives are deprecated since 20. |
| `NgClass` / `NgStyle` | 2 | `[class]`, `[class.x]`, `[style]`, and `[style.x]` bindings. |
| `@Input` / `@Output` / `EventEmitter` | 2 | `input()`, `model()`, and `output()`; keep decorators only where the surrounding code still uses them. |
| `ComponentFactoryResolver` / `ComponentFactory` | 2 | `ViewContainerRef.createComponent(Cmp)` or `createComponent`; removed in 22. |
| `CanActivate` / `Resolve` classes | 2 | `CanActivateFn` and `ResolveFn`. |
| `HttpClientModule` / `HTTP_INTERCEPTORS` | 4.3 | `provideHttpClient(withInterceptors([...]))` with `HttpInterceptorFn`. |
| `withFetch()` | 16 | Remove it on 22+, where fetch is the default; `withXhr()` only for upload progress. |
| `withIncrementalHydration()` / `withEventReplay()` | 19 / 18 | Plain `provideClientHydration()` on 22+; `withIncrementalHydration` is deprecated and slated for removal in 24. |
| `ChangeDetectionStrategy.Default` | 2 | Omit the strategy on 22+, or `Eager`; `Default` is deprecated. |
| `NgZone` APIs, `provideZoneChangeDetection` | 2 / 16 | Zoneless change detection with signals, `afterNextRender`, and `afterRenderEffect`. |
| `fakeAsync` / `tick` | 2 | Native `async` tests, `await fixture.whenStable()`, and Vitest fake timers. |
| `UntypedFormControl` and other `Untyped*` classes | 14 | Typed `FormControl<T>` and `FormGroup<T>`. |
| `APP_INITIALIZER` | 2 | `provideAppInitializer()`. |
| `@HostBinding` / `@HostListener` | 2 | The `host` metadata object (style guide preference, not deprecated). |
| `RouterTestingModule` | 2 | `provideRouter()` with `RouterTestingHarness`. |
