# Outdoor Area

Buy a fenced yard behind the east wall and build your power equipment outside.

- **Buying:** stand near the east wall, left of the ops screen, and press F6 twice. $250,000 by default, once per save.
- **What can be built outside:** generators, gas turbine, reactors, substation, transformers, switchgear, UPS, combiners,
  power distributors, junctions and repeaters, floor cable shelves and radiation shielding. Nothing else.
- **Cables** run through the doorway.
- All four halls share this wall, so the yard is made to stay in place when you move to another hall.

## Install

1. Install [DCT ModKit](https://github.com/MajinBarx/DCTModKit#installation) 0.3.0 or newer (includes the UE4SS setup).
2. **Back up your saves** (`%LOCALAPPDATA%\AITycoon\Saved\SaveGames`).
3. Extract the zip into `DataCenter Tycoon\DCTMods\`, so that `DCTMods\OutdoorArea\mod.json` exists.
4. Restart the game.

## Settings

Change them in the DCT Launcher, or create `DCTMods\OutdoorArea\config.json`. Restart the game afterwards.

| Key | Default | Meaning |
|---|---|---|
| `price` | `250000` | Price of the yard |
| `buy_key` | `"F6"` | Key to buy it |
| `lights` | `true` | Floodlights in the yard |
| `lang` | `"auto"` | Language of the hints: `"auto"` (like the game), `"en"` or `"de"` |

## Status

Tested in single player in the Datacenter Hall, with the game version of 13 December 2026 (1.0.1, build 27358307):
buying, the doorway, building, cables, saving and loading. Racks are refused outside.

**Not tested in game:** moving to another hall, the other three halls, and whether staff can reach the yard. Staff probably
can't, because their walking area ends just behind the hall. Then you have to do repairs outside yourself.

## Good to know

- Single player only.
- **Before you remove the mod, move everything inside.** The purchase and what you built stay in your save, but without
  the mod the doorway is closed.
- The sky outside is black.
- The mod changes no game files and no game code.
