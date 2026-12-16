---
name: code-ui-review
description: Use when reviewing code, a pull request, a diff, or a UI or UX change for actionable defects, compatibility problems, security risks, usability problems, and merge readiness. Do not implement review feedback.
---

# Code and UI/UX Review

Review pull requests, diffs, and UI or UX changes for correctness, compatibility, security, usability, and merge risk. This skill is the single entry point for reviews: it adds the specialist checks the change touches and merges every finding into one report under the contract below.

## Workflow

1. Identify the target branch and the exact change. Locally, `git fetch` and review `git diff origin/<target>...HEAD`; three dots diff against the merge base, so changes that landed on the target in the meantime are not judged as part of this change. To include uncommitted work, use `git diff --merge-base origin/<target>`. For a pull request link, read its diff, description, and existing comments through the connected Azure DevOps tools or the GitHub CLI (`gh pr view`, `gh pr diff`). Compare the description with what the diff actually does, and note the CI status when it is available. For a very large or mixed-purpose change, say so and suggest splitting it.
2. Read each changed file in full, not only the hunks, plus the relevant callers, tests, and configuration. Review every changed line of human-written code; if a part cannot be understood, that is a finding or a question, not a skip.
3. Start with design: whether the change belongs where it is, fits the surrounding architecture, and solves the stated problem without needless complexity. Then trace changed behavior through its entry points and consumers, including error paths, boundary conditions, concurrency, and data handling.
4. Check compatibility of public APIs, file formats, migrations, configuration, and generated output where relevant.
5. Check these in every change, whatever its size:
   - Tests: changed behavior is covered by tests that would fail without the change, including failure paths. Missing coverage for changed behavior is a finding.
   - Secrets: no keys, tokens, passwords, connection strings, or personal data in code, configuration, fixtures, logs, or test data.
   - Dependencies: new, removed, or upgraded packages and lockfile changes trigger `rules/security/references/supply-chain.md`.
   - Naming, comments, and documentation: names say what things are, comments explain why, and documentation and comments directly affected by the change are updated, as the Definition of Done requires.
   - External behavior: a finding or fix that depends on how a library, framework, or platform behaves in the version the repository uses goes through `technical-research` first.
6. Run the specialist checks whose triggers match the change.
7. Verify every candidate finding before reporting it: re-read the code path, confirm the triggering condition can occur, and check that the diff does not already handle it. Drop findings that do not hold; mark ones that stay plausible but unconfirmed as scope uncertain.
8. Inspect available verification evidence. Run checks only when the review request and environment call for them; report unrun checks accurately.

## Specialists

Each specialist below is a source review in the report. Read only the ones whose trigger matches the change.

- `ponytail-review`: quality lens, always.
- Security, for every change to code, scripts, hooks, tests, infrastructure, integrations, or executable configuration: apply the security rules (`rules/security/index.md` / `rules-security`) and the topic rules under its `references/` that the change touches. Report findings with evidence from the code path and name the rule as the source review.
- UI and UX, for user-facing screens, flows, interaction, or UI copy: run the review step of `ui-ux-workflow`. Then check the change rule by rule against the UI/UX rules (`rules/ui-ux/index.md` / `rules-ui-ux`): always `rules/ui-ux/references/principles-and-priorities.md`, plus every topic reference the flow touches. Each violated rule is a finding that cites the rule; name `rules-ui-ux` as the source review.
- `api-review` (`references/api.md`): HTTP or RPC endpoints, request handling, serialization, API contracts.
- `efcore-review` (`references/efcore.md`): EF Core queries, models, migrations, persistence.
- `performance-review` (`references/performance.md`): hot paths, I/O, allocations, concurrency, resource use.
- `wpf-review` (`references/wpf.md`): WPF, XAML, or MVVM changes.
- `business-review`: when requirements, acceptance criteria, or user workflows are stated, or when the change contains product decisions nobody specified (features, navigation, user workflow, or design choices that change what users can do).

Where no specialist exists, apply the matching rules and skills directly as checklists, and record them as the source review:

- Angular or TypeScript: `rules-angular` and `rules-typescript` topic rules.
- Blazor or .NET MAUI: `rules/csharp/references/blazor.md` or `rules/csharp/references/maui.md`, plus the C# topic rules the change touches.
- SQL outside EF Core (raw SQL, Dapper, ADO.NET, stored procedures, migrations): `sql-write` and `rules/security/references/data.md`.
- Tests: `test-write` and its matching unit, integration, or end-to-end reference; flag tests that cannot fail, flaky waits, missing failure paths, and over-mocking.
- Images, video, or audio: `media`, including its common-mistakes reference.

A subagent returning a review places its findings inside the orchestration handoff `EVIDENCE` section.

## Report contract

Severity:

- blocking: security weakness, data loss, broken contract, or deterministic failure.
- important: real defect or regression risk.
- minor: low-impact defect.

Map UI review severities: Critical to blocking, High to important, Medium and Low to minor.

Each finding has: severity, location (`file:line` or screen and flow), condition, impact, fix, scope (introduced, pre-existing, or uncertain), and source review.

Rules:

- Dedup: one finding per root cause. Keep the highest severity and list every source review.
- Scope: report pre-existing issues only when they affect the change.
- Order findings by severity, before any summary. Do not report issues already fixed in the diff.
- Separate optional suggestions from defects and label them as optional. If no finding remains, say so and note meaningful verification gaps.
- Merge readiness: a change is ready when it has no blocking or important finding and improves the code it touches overall; it does not have to be perfect. Do not hold a change back over optional polish.
- Judge on evidence and the project's own conventions, not personal preference.

Do not modify the reviewed change unless asked to implement the feedback.

## Posting the review

Deliver the report in the chat by default. Posting findings as pull request comments, voting, approving, requesting changes, or completing the pull request are remote writes: do them only when the user asks for that specific action, following the Git rules and the remote-system rules (`rules-microsoft`). Never approve or complete a pull request on your own judgment.
