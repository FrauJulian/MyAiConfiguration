#!/usr/bin/env python3
"""Validate the generated configuration formats without third-party packages."""

from __future__ import annotations

import json
import re
import sys
import tomllib
from pathlib import Path


CLAUDE_TOP_LEVEL = {"permissions", "sandbox", "env", "statusLine", "hooks"}
CLAUDE_PERMISSION_KEYS = {"defaultMode", "allow", "deny"}
CLAUDE_SANDBOX_KEYS = {"enabled", "allowUnsandboxedCommands", "failIfUnavailable", "excludedCommands", "network"}
# The only command allowed outside the sandbox: QMD search needs its localhost daemon and home-directory index.
CLAUDE_SANDBOX_EXCLUDED = ['node "$HOME/.my-ai-configuration/qmd/qmd-search.mjs" *']
CLAUDE_STATUS_LINE_KEYS = {"type", "command"}
CLAUDE_HOOK_KEYS = {"type", "command", "timeout"}
CLAUDE_PERMISSION_MODES = {"acceptEdits", "auto", "bypassPermissions", "default", "dontAsk", "plan"}
CLAUDE_VALID_TOOLS = {"Read", "Grep", "Glob", "Edit", "Write", "Bash", "PowerShell", "WebFetch", "WebSearch", "Skill"}


def fail(message: str) -> None:
    raise ValueError(message)


def require_keys(value: object, allowed: set[str], label: str) -> dict[str, object]:
    if not isinstance(value, dict):
        fail(f"{label} must be an object")
    unknown = set(value) - allowed
    if unknown:
        fail(f"{label} has unknown keys: {', '.join(sorted(unknown))}")
    return value


def validate_claude(path: Path) -> None:
    settings = require_keys(json.loads(path.read_text(encoding="utf-8-sig")), CLAUDE_TOP_LEVEL, str(path))
    permissions = require_keys(settings.get("permissions"), CLAUDE_PERMISSION_KEYS, "permissions")
    if permissions.get("defaultMode") not in CLAUDE_PERMISSION_MODES:
        fail("permissions.defaultMode is unsupported")
    for key in ("allow", "deny"):
        if not isinstance(permissions.get(key), list) or not all(isinstance(item, str) for item in permissions[key]):
            fail(f"permissions.{key} must be an array of strings")
    sandbox = require_keys(settings.get("sandbox"), CLAUDE_SANDBOX_KEYS, "sandbox")
    if sandbox != {"enabled": False} and sandbox != {"enabled": True, "allowUnsandboxedCommands": False, "failIfUnavailable": True,
                                                   "excludedCommands": CLAUDE_SANDBOX_EXCLUDED,
                                                   "network": {"allowedDomains": ["mcp.context7.com"]}}:
        fail("sandbox must be disabled or enabled with fail-closed settings")
    env = settings.get("env")
    if not isinstance(env, dict) or not all(isinstance(key, str) and isinstance(value, str) for key, value in env.items()):
        fail("env must be an object of string values")
    status_line = require_keys(settings.get("statusLine"), CLAUDE_STATUS_LINE_KEYS, "statusLine")
    if status_line.get("type") != "command" or not isinstance(status_line.get("command"), str):
        fail("statusLine must be a command")
    hooks = settings.get("hooks")
    if not isinstance(hooks, dict):
        fail("hooks must be an object")
    for event, matchers in hooks.items():
        if not isinstance(event, str) or not isinstance(matchers, list):
            fail("hooks must map event names to arrays")
        for matcher in matchers:
            if not isinstance(matcher, dict) or not isinstance(matcher.get("hooks"), list):
                fail(f"hooks.{event} must contain hook arrays")
            for hook in matcher["hooks"]:
                hook = require_keys(hook, CLAUDE_HOOK_KEYS, f"hooks.{event}")
                if hook.get("type") != "command" or not isinstance(hook.get("command"), str) or not isinstance(hook.get("timeout"), int):
                    fail(f"hooks.{event} contains an unsupported command hook")


def validate_rule_skills(package: Path) -> None:
    paths = sorted((package / "skills").glob("rules-*/SKILL.md"))
    if not paths:
        fail(f"{package}: no generated rules-* skills found")
    for path in paths:
        lines = path.read_text(encoding="utf-8-sig").splitlines()
        if len(lines) < 4 or lines[0] != "---" or lines[3] != "---" or not lines[1].startswith("name: ") or not lines[2].startswith("description: "):
            fail(f"{path}: invalid generated skill frontmatter")
        description = json.loads(lines[2].removeprefix("description: "))
        if not isinstance(description, str) or not description.strip():
            fail(f"{path}: skill description must be a quoted, nonempty string")


def validate_agent_tools(package: Path) -> None:
    for path in (package / "agents").glob("*.md"):
        lines = path.read_text(encoding="utf-8-sig").splitlines()
        tools_line = next((line for line in lines if line.startswith("tools: ")), None)
        if tools_line is None:
            continue
        tools = [item.strip() for item in tools_line.removeprefix("tools: ").split(",")]
        unknown = [tool for tool in tools if tool not in CLAUDE_VALID_TOOLS]
        if unknown:
            fail(f"{path}: unknown Claude tool name(s): {', '.join(unknown)}")
        # Claude skips a missing preloaded skill silently, so check the names against the package.
        if "skills:" in lines:
            for line in lines[lines.index("skills:") + 1:]:
                if not line.startswith("  - "):
                    break
                skill = line.removeprefix("  - ").strip()
                if not (package / "skills" / skill / "SKILL.md").is_file():
                    fail(f"{path}: preloads missing skill {skill}")


RULE_PATH = re.compile(r"`(rules/[A-Za-z0-9_./-]+\.md)`")
RULE_SKILL = re.compile(r"`(rules-[a-z0-9-]+)`")
REFERENCE_LINK = re.compile(r"`(references/[A-Za-z0-9_./-]+\.md)`")


def validate_rule_tree(codex_package: Path) -> None:
    """Keep the rule catalog routable: unique H1 titles, complete indexes, and no dangling links."""
    rules = codex_package / "rules"
    titles: dict[str, Path] = {}
    for path in sorted(rules.rglob("*.md")):
        first = next((line for line in path.read_text(encoding="utf-8-sig").splitlines() if line.strip()), "")
        if not first.startswith("# "):
            fail(f"{path}: a rule must start with a level-1 heading; it becomes the Claude skill description")
        title = first[2:].strip().lower()
        if title in titles:
            fail(f"{path}: title duplicates {titles[title]}; rule titles must be unique")
        titles[title] = path
    for index in sorted(rules.rglob("index.md")):
        linked = set(REFERENCE_LINK.findall(index.read_text(encoding="utf-8-sig")))
        for link in linked:
            if not (index.parent / link).is_file():
                fail(f"{index}: links missing rule {link}")
        for reference in sorted((index.parent / "references").glob("*.md")):
            if f"references/{reference.name}" not in linked:
                fail(f"{reference}: not linked from {index}")
    # Skills and rules cite topic rules by their Codex path, so every cited path must exist.
    sources = [codex_package / "AGENTS.md", *sorted((codex_package / "skills").rglob("SKILL.md")), *sorted(rules.rglob("*.md"))]
    for source in sources:
        for link in set(RULE_PATH.findall(source.read_text(encoding="utf-8-sig"))):
            if not (codex_package / link).is_file():
                fail(f"{source}: routes to missing rule {link}")


def validate_rule_routing(claude_package: Path) -> None:
    # Catches leftover names of rule skills the build no longer generates, such as per-topic skills.
    for source in [claude_package / "CLAUDE.md", *sorted((claude_package / "skills").glob("*/SKILL.md"))]:
        for skill in set(RULE_SKILL.findall(source.read_text(encoding="utf-8-sig"))):
            if not (claude_package / "skills" / skill / "SKILL.md").is_file():
                fail(f"{source}: routes to missing skill {skill}")


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: validate-config.py <codex-toml> <claude-json>", file=sys.stderr)
        return 2
    tomllib.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
    validate_claude(Path(sys.argv[2]))
    validate_rule_skills(Path(sys.argv[2]).parent)
    validate_agent_tools(Path(sys.argv[2]).parent)
    validate_rule_tree(Path(sys.argv[1]).parent)
    validate_rule_routing(Path(sys.argv[2]).parent)
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, json.JSONDecodeError, tomllib.TOMLDecodeError) as error:
        print(f"configuration validation failed: {error}", file=sys.stderr)
        raise SystemExit(1)
