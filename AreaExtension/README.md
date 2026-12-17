# Outdoor Area

Buy a fenced yard behind the east wall and build your power, cooling and water equipment outside.

> [!WARNING]
> **Playing in a smaller hall? Read this before updating to 0.6.0.** From 0.6.0 on, the door to the yard only exists
> in the Datacenter Hall; in the Garage, the Old Warehouse and the Logistics Hall the wall stays closed. A yard bought
> there keeps everything you built in it and the connections in the wall, and power and water should keep flowing. But
> you can't walk into the yard: nothing outside can be repaired, refuelled, rebuilt or removed until your company works
> in the Datacenter Hall. Either stay on [0.5.1](https://github.com/ModworksDCT/DCT-OutdoorArea/releases/tag/OutdoorArea-v0.5.1)
> until then, or take what needs care back inside before updating. Back up your saves first. Cables that ran through
> the old doorway should keep working, but this was not tested.

- **Only in the Datacenter Hall.** The door is in its east wall, left of the ops screen. In the smaller halls there is
  no door and the yard can't be bought.
- **Buying:** in the company menu, page Locations, the card "Outdoor Area" below the milestones: click its button twice.
  Or at the closed door with the price on it: stand in front of it, look at it and press E twice. $45,000,000 by default,
  once per save: it is meant for the late game.
- **The door** is an industrial sliding door. It opens by itself when somebody comes near, from the hall or from the yard.
  Nothing can be built in front of it or in the way of its leaf, on either side ("Keep the door free").
- **Parts that may stand outside** can only be built inside the yard, not elsewhere outside the hall ("Only inside the
  Outdoor Area").
- **What can be built outside:** generators, gas turbine, reactors, substation, transformers, switchgear, UPS, combiners,
  power distributors, junctions and repeaters, floor cable shelves and radiation shielding; chillers, cooling pumps,
  cooling towers, CDUs, buffer tanks, cryo plants, immersion tanks, coolant and water manifolds, drain collectors,
  water treatment, filters and reverse osmosis, pipe junctions and repeaters, floor pipe shelves. Nothing else.
- **Cables** run through the door, or through the **eight power sockets** in the wall right of the ops screen:
  plug the cable from the yard into a socket on the yard side, and take the power from the same socket on the hall side.
- **Water and drain** run through **six water and six drain connections** right of the sewer: water from the yard's
  water main or a CDU outside goes into the hall, drain lines from the hall go out to the yard's sewer. In the two
  smaller halls the east wall is too short for them; there only the power sockets are built.
- **A second water main and sewer** stand at the back fence of the yard; the ones in the hall stay. The game saves them
  with their lines like anything you build. Without the mod they are gone from a save, and so are their lines.
- **Live view:** up close, the open door shows the real other side.
- All four halls share this wall, so the yard stays in place when you move to another hall. If you bought it with an
  older version in a smaller hall, you keep it and its connections; the door appears once you work in the Datacenter Hall.

## Co-op

New in 0.4.0. Tested with two players in a save that already had the yard: the guest walked through the doorway into the
yard without stutter. **Not tested yet:** buying while a guest is in the session, and building or cabling outside as a guest.

- **Everybody needs the mod in the same version.** A guest without it sees the things in the yard, but the wall stays closed.
- The host buys the yard and the company pays. The door then works for all players, also for those who join later.
- Everybody can build outside.
- The price comes from the host's settings. Lights, scenery and sign are up to each player.

## Install

1. Install [DCT ModKit](https://github.com/ModworksDCT/DCTModKit#installation) 0.8.0 or newer (includes the UE4SS setup).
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
| `live` | `true` | Live view through the open door. Costs some frame rate, only while you are near the door and face it |
| `sockets` | `true` | Connections through the wall: 8 power ($1,200), 6 water ($1,500) and 6 drain ($1,800). Built once after the purchase |
| `mains` | `true` | Second water main and sewer at the back fence of the yard. Placed once after the purchase, free |
| `sign` | `true` | The closed door with its sign and price before you buy the yard |
| `lang` | `"auto"` | Language of the hints: `"auto"` (like the game), `"en"` or `"de"` |

## Status

0.6.0 was tested in single player with game build 27393617 (16 December 2026): the door in the Datacenter Hall opens and
closes, and the card shows on the Locations page. Buying from the card was tested offline only. Co-op is untested for it.

0.5.0 was tested in single player with game build 27393617 (16 December 2026): the live view, the power, water and drain
connections, cooling and water equipment outside, and the second water main and sewer with their lines after saving and
loading. Co-op is untested for these.

Tested in single player with the game version of 13 December 2026 (1.0.1, build 27358307): buying, the doorway, building,
cables, saving and loading. Racks are refused outside. One save was moved through all four halls, from the garage to the
Datacenter Hall, and the doorway opened in each of them.

The doorway was improved after the test in all four halls. Since then, it and the sky and grass were tested
in the garage and the Datacenter Hall.

**Not tested:** whether staff can reach the yard. They probably can't, because their walking area ends just behind the hall.
Then you have to do repairs outside yourself.

## Good to know

- **Before you remove the mod, move everything inside.** The purchase and what you built stay in your save, but without
  the mod the door is gone and the wall is closed.
- Sky and grass are only scenery. You can't leave the yard.
- From far away, the view behind the open door is painted, because the hall is one 3D model that can't be cut. Just walk through it.
- The mod changes no game files and no game code.
- The idea and the projection of the live view and the way of adding the card to the Locations page come from
  "The Office" by p0st21 (MIT License, see `LICENSE-TheOffice.txt`).
