# One-shot: link this repo into Cursor + Codex skill/rule slots.
# Run from repo root:  .\install.ps1
param([switch]$LaunchKitOnly)
$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot

# Launch Kit is shared by both clients. Never replace an unrelated installation.
$launchKit = Join-Path $Root "launch-kit"
foreach ($file in @("SKILL.md", "rules.md")) {
  if (-not (Test-Path -LiteralPath (Join-Path $launchKit $file) -PathType Leaf)) { throw "Missing launch-kit/$file" }
}
foreach ($client in @(".agents", ".cursor")) {
  $parent = Join-Path $env:USERPROFILE "$client\skills"
  $link = Join-Path $parent "launch-kit"
  $current = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
  if ($current) {
    if ($current.LinkType -ne "Junction" -or @($current.Target)[0] -ne $launchKit) {
      throw "Existing path has another target: $link"
    }
  } else {
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    New-Item -ItemType Junction -Path $link -Target $launchKit | Out-Null
  }
  Write-Host "Launch Kit: $link -> $launchKit"
}
if ($LaunchKitOnly) { return }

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
$templatePath = Join-Path $Root "codex-agents.uiux.md"
$block = ([System.IO.File]::ReadAllText($templatePath)).Replace("__UIUX_ABS__", $uiuxAbs).Trim()

$utf8 = New-Object System.Text.UTF8Encoding $false
$existing = if (Test-Path $agentsMd) { [System.IO.File]::ReadAllText($agentsMd) } else { "" }
function Write-Utf8NoBom([string]$Path, [string]$Text) {
  $enc = New-Object System.Text.UTF8Encoding $false
  [System.IO.File]::WriteAllText($Path, $Text.TrimEnd() + "`n", $enc)
}
if ([string]::IsNullOrWhiteSpace($existing)) {
  Write-Utf8NoBom $agentsMd $block
} elseif ($existing -match [regex]::Escape($marker)) {
  $updated = [regex]::Replace($existing, "(?s)$marker.*?$marker", $block)
  Write-Utf8NoBom $agentsMd $updated
} else {
  Write-Utf8NoBom $agentsMd ($existing.TrimEnd() + "`r`n`r`n" + $block)
}

Write-Host "Done. Source of truth: $Root"
Write-Host "  Cursor skill: $cursorByok"
Write-Host "  Codex skill:  $agentsByok"
Write-Host "  Cursor rule:  $cursorUiux"
Write-Host "  Codex AGENTS: $agentsMd"
