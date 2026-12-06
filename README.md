# ForeverRoute

A step-by-step leveling guide addon for **WoW Forever**. It shows the next step in a small window, points an arrow at where to go, and tracks your quests as you play.

## Features

- Guide window with the current step, quest objectives and progress
- Missing quests: when a step needs a quest that is not in your log (or whose pre-quest is missing), a card offers a route to get it (a detour that returns to the guide) or to skip it, and lists the later quests you may miss. Uses Questie's database when installed; `/fr missed` lists skipped quests
- Flight-path-aware steps: a "Fly to ..." step is hidden while you have not learned the flight path of that place, and a step that leads you to its flight master on foot (and teaches the flight path) is shown instead. `/fr fp` shows how the guide reads your flight paths
- Hearthstone-aware steps: a "Hearth to ..." step is hidden while your hearthstone is bound elsewhere or cooling down, and a travel step to the same place (flight path or on foot) is shown instead. `/fr bind` shows how the guide reads your hearthstone
- `/fr quests` lists quests in your log that the rest of the guide no longer mentions
- Attunements & Keys (guide menu): the quickest way to get attuned to Onyxia, Molten Core, Blackwing Lair and Naxxramas, and to get the Upper Blackrock Spire, Blackrock Depths, Dire Maul and Scholomance keys
- Talent advisor: pick a leveling or dungeon build for your class with the ForeverRoute button beside the talent window (separately for the Primary and Secondary talents). A line in the guide window says where your next point goes, and the talent window shows the levels of the next picks, with a glow on the next one. Nothing is learned for you. `/fr talents` shows what the advisor sees
- Fly and hearthstone steps are main steps: a step that only flies or only uses the hearthstone is a step of its own with its own number, even where the guide wrote it as a small side step. It is passed when you already stand where it leads (setting "Fly and hearthstone steps are main steps")
- Waypoint arrow, world map pins and minimap pins
- Name plate icons for the enemies and NPCs the current step needs
- Optional quest automation (accept, turn in, gossip) and an inventory/junk manager
- Party step sharing, hardcore mode, gold mode, leveling report and step history
- Guides in English, German, Spanish, French, Portuguese and Chinese (menus in English and German)
- A chat notice when another ForeverRoute user runs a newer version

## Install

Copy the `ForeverRoute` folder into `Interface\AddOns`, or install it with the CurseForge app. Type `/fr` in game to open the window and `/fr help` for all commands.

## Update notice

An addon cannot look up the newest version on the internet, so ForeverRoute users tell each other: after login the version is shared with your guild, your group and a hidden chat channel (`FRVersion`, switch it off under Settings > General > "Check for new versions"). Nothing but the version number is sent. If someone runs a newer version, you get a chat line on login, and again on every login until you update. `/fr version` shows the state, `/fr update` explains how to update. This works between players who run a version that has this check.

## Checking the guides (for the author)

`node tools/Audit-Guides.js` reads every bundled guide the way the addon does (class / race / faction tags, `#include` ranges, `#next` routes) and reports mismatches: hearthstone steps with no way to reach their place, `#completewith` labels that do not exist, quests accepted but never turned in, flight paths a `.fly` step needs but the route never learns, unknown commands and directives, and (with `--langs`) translations that fell out of step. `--emit-flight-places` regenerates `FlightPlaces.lua` (where the guides teach each flight path) and `--emit-hearth-areas` regenerates `HearthAreas.lua`. Reviewed findings go into `tools/audit-allow.json`. The guide files themselves stay as RestedXP wrote them; fixes for their quirks live in the engine (`Parser.lua`, `Hearth.lua`).

## Talent builds (for the author)

`node tools/Update-TalentPaths.js` reads the talent trees and the leveling / dungeon paths of every class and writes `TalentData.lua` (builds are stored by the game's talent node ids, so they do not depend on the client's language). `node tools/Audit-Talents.js --table` checks every build against its tree and the level rule; `--game-data` and `--saved` compare the trees with the game's own (`/fr talents dumptree` saves them). `npm install --prefix tools` once, then `node tools/Test-Talents.js` runs the tests of the advisor's decision functions and a syntax check of the addon's Lua files.

## Releasing (for the author)

`.\tools\Release.ps1 -Message "what changed"` bumps the version in `ForeverRoute.toc`, commits, tags and pushes. Pushing a `v*` tag runs the GitHub Action that packages the addon and uploads it to CurseForge (needs the `CF_API_KEY` repository secret and `## X-Curse-Project-ID` in the TOC).

## Credits and license

The guides are by **RestedXP** and are used under the [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-nc-sa/4.0/) license. They were modified for ForeverRoute. This project is free and non-commercial. See `Guides\LICENSE.txt`.
