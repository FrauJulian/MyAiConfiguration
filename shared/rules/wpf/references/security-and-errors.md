# WPF Security, Errors, and Validation

Apply these rules when a WPF application handles secrets, files, processes, untrusted data, exceptions, logging, or input validation. Load the C# security rule and the shared security rules as well.

## Security

* Follow the client app security rule (`rules-security-clients`): no service secrets in the app, server-side authorization, and per-user secrets only in DPAPI (`ProtectedData` with `DataProtectionScope.CurrentUser`) or Windows Credential Manager, never in settings, `app.config`, or files. Use per-user authentication such as MSAL with the Windows broker.
* Follow the C# deserialization rule. Never pass untrusted XAML to `XamlReader.Load` or `XamlReader.Parse`, which can instantiate arbitrary types, and treat clipboard and drag-and-drop payloads from other processes as untrusted input.
* Run with standard user rights; request elevation only for the specific operation that needs it, never for the whole application.

## File and Process Access

* Resolve and validate file paths as the C# security rule defines before use.
* Do not assume files or directories exist; handle missing files, permissions, and locked files with clear user feedback.
* Start processes as the C# security rule defines: `UseShellExecute = false` set explicitly (it defaults to `true` on .NET Framework), an absolute executable path, `ArgumentList` on .NET Core 2.1+, and no untrusted arguments to `.bat` or `.cmd` targets.
* Create temporary files with `Path.GetTempFileName` or a private directory and delete them when done.

## Error Handling

Follow the C# safety and error-handling rule, plus:

* Show users clear, actionable messages instead of raw exception text.
* Wire `Application.DispatcherUnhandledException`, `TaskScheduler.UnobservedTaskException`, and `AppDomain.CurrentDomain.UnhandledException` once at startup to log the failure and decide whether the app can continue.
* Do not start fire-and-forget tasks whose exceptions nobody observes.

## Logging

Follow the C# logging rule (message templates, no secrets), plus:

* Do not log every property change or binding update, and keep logging off the UI thread's hot paths.

## Validation

* Implement input validation in view models with `INotifyDataErrorInfo` (or the project's MVVM library, such as CommunityToolkit.Mvvm `ObservableValidator`); keep complex validation out of XAML `ValidationRule`s.
* UI validation is not a security boundary; validate again in the domain or backend.
