-- Example for gameui.lua: a menu in the look of the game. Changes nothing in the game.
local UI = require("gameui")
local cfg = DCT.config({ key = "HOME", lights = true, count = 3 })
UI.font_scale = tonumber(cfg.font_scale) or 1

local menu
menu = UI.menu({
  title = "Example menu", subtitle = "Built with gameui.lua", width = 640, height = 420,
  build = function(m)
    m:section("Settings")
    m:toggle("Lights", function() return cfg.lights end, function(v) cfg.lights = v end)
    m:stepper("Number", function() return cfg.count end,
      function(d) cfg.count = math.max(0, math.min(10, cfg.count + d)) end)
    m:button("Reset", "Secondary", function() cfg.lights, cfg.count = true, 3 end)
    m:button("Save", "Primary", function() DCT.save_config(cfg); DCT.log("saved"); menu:close() end)
  end,
})

-- For the log: what the game uses itself
local function report()
  local s, panels, buttons = UI.style(), 0, 0
  for _ in pairs(s.panels) do panels = panels + 1 end
  for _ in pairs(s.buttons) do buttons = buttons + 1 end
  DCT.log("style: %d panel kinds, %d button kinds, font %s", panels, buttons, tostring(UI.valid(s.font)))
  local prompt = DCT.find("DCTInteractionPromptWidget")
  if prompt and UI.valid(prompt.ActionText) then
    local f = prompt.ActionText.Font
    DCT.log("prompt of the game: size %s, typeface %s", tostring(f.Size), DCT.value(f.TypefaceFontName))
  end
end

DCT.key(cfg.key, function()
  if menu:is_open() then menu:close(); return end
  if menu:open() then pcall(report) end
end)
