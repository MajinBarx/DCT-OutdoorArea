-- Small toolkit for menus and prompts in the look of DataCenter Tycoon. Copy this file into your mod.
-- Everything is built from UMG widgets at runtime. Colours, fonts and sizes come from the game's own style asset.
-- Guide: docs/ingame-ui.md
local UI = {}

-- Enum values, the same names as in the engine
local VISIBLE, COLLAPSED, NO_MOUSE, NO_MOUSE_SELF = 0, 1, 3, 4   -- ESlateVisibility
local LEFT, CENTER, RIGHT = 1, 2, 3                              -- EHorizontalAlignment (CENTER also vertically)
local ROUNDED_BOX, FIXED_RADIUS = 4, 0                           -- ESlateBrushDrawType, ESlateBrushRoundingType
UI.PANEL = { Window = 0, Card = 1, Inset = 2, Highlight = 3, Gold = 4, Lab = 5, Success = 6, Bar = 7, Hud = 8 }
UI.BUTTON = { Primary = 0, Secondary = 1, Tab = 2, Lab = 3, Success = 4, Danger = 5, Ghost = 6, Segment = 7 }

local function valid(o)
  if o == nil then return false end
  local ok, r = pcall(function() return o:IsValid() end)
  return ok and r == true
end
UI.valid = valid

local warned = {}
local function optional(what, fn)                        -- looks only: without it, the menu is plainer but works
  local ok, r = pcall(fn)
  if ok then return r end
  if not warned[what] then warned[what] = true; DCT.warn("%s: %s", what, tostring(r)) end
end

-- Style ------------------------------------------------------------------------------

local function rgba(r, g, b, a) return { R = r, G = g, B = b, A = a or 1 } end
local function copy(c) return rgba(c.R, c.G, c.B, c.A) end

-- Fallbacks: values of game build 27358307
local COLORS = {
  Text = rgba(0.888, 0.922, 1), TextSubtle = rgba(0.402, 0.491, 0.645), TextMuted = rgba(0.238, 0.296, 0.413),
  TextOnBright = rgba(0.0012, 0.0044, 0.013), Accent = rgba(0.003, 0.231, 1), AccentBright = rgba(0.051, 0.515, 1),
  Success = rgba(0.034, 0.651, 0.188), Warning = rgba(1, 0.552, 0.047), Danger = rgba(1, 0.156, 0.156),
  Money = rgba(0.051, 0.831, 0.352), Backdrop = rgba(0.0006, 0.0024, 0.007, 0.59),
  InputFill = rgba(0.0024, 0.007, 0.0212, 0.94), InputOutline = rgba(0.0273, 0.107, 0.3231, 0.86),
}
local SIZES = {
  CornerRadius = 12, SmallCornerRadius = 8, ChipRadius = 6, SpaceM = 12, SpaceL = 16, SpaceXL = 24, CardPadding = 20,
  ControlHeight = 44, ControlHeightSmall = 34, KeyCapHeight = 26, SettingRowMinHeight = 52,
  BodySize = 17, SmallSize = 15, CaptionSize = 13, PageTitleSize = 24,
}
UI.font_scale = 1                                        -- for all text of this mod
local style

function UI.style()
  if style then return style end
  local s = { panels = {}, buttons = {} }
  local asset = DCT.object("/Game/DCT/UI/DA_DCT_UIStyle.DA_DCT_UIStyle")
  for k, v in pairs(COLORS) do s[k] = optional("style " .. k, function() return copy(asset[k]) end) or v end
  for k, v in pairs(SIZES) do
    local n = optional("style " .. k, function() return asset[k] end)
    s[k] = type(n) == "number" and n or v
  end
  -- Two maps: kind -> struct of colours
  optional("style Panels", function()
    asset.Panels:ForEach(function(k, v)
      local p = v:get()
      s.panels[k:get()] = { fill = copy(p.Fill), outline = copy(p.Outline), width = p.OutlineWidth }
    end)
  end)
  optional("style Buttons", function()
    asset.Buttons:ForEach(function(k, v)
      local b = v:get()
      s.buttons[k:get()] = { fill = copy(b.Fill), hover = copy(b.FillHovered), outline = copy(b.Outline), text = copy(b.Text) }
    end)
  end)
  s.font = optional("font", function() return valid(asset.UIFont) and asset.UIFont or nil end)
    or DCT.object("/Game/DCT/UI/Fonts/F_DCT_UI.F_DCT_UI")
  style = s
  return s
end

local function panel_style(kind)
  local s = UI.style()
  return s.panels[UI.PANEL[kind]] or { fill = rgba(0.0018, 0.0056, 0.0137, 0.96), outline = s.InputOutline, width = 1 }
end

local function button_style(kind)
  local s = UI.style()
  if s.buttons[UI.BUTTON[kind]] then return s.buttons[UI.BUTTON[kind]] end
  if kind == "Primary" then return { fill = s.Accent, hover = s.AccentBright, outline = s.AccentBright, text = s.Text } end
  return { fill = s.InputFill, hover = rgba(0.006, 0.03, 0.09), outline = s.InputOutline, text = s.Text }
end

-- Widgets ----------------------------------------------------------------------------

local count = 0
local function new(class, outer)
  count = count + 1
  local o = StaticConstructObject(StaticFindObject("/Script/UMG." .. class), outer, FName(DCT.mod.id .. "_" .. class .. count))
  if not valid(o) then error("could not create " .. class, 0) end
  return o
end

local function pad(l, t, r, b) return { Left = l, Top = t or l, Right = r or l, Bottom = b or t or l } end
local function ink(c) return { SpecifiedColor = c, ColorUseRule = 0 } end

-- Text. Set the font before the widget is shown: later changes of t.Font have no effect on screen.
function UI.text(tree, value, size, color, face)
  local s, t = UI.style(), new("TextBlock", tree)
  optional("font", function()
    if valid(s.font) then
      t.Font.FontObject = s.font
      t.Font.TypefaceFontName = FName(face or "Regular")
    end
    t.Font.Size = size * UI.font_scale
  end)
  t:SetText(FText(value))
  t:SetColorAndOpacity(ink(color))
  t:SetVisibility(NO_MOUSE)                              -- the box behind the text takes the mouse
  return t
end

-- Rounded box. The fill is the brush colour, so SetBrushColor can change it at any time, e.g. for hover.
function UI.box(tree, fill, outline, radius, width, padding)
  local b = new("Border", tree)
  optional("rounded box", function()
    local brush = b.Background
    brush.OutlineSettings.CornerRadii = { X = radius, Y = radius, Z = radius, W = radius }
    brush.OutlineSettings.RoundingType = FIXED_RADIUS
    brush.OutlineSettings.Width = width
    brush.OutlineSettings.Color.SpecifiedColor = outline
    brush.TintColor.SpecifiedColor = rgba(1, 1, 1)
    brush.DrawAs = ROUNDED_BOX
  end)
  b:SetBrushColor(fill)
  b:SetPadding(padding)
  return b
end

local function sized(tree, child, width, height)
  local b = new("SizeBox", tree)
  if width then b:SetWidthOverride(width) end
  if height then b:SetHeightOverride(height) end
  b:SetContent(child)
  return b
end

local function add_row(row, child, left, fill)           -- fill: takes the free width
  local slot = row:AddChildToHorizontalBox(child)
  slot:SetPadding(pad(left or 0, 0, 0, 0))
  slot:SetVerticalAlignment(CENTER)
  if fill then slot:SetSize({ SizeRule = 1, Value = 1 }) end
  return slot
end

-- Menu -------------------------------------------------------------------------------
-- local menu = UI.menu({ title = "...", subtitle = "...", width = 640, height = 420, build = function(m) ... end })
-- In build: m:section(text), m:toggle(label, get, set), m:stepper(label, get, change), m:button(label, kind, fn)

local Menu = {}
Menu.__index = Menu
local open_menu, owner_of_input

function UI.menu(opts) return setmetatable({ opts = opts, controls = {} }, Menu) end

function Menu:is_open() return open_menu == self end

function Menu:button_at(parent_add, label, kind, fn, height)
  local s, b = UI.style(), button_style(kind)
  local text = UI.text(self.tree, label, s.SmallSize, b.text, "SemiBold")
  local box = UI.box(self.tree, b.fill, b.outline, s.SmallCornerRadius, 1, pad(16, 0))
  box:SetVerticalAlignment(CENTER)
  box:SetHorizontalAlignment(CENTER)
  box:SetContent(text)
  box:SetVisibility(VISIBLE)                             -- takes the mouse, needed for IsHovered
  parent_add(sized(self.tree, box, nil, height or s.ControlHeight))
  local c = { box = box, text = text, fn = fn, fill = b.fill, hover = b.hover }
  self.controls[#self.controls + 1] = c
  return c
end

function Menu:section(title)
  local s = UI.style()
  self.list:AddChild(UI.text(self.tree, title:upper(), s.CaptionSize, s.TextMuted, "SemiBold"))
end

function Menu:row(label)                                 -- a card with a label, returns its line for the controls
  local s, p = UI.style(), panel_style("Card")
  local line = new("HorizontalBox", self.tree)
  add_row(line, UI.text(self.tree, label, s.BodySize, s.Text, "Regular"), 0, true)
  local card = UI.box(self.tree, p.fill, p.outline, s.SmallCornerRadius, p.width, pad(s.SpaceL, 0))
  card:SetVerticalAlignment(CENTER)
  card:SetContent(line)
  local gap = new("Border", self.tree)                   -- space between two rows
  gap:SetBrushColor(rgba(0, 0, 0, 0))
  gap:SetPadding(pad(0, 4, s.SpaceM, 4))
  gap:SetContent(sized(self.tree, card, nil, s.SettingRowMinHeight))
  self.list:AddChild(gap)
  return line
end

function Menu:toggle(label, get, set)
  local s, line = UI.style(), self:row(label)
  local thumb = UI.box(self.tree, s.Text, s.Text, 11, 0, pad(0))
  local track = UI.box(self.tree, s.InputFill, s.InputOutline, 15, 1, pad(4, 0))
  track:SetVerticalAlignment(CENTER)
  track:SetContent(sized(self.tree, thumb, 22, 22))
  track:SetVisibility(VISIBLE)
  add_row(line, sized(self.tree, track, 52, 30), s.SpaceM)
  local c = { box = track, fn = function() set(not get()) end }
  function c.update()
    local on = get() and true or false
    if on == c.on then return end
    c.on = on
    c.fill, c.hover, c.state = on and s.Accent or s.InputFill, on and s.AccentBright or button_style("Secondary").hover, nil
    track:SetHorizontalAlignment(on and RIGHT or LEFT)
  end
  self.controls[#self.controls + 1] = c
end

function Menu:stepper(label, get, change)                -- get() returns the text, change(-1 or 1) the next value
  local s, line = UI.style(), self:row(label)
  local function at(w) add_row(line, w, 8) end
  self:button_at(at, "-", "Secondary", function() change(-1) end, s.ControlHeightSmall)
  local value = UI.text(self.tree, "", s.BodySize, s.Text, "SemiBold")
  at(value)
  local plus = self:button_at(at, "+", "Secondary", function() change(1) end, s.ControlHeightSmall)
  function plus.update()
    local v = tostring(get())
    if v ~= plus.value then plus.value = v; value:SetText(FText(v)) end
  end
end

function Menu:button(label, kind, fn)
  return self:button_at(function(w) add_row(self.footer, w, 8) end, label, kind or "Secondary", fn)
end

function Menu:build(pc)
  local s, p, o = UI.style(), panel_style("Window"), self.opts
  self.controls = {}
  local w = new("UserWidget", pc)
  local tree = new("WidgetTree", w)
  w.WidgetTree, self.tree = tree, tree
  local canvas = new("CanvasPanel", tree)
  tree.RootWidget = canvas

  local shade = new("Border", tree)                      -- dark layer over the whole screen
  shade:SetBrushColor(s.Backdrop)
  local slot = canvas:AddChildToCanvas(shade)
  slot:SetAnchors({ Minimum = { X = 0, Y = 0 }, Maximum = { X = 1, Y = 1 } })
  slot:SetOffsets(pad(0))

  local column = new("VerticalBox", tree)
  local window = UI.box(tree, p.fill, p.outline, s.CornerRadius, p.width, pad(s.SpaceXL))
  window:SetContent(column)
  slot = canvas:AddChildToCanvas(sized(tree, window, o.width or 640, o.height or 420))
  slot:SetAnchors({ Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } })
  slot:SetAlignment({ X = 0.5, Y = 0.5 })
  slot:SetAutoSize(true)

  local head, titles = new("HorizontalBox", tree), new("VerticalBox", tree)
  titles:AddChildToVerticalBox(UI.text(tree, o.title, s.PageTitleSize, s.Text, "Bold"))
  if o.subtitle then titles:AddChildToVerticalBox(UI.text(tree, o.subtitle, s.SmallSize, s.TextSubtle, "Regular")) end
  add_row(head, titles, 0, true)
  column:AddChildToVerticalBox(head)
  self:button_at(function(b) add_row(head, b, 8) end, "X", "Ghost", function() self:close() end, s.ControlHeightSmall)

  self.list = new("ScrollBox", tree)
  slot = column:AddChildToVerticalBox(self.list)
  slot:SetSize({ SizeRule = 1, Value = 1 })
  slot:SetPadding(pad(0, s.SpaceL))
  self.footer = new("HorizontalBox", tree)
  slot = column:AddChildToVerticalBox(self.footer)
  slot:SetHorizontalAlignment(RIGHT)

  o.build(self)
  self:paint()
  return w
end

function Menu:paint()
  for _, c in ipairs(self.controls) do
    if c.update then c.update() end
    if c.fill and valid(c.box) then
      local state = c.box:IsHovered() and "hover" or "fill"
      if state ~= c.state then c.state = state; c.box:SetBrushColor(c[state]) end
    end
  end
end

local function library() return DCT.object("/Script/UMG.Default__WidgetBlueprintLibrary") end

local function mouse(pc, on, widget)
  if on then library():SetInputMode_UIOnlyEx(pc, widget, 0, true) -- 0: the mouse is not locked to the window
  else library():SetInputMode_GameOnly(pc, true) end
  pc.bShowMouseCursor = on
end

-- Returns false when there is no player, or when a menu of the game (or of another mod) already shows the mouse.
function Menu:open()
  if open_menu then return false end
  local pc = DCT.player()
  if not valid(pc) or pc.bShowMouseCursor then return false end
  self.widget = self:build(pc)                           -- new each time: never keeps widgets of an old world
  self.widget.bIsFocusable = true
  self.widget:SetVisibility(NO_MOUSE_SELF)
  self.widget:AddToViewport(50)
  open_menu, owner_of_input = self, pc
  local ok, e = pcall(mouse, pc, true, self.widget)
  if not ok then self:close(); error(e, 0) end
  return true
end

function Menu:close()
  if open_menu ~= self then return end
  open_menu = nil
  if valid(self.widget) then self.widget:RemoveFromParent() end
  self.widget, self.controls = nil, {}
  if valid(owner_of_input) then mouse(owner_of_input, false) end
  owner_of_input = nil
end

-- One click, one timer for all menus of the mod
local function guarded(fn)
  return function()
    if not open_menu then return end
    local ok, e = pcall(fn, open_menu)
    if not ok then
      DCT.warn("menu closed: %s", tostring(e))
      if open_menu then pcall(open_menu.close, open_menu) end
    end
  end
end

DCT.key("LEFT_MOUSE_BUTTON", guarded(function(menu)
  for _, c in ipairs(menu.controls) do
    if c.fn and valid(c.box) and c.box:IsHovered() then
      c.fn()
      if open_menu == menu then menu:paint() end
      return
    end
  end
end))
DCT.key("ESCAPE", guarded(function(menu) menu:close() end))
DCT.every(50, guarded(function(menu) menu:paint() end))

-- A loaded map has destroyed the widgets. Forget them, and give the keyboard back to the game once it is ready.
local lost = false
DCT.on("map_loaded", function()
  lost = lost or open_menu ~= nil
  open_menu, owner_of_input = nil, nil
end)
DCT.on("game_ready", function()
  if not lost then return end
  lost = false
  local pc = DCT.player()
  if valid(pc) and not pc.bShowMouseCursor then library():SetInputMode_GameOnly(pc, true) end
end)

return UI
