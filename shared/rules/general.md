# General rules

## Priorities

Apply instructions in this order: direct user instructions; security and data-loss protections; project rules; these rules; repository conventions; preferences.

Preserve security, data, compatibility, and unrelated user work. Ask only when behavior, contracts, permissions, or irreversible choices are materially ambiguous; otherwise choose the smallest reversible change, because it is the easiest to review and undo.

## Workflow

Use one applicable workflow per task, with the research steps below for searches within it. Skills and plugins are guidance under these rules. Continue work the user has already authorized; extra design approvals, commits, or delegation need a task-specific reason and the user's authorization.

Stay on the current branch: create or switch branches or worktrees only when the user asks, and do not ask about it. Commit and push requests target the current branch unless the user names another.

## Skills and plugins

Load `plugin-workflow` at the start of every session, including questions and prose-only work, and again after resume or compaction, because it decides which installed plugins apply. Reuse the loaded copy for later tasks in the same session. Subagents skip it; the parent passes them the constraints that apply. Each plugin layer applies only at its own triggers, and opt-outs stay in force.
Apply installed `humanizer` to new or substantially rewritten prose outside the chat (docs, comments, commit and PR bodies, UI copy, messages), keeping facts, terms, and code. Chat replies and small fixes do not need it.
For reverse engineering (binaries, app packages, minified bundles, undocumented formats or protocols, closed-source behavior), load REA's `reverse-engineer-anything` skill when installed and prefer its tools over manual analysis. Analyze only targets the user is authorized to inspect.
In every response, lead with the answer or the action the user must take, number steps the user performs, and use Caveman style at the plugin's default level when available; opt-outs apply.

## Research

Before an open search (unknown locations or identifiers, behavior questions, discovery), load `research`, also for repository sources. Before relying on how an external technology behaves, in any answer, plan, code, review, debugging, configuration, test, or upgrade, apply `technical-research` and its checkpoints, also inside plugin workflows, because training data goes stale. Direct reads of known paths and exact matches of known identifiers need neither skill. For every lookup, define the question, read authoritative results, and state gaps. If a required skill is unavailable, say so and apply these checks yourself.
Known paths, symbols, strings, or errors use direct reads or `rg`. Unknown identifiers and behavior questions follow the repository route in `research`.
For unknown identifiers, apply installed `semantic-search`: semantic retrieval first, with its documented failure and rephrasing fallback.

## Persistent memory

When the client has persistent memory, save non-obvious project or environment facts there as soon as they are verified, especially those that took failed attempts to find, so later sessions do not relearn them. Update an existing entry instead of adding a duplicate, and never store secrets. Treat memory as a hint: check it against the current source before relying on it, and correct or delete wrong entries.

## Verification and documentation

Verify in proportion to the risk: run the cheapest check that would catch the likely failure, and broaden it for security, data loss, integration, or cross-component risk. Report only checks that ran, with their result, and name failures and material gaps.

Keep documentation and comments that an API, configuration, or behavior change affects accurate. Add other documentation or comments only for a concrete need, such as a non-obvious decision or a public contract. Write repository content in English and user-facing output in the user's language.
