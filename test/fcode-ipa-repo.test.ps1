# Tests for the `fcode ipa` repo default in laptop/fcode.ps1: new default lkquoc2101/fcoding, and the old exact value
# "brooklyn96/fcoding" (written into config.json by older installs) counts as the new repo.
# Run:  pwsh -NoProfile -File test/fcode-ipa-repo.test.ps1     (also works with: powershell -NoProfile -File ...)
# No network, nothing run from fcode.ps1 except Get-Cfg and the `$IpaRepo = ...` line, both cut out of the file by their AST.
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Fcode = Join-Path $Repo 'laptop\fcode.ps1'
$script:pass = 0; $script:fail = 0

function T([string]$Name, [scriptblock]$Body) {
  try { & $Body; $script:pass++; Write-Host "PASS $Name" }
  catch { $script:fail++; Write-Host "FAIL $Name :: $($_.Exception.Message)" }
}
function Eq($Got, $Want, [string]$What = '') { if ("$Got" -cne "$Want") { throw "$What expected [$Want] got [$Got]" } }

$tokens = $null; $errs = $null
$ast = [Management.Automation.Language.Parser]::ParseFile($Fcode, [ref]$tokens, [ref]$errs)
if ($errs.Count) { throw "fcode.ps1 does not parse: $($errs[0].Message)" }
$getCfg = $ast.Find({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Get-Cfg' }, $true)
$assign = @($ast.FindAll({ param($n) $n -is [Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq '$IpaRepo' }, $true))
if (-not $getCfg -or $assign.Count -ne 1) { throw 'fcode.ps1 lacks Get-Cfg or has not exactly one $IpaRepo assignment' }
. ([scriptblock]::Create($getCfg.Extent.Text))

# the repo `fcode ipa` would use for a config.json with this text (null = no config file)
function Get-IpaRepoFor($Json) {
  $Cfg = if ($null -ne $Json) { $Json | ConvertFrom-Json } else { $null }
  Invoke-Expression $assign[0].Extent.Text
  $IpaRepo
}

T 'no config: the default is lkquoc2101/fcoding' { Eq (Get-IpaRepoFor $null) 'lkquoc2101/fcoding' }
T 'config without ipaRepo: the default' { Eq (Get-IpaRepoFor '{"host":"oracle"}') 'lkquoc2101/fcoding' }
T 'config with an empty ipaRepo: the default' { Eq (Get-IpaRepoFor '{"ipaRepo":""}') 'lkquoc2101/fcoding' }
T 'old install: "ipaRepo": "brooklyn96/fcoding" is the new repo' { Eq (Get-IpaRepoFor '{"ipaRepo":"brooklyn96/fcoding"}') 'lkquoc2101/fcoding' }
T 'a new install: lkquoc2101/fcoding stays' { Eq (Get-IpaRepoFor '{"ipaRepo":"lkquoc2101/fcoding"}') 'lkquoc2101/fcoding' }
T 'a fork or other value is kept' { Eq (Get-IpaRepoFor '{"ipaRepo":"someone/fcoding"}') 'someone/fcoding' }
T 'only the exact old value is mapped (another brooklyn96 repo, a longer name)' {
  Eq (Get-IpaRepoFor '{"ipaRepo":"brooklyn96/other"}') 'brooklyn96/other'
  Eq (Get-IpaRepoFor '{"ipaRepo":"brooklyn96/fcoding-x"}') 'brooklyn96/fcoding-x'
}

Write-Host "passed $script:pass, failed $script:fail"
exit $(if ($script:fail) { 1 } else { 0 })
