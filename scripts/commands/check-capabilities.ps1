[CmdletBinding()]
param()
$ErrorActionPreference = 'Continue'
$failed = $false
function Pass([string]$message) { Write-Output "PASS $message" }
function Fail([string]$message) { $script:failed = $true; Write-Error "FAIL $message" -ErrorAction Continue }
function Require-Command([string]$name) { if (Get-Command $name -ErrorAction SilentlyContinue) { Pass "$name available" } else { Fail "$name is required" } }
function Version-AtLeast([string]$version, [version]$minimum) { try { return ([version]$version -ge $minimum) } catch { return $false } }
function Check-Version([string]$name, [string]$version, [version]$minimum) { if (Version-AtLeast $version $minimum) { Pass "$name $version (minimum $minimum)" } else { Fail "$name $version is below minimum $minimum" } }

Check-Version 'PowerShell' $PSVersionTable.PSVersion.ToString() ([version]'5.1')
if (Get-Command jq -ErrorAction SilentlyContinue) { Pass 'jq available for Claude Bash status line' }
else { Write-Warning 'jq unavailable; Claude Bash status line is disabled' }
. (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'shared/hooks/scripts/Resolve-Python.ps1')
$python = Get-PythonCommand
if ($python) {
    $pythonVersion = (& $python.Path @($python.Arguments) -c 'import platform; print(platform.python_version())' 2>$null | Out-String).Trim()
    Check-Version 'Python' $pythonVersion ([version]'3.11')
} else { Fail (Get-PythonMissingMessage) }

if ($failed) { Write-Error 'Capability check: FAIL'; exit 1 }
Write-Output 'Capability check: PASS'
