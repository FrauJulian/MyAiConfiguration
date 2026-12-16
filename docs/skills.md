# Skills

Skills are reusable workflows. Rules are persistent constraints and agents are specialized roles. Each skill has a readable `SKILL.md` with YAML frontmatter; detailed guidance may live in that file or its `references/` directory.

The current structure is organized by purpose:

- `planning/`: change impact analysis
- `research/`: `research` gate for open searches, with its repository route and the `technical-research` specialist, plus `semantic-search`, which is installed only while local QMD search is enabled
- `reviews/`: `code-ui-review` as the single code and UI/UX review entry point, with API, EF Core, performance, and WPF checks in its `references/`, plus `business-review`
- `implementation/`: SQL, unit-test, integration-test, and end-to-end or UI test writing
- `diagnostics/`: read-only incident investigation from Grafana, Azure DevOps, and SQL Server evidence, and before/after performance measurement
- `work-items/`: work-item definition and verification, including Azure DevOps items (fact checking lives in `research`)
- `extensions/`: launchers for managed extensions (currently `roast-room`, run by name with `/roast-room` in Claude Code or `$roast-room` in Codex, or rarely by `business-review`)
- `media/`: images, screenshots, video, and audio: formats, delivery and performance, captions and transcripts, playback, social-preview metadata, practical marketing workflows, design tools, and common mistakes

General planning, debugging, code review, and completion verification workflows come from Superpowers, so the catalog does not duplicate their triggers. The remaining skills cover focused domains Superpowers does not.

The shared `plugin-workflow` skill coordinates automatic plugin use: Superpowers for process, Ponytail for implementation and review, the shared `ui-ux-workflow` skill for UI and UX (the user's `rules-ui-ux` rules rank above both plugins, Impeccable leads execution, and Apple Design co-designs and reviews with cited guidelines), REA for reverse engineering, and i-have-adhd with Caveman for responses. Global instructions require loading it at the start of every session, including questions and prose, and again after resume and compaction; each plugin layer inside it applies only at its own triggers. It routes to installed skills, preserves explicit opt-outs, and handles missing or manual-only plugins without replacing upstream workflows.

Each skill defines a focused workflow with the investigation, decision points, and output expected for that task. Each skill also has an `evals/evals.json` with test prompts and checkable assertions derived from its instructions, including negative and near-miss cases; some assertions about tool use or skill loading can only be graded from a session transcript. Keep guidance specific to the skill; shared repository constraints belong in the rules.

The single catalog in `shared/skills/` holds development skills, the `media` skill, the `plugin-workflow` and `ui-ux-workflow` coordinators, and the Roast Room launcher. The `media` skill has a short core and seven focused references loaded only when relevant: image optimization, OG and social-preview images, video, audio, marketing workflows, design tools, and common mistakes. Builds include every retained skill for both clients. Updating a managed installation backs up and removes unchanged setup-owned skills deleted from the catalog; local changes are backed up and retained.

Claude discovers only `skills/<name>/SKILL.md`, so its generated package flattens the categorized catalog to one directory per skill name, together with the skill's `references/`; the build fails on duplicate names or a `name` that differs from its directory. Claude's package additionally has a `rules-*` skill for each top-level rule file and each rule directory in
`shared/rules/`. The rule-to-skill loading conditions live in `shared/global-instructions.md`, so full rule text loads
only when Claude invokes a matching skill instead of sitting permanently in context. Codex reads the matching rule
files directly. Both clients embed the general rules in their global instructions.
Language, framework, library, and security rules use directory indexes plus focused topic files. Each directory becomes one Claude skill: the index is its body, and the topic files ship in its `references/`, which Claude reads only when the index points there. See [Configuration](configuration.md).

Open searches (unknown locations or identifiers, behavior questions, discovery) must use `research` and the applicable specialist, including familiar areas and follow-up queries during implementation or verification. Direct reads of known paths and exact matches of known identifiers need no skill load. Loaded instructions can be reused; their checks apply to each search. Semantic retrieval runs first for unknown repository identifiers; known identifiers still use direct reads or `rg` within the research workflow. Disabling QMD does not disable the research requirement. These are agent instructions, not a runtime tool interceptor.

Context7 phase checkpoints are defined once in `research/technical-research/SKILL.md`. Focused planning, SQL and test-writing, and verification skills call them explicitly, as do the architect, implementer, and verifier roles. The global rule applies the same checkpoints inside Superpowers and other plugin workflows without modifying upstream plugin caches or duplicating general workflow skills. Planning verifies external assumptions before accepting a design; implementation checks them against actual versions before coding; verification requires both applicable source evidence and proportionate execution results. Evidence travels in the existing plan or handoff and is reused across phases when the behavior, version, and environment match. Queries contain only public, sanitized concepts, use bounded timeouts and refinement, and report source fallback or unresolved gaps explicitly. This enforces an instruction contract; it does not guarantee model compliance or add network calls to builds and tests.

Other skills guide a task when needed; their availability does not require a full review, build, or test suite after every
change. The shared Verification rules govern proportional checking, including when generic skill workflows call
for more work than the change needs.
