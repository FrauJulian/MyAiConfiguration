---
name: test-write
description: Use when adding, changing, or fixing tests - unit tests for one isolated function, component, or decision; integration tests across a real boundary such as an API and database, a filesystem command, or cooperating services; or end-to-end and UI tests that drive a running app (Playwright, FlaUI, Appium), including flaky UI tests. Covers choosing edge cases, failure cases, and what real users actually do.
---

# Test Write

Pick the narrowest test that proves the behavior, then read only its reference:

| Test | Reference |
| --- | --- |
| One isolated function, component, or decision | `references/unit.md` |
| Behavior across a real application boundary, without driving the UI | `references/integration.md` |
| A user journey through the real interface of a running application | `references/e2e.md` |

When a change needs tests at several levels, read each matching reference.

## Choose the cases

Before writing a test, list candidate cases from the code's branches, the requirement, and any bug report. Keep the smallest set in which every case exercises a different behavior: one case per branch or class of input, not one per value. Look for:

- Boundaries: zero, one, and many; empty, null, or missing; the minimum and maximum and one past each; the exact threshold of every comparison (`>` against `>=`).
- Unusual input: wrong type or format, leading or trailing whitespace, mixed case, Unicode and emoji, very long values, duplicates, and text that looks like markup or SQL, used as plain data.
- Time and locale: time zones, daylight saving changes, month and year ends, leap days, other decimal and date formats, and culture-specific sorting.
- Sequence and state: the same call twice (idempotency), calls out of order, concurrent changes to the same record, cancellation, and a retry after a partial failure.
- Failing dependencies: a timeout, an error status, a malformed or empty response, and a dependency that is slow but succeeds.
- What users actually do: double-click a submit button, press Back or Refresh in the middle of a flow, open the same record in two tabs, paste instead of type, use only the keyboard, let the browser autofill, leave with unsaved changes, open a deep link into the middle of a flow, keep a form open until the session expires, lose the network, shrink the window, and enlarge the text.

Rank the list by risk and write the top cases first: branches the change touched, cases the requirement or bug report names, and cases that would lose, corrupt, or expose data. Put each case at the lowest level that can prove it. End-to-end tests keep only the cases that need the real interface, such as double submits, navigation, network loss, and session expiry; validation rules and calculations go to unit or component tests. Name each test after its case and expected outcome.

When a rule must hold for every input, such as a round trip, idempotence, ordering, or totals that must match, add a property-based test with the project's library (for example fast-check, FsCheck, or Hypothesis). Keep the smallest counterexample it reports as a regular regression test.

Confirm that each new test fails when the behavior it covers is broken, for example against the reverted code. When the project already runs mutation testing (Stryker), read the mutants that survive in the changed code; each one points to a missing case.
