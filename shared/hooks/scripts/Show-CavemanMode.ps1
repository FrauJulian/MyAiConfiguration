[CmdletBinding()]
param()
# Codex SessionStart hook: Codex adds plain stdout to the session context, so printing the installed
# Caveman skill makes caveman style always-on like the Claude plugin. CAVEMAN_DEFAULT_MODE=off disables it.
try {
    $ErrorActionPreference = 'Stop'
    $mode = if ($env:CAVEMAN_DEFAULT_MODE) { $env:CAVEMAN_DEFAULT_MODE.ToLowerInvariant() } else { 'caveman' }
    if ($mode -in @('off', 'manual')) { exit 0 }
    $userHome = if ($env:USERPROFILE) { $env:USERPROFILE } elseif ($env:HOME) { $env:HOME } else { [Environment]::GetFolderPath('UserProfile') }
    $skill = Join-Path $userHome '.agents/skills/caveman/SKILL.md'
    if (-not (Test-Path -LiteralPath $skill -PathType Leaf)) { exit 0 }
    $text = [IO.File]::ReadAllText($skill)
    $body = [regex]::Replace($text, '\A---\r?\n.*?\r?\n---\r?\n', '', 'Singleline')
    [Console]::Out.Write("CAVEMAN MODE ACTIVE (mode: $mode). Follow these rules for every response until the user says ""stop caveman"" or ""normal mode"".`n`n$body")
} catch {}
exit 0
