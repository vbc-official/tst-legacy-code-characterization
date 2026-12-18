<#
.SYNOPSIS
PowerShell runner for standalone skill repository tst-legacy-code-characterization.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tst-legacy-code-characterization'
)

$ErrorActionPreference = 'Stop'
$SkillId = '110'
$SkillSlug = 'tst-legacy-code-characterization'
$RepoUrl = 'https://github.com/vbc-official/tst-legacy-code-characterization.git'

$RequiredInputs = @(
    @{ Field = 'Legacy Target'; Detail = 'File path, function/class name, and call sites of the legacy component.' },
    @{ Field = 'Input Matrix'; Detail = 'Representative real-world inputs, feature flags, and boundary combinations.' },
    @{ Field = 'Side-Effect Seams'; Detail = 'Global singletons, static DB calls, clocks, or file writes that block in-process testing.' },
    @{ Field = 'Known Quirks'; Detail = 'Suspected bugs or edge behaviors that callers may currently depend on.' }
)
$Checklist = @(
    'Characterization test suite capturing actual current outputs across branches.',
    'Documented list of any surprising legacy behaviors observed.',
    'Branch coverage report confirming the target legacy code is covered.',
    'Safe refactoring completed with all characterization tests passing.'
)

$WorkflowSteps = @(
    @{ Step = 'Map Inputs, Outputs, and Hidden Side Effects'; Actions = @('Inspect the legacy code and its callers to list all inputs, global reads, DB/network calls, and return/mutation outputs.', 'Identify the minimal seam needed to invoke the unit in a test harness without altering logic.') },
    @{ Step = 'Create a Probe Test to Observe Actual Behavior'; Actions = @('Write a test calling the legacy code with representative inputs and assert a dummy sentinel value or log the output.', 'Record the actual observed output (including exceptions and side effects) as the golden-master expectation.') },
    @{ Step = 'Expand to a Combinatorial Input Matrix'; Actions = @('Cover all branches, null/empty cases, legacy flags, and boundary values across a parameterized matrix.', 'Verify with line/branch coverage that every critical path in the legacy block is exercised.') },
    @{ Step = 'Flag Accidental Quirks Separately'; Actions = @('Add clear comments on tests that lock in surprising or buggy legacy behavior (`// Characterization: current prod returns 0 here`).', 'Confirm with stakeholders before changing any characterized behavior in a later PR.') },
    @{ Step = 'Refactor Safely Behind the Safety Net'; Actions = @('Perform incremental refactors while keeping all characterization tests green.', 'Replace coarse golden-master tests with focused unit tests once the new modular boundaries are stable.') }
)
$Rules = @(
    'Preserve-First Rule: Separate ''characterize + refactor'' commits from ''behavior change'' commits.',
    'Minimal-Seam Rule: Use automated IDE/AST-safe extractions (Extract Method, Parameterize) when breaking dependencies.',
    'Coverage Gate: Aim for high branch coverage on the target legacy block before starting structural edits.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Writing Characterization Tests Before Refactoring Legacy Systems'
            Category = 'Testing, Debugging & Quality'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
