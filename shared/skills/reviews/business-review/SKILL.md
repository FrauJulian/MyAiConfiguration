---
name: business-review
description: Use when requirements, acceptance criteria, or user workflows are stated and a change must be checked against them, including actors, domain rules, and unmet cases.
---

# Business Review

Use only when requirements, acceptance criteria, or user workflows are stated.

## Review

1. Identify the intended actors, goals, and acceptance criteria from the request or product evidence.
2. Trace the affected workflow across its relevant states, permissions, handoffs, and failure paths.
3. Check domain terms, invariants, eligibility rules, and calculations against existing behavior and authoritative product definitions.
4. Look for unmet acceptance criteria, inconsistent outcomes between related workflows, and impacts on existing users or data.
5. Separate stated requirements, observed behavior, assumptions, and recommendations. Ask about material ambiguity rather than inventing business policy.

Report findings in the `review-pull-request` finding schema and severity scale. Use `file:line` or the affected workflow step as the location, and name the requirement or decision needed in the fix field. Do not substitute implementation preference for business intent.
