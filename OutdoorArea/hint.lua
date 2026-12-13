-- One line of text near the bottom of the screen, built from UMG widgets.
local Hint = {}
local widget, text, shown, n = nil, nil, nil, 0

local function valid(o)
  if o == nil then return false end
  local ok, r = pcall(function() return o:IsValid() end)
  return ok and r == true
end

local function new(class, outer)
  n = n + 1
  local o = StaticConstructObject(StaticFindObject("/Script/UMG." .. class), outer, FName("OutdoorArea_" .. class .. n))
  if not valid(o) then error("could not create " .. class, 0) end
  return o
end

local function build(owner)
  widget = new("UserWidget", owner)
  local tree = new("WidgetTree", widget); widget.WidgetTree = tree
  local canvas = new("CanvasPanel", tree); tree.RootWidget = canvas
  local border = new("Border", tree)
  border:SetBrushColor({ R = 0.015, G = 0.02, B = 0.035, A = 0.9 })
  border:SetPadding({ Left = 20, Top = 12, Right = 20, Bottom = 12 })
  local slot = canvas:AddChildToCanvas(border)
  slot:SetAnchors({ Minimum = { X = 0.5, Y = 0.72 }, Maximum = { X = 0.5, Y = 0.72 } })
  slot:SetAlignment({ X = 0.5, Y = 0.5 })
  slot:SetAutoSize(true)
  text = new("TextBlock", tree)
  border:SetContent(text)
  widget:AddToViewport(900)
  DCT.log("hint created")
end

-- The widget belongs to one world: forget it, untouched, when another one is loaded.
function Hint.reset() widget, text, shown = nil, nil, nil end

function Hint.show(owner, msg)
  if msg == shown then return end
  if msg == nil then
    shown = nil
    if valid(widget) then widget:SetVisibility(1) end
    return
  end
  if not valid(widget) or not valid(text) then build(owner) end
  text:SetText(FText(msg))
  widget:SetVisibility(3) -- visible, takes no mouse input
  shown = msg
end

return Hint
