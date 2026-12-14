# In-game UI in the look of DataCenter Tycoon

How to build prompts and whole menus that look like the game's own, from Lua, without any new assets.
For [DCT ModKit](https://github.com/MajinBarx/DCTModKit) 0.5.1 or newer and game build 27358307 (1.0.1).

| What | State |
|---|---|
| Prompt with key cap, text and grey addition ([`hint.lua`](../OutdoorArea/hint.lua)) | **Works in game** (Outdoor Area 0.3.0) |
| Own widgets, rounded boxes, the game's font | **Works in game** (same prompt) |
| Colours and sizes of `DA_DCT_UIStyle` | **Read from the running game** (value dump) |
| Window, buttons, switches, mouse and Esc ([`gameui.lua`](../examples/ExampleMenu/gameui.lua)) | Tested **offline only**, against a mock of the UI |
| Reading the `Panels` and `Buttons` maps | Structure known, reading them from Lua is **not tested in game** |

## Quick start

1. Copy [`examples/ExampleMenu`](../examples/ExampleMenu) to `DCTMods/ExampleMenu`, start the game, load a save and press **Home**.
2. For your own mod, copy `gameui.lua` into your mod's folder and describe the menu:

```lua
local UI = require("gameui")
local cfg = DCT.config({ lights = true, count = 3 })

local menu
menu = UI.menu({
  title = "My menu", subtitle = "What it does", width = 640, height = 420,
  build = function(m)
    m:section("Settings")
    m:toggle("Lights", function() return cfg.lights end, function(v) cfg.lights = v end)
    m:stepper("Number", function() return cfg.count end, function(d) cfg.count = cfg.count + d end)
    m:button("Save", "Primary", function() DCT.save_config(cfg); menu:close() end)
  end,
})
DCT.key("HOME", function() if menu:is_open() then menu:close() else menu:open() end end)
```

The rest of this page explains how it works, so that you can build your own elements.

## 1. Use the game's style, don't guess

The game keeps the look of its UI in one asset. Read it instead of picking colours by eye:

```lua
local style = DCT.object("/Game/DCT/UI/DA_DCT_UIStyle.DA_DCT_UIStyle")
local c = style.Accent
local accent = { R = c.R, G = c.G, B = c.B, A = c.A }   -- copy into a plain table
```

| Colour | sRGB | Use |
|---|---|---|
| `Text` | `#F2F6FF` | Main text |
| `TextSubtle` | `#AABAD2` | Second line |
| `TextMuted` | `#8694AC` | Captions |
| `TextOnBright` | `#040E1E` | Text on bright buttons |
| `Accent`, `AccentBright` | `#0A84FF`, `#40BEFF` | Main buttons, active things |
| `Success`, `Warning`, `Danger` | `#34D378`, `#FFC43D`, `#FF6E6E` | States |
| `Money` | `#40EBA0` | Amounts of money |
| `InputFill`, `InputOutline` | `#081428`, `#2E5C9A` | Fields |
| `Backdrop` | `#020814`, 59 % | Dark layer behind a menu |

| Size | Value | Size | Value |
|---|---|---|---|
| `CornerRadius` / `SmallCornerRadius` / `ChipRadius` | 12 / 8 / 6 | `ControlHeight` (small, large) | 44 (34, 56) |
| `SpaceXS` / `S` / `M` / `L` / `XL` / `XXL` | 4 / 8 / 12 / 16 / 24 / 32 | `KeyCapHeight` | 26 |
| `PageTitleSize`, `HeadingSize` | 24, 22 | `SettingRowMinHeight` | 52 |
| `BodySize`, `SmallSize`, `CaptionSize` | 17, 15, 13 | `ToggleSize` | 52 x 30 |

- **Colours are linear, not sRGB.** `#0A84FF` is `{ R = 0.003, G = 0.231, B = 1 }`. Per channel, with `s` from 0 to 1:
  `s <= 0.04045 and s / 12.92 or ((s + 0.055) / 1.055) ^ 2.4`. Forgetting this gives washed-out, far too bright colours.
- Box and spacing sizes match pixels on a 1920 x 1080 screenshot: the key cap of the game's prompt is 26 pixels high.
- Whether the font sizes can be used for `Font.Size` as they are is **still open**: UMG uses points, and 17 points are about
  23 pixels. If your text is too big, set `UI.font_scale = 0.75`. The surest way is to copy the size of a text of the game
  (section 3). ExampleMenu writes that size to the log.
- Two maps hold the colours per kind: `Panels` (`Fill`, `Outline`, `OutlineWidth`) and `Buttons` (`Fill`, `FillHovered`,
  `FillPressed`, `Outline`, `OutlineHovered`, `Text`). The keys are numbers:

| | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|---|
| `Panels` | Window | Card | Inset | Highlight | Gold | Lab | Success | Bar | Hud |
| `Buttons` | Primary | Secondary | Tab | Lab | Success | Danger | Ghost | Segment | |

- The measured background of the game's prompt is about `#06111F`. Use it if you can't read the maps.
- Only read the asset. Changing it would restyle the whole game. Always keep fallback values, an update may rename things.

Press Ctrl+F8 in game to write all values to `DCTMods/_dump/assets.json`, also after an update.

## 2. Create widgets

```lua
local n = 0
local function new(class, outer)
  n = n + 1
  return StaticConstructObject(StaticFindObject("/Script/UMG." .. class), outer, FName("MyMod_" .. class .. n))
end

local widget = new("UserWidget", DCT.player())
local tree = new("WidgetTree", widget)
widget.WidgetTree = tree
local canvas = new("CanvasPanel", tree)
tree.RootWidget = canvas
-- ... add your widgets to the canvas ...
widget:AddToViewport(50)
```

- The outer object is the player for the `UserWidget`, the `UserWidget` for the tree, and **the tree for everything else**.
- **Never use a name twice** with the same outer. The engine can stop the game for that, and `pcall` does not help. Count up.
- Build everything first and call `AddToViewport` last.
- `Border` and `SizeBox` hold one child (`SetContent`). `VerticalBox`, `HorizontalBox`, `ScrollBox` and `CanvasPanel` hold many.
- The `AddChildTo...` functions return a *slot*. Padding, alignment and size of the child are set there:

```lua
local slot = row:AddChildToHorizontalBox(child)
slot:SetPadding({ Left = 12, Top = 0, Right = 0, Bottom = 0 })
slot:SetVerticalAlignment(2)                 -- 0 fill, 1 top, 2 centre, 3 bottom
slot:SetSize({ SizeRule = 1, Value = 1 })    -- take the free width
```

To centre a window on every resolution:

```lua
local slot = canvas:AddChildToCanvas(window)
slot:SetAnchors({ Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } })
slot:SetAlignment({ X = 0.5, Y = 0.5 })
slot:SetAutoSize(true)
```

## 3. Text in the game's font

```lua
local t = new("TextBlock", tree)
t.Font.FontObject = style.UIFont
t.Font.TypefaceFontName = FName("SemiBold")
t.Font.Size = 15
t:SetText(FText("Hello"))
t:SetColorAndOpacity({ SpecifiedColor = { R = 0.888, G = 0.922, B = 1, A = 1 }, ColorUseRule = 0 })
```

- Set `Font` **before** the widget is shown. Writing to `t.Font` later changes the value, but not the picture.
- `SetText` needs an `FText`, not a plain string.
- For an exact match, copy the font of a text the game shows. The prompt of Outdoor Area does this:

```lua
local prompt = DCT.find("DCTInteractionPromptWidget")
local f = prompt and prompt.ActionText.Font
-- f.FontObject, f.TypefaceFontName:ToString(), f.Size
```

## 4. Rounded boxes

A `Border` becomes a rounded panel through its brush:

```lua
local b = new("Border", tree)
local brush = b.Background
brush.OutlineSettings.CornerRadii = { X = 8, Y = 8, Z = 8, W = 8 }
brush.OutlineSettings.RoundingType = 0                 -- fixed radius
brush.OutlineSettings.Width = 1
brush.OutlineSettings.Color.SpecifiedColor = outline
brush.TintColor.SpecifiedColor = { R = 1, G = 1, B = 1, A = 1 }
brush.DrawAs = 4                                       -- rounded box
b:SetBrushColor(fill)
```

Keep the tint white and give the fill to `SetBrushColor`. Then you can change the colour while the menu is open, e.g. for hover.
Change the other brush values only before the widget is shown.

**A key cap** is such a box without fill, radius 5, outline 1.5, with the key name inside.
**A switch** is a 52 x 30 box with radius 15 and a 22 x 22 box inside; `SetHorizontalAlignment(1)` or `(3)` moves the thumb.

## 5. Mouse and clicks

Lua can't attach a function directly to `OnClicked` of a button. Ask instead which box is under the mouse when it is pressed:

```lua
box:SetVisibility(0)                                   -- takes the mouse
label:SetVisibility(3)                                 -- visible, but lets the mouse through to the box

DCT.key("LEFT_MOUSE_BUTTON", function()
  if is_open and box:IsHovered() then on_click() end
end)
```

| Visibility | Meaning |
|---|---|
| 0 | Visible, takes the mouse |
| 1 | Gone, takes no space |
| 2 | Invisible, keeps its space |
| 3 | Visible, it and its children take no mouse. Right for text, prompts and HUD |
| 4 | Visible, only its children take the mouse. Right for the `UserWidget` of a menu |

For hover colours, look at `IsHovered()` in a timer of about 50 ms, and only call `SetBrushColor` when something changed.

A menu needs the cursor, and the game must not react to the keys:

```lua
local lib = DCT.object("/Script/UMG.Default__WidgetBlueprintLibrary")
local pc = DCT.player()
-- open
lib:SetInputMode_UIOnlyEx(pc, widget, 0, true)
pc.bShowMouseCursor = true
-- close
lib:SetInputMode_GameOnly(pc, true)
pc.bShowMouseCursor = false
```

- Don't open your menu while `pc.bShowMouseCursor` is already true. Then a menu of the game is open, and closing yours would
  take the mouse away from it.
- Every way out must give the mouse back: button, Esc and **errors**. Otherwise the player is stuck. `gameui.lua` closes the
  menu when one of your functions fails.
- A prompt or HUD needs none of this. Give it visibility 3.

## 6. Pitfalls

- **Loading a save destroys your widgets.** Forget all references in `DCT.on("map_loaded", ...)` and build again later. Never
  touch the old ones. `gameui.lua` builds the menu new each time it opens.
- An error in `DCT.every` stops that timer for good. Use `pcall` inside if it has to go on.
- Only call `SetText` and colour functions when the value changed, not on every tick.
- Wrap what is only looks in `pcall`, so that the menu still works, just plainer, after a game update.
- `DCT.key` also fires while the player types in a text field of the game. Pick a key that nobody types, and let players change it
  ([settings in `mod.json`](https://github.com/MajinBarx/DCTModKit#settings-for-players), type `key`).
- Changing values of the game from a menu is a different topic. Check `DCT.has_authority()` before you do it.

## 7. Adding a page to a menu of the game

You can also hang your widgets into an open menu of the game, where mouse and Esc already work. The Company menu is
`DCT.player().MyHUD.CompanyMenuWidget`. Use **its** `WidgetTree` as the outer object. Its frame has a list of entries on the left
(`Rail.ItemBox`) and a switcher with the pages (`Pages`).
[AI Platform Control](https://github.com/jcodog/dct-ai-platform) by JCoNet does this for a whole page with tabs, see
`PlatformProbe/company_panel.lua` there.

It is more work than an own window: the game rebuilds its menus, so check with `IsValid()` each time, put everything back when the
player leaves your page, and expect changes with every game update.

## Not covered yet

Text fields, sliders, icons, gamepad control and co-op. The game's finished elements such as `DCTStyledButton` exist as classes, but
creating them from a mod is untested.
