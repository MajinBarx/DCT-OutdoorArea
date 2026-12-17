# Changelog

## 0.7.3 – 2026-12-17

- Fixed: the doorways in the hall's walls flickered, inside and outside. The game showed the hall's own walls again
  now and then, over the rebuilt ones with the openings; now they stay hidden.

## 0.7.2 – 2026-12-17

- **What the mod places can no longer be sold.** "Sell all" sold the wall connections, the office's power sockets,
  the yard's second water main and sewer and the office's network hub, like anything else that was built. Now they
  can't be sold or moved, neither one by one nor with "Sell all". Wall connections are built as the mod's own copies
  of the game's repeaters ("Wall power/water/drain connection"); those from older versions are switched over after
  loading, with their cables. Your own repeaters stay as they are.
- **The yard's water main and sewer and the office's network hub come back** if they are gone from a save (sold with
  an older version), about 10 seconds after loading, for free.

## 0.7.1 – 2026-12-17

- **Missing wall connections are rebuilt.** If power, water or drain connections in the hall's east wall or power
  sockets in the office's wall are gone from a save (sold, or lost because the save was written while something broke
  their part), the host's game builds the missing ones again about 10 seconds after loading, and says so. The hall's
  connections cost the game's normal price, the office's are free. Seen in a test save on 2026-12-17: all water
  connections were gone after a ModKit test had broken the water repeater's build definition while the game saved.

## 0.7.0 – 2026-12-17

- **New name: Area Extension** (formerly Outdoor Area). The mod folder is now `DCTMods\AreaExtension`, the mod id
  `AreaExtension`. Delete the old folder `DCTMods\OutdoorArea` after updating: while it is there, Area Extension
  builds nothing and says so. Saves go on as before; the settings of the old folder are taken over on the first start.
- **The Datacenter Hall's shell, rebuilt.** The game's shell is one model that can't be cut. With the new setting
  "Real doorway" (on by default) the mod hides it and builds a copy of its walls, roof and ceiling from blocks, with
  real openings for the doors. Off: the painted doorway and the live view as in 0.6.
- **Outdoor Area West:** a second fenced yard behind the west wall, through a steel double door that swings open when
  somebody comes near. $30,000,000 by default, its own card on the Locations page, after the Outdoor Area.
- **A lorry gate and the loading zone:** a sliding gate in the west yard's north fence. While the yard is yours, the
  game's freight dock stands in front of it: lorries come in from the north, the gate opens for them, and the BotHub
  picks up the crates. Without the west yard the dock is back at its place by the west wall.
- **The office:** a walkable building on the lawn west of the west yard, along a walkway from a gate in the yard's back
  fence. $20,000,000 by default, its own card. Automatic door, windows, lights. Staff work at the desks and
  workstations you build in it. It has a copy of the ops screen with the live Agent Ops view, its own network hub and 8
  power sockets in its east wall (in from outside, out inside). Office furniture (workstations, desks, chairs, sofas,
  plants, whiteboards, partitions, coffee corner, vending machine) can be built there; outside the hall, nowhere else
  ("Only in the hall or the office").
- **The grounds:** a fenced lawn around the office with a park (pond, trees, benches, flowers, paths, lamps) and a car
  park with cars.
- **A road and a skyline:** a road runs north from the lorry gate into a city skyline all around the campus. Only
  scenery: you can't leave the grounds.
- **Buying only on the Locations page.** The E key at the door and the price sign are gone, and with them the settings
  `buy_key` and `sign`. The door in the east wall is always there.
- New settings: `price_west`, `price_office`, `hole`.
- Fixed: right after loading, the yard's water main and sewer and the office's network hub could be loaded as the parts
  they are copied from. The mod now prepares them as soon as DCT ModKit has made them.
- Needs DCT ModKit 0.8.0 or newer, as before.

## 0.6.1 – 2026-12-16

- **The door stays free:** nothing can be built in front of the door or in the way of its leaf, on either side. The
  game shows "Keep the door free". Things that already stand there stay.
- **Outside only in the yard:** the parts that the yard allows outside the game's build zones can no longer be built
  elsewhere outside the hall. The game shows "Only inside the Outdoor Area".
- News such as the purchase, the wall connections and the second water main now appear in the game's notification
  corner, also while a menu is open. The prompt at the door stays.
- Uses the new helpers of DCT ModKit 0.8.0 (`DCT.on_can_place`, `DCT.toast`, `DCT.valid`, `DCT.language`,
  `DCT.money`, `DCT.spend_money`). **Needs DCT ModKit 0.8.0 or newer.**

## 0.6.0 – 2026-12-16

- **A new door.** The doorway left of the ops screen is gone. Instead, an industrial sliding door further left in the
  east wall, smaller (1.4 × 2.3 m), with hazard stripes, a window and a green sign. It opens by itself when a player or
  staff comes near, from the hall or from the yard, and shows the live view when open.
- **Only in the Datacenter Hall.** In the smaller halls there is no door and the yard can't be bought. A yard bought
  with an older version in a smaller hall stays, with its connections; the door appears in the Datacenter Hall.
- **Card on the Locations page** of the company menu: buy the yard there with two clicks, or see why you can't. The way
  of adding the card comes from "The Office" by p0st21 (MIT License).
- Before buying, the closed door shows the price and the key; E still works there.
- Tested in single player with game build 27393617: the door, the live view through it and the card. Buying from the
  card was tested offline only.

## 0.5.1 – 2026-12-16

- The water main in the yard showed CLOSED and 0 L/min, although the water flowed: the game keeps one water budget, on
  its own main in the hall, and counts the coolers on both mains there. The yard's main now shows the same budget.
- Screenshots in the README.

## 0.5.0 – 2026-12-16

- **Cooling and water equipment** may now be built in the yard too: chillers, cooling pumps, cooling towers, CDUs,
  buffer tanks, cryo plants, immersion tanks, manifolds, drain collectors, water treatment, pipe junctions, repeaters
  and floor pipe shelves. The power distributor 12 too.
- **A second water main and sewer** at the back fence of the yard, free; the ones in the hall stay. They are new
  buildables (`buildables/mains.json`) that place the game's own water main and sewer, so the game saves them with
  their lines. Without the mod they are gone from a save, with their lines. Setting `mains`.
- **Connections through the east wall**, built once after the purchase from the game's own repeaters:
  - 8 power sockets right of the ops screen, power from the yard into the hall ($1,200).
  - 6 water and 6 drain connections right of the hall's sewer: water from the yard's main or CDUs into the hall, drain
    lines from the hall to the yard's sewer ($3,300). Only in the Datacenter Hall and Logistics; the east wall of the
    two smaller halls is too short.
  - Setting `sockets`.
- **Live view through the doorway:** up close and facing it, the doorway shows the real other side, from the hall and
  from the yard. From far away it shows the painted view as before. Setting `live`. Idea and projection from
  "The Office" by p0st21 (MIT License, notice in `LICENSE-TheOffice.txt`).
- Needs DCT ModKit 0.6.0 or newer.
- Tested in single player with game build 27393617: everything above, including lines to the second water main and
  sewer after saving and loading, and liquid cooling from a CDU in the yard through the wall.

## 0.4.1 (2026-12-15, pre-release)

- The yard is late-game content now: it costs $45,000,000 by default instead of $250,000. The setting allows up to $200,000,000.
  If the launcher already saved a price for you, that one still counts.
- Buy with E instead of F6, like using things in the game. It only counts while you look at the gate from close by, so E at the
  ops screen next to it buys nothing. A key the launcher already saved still counts.

## 0.4.0 (2026-12-14, pre-release)

- Co-op: the host buys the yard, and it opens for all players who have the mod. Tested with two players in a save that
  already had the yard. Buying with a guest in the session and building as a guest are not tested yet.
- The floor of the yard is no longer movable, because guests would be thrown back on it.

## 0.3.0 (2026-12-13, pre-release)

- A yellow gate with a big sign shows where to buy the yard, with the price and the key. After the purchase, it becomes the
  doorway. It can be turned off with the setting "Gate and sign before buying" (`sign`).
- The hint for buying looks like the game's own prompts.

## 0.2.0 (2026-12-13, pre-release)

- Sky, clouds and grass around the yard. They can be turned off with the setting "Sky and grass" (`scenery`).
- The painted view in the doorway shows them too.

## 0.1.0 (2026-12-13, pre-release)

- First version: buy the yard once per save, build power equipment outside, run cables through the doorway.
