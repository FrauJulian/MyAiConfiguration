---
name: ui-ux-review
description: Use when reviewing a user-facing screen or interaction for task clarity, accessibility, validation, error recovery, responsive behavior, and consistency.
---

# UI UX Review

Use when reviewing a user-facing screen or interaction for usability, clarity, accessibility, or consistency. When Impeccable or Apple Design is installed, run these checks inside their review step. Route all findings into the `review-pull-request` report, not a separate one.

Load `rules-ui-ux` and follow its index to the matching `rules-ui-ux-*` topic skills, such as forms, visual and accessibility, navigation and actions, or destructive and error prevention.

## Review

1. Identify the user's goal and walk through the normal flow, including loading, empty, success, error, and recovery states that apply.
2. Check the screen against the loaded rules: labels and feedback, keyboard and focus, contrast and accessible names, validation and data preservation, destructive actions, narrow layouts, and long or localized content.
3. Compare navigation and interaction patterns with nearby screens.
4. Distinguish a usability defect from a stylistic preference and tie each finding to a specific user task.

Report findings in the `review-pull-request` finding schema and severity scale, mapping Critical to blocking, High to important, and Medium or Low to minor. Use screen and flow as the location when no file line applies. Do not redesign unrelated parts of the interface.
