# Area Extension

Formerly **Outdoor Area**. In the game, the yard behind the east wall is still called the Outdoor Area.

> [!IMPORTANT]
> **Outdoor Area is now called Area Extension.** The mod folder is now `DCTMods\AreaExtension`. When updating from
> Outdoor Area 0.6.1 or older: extract the new zip, then **delete the old folder `DCTMods\OutdoorArea`** (while it is
> there, Area Extension builds nothing and tells you). Your saves go on as before, and your settings are taken over
> from the old folder on the first start.

Extend the Datacenter Hall into a campus: two fenced yards for your power, cooling and water equipment, an office
for your staff, a park and a car park, with a road and a city skyline around it all.

- **Only in the Datacenter Hall.** In the smaller halls there is no door, and nothing can be bought.
- **Buying:** in the company menu, page Locations, below the milestones: one card each for the **Outdoor Area**
  ($45,000,000), the **Outdoor Area West** ($30,000,000, after the Outdoor Area) and the **Office** ($20,000,000,
  after the west yard). Click the button twice. Once per save; it is meant for the late game. Only the host buys.
- **The hall's shell, rebuilt.** The game's hall is one model that can't be cut. With "Real doorway" on (default),
  the mod hides it and builds a copy of its walls, roof and ceiling from blocks, with real openings for the doors.
  Off: a painted doorway with a live view of the other side, as in 0.6.

### Outdoor Area (east)

- **The door** is an industrial sliding door in the east wall, left of the ops screen. It opens by itself when somebody
  comes near, from either side. Nothing can be built in front of it or in the way of its leaf ("Keep the door free").
- **What can be built outside:** generators, gas turbine, reactors, substation, transformers, switchgear, UPS, combiners,
  power distributors, junctions and repeaters, floor cable shelves and radiation shielding; chillers, cooling pumps,
  cooling towers, CDUs, buffer tanks, cryo plants, immersion tanks, coolant and water manifolds, drain collectors,
  water treatment, filters and reverse osmosis, pipe junctions and repeaters, floor pipe shelves. Nothing else, and only
  inside the yards ("Only inside the Outdoor Area").
- **Cables** run through the door, or through the **eight power sockets** in the wall right of the ops screen:
  plug the cable from the yard into a socket on the yard side, and take the power from the same socket on the hall side.
- **Water and drain** run through **six water and six drain connections** right of the sewer: water from the yard's
  water main or a CDU outside goes into the hall, drain lines from the hall go out to the yard's sewer.
- **They can't be sold or moved**, not one by one and not with "Sell all"; neither can the water main, the sewer and
  the office's network hub below.
- **Missing connections come back:** if one of them is gone after loading (lost from a save, or sold with a version
  before 0.7.2), the host's game builds it again about 10 seconds later, at the game's normal price. The office's
  sockets, its network hub and the yard's second water main and sewer too, for free.
- **A second water main and sewer** stand at the back fence of the yard; the ones in the hall stay. The game saves them
  with their lines like anything you build. Without the mod they are gone from a save, and so are their lines.

### Outdoor Area West

- A second yard behind the west wall, through a **steel double door** that swings open when somebody comes near. The
  same parts can be built in it.
- **Lorry gate and loading zone:** a sliding gate in its north fence. While the yard is yours, the game's freight dock
  stands in front of the gate: lorries come in from the north, the gate opens for them and the BotHub picks up the
  crates. Without the west yard, the dock is back at its place by the west wall.
- A road runs north from the gate into the city. It is scenery: you can't drive or walk out.

### Office

- A walkable building on the lawn west of the west yard, along a walkway from a gate in the yard's back fence, with an
  automatic door, windows and lights.
- **Your staff work there.** Build workstations, desks, chairs, sofas, plants, whiteboards, partitions, a coffee corner
  or a vending machine in it. Outside the hall, these can only be built in the office ("Only in the hall or the office").
- **An ops screen** with the live Agent Ops view, a copy of the one in the hall, and **its own network hub** under it.
  Run a network cable from the hall's hub through the west yard to it.
- **Eight power sockets** in its east wall, south of the door: plug in from outside, take the power inside.
- **The grounds:** a fenced lawn with a park (pond, trees, benches, flowers, paths, lamps) and a car park with cars.

### Around it all

- Sky, clouds, a lawn and a city skyline all around the campus. Only scenery: you can't leave the grounds.

## Co-op

New in 0.4.0. Tested with two players in a save that already had the yard: the guest walked through the doorway into the
yard without stutter. **Not tested yet:** buying while a guest is in the session, and building or cabling outside as a guest.

- **Everybody needs the mod in the same version.** A guest without it sees the things in the yard, but the wall stays closed.
- The host buys and the company pays. The doors then work for all players, also for those who join later.
- Everybody can build outside. The freight dock is moved by the host.
- The prices come from the host's settings. Lights and scenery are up to each player.
- **Not tested in co-op yet:** the west yard, the lorry gate, the office and the rebuilt shell.

## Install

1. Install [DCT ModKit](https://github.com/ModworksDCT/DCTModKit#installation) 0.8.0 or newer (includes the UE4SS setup).
2. **Back up your saves** (`%LOCALAPPDATA%\AITycoon\Saved\SaveGames`).
3. Extract the zip into `DataCenter Tycoon\DCTMods\`, so that `DCTMods\AreaExtension\mod.json` exists. Updating
   from Outdoor Area: delete the old folder `DCTMods\OutdoorArea` afterwards.
4. Restart the game.

## Settings

Change them in the ModRack Launcher, or create `DCTMods\AreaExtension\config.json`. Restart the game afterwards.

| Key | Default | Meaning |
|---|---|---|
| `price` | `45000000` | Price of the Outdoor Area |
| `price_west` | `30000000` | Price of the Outdoor Area West |
| `price_office` | `20000000` | Price of the office |
| `lights` | `true` | Floodlights in the yards |
| `scenery` | `true` | Sky, clouds, lawn, road and skyline. Without it, the sky is black |
| `hole` | `true` | Real doorways: the Datacenter Hall's shell is rebuilt from blocks. Needed for the west yard and the office |
| `live` | `true` | Live view in the painted doorway (only when `hole` is off). Costs some frame rate, only near the door |
| `sockets` | `true` | Connections through the wall: 8 power ($1,200), 6 water ($1,500) and 6 drain ($1,800). Built once after the purchase |
| `mains` | `true` | Second water main and sewer at the back fence of the yard. Placed once after the purchase, free |
| `lang` | `"auto"` | Language of the messages: `"auto"` (like the game), `"en"` or `"de"` |

`buy_key` and `sign` from older versions are no longer used: buying is only on the Locations page.

## Status

0.7.2 was tested in single player with game build 27393617 (17 December 2026): "Sell all" left all wall connections,
the office's power sockets and hub and the yard's water main and sewer standing; connections from 0.7.1 were switched
over with their cables and stayed so after saving and loading.

0.7.0 was tested in single player with game build 27393617 (17 December 2026): the rebuilt shell with both doors, buying
the west yard and the office from their cards, staff working in the office, its ops screen, network hub and power
sockets with cables after saving and loading, the lorry gate with a delivery picked up by the BotHub, the park, road
and skyline, and the rename from Outdoor Area. Co-op is untested for all of these.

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

- **Before you remove the mod, move everything inside.** The purchases and what you built stay in your save, but without
  the mod the doors are gone, the walls are closed, and the wall connections, the office's power sockets and network
  hub and the yard's water main and sewer are gone with their cables.
- Sky, lawn, road and skyline are only scenery. You can't leave the grounds.
- The mod changes no game files and no game code.
- The idea and the projection of the live view, the way of adding the cards to the Locations page and the way of
  making room for staff in the office come from "The Office" by p0st21 (MIT License, see `LICENSE-TheOffice.txt`).
