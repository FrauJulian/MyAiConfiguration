# WPF Security, Errors, and Validation

Apply these rules when a WPF application handles secrets, files, processes, untrusted data, exceptions, logging, or input validation. The shared security rules decide what to protect: load `rules/security/index.md`, the topic rule for each affected boundary, and `rules/csharp/references/security.md` for the .NET APIs. This file only adds what is specific to WPF; where the two differ, the shared rule wins.

## Client app security (`rules/security/references/clients.md`)

* Store per-user secrets with DPAPI (`ProtectedData` with `DataProtectionScope.CurrentUser`) or Windows Credential Manager, and authenticate users with MSAL and the Windows broker (WAM).
* Declare `requestedExecutionLevel="asInvoker"` in the manifest; start a separate elevated process only for the operation that needs administrator rights.
* Replace the `WebBrowser` control (Internet Explorer engine) with WebView2, restricted as the client rule requires.

## Untrusted data (`rules/security/references/files.md`)

* Never pass untrusted XAML to `XamlReader.Load` or `XamlReader.Parse`, which can instantiate arbitrary types; load XAML only from the app's own resources.
* Treat clipboard and drag-and-drop payloads from other processes as untrusted input. On .NET 10+, exchange custom data with `Clipboard.SetDataAsJson<T>` and `Clipboard.TryGetData<T>`; since .NET 9, custom types otherwise fall back to the removed `BinaryFormatter` and fail. Never enable `Windows.ClipboardDragDrop.EnableUnsafeBinaryFormatterSerialization` or the BinaryFormatter compatibility package.
* File paths, processes, and temporary files follow the file rule and the C# security rule; create temporary files in `Directory.CreateTempSubdirectory()` (.NET 7+) or with `Path.GetRandomFileName()` and `FileMode.CreateNew`, not `Path.GetTempFileName`.
* Do not assume files or directories exist; handle missing files, permissions, and locked files with clear user feedback.

## Error handling (`rules/csharp/references/safety-and-errors.md`)

* Show users clear, actionable messages instead of raw exception text.
* Wire the global handlers once at startup. `Application.DispatcherUnhandledException` is the only one that can keep the app running: set `Handled` only when the state is known to be consistent. `AppDomain.CurrentDomain.UnhandledException` only notifies before the process ends, so log and flush there. `TaskScheduler.UnobservedTaskException` does not end the process; log it and call `SetObserved()` deliberately.
* Do not start fire-and-forget tasks whose exceptions nobody observes.

## Logging (`rules/security/references/logging.md`)

* Do not log every property change or binding update, and keep logging off the UI thread's hot paths.

## Validation

* Implement input validation in view models with `INotifyDataErrorInfo` (or the project's MVVM library, such as CommunityToolkit.Mvvm `ObservableValidator`); keep complex validation out of XAML `ValidationRule`s. UI validation is not a security boundary (client rule).
