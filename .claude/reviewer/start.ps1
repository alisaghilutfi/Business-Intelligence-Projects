# Start the project-reviewer as its own guarded session. ASCII only.
# Usage: .\.claude\reviewer\start.ps1 handoff\T001-readme-images.md
param([string]$TaskFile)

Set-Location (Join-Path $PSScriptRoot '..\..')

$guard = Join-Path $PSScriptRoot 'guard.ps1'
if (-not (Test-Path $guard)) { Write-Error "guard.ps1 is missing; not starting"; exit 1 }

$claudeArgs = @(
    '--agent', 'project-reviewer',
    '--model', 'opus',
    '--effort', 'high',
    '--permission-mode', 'manual',
    '--tools', 'Read,Grep,Glob,Bash,Edit',
    '--strict-mcp-config',
    '--settings', (Join-Path $PSScriptRoot 'settings.json')
)
if ($TaskFile) { $claudeArgs += "Review $TaskFile" }

& claude @claudeArgs
