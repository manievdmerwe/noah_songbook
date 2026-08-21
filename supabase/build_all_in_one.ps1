# Regenerates all_in_one.sql from the numbered scripts, in run order.
# Usage:  powershell -ExecutionPolicy Bypass -File supabase/build_all_in_one.ps1
#         (or pwsh -File ... if you have PowerShell 7)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$files = @(
  '01_schema.sql',
  '02_functions.sql',
  '03_policies.sql',
  '04_seed.sql',
  '05_storage.sql'
)

foreach ($f in $files) {
  if (-not (Test-Path $f)) { throw "missing $f" }
}

$out = New-Object System.Text.StringBuilder
[void]$out.AppendLine('-- =========================================================================')
[void]$out.AppendLine('-- NOAH SongBook - all_in_one.sql   (GENERATED - do not edit by hand)')
[void]$out.AppendLine('-- Concatenation of 01_schema, 02_functions, 03_policies, 04_seed, 05_storage.')
[void]$out.AppendLine('-- Regenerate with supabase/build_all_in_one.ps1')
[void]$out.AppendLine('-- Paste into: Supabase Dashboard > SQL Editor > New query > Run')
[void]$out.AppendLine('-- =========================================================================')
[void]$out.AppendLine('')

foreach ($f in $files) {
  [void]$out.AppendLine("-- >>>>>>>>>>>>>>>>>>>> BEGIN $f >>>>>>>>>>>>>>>>>>>>")
  [void]$out.AppendLine((Get-Content $f -Raw))
  [void]$out.AppendLine("-- <<<<<<<<<<<<<<<<<<<< END $f <<<<<<<<<<<<<<<<<<<<")
  [void]$out.AppendLine('')
}

$out.ToString() | Out-File -FilePath 'all_in_one.sql' -Encoding utf8
Write-Host "all_in_one.sql regenerated ($((Get-Item all_in_one.sql).Length) bytes)"
