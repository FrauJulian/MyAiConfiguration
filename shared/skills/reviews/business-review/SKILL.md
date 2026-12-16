---
name: business-review
description: Use when requirements, acceptance criteria, or user workflows are stated and a change must be checked against them, or when a change contains product decisions nobody specified, such as design, navigation, user-workflow, or feature choices the agent made on its own. Covers actors, domain rules, unmet cases, and the business fit of those decisions.
---

# Business Review

Use when requirements, acceptance criteria, or user workflows are stated, or when the change contains product decisions that no requirement or user instruction dictated. A behavior-neutral refactor with neither gets no business review.

## Requirements

1. Identify the intended actors, goals, and acceptance criteria from the request or product evidence.
2. Trace the affected workflow across its relevant states, permissions, handoffs, and failure paths.
3. Check domain terms, invariants, eligibility rules, and calculations against existing behavior and authoritative product definitions.
4. Look for unmet acceptance criteria, inconsistent outcomes between related workflows, and impacts on existing users or data.
5. Separate stated requirements, observed behavior, assumptions, and recommendations. Ask about material ambiguity rather than inventing business policy.

## Decisions made without a requirement

List every product decision in the change that no requirement, project rule, or user instruction dictated: features added, cut, or reshaped; navigation structure and entry points; workflow steps, their order, and defaults; and design choices that change what users can do or understand. Skip decisions the user made, and leave visual craft to `ui-ux-workflow`.

For each decision:

1. Name the decision, the options that were open, and who it affects.
2. Check it against the product's goals and users as the request, ticket, README, docs, and existing workflows describe them. Where the project keeps Impeccable's PRODUCT.md or DESIGN.md, read those too; when no source states a goal, say so instead of assuming one.
3. Judge how hard it is to reverse once users depend on it.
4. Report it as a finding when it contradicts the stated goal, an existing workflow, or product evidence. When the evidence supports it, keep it and say why in one line. When the evidence is silent and the decision matters to users, list it as a decision for the user to confirm, with a recommendation.

## Roast Room

Roast Room is the user's advisory board for business decisions. Use it rarely: only when all of these hold for one decision.

- It is a business or product bet, such as which feature to build or cut, pricing, positioning, target users, or a workflow change most users will feel.
- It is costly to reverse after release.
- The evidence leaves at least two defensible options, and no requirement, project rule, or user decision settles it.
- The user has not declined Roast Room for this decision and has not already run it.

Design, navigation, and technical choices stay with `ui-ux-workflow` and the code review. Run it at most once per task. Tell the user in one line which decision goes to the board and why, then invoke the `roast-room` skill with the decision, the options, and the evidence. It picks the board and asks the user to confirm it. Treat its verdict as one input to the recommendation; the user still decides. A subagent never starts Roast Room: it reports the decision as a Roast Room candidate, and the main agent runs it.

## Report

Report findings in the `code-ui-review` finding schema and severity scale. Use `file:line` or the affected workflow step as the location, and name the requirement or decision needed in the fix field. List decisions for the user to confirm after the findings. Do not substitute implementation preference for business intent.
