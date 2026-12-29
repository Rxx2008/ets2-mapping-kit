# ETS2 Editor MCP and mapping skill for Windows

Keep this extracted folder in a permanent location. The server runs locally through Node.js and Windows PowerShell. It uses the editor window and can send mouse and keyboard input. Review Setup.ps1 and mcp/bridge.ps1 before installation. No profile, game assets, map, Steam account, API key, game launch or remote service is included.

## Setup

1. Install your own ETS2 copy, Codex with the codex command available, and a current Node.js LTS. Check Get-Command node.exe,codex.exe in PowerShell. The desktop needs to be unlocked. Run the editor and client at the same privilege level.
2. Open a PowerShell terminal in this extracted folder. Substitute the actual path from Steam's Browse local files option. Run the first command as a dry run and the second to register the local server and install the skill.

~~~powershell
$game = 'D:\Steam\steamapps\common\Euro Truck Simulator 2\bin\win_x64\eurotrucks2.exe'
.\Setup.ps1 -GameExe $game
.\Setup.ps1 -GameExe $game -Install
~~~

If script execution is restricted, use the manual registration below. The MCP itself requires permission to execute the reviewed PowerShell bridge. Do not disable organization security settings. The installer refuses to overwrite an existing skill or registration. To install manually, copy skills/ets2-mapping to the skills directory under CODEX_HOME (normally $HOME\.codex\skills) and run this in the extracted folder after setting $game.

~~~powershell
codex mcp add ets2_editor --env "ETS2_EXE=$game" -- node "$PWD\mcp\server.mjs"
codex mcp list
~~~

3. Restart Codex. Open a disposable editor copy with the mods required by your project. Enable the SCS console and developer settings if using goto. Example for an existing Europe project with the correct active mods already configured

~~~powershell
Start-Process -FilePath $game -ArgumentList '-edit europe -noworkshop -unlimitedlog'
~~~

4. First prompt to try

> Use $ets2-mapping and ets2_editor. List windows and preview my focused map. Report the map name and any unsaved edits. Make no changes.

The server uses the existing editor. An error before the map has finished loading is expected. Use the matching editor window, foreground it, then refresh windows. Preview coordinates are half size. Keep personal windows out of the capture area. Never type camera bookmarks into an occupied console. Bookmarks are project-specific, including east-up Xisha and AmurMap. The lab operations require a separate islelab project in terrain-lab/native alongside mcp and the exact -homedir and -edit islelab arguments. Those map files are excluded. The author's local island hash check is excluded too.

TruckLib is optional for file-level work and separate from editor control. Use PowerShell 7 with a compatible .NET runtime and your own legally obtained TruckLib and dependencies. The training version used TruckLib 0.5.4 with a .NET 10 build. Extract your own matching game data for asset studies. Never run a project-specific sector patch against another build.

To unregister use codex mcp remove ets2_editor. Remove only the installed ets2-mapping skill folder if no longer needed.
