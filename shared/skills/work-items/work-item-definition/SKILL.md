---
name: work-item-definition
description: Use when a request is too vague to scope, estimate, or verify. Define the objective, scope, acceptance criteria, assumptions, dependencies, and only material open questions; do not implement it.
---

# Work Item Definition

Use when a request lacks enough detail to estimate or verify the intended outcome. When the work item lives in Azure DevOps or another tracker, read it first through the connected tools: description, acceptance criteria, comments, and linked items.

## Workflow

1. State the user or system outcome in concrete terms.
2. Inspect the current behavior the request touches through `research` before scoping. Cite what exists; mark what you could not inspect.
3. Define what is in scope and what is explicitly out of scope, based on the request and current behavior.
4. Write observable acceptance criteria as Given/When/Then, including the failure and edge cases that matter. Each criterion must be checkable by a test or a visible outcome, because `work-item-verification` maps evidence to exactly these lines.
5. Record constraints, dependencies, compatibility requirements, and assumptions separately. Apply the planning checkpoint in `technical-research` before accepting external technology constraints as established, and carry its evidence or gaps into the item.
6. Route open decisions instead of guessing: run `business-review` on product, design, navigation, or workflow choices (such as which export format customers need) before writing criteria that depend on them, and do not settle them with a default in the title or scope; uncertain callers, contracts, or blast radius go to `change-impact-analysis`.
7. Ask only questions whose answers would materially change behavior, contracts, permissions, or acceptance. Choose safe, reversible defaults for minor implementation details.
8. Give a rough size (small, medium, or large, with the main driver). Split a large item into vertical slices: each child delivers one user-visible outcome through every layer it needs and has its own acceptance criteria, never a split by layer such as "backend" and "UI".

If the request is already well defined, keep its scope and fill only real gaps. Do not invent business rules or start implementation unless asked.

## Output

```text
Title: <outcome in a few words>
Description: <who needs what and why; current behavior with references>
Acceptance criteria:
  1. Given <context>, when <action>, then <observable result>
Out of scope: <items>
Assumptions: <items>
Dependencies and constraints: <items, with technical-research evidence or gaps>
Open questions: <only material ones, each with the default used until answered>
Size: <small | medium | large> (<main driver>)
Children: <title and criteria per vertical slice, if split>
Risks and verification: <risk, how it will be verified>
Next step: implement; the acceptance criteria become the case list for `test-write`.
```

## Writing back

Offer the result as a ready draft for the tracker: the updated item, and one child per vertical slice when split. Create or update it only after the user confirms that specific write, following the remote-system rules (`rules-microsoft`); show the fields that will change before writing.
