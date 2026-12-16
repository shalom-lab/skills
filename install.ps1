# One-shot: link this repo into Cursor + Codex skill/rule slots.
# Run from repo root:  .\install.ps1
$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$ByokSrc = Join-Path $Root "BYOK"
$UiuxSrc = Join-Path $Root "UIUX\rules.md"

function Ensure-Parent([string]$Path) {
  $dir = Split-Path -Parent $Path
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
}

function Link-Junction([string]$Link, [string]$Target) {
  Ensure-Parent $Link
  if (Test-Path $Link) {
    $item = Get-Item $Link -Force
    if ($item.LinkType -eq "Junction" -or $item.Attributes -match "ReparsePoint") {
      cmd /c rmdir "$Link" | Out-Null
    } else {
      Remove-Item -LiteralPath $Link -Recurse -Force
    }
  }
  cmd /c mklink /J "$Link" "$Target"
  if ($LASTEXITCODE -ne 0) { throw "Failed junction: $Link -> $Target" }
}

function Link-File([string]$Link, [string]$Target) {
  Ensure-Parent $Link
  if (Test-Path $Link) { Remove-Item -LiteralPath $Link -Force }
  cmd /c mklink "$Link" "$Target"
  if ($LASTEXITCODE -ne 0) {
    # Fallback: hardlink or copy
    try {
      New-Item -ItemType HardLink -Path $Link -Target $Target -Force | Out-Null
      Write-Host "Hardlinked $Link (symlink needs Developer Mode)"
    } catch {
      Copy-Item -LiteralPath $Target -Destination $Link -Force
      Write-Host "Copied $Link (re-run install after UIUX edits if not linked)"
    }
  }
}

$cursorByok = Join-Path $env:USERPROFILE ".cursor\skills\byok"
$agentsByok = Join-Path $env:USERPROFILE ".agents\skills\byok"
$cursorUiux = Join-Path $env:USERPROFILE ".cursor\rules\uiux.mdc"
$agentsMd = Join-Path $env:USERPROFILE ".codex\AGENTS.md"

Write-Host "Linking BYOK skill..."
Link-Junction $cursorByok $ByokSrc
Link-Junction $agentsByok $ByokSrc

Write-Host "Linking UIUX into Cursor rules..."
Link-File $cursorUiux $UiuxSrc

Write-Host "Ensuring Codex AGENTS.md points at UIUX..."
Ensure-Parent $agentsMd
$uiuxAbs = (Resolve-Path $UiuxSrc).Path
$marker = "<!-- skills-repo-uiux -->"
$block = @"
$marker
## UIUX

做界面 / 交互 / 前端时，遵守本机技能仓中的 UI 偏好（与 Cursor 共用同一文件）：

$uiuxAbs

改那一份即可；勿在 Codex rules/*.rules 里写界面偏好（那边是命令执行策略）。
$marker
"@

$existing = if (Test-Path $agentsMd) { Get-Content -LiteralPath $agentsMd -Raw -ErrorAction SilentlyContinue } else { "" }
function Write-Utf8NoBom([string]$Path, [string]$Text) {
  $utf8 = New-Object System.Text.UTF8Encoding $false
  [System.IO.File]::WriteAllText($Path, $Text.TrimEnd() + "`n", $utf8)
}
if ([string]::IsNullOrWhiteSpace($existing)) {
  Write-Utf8NoBom $agentsMd $block.Trim()
} elseif ($existing -match [regex]::Escape($marker)) {
  $updated = [regex]::Replace($existing, "(?s)$marker.*?$marker", $block.Trim())
  Write-Utf8NoBom $agentsMd $updated
} else {
  Write-Utf8NoBom $agentsMd ($existing.TrimEnd() + "`r`n`r`n" + $block.Trim())
}

Write-Host "Done. Source of truth: $Root"
Write-Host "  Cursor skill: $cursorByok"
Write-Host "  Codex skill:  $agentsByok"
Write-Host "  Cursor rule:  $cursorUiux"
Write-Host "  Codex AGENTS: $agentsMd"
