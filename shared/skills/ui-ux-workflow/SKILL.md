---
name: ui-ux-workflow
description: MUST load before UI or UX planning, edits, debugging, or review, including screens, user flows, interaction, accessibility, responsive behavior, UI copy, and frontend performance. Runs the user's UI/UX rules, Impeccable, and Apple Design as one design loop. Backend-only tasks skip it.
---

# UI/UX Workflow

MUST load the user's UI/UX rules (`rules/ui-ux/index.md` / `rules-ui-ux`), `impeccable`, and `apple-design` before UI or UX planning, edits, debugging, or review. Backend-only tasks skip this layer. If a plugin is missing, report it once and run the rest. Follow installed context setup, relevant references, and launcher fallback within permissions. Preserve the brief and existing design system. Report unavailable previews honestly. Superpowers owns process.

## Roles

- The UI/UX rules are the user's own requirements. They cover points the plugins leave open and settle the ones where the user wants specific behavior. Read `rules/ui-ux/references/principles-and-priorities.md` for every UI task, plus each topic reference the flow touches. Each loaded rule is a requirement while planning, a constraint while building, and a checklist item in review.
- Impeccable leads execution: project context (PRODUCT.md, DESIGN.md), surface mode, visual world, commands, craft floor, edits, rendered verification, and its detector.
- Apple Design is a co-designer as well as a reviewer. It takes part in every design decision: structure, hierarchy, navigation, components, layout, type, color, motion, and copy. It brings its design principles, five lenses, and design improvement mode. Its always-load set is where it starts. Whenever a decision or finding touches a topic, at any step, it opens that page from its `references/`; its per-review file budget does not limit reading during direction and build. It cites a guideline as `file.md › Heading` once it has opened that page, and labels anything else as its judgment, which still counts in the decision.

## Loop

1. Context: Impeccable runs its context setup. Load the matching UI/UX rule references. Apple Design pins platform, framework, and the screen's single job, reads its always-load set and the pages for the components and patterns in scope, and hands over constraints: target sizes, type minimums, contrast, navigation pattern, and modality rules.
2. Direction: Impeccable and Apple Design set the direction together, inside the UI/UX rules. Impeccable proposes the visual world and mode. Apple Design proposes structure, system components, and a token plan from its design improvement mode, then critiques the joint plan: would the same plan fit another product? Record both positions on each material decision and settle differences under [Decisions](#decisions).
3. Build: Impeccable reads its craft floor and edits. Apple Design checks each decision as it is made and reads further pages when a new component or pattern appears. Navigation and controls use the components agreed in step 2; identity lives in color, type, imagery, voice, and a few defining moments.
4. Review: on the same rendered result, run Impeccable `critique` or `audit` and Apple Design's lens review, and walk the user's task through the flow, including the loading, empty, success, error, and recovery states that apply. Compare navigation and interaction with nearby screens, then check the result rule by rule against every loaded UI/UX rule. Tie each finding to a user task, and keep stylistic preferences out of the defects. Merge everything into one report in the `code-ui-review` finding schema. Map Apple Design's severity onto its scale (Critical to blocking, High to important, Medium and Low to minor). Keep Apple Design's citations, Impeccable's evidence and detector output, and the task impact, and name `rules-ui-ux` as the source review for rule violations. Use screen and flow as the location when no file line applies. Never deliver separate reports. When the change is a finished build, include `impeccable-finish-reviewer`. When it adds or changes motion, include `impeccable-motion-reviewer`. Both are read-only, and an authorized UI task covers them. Codex registers the Impeccable agents with underscores (`impeccable_finish_reviewer`, and likewise for the others); without them Impeccable runs its degraded in-context review.
5. Fix: resolve Critical and High findings and UI/UX rule violations through the matching Impeccable command (`harden`, `adapt`, `clarify`, `layout`, `typeset`, `polish`), then run one bounded confirmation pass with both plugins. Do not loop again without new evidence.

## Decisions

When Impeccable and Apple Design disagree on a design decision:

1. Take an option that satisfies both when one exists.
2. On usability, clarity, accessibility, or platform fit, Apple Design's position wins.
3. On brand, personality, mood, or ambition, Impeccable's position wins as long as usability holds.
4. If both positions stay defensible and the choice changes the user flow or is costly to reverse, such as the navigation model or the page structure, show the user both options with their reasons and a recommendation. Otherwise take the recommendation and name the alternative in the report.

## Precedence

Highest first; a higher source wins every conflict with a lower one:

1. The user's direct and personal instructions.
2. Project rules: the project's AGENTS.md or CLAUDE.md, PRODUCT.md, DESIGN.md, a pinned brief, and the existing design system and components.
3. The user's UI/UX rules (`rules-ui-ux`). They override both plugins.
4. Apple Design for accessibility, usability, and platform conventions, and as co-designer under [Decisions](#decisions).
5. Impeccable for visual direction, brand, mode, and ambition, under [Decisions](#decisions). Apple Design's craft lens advises it and never flattens personality.

Accessibility failures are always reported, even when a higher source causes them; name the trade-off and let the user decide. Never silently override a higher source to satisfy a lower one.

Platform scope: Apple platform conventions apply only where the product targets iOS, iPadOS, or macOS. For web, Android, Windows (WPF, WinUI), and Linux, Apple Design still co-designs with its principles and foundations (accessibility, color, typography, layout, writing), but that platform's own conventions decide navigation, menus, settings, and window behavior (Material on Android, Fluent and Windows conventions on Windows, browser conventions on the web), together with the matching technology rules such as `rules-wpf` or `rules-angular`.

## Supporting skills

Supporting skills join the same loop instead of running beside it. Each keeps its specialty, and the precedence above decides conflicts:

- Copy has one writer. Impeccable writes interface and marketing copy (`clarify` for fixes). Apple Design's writing lens and the UI/UX content rules check the result in the review step. `humanizer` runs last on new or rewritten copy and keeps labels, terms, length, and platform capitalization. Persuasion stays honest: no fake scarcity, dark patterns, or manipulation.
- `media` prepares and optimizes images, video, and audio inside Impeccable's visual world. `impeccable-asset-producer` may produce raster assets from an approved mock.
- `impeccable-documenter` writes DESIGN.md after a finished build, but only when the project keeps one or the user asks. `impeccable-manual-edit-applier` runs only for Impeccable's live edit batches. Both write files, so they stay within the task's scope.
- Technical reviews such as the WPF review in `code-ui-review` and the Angular or WPF rules add their findings to the same merged report.

Visual restraint from the UI/UX rules is the default for Impeccable's Operate and Read modes. In Persuade and Experience modes, Impeccable's mode sets the ambition unless a higher source pins it.
