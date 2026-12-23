# PreToolUse guard for the project-reviewer session. ASCII only.
# Allows: Read/Grep/Glob, a short list of read-only commands, Edit inside handoff/.
# Exit 2 blocks the call. Any error also blocks (fail closed).

function Stop-Call([string]$why) {
    [Console]::Error.WriteLine("reviewer guard: blocked - $why")
    exit 2
}

try {
    $call = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $tool = [string]$call.tool_name

    if (@('Read', 'Grep', 'Glob') -contains $tool) { exit 0 }

    if ($tool -eq 'Edit') {
        $root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
        $handoff = (Join-Path $root 'handoff') + '\'
        $target = [IO.Path]::GetFullPath([string]$call.tool_input.file_path)
        if (-not $target.StartsWith($handoff, [StringComparison]::OrdinalIgnoreCase)) {
            Stop-Call "edits are limited to handoff/"
        }
        if ((Split-Path $target -Leaf) -eq '_TEMPLATE.md') { Stop-Call "the template is not a task file" }
        exit 0
    }

    if ($tool -ne 'Bash') { Stop-Call "tool '$tool' is not available to the reviewer" }

    $cmd = ([string]$call.tool_input.command).Trim()
    if ($cmd -match "[\r\n]") { Stop-Call "one command per call" }

    # Drop quoted text that cannot expand, then reject shell syntax in what is left.
    $bare = [regex]::Replace($cmd, '''[^'']*''|"[^"$`\\]*"', 'Q')
    if ($bare -match '[;&|<>`$()\\"'']') { Stop-Call "no chaining, pipes, redirects or expansion" }

    # Flags are checked with quotes removed, so quoting cannot hide them.
    $flat = $cmd -replace '["'']', ''

    if ($flat -cmatch '^git (status|log|diff|show|ls-files|ls-tree|rev-parse|cat-file|check-ignore)( |$)') {
        if ($flat -cmatch ' --(ou|ext|textc|filters|exec|upload)') { Stop-Call "git option can write or run programs" }
        exit 0
    }
    if ($flat -cmatch '^gh (pr view|pr diff|repo view)( |$)') {
        if ($flat -cmatch ' (--web|-w)( |$)') { Stop-Call "no browser" }
        exit 0
    }
    if ($flat -cmatch '^gh api ') {
        if ($flat -cmatch ' (-[a-zA-Z]*[XfF]|--method|--field|--raw-field|--input|--hostname)') {
            Stop-Call "gh api is read-only here"
        }
        exit 0
    }
    if ($cmd -cmatch '^curl (-sI|-I|-sIL|-sSIL) ("https://[^"\s$`\\]+"|''https://[^''\s]+''|https://[^\s"''$`\\;&|<>()]+)$') {
        exit 0
    }

    Stop-Call "command is not on the read-only list"
}
catch {
    Stop-Call "guard error: $($_.Exception.Message)"
}
