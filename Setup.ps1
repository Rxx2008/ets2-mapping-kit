param([Parameter(Mandatory=$true)][string]$GameExe,[switch]$Install)
$ErrorActionPreference='Stop'
$exe=(Resolve-Path -LiteralPath $GameExe).Path
if([IO.Path]::GetFileName($exe) -ne 'eurotrucks2.exe'){throw 'Select the real ETS2 executable'}
$node=(Get-Command node.exe).Source
$server=Join-Path $PSScriptRoot 'mcp/server.mjs'
$homeDir=if($env:CODEX_HOME){$env:CODEX_HOME}else{"$HOME/.codex"}
$target=Join-Path $homeDir 'skills/ets2-mapping'
$req='{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
$list=$req|& $node $server|ConvertFrom-Json
if(!$list.result.tools.Count){throw 'Tool discovery failed'}
"Discovered $($list.result.tools.Count) tools"
if($Install){
 if(Test-Path $target){throw "Existing skill at $target. Back it up and compare before upgrading."}
 $config=Join-Path $homeDir 'config.toml'
 if((Test-Path $config) -and (Select-String -LiteralPath $config -Pattern 'ets2_editor')){throw 'Existing MCP registration. Compare settings first.'}
 $cli=Get-Command codex.exe
 & $cli.Source mcp add ets2_editor --env "ETS2_EXE=$exe" -- $node $server
 if($LASTEXITCODE){throw 'MCP registration failed'}
 New-Item -ItemType Directory -Force (Split-Path $target)|Out-Null
 Copy-Item -LiteralPath "$PSScriptRoot/skills/ets2-mapping" -Destination $target -Recurse
 'Restart Codex. Request ets2_editor windows first.'
}else{"Dry run. Use -Install to register the MCP and copy the skill to $target"}
