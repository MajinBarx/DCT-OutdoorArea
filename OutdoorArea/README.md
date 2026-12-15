# Outdoor Area

Buy a fenced yard behind the east wall and build your power equipment outside.

- **Buying:** look for the yellow gate with the big sign, left of the ops screen. Stand in front of it and look at it and press E twice. $45,000,000 by default, once per save: it is meant for the late game.
- **What can be built outside:** generators, gas turbine, reactors, substation, transformers, switchgear, UPS, combiners,
  power distributors, junctions and repeaters, floor cable shelves and radiation shielding. Nothing else.
- **Cables** run through the doorway.
- All four halls share this wall, so the yard stays in place when you move to another hall.

## Co-op

New in 0.4.0. Tested with two players in a save that already had the yard: the guest walked through the doorway into the
yard without stutter. **Not tested yet:** buying while a guest is in the session, and building or cabling outside as a guest.

- **Everybody needs the mod in the same version.** A guest without it sees the things in the yard, but the wall stays closed.
- The host buys the yard and the company pays. The doorway then opens for all players, also for those who join later.
- Everybody can build outside.
- The price comes from the host's settings. Lights, scenery and sign are up to each player.

## Install

1. Install [DCT ModKit](https://github.com/ModworksDCT/DCTModKit#installation) 0.3.0 or newer (includes the UE4SS setup).
2. **Back up your saves** (`%LOCALAPPDATA%\AITycoon\Saved\SaveGames`).
3. Extract the zip into `DataCenter Tycoon\DCTMods\`, so that `DCTMods\OutdoorArea\mod.json` exists.
4. Restart the game.

## Settings

Change them in the ModRack Launcher, or create `DCTMods\OutdoorArea\config.json`. Restart the game afterwards.

| Key | Default | Meaning |
|---|---|---|
| `price` | `45000000` | Price of the yard |
| `buy_key` | `"E"` | Key to buy it. It only counts while you look at the gate |
| `lights` | `true` | Floodlights in the yard |
| `scenery` | `true` | Sky, clouds and grass around the yard. Without it, the sky is black |
| `sign` | `true` | Gate and sign at the wall before you buy the yard |
| `lang` | `"auto"` | Language of the hints: `"auto"` (like the game), `"en"` or `"de"` |

## Status

Tested in single player with the game version of 13 December 2026 (1.0.1, build 27358307): buying, the doorway, building,
cables, saving and loading. Racks are refused outside. One save was moved through all four halls, from the garage to the
Datacenter Hall, and the doorway opened in each of them.

The doorway was improved after the test in all four halls. Since then, it and the sky and grass were tested
in the garage and the Datacenter Hall.

**Not tested:** whether staff can reach the yard. They probably can't, because their walking area ends just behind the hall.
Then you have to do repairs outside yourself.

## Good to know

- **Before you remove the mod, move everything inside.** The purchase and what you built stay in your save, but without
  the mod the doorway is closed.
- Sky and grass are only scenery. You can't leave the yard.
- The view in the yellow frame is painted, because the hall is one 3D model that can't be cut. Just walk through it.
- The mod changes no game files and no game code.
