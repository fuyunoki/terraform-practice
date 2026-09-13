# tools/sync-shared.sh の PowerShell 版（使い方は同じ）
#   .\tools\sync-shared.ps1
#   .\tools\sync-shared.ps1 -Check
param([switch]$Check)

$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$drift = $false

function Copy-Shared($src, $dst) {
  if ($Check) {
    $same = (Test-Path $dst) -and
            ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash)
    if (-not $same) {
      Write-Host "DRIFT: $dst (元: $src)"
      $script:drift = $true
    }
  } else {
    Copy-Item $src $dst -Force
  }
}

foreach ($envDir in Get-ChildItem envs -Directory) {
  foreach ($d in Get-ChildItem $envDir.FullName -Directory | Where-Object { $_.Name -match '^\d\d\.' }) {
    Copy-Shared (Join-Path $envDir.FullName "main.tf") (Join-Path $d.FullName "main.tf")
    Copy-Shared "global_variables/sb_global_variables.tf" (Join-Path $d.FullName "sb_global_variables.tf")
  }
}

foreach ($acctDir in Get-ChildItem accounts -Directory) {
  foreach ($d in Get-ChildItem $acctDir.FullName -Directory | Where-Object { $_.Name -match '^\d\d\.' }) {
    Copy-Shared (Join-Path $acctDir.FullName "main.tf") (Join-Path $d.FullName "main.tf")
    Copy-Shared "global_variables/account_global_variables.tf" (Join-Path $d.FullName "account_global_variables.tf")
  }
}

if ($Check) {
  if ($drift) { Write-Host "配布元を編集したら .\tools\sync-shared.ps1 を実行すること"; exit 1 }
  else { Write-Host "OK: 配布済みファイルは配布元と一致している" }
} else {
  Write-Host "同期しました"
}
