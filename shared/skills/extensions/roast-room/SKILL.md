---
name: roast-room
description: Run the Roast Room advisory board on a business decision from any folder, starting its live room when needed. Only when the user invokes it by name, or when business-review's Roast Room criteria are met; never for other business or "should I" questions.
argument-hint: "[the decision] [--quick] [--all] [--seats a,b,...] | ask <seat> [question] | board"
---

# Roast Room

Launch the managed Roast Room from any working directory, in Claude Code (`/roast-room`) or Codex (`$roast-room`). `ROOM` below is `~/.my-ai-configuration/roast-room` (`$HOME` in Bash, `$env:USERPROFILE` in PowerShell). The request is: $ARGUMENTS

If the line above still shows a literal `$ARGUMENTS` (Codex does not substitute it), the request is the user's text after the skill name.

## 1. Check the installation

If `ROOM/.claude/skills/roast-room/SKILL.md` does not exist, stop and tell the user to run the configuration update with Roast Room selected. Do not clone or install anything yourself.

## 2. Make sure the live room runs

1. Request `http://127.0.0.1:4730/api/seats` with a 3-second timeout. A JSON answer means the room is already running; continue.
2. Otherwise start it detached from this session so it keeps running afterwards. It needs Node.js 20 or newer and no package install:
   - PowerShell: `Start-Process node -ArgumentList 'app/server.mjs' -WorkingDirectory "$env:USERPROFILE\.my-ai-configuration\roast-room" -WindowStyle Hidden`
   - Bash: `(cd "$HOME/.my-ai-configuration/roast-room" && nohup node app/server.mjs >/dev/null 2>&1 &)`
3. Poll the same URL every second for up to 10 seconds. When it answers, tell the user the room is live at http://localhost:4730.
4. If Node.js is missing, the start fails, or port 4730 belongs to another program, say so in one line and run the board without the live room. Never stop the server when the board finishes.

## 3. Run the board

Read `ROOM/.claude/skills/roast-room/SKILL.md` and follow it with the request above. Resolve every project path it names against `ROOM`, not against the current folder:

- Write sessions to `ROOM/sessions/<date>-<slug>/`. The live room reads only that folder.
- Read `roster.json`, `brains/`, `references/`, and `scripts/check_quotes.py` from `ROOM/.claude/skills/roast-room/`, and seat files from `ROOM/.claude/agents/council-<seat>.md`.
- Spawn each seat as `council-<seat>` when that agent type is registered in this session. Otherwise use the upstream fallback: a general subagent (`general-purpose` in Claude Code; a default subagent through `spawn_agent` in Codex) given the seat's agent file and the fallback lines from `round-prompts.md`.
- Business context comes from the user's current project: read its `CLAUDE.md`, `business.md`, or similar notes before asking for numbers.

Building new seats (`/newroaster`) still runs only in a Claude Code session started in `ROOM`.
