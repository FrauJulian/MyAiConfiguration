# EF Core Review

Use when reviewing Entity Framework Core queries, model changes, migrations, or persistence behavior.

Load and follow `rules/csharp/references/security.md`, `rules/csharp/references/architecture-and-apis.md`, and `rules/security/references/data.md`. Check the EF Core version the project references first: several checks below depend on it.

## Review

- Check whether LINQ translates as intended for the configured provider and whether filters are applied before materialization.
- Look for N+1 access, unbounded result sets, unnecessary tracking, duplicate queries, and over-fetching. Flag cartesian explosion from multiple collection includes where `AsSplitQuery` fits.
- Flag the raw methods (`FromSqlRaw`, `SqlQueryRaw`, `ExecuteSqlRaw`) when any fragment comes from concatenation or interpolation of untrusted input. Values belong in the interpolating forms (`FromSql`, `SqlQuery`, `ExecuteSql` from EF Core 7; `FromSqlInterpolated` before that), which send each value as a parameter. Dynamic identifiers in a raw query must come from an allowlist. EF Core 10 adds an analyzer warning for concatenation inside raw SQL calls; do not suppress it without that justification.
- Flag `IgnoreQueryFilters` that bypasses tenant or soft-delete filters without an explicit, authorized reason. Called without arguments it disables every filter on the entity, including tenant isolation. On EF Core 10 or later, with named filters (`HasQueryFilter("SoftDelete", ...)`), require `IgnoreQueryFilters(["SoftDelete"])` so only the intended filter is lifted.
- Check `DbContext` lifetime: no singleton or static context, no sharing across threads or parallel tasks.
- Review relationship configuration, delete behavior, keys, nullability, indexes, and concurrency tokens against the domain invariants.
- Check migration ordering, generated SQL, data backfills, rollback limits, and compatibility while old and new application versions coexist.
- Inspect transaction scope, isolation, retry behavior, cancellation, and concurrency conflict handling where applicable.

Report findings in the `code-ui-review` finding schema and severity scale. Avoid recommending indexes or caching without evidence of a query need.
