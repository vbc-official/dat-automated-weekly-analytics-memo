<#
.SYNOPSIS
PowerShell runner for standalone skill repository dat-automated-weekly-analytics-memo.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dat-automated-weekly-analytics-memo'
)

$ErrorActionPreference = 'Stop'
$SkillId = '224'
$SkillSlug = 'dat-automated-weekly-analytics-memo'
$RepoUrl = 'https://github.com/vbc-official/dat-automated-weekly-analytics-memo.git'

$RequiredInputs = @(
    @{ Field = 'Weekly KPI Dataset'; Detail = 'Current week, prior week, 4-week average, YoY, and Plan/Target figures.' },
    @{ Field = 'Dimension Breakdowns'; Detail = 'Channel, product, region, or segment cuts explaining aggregate movements.' },
    @{ Field = 'Context & Events Log'; Detail = 'Launches, outages, promos, or holidays occurring during the reporting week.' },
    @{ Field = 'Audience & Format'; Detail = 'Target readers (Exec, Growth, Ops) and length constraint (e.g., 1-page Slack/email/doc).' }
)
$Checklist = @(
    '3-bullet Executive Summary (BLUF) with overall status.',
    'Compact KPI Scorecard table (Actual, WoW %, YoY %, vs Plan %).',
    'Driver decomposition notes distinguishing mix shifts from rate changes.',
    'Action items list with owner and next-step date for any off-track metrics.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Generating Concise Weekly Business Performance Memos from Data'
            Category = 'Data Analytics & Spreadsheets'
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
