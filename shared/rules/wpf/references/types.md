# WPF Types

Apply these rules when choosing a WPF, XAML, or MVVM type for a view, view model, control, or resource. C# language and BCL types follow `rules/csharp/references/types.md`. Check `TargetFramework` and the CommunityToolkit.Mvvm package version against the "Since" column.

* Pick the first row whose "Use when" matches the requirement. Where a row says "avoid", use the named replacement.
* "Since" names the first .NET Framework or .NET release for WPF types and the first CommunityToolkit.Mvvm version for toolkit types; "NuGet" means a separate package.

## Property system

| Type | Since | Use when |
| --- | --- | --- |
| `DependencyProperty` | .NET Framework 3.0 | Control properties that must accept bindings, styles, animation, or inherited values; register as `static readonly` and never use a mutable reference type as the metadata default. |
| `DependencyPropertyKey` | .NET Framework 3.0 | Read-only control state (like `IsPressed`) set only by the owner through `RegisterReadOnly`; expose `Key.DependencyProperty` publicly. |
| Attached property (`RegisterAttached`) | .NET Framework 3.0 | A value one element sets on another (`Grid.Row`), or reusable view behavior without subclassing; remove event handlers when the value is cleared. |
| `FrameworkPropertyMetadata` | .NET Framework 3.0 | Declaring `AffectsMeasure`, `AffectsRender`, or `BindsTwoWayByDefault`; set only the flags that apply, because each triggers extra layout or render passes. |
| `DependencyObject` | .NET Framework 3.0 | The base of types that own dependency properties; it is bound to its creating thread, so never a view-model base. |

## Notification and validation

| Type | Since | Use when |
| --- | --- | --- |
| `INotifyPropertyChanged` | .NET Framework 2.0 | Every binding source; sources without it are tracked through `PropertyDescriptor` and kept alive (leak). |
| `INotifyDataErrorInfo` | .NET Framework 4.5 | View-model validation with several errors per property, cross-property rules, or async checks; raise `ErrorsChanged` for each affected property. |
| `ObservableCollection<T>` | .NET Framework 3.0 | An `ItemsSource` that changes item by item; for bulk loads replace the instance, because `CollectionView` rejects range notifications. |

## Collection views

| Type | Since | Use when |
| --- | --- | --- |
| `ICollectionView` | .NET Framework 3.0 | Sorting, filtering, grouping, and the current item from the view model without copying the source; batch changes inside `DeferRefresh()`. |
| `CollectionViewSource` | .NET Framework 3.0 | Declaring a view in XAML; each instance creates a separate view, so share one when controls must stay in sync. |
| `ListCollectionView` | .NET Framework 3.0 | The view over an `IList`; sort large lists with `CustomSort` and an `IComparer` instead of reflection-based `SortDescriptions`. |
| `ICollectionViewLiveShaping` | .NET Framework 4.5 | Re-sorting or re-filtering when item properties change; every live property is watched on every item, so list as few as possible. |

## Commands

| Type | Since | Use when |
| --- | --- | --- |
| `RelayCommand` / `RelayCommand<T>` | CommunityToolkit.Mvvm 8.0 | Synchronous view-model commands; call `NotifyCanExecuteChanged()` yourself, because they ignore `CommandManager`. |
| `AsyncRelayCommand` / `AsyncRelayCommand<T>` | CommunityToolkit.Mvvm 8.0 | Async view-model commands: re-entry is blocked by default, and `IsRunning` and `ExecutionTask` drive busy UI. |
| `[RelayCommand]` | CommunityToolkit.Mvvm 8.0 | Generating the command property from a method: a `Task` method yields an async command, `IncludeCancelCommand = true` with a `CancellationToken` parameter adds a cancel command, and `CanExecute = nameof(...)` wires the predicate. |
| `ICommand` | .NET Framework 3.0 | Custom command implementations behind `Command` bindings; raise `CanExecuteChanged` only when the answer changes. |
| `RoutedCommand` | .NET Framework 3.0 | View-level commands that bubble to a `CommandBinding` (editing, navigation); `CanExecute` re-runs on every input event, so keep it trivial. |
| `RoutedUICommand` | .NET Framework 3.0 | Routed commands with localized `Text` for menus and toolbars; reuse `ApplicationCommands` and `EditingCommands` before defining new ones. |

## MVVM Toolkit

| Type | Since | Use when |
| --- | --- | --- |
| `ObservableObject` | CommunityToolkit.Mvvm 8.0 | The default view-model base; `SetProperty` compares and notifies in one call. |
| `[ObservableProperty]` | CommunityToolkit.Mvvm 8.0 (partial properties 8.4.0, without preview from 8.4.1 with C# 14) | Generating notifying properties; add `[NotifyPropertyChangedFor]` and `[NotifyCanExecuteChangedFor]` for dependents instead of manual `OnPropertyChanged` calls. |
| `ObservableValidator` | CommunityToolkit.Mvvm 8.0 | DataAnnotations validation through `INotifyDataErrorInfo`; add `[NotifyDataErrorInfo]` per property and call `ValidateAllProperties()` before submit. |
| `ObservableRecipient` | CommunityToolkit.Mvvm 8.0 | View models that receive messages; set `IsActive` to `true` when shown and `false` when unloaded so handlers stop. |
| `WeakReferenceMessenger` | CommunityToolkit.Mvvm 8.0 | The default messenger; recipients that forget to unregister are still collected, at the cost of slower dispatch. |
| `StrongReferenceMessenger` | CommunityToolkit.Mvvm 8.0 | Measured hot message paths only; every recipient must call `UnregisterAll`, or it leaks. |

## Threading

| Type | Since | Use when |
| --- | --- | --- |
| `Dispatcher` | .NET Framework 3.0 | Marshaling to the UI thread from view-layer code with `InvokeAsync` (.NET Framework 4.5); avoid `Invoke`, which blocks the caller and can deadlock. |
| `DispatcherPriority` | .NET Framework 3.0 | Deferring non-urgent UI work behind input and rendering with `Background` or `ContextIdle`; avoid `Send`, which starves input. |
| `DispatcherTimer` | .NET Framework 3.0 | Periodic UI-thread work such as clocks; keep `Tick` short and call `Stop()` on unload, because the dispatcher keeps a running timer alive. |
| `DispatcherObject` | .NET Framework 3.0 | The base of every thread-affine UI type; call `CheckAccess()` before touching one from shared code. |

## Rendering and graphics

| Type | Since | Use when |
| --- | --- | --- |
| `Freezable` | .NET Framework 3.0 | Brushes, pens, geometries, transforms, and bitmaps that never change after creation: `Freeze()` removes change tracking and allows cross-thread use. |
| `SolidColorBrush` | .NET Framework 3.0 | Solid fills defined once as a frozen resource (`PresentationOptions:Freeze="True"`), never created per element. |
| `DrawingBrush` / gradient brushes | .NET Framework 3.0 | Non-solid fills for static content. |
| `VisualBrush` | .NET Framework 3.0 | Fills that must mirror a live visual; it re-renders that visual, so static content uses `DrawingBrush` or a cached bitmap. |
| `BitmapCache` | .NET Framework 4.0 | `CacheMode` for complex static content that moves or animates; it rasterizes again when content or scale changes. |
| `DrawingVisual` | .NET Framework 3.0 | Thousands of static shapes (charts, diagrams) without the layout, input, and binding cost of `Shape` elements. |
| `StreamGeometry` | .NET Framework 3.0 | Static geometry such as icons and chart lines: the lightest geometry, without binding or per-segment animation. |
| `PathGeometry` | .NET Framework 3.0 | Geometry whose figures or segments change or animate after creation. |
| `BitmapSource` | .NET Framework 3.0 | The parameter and property type for bitmaps, and `BitmapSource.Create` from a pixel buffer; freeze it before passing it across threads. |
| `BitmapImage` | .NET Framework 3.0 | Loading an image from a URI or stream: set `DecodePixelWidth` or `DecodePixelHeight` and `CacheOption = OnLoad` between `BeginInit` and `EndInit`, then `Freeze()`. |
| `WriteableBitmap` | .NET Framework 3.0 | Pixels updated every frame (video, heat maps): `Lock`, write, `AddDirtyRect` for the changed region only, then `Unlock`. |
| `RenderTargetBitmap` | .NET Framework 3.0 | One-off snapshots of a visual for export or printing; rendered in software on the UI thread, so never per frame. |

## Items controls and panels

| Type | Since | Use when |
| --- | --- | --- |
| `ListBox` | .NET Framework 3.0 | Lists with single or multiple selection; virtualizes by default. |
| `ListView` with `GridView` | .NET Framework 3.0 | Read-only multi-column lists; lighter than `DataGrid`. |
| `DataGrid` | .NET Framework 4.0 | Editable tabular data; set `EnableColumnVirtualization="True"` for wide grids, because only rows virtualize by default. |
| `ItemsControl` | .NET Framework 3.0 | Repeating templated items without selection; its default `StackPanel` does not virtualize, so long lists need a `VirtualizingStackPanel` and a `ScrollViewer` in the template. |
| `VirtualizingStackPanel` | .NET Framework 3.0 | The items panel for long lists, with `VirtualizationMode="Recycling"`; `TreeView` needs `VirtualizingPanel.IsVirtualizing="True"` explicitly. |

## Resources and binding

| Type | Since | Use when |
| --- | --- | --- |
| `ResourceDictionary` | .NET Framework 3.0 | Sharing styles, brushes, and templates, merged once at application or feature level, because every `Source=` reference parses a new instance. |
| `StaticResource` | .NET Framework 3.0 | The default resource reference, resolved once at load; it fails for keys defined later in the markup. |
| `DynamicResource` | .NET Framework 3.0 | Values replaced at run time, such as theme brushes and `SystemColors.AccentColorBrushKey` (.NET 9); each use keeps a lookup alive. |
| `Binding` with `Mode=OneTime` | .NET Framework 3.0 | Values fixed after load, without change tracking. |
| `Binding` with `Mode=OneWay` | .NET Framework 3.0 | Displaying view-model state that changes. |
| `Binding` with `Mode=TwoWay` | .NET Framework 3.0 | Editable input; `TextBox.Text` updates on `LostFocus` by default, so set `UpdateSourceTrigger=PropertyChanged` only for cheap setters. |
| `IValueConverter` | .NET Framework 3.0 | Stateless view-only formatting (`bool` to `Visibility`), shared as one resource instance; never business logic. |
| `IMultiValueConverter` | .NET Framework 3.0 | Combining several sources when the view model cannot expose the combined property; it runs on every source change. |
| `WeakEventManager<TSource, TEventArgs>` | .NET Framework 4.5 | Subscribing to a much longer-lived publisher without an explicit unsubscribe; slower than a direct handler. |
| `Behavior<T>` | NuGet (Microsoft.Xaml.Behaviors.Wpf) | Reusable view interaction attached in XAML; release handlers in `OnDetaching`. |
| `x:Bind` | Not in WPF (UWP and WinUI only) | Never: WPF has no compiled bindings; use `{Binding}` with `d:DataContext="{d:DesignInstance ...}"` for design-time type checks. |

## Views and controls

| Type | Since | Use when |
| --- | --- | --- |
| `Window` | .NET Framework 3.0 | Top-level windows; set `Owner` for dialogs, and use `WindowChrome` (.NET Framework 4.5) instead of `AllowsTransparency="True"` for custom chrome. |
| `UserControl` | .NET Framework 3.0 | Composing an app-specific view from existing controls; consumers cannot re-template it. |
| Custom control (`Control` with `Themes/Generic.xaml`) | .NET Framework 3.0 | Reusable controls that consumers restyle; set `DefaultStyleKey` in the static constructor and expose state as dependency properties. |
| `AutomationPeer` | .NET Framework 3.0 | Custom controls that Narrator and UI Automation must understand: return a `FrameworkElementAutomationPeer` subclass from `OnCreateAutomationPeer` with the correct control type, name, and patterns. |

## Legacy to avoid

None of these may appear in new code.

| Type | Since | Use instead |
| --- | --- | --- |
| `BackgroundWorker` | .NET Framework 2.0 | `async` and `await`, with `Task.Run` for CPU work and `IProgress<T>` for progress. |
| `DispatcherFrame` / `PushFrame` loops ("DoEvents") | .NET Framework 3.0 | `async` and `await`; nested message loops cause re-entrancy bugs. |
| `Dispatcher.Invoke` from background threads | .NET Framework 3.0 | `await` back to the UI context, or `Dispatcher.InvokeAsync`. |
| `IDataErrorInfo` | .NET Framework 1.1 | `INotifyDataErrorInfo` or `ObservableValidator`: several errors per property and async validation. |
| `XamlReader.Load` / `XamlReader.Parse` on untrusted input | .NET Framework 3.0 | Data templates over typed data; XAML can instantiate arbitrary types. |
| `Clipboard.SetData` / `GetData` / `DataObject.GetData` with custom types | .NET Framework 3.0 | `SetDataAsJson<T>` and `TryGetData<T>` (.NET 10); custom types otherwise fall back to the removed `BinaryFormatter`. |
| `BitmapImage` without `DecodePixelWidth` and `CacheOption` | .NET Framework 3.0 | Decoding at display size with `CacheOption = OnLoad`, then `Freeze()`; full-size decoding wastes memory and the default locks the file. |
| `BitmapEffect` | .NET Framework 3.0 | `Effect` (`DropShadowEffect`, `BlurEffect`, `ShaderEffect`); `BitmapEffect` is obsolete since .NET Framework 4.0 and rendered in software. |
| `WebBrowser` control | .NET Framework 3.5 SP1 | WebView2 (`Microsoft.Web.WebView2`); the Internet Explorer engine is unsupported. |
| `DependencyPropertyDescriptor.AddValueChanged` | .NET Framework 3.0 | A property-changed callback or a binding; the descriptor holds the handler strongly and leaks. |
| `System.Windows.Interactivity` (Blend SDK) | .NET Framework 4.0 | `Microsoft.Xaml.Behaviors.Wpf`. |
| MvvmLight / `Microsoft.Toolkit.Mvvm` | NuGet | `CommunityToolkit.Mvvm`. |
