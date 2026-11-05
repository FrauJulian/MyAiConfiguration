$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $root 'shared/hooks/scripts/Resolve-Python.ps1')
Invoke-Python (Join-Path $root 'scripts/benchmarks/context.py') @args
exit $LASTEXITCODE
