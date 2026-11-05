[CmdletBinding()]
param()
try {
    $ErrorActionPreference = 'Stop'
    & python (Join-Path $PSScriptRoot 'agent-guards.py') prompt 2>$null
} catch {}
exit 0
