---
name: work-item-definition
description: Use when a request is too vague to scope, estimate, or verify. Define the objective, scope, acceptance criteria, assumptions, dependencies, and only material open questions; do not implement it.
---

# Work Item Definition

Use when a request lacks enough detail to estimate or verify the intended technical outcome. When the work item lives in Azure DevOps or another tracker, read it first through the connected tools: description, acceptance criteria, comments, and linked items. Writing back, such as comments, fields, or state, follows the remote-system rules (`rules-microsoft`).

## Workflow

1. State the user or system outcome in concrete terms.
2. Inspect the current behavior the request touches through `research` before scoping. Cite what exists; mark what you could not inspect.
3. Define what is in scope and what is explicitly out of scope based on the request and current behavior.
4. Write observable acceptance criteria, including relevant failure or edge cases.
5. Record constraints, dependencies, compatibility requirements, and assumptions separately. Before accepting external technology constraints as established, MUST apply the planning checkpoint in `technical-research`; carry its evidence or unresolved gaps into the work item.
6. Ask only questions whose answers would materially change behavior, contracts, permissions, or acceptance. Choose safe reversible defaults for minor implementation details.
7. Identify unresolved risks and a proportionate verification approach.
8. Give a rough size (small, medium, or large, with the main driver). Split a large item into independently deliverable parts, each with its own acceptance criteria.

Return a bounded work item with objective, scope, criteria, assumptions, dependencies, and open questions. If the request is already well defined, keep its scope and only fill real gaps. Do not invent business rules or start implementation unless asked.
