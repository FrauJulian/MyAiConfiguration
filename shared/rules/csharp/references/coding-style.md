# C# Coding Style

Apply these rules when editing C# syntax, class structure, and everyday code organization.

* Follow the style already used in the project. Before using newer syntax, check `TargetFramework` and `LangVersion`, including `Directory.Build.props`: `net11.0` defaults to C# 15 and `net10.0` to C# 14, while .NET Framework 4.x defaults to C# 7.3, where records, file-scoped namespaces, collection expressions, primary constructors, and the `field` keyword are unavailable. Do not raise `LangVersion` without approval.
* Declare locals with `var` wherever the compiler can infer the type (IDE0007). Write the type only where `var` cannot express it or would change it: target-typed `new()` and collection expressions (`[]`), a literal that must have a different numeric type, or a variable deliberately declared as a narrower interface.
* Within the available language version, prefer direct, readable code over clever control flow, hidden magic, or outdated verbosity.
* Keep classes, methods, and responsibilities focused. Use descriptive names and established domain terms; avoid unexplained abbreviations.
* Prefer composition over inheritance. Use inheritance only for a real substitutable contract, and seal types when extension is not intended.
* Avoid unnecessary wrappers, abstractions, reflection, runtime type checks, and global mutable state.
* Keep side effects visible. Make behavior deterministic and easy to test where practical.
