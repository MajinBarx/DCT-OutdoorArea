-- Connections through the east wall: 8 power sockets right of the ops screen, and 6 water and 6 drain connections
-- right of the hall's sewer.
--
-- Each connection is a repeater of the game ("In at the back, out at the front"), placed with the game's own build call
-- in the yard against the wall. Since 0.7.2 it is built as one of the mod's own buildables (buildables/mains.json),
-- a copy of the game's repeater that can't be sold or moved; older ones are switched over to it (Sockets.adopt). The mod hides its box and moves its two sockets onto the two faces of the
-- wall. The game saves the repeaters like anything else that was built; the moved sockets are not saved, so they are
-- moved again whenever a repeater starts (also while a save loads).
local Sockets = {}
local Mains = require("mains")

Sockets.X = 1062.5           -- the repeaters, on the 25 cm grid outside the hall (measured in game, 2026-12-16)
Sockets.STEP = 25
Sockets.HEIGHT = 40          -- of a socket above the floor
Sockets.HALL = 997           -- x of the sockets on the hall side, 3 cm in front of the hall's inner face
Sockets.YARD = 1036          -- x of the sockets on the yard side, 3 cm in front of the yard's outer wall
Sockets.INSIDE = 1015        -- x of the middle of the east wall
local GRID_MODE = 1          -- EBaquPlacementMode::Grid

-- The kinds of connections. `hall` and `yard` name the components that go to that face of the wall.
-- Everything comes from the yard: power, water from the yard's water main or a CDU there, and the drain lines of the
-- hall go to the yard's sewer. A repeater has its input on the side of the source, and for drain lines the source
-- is the sewer (read from the game, 2026-12-16: a drain repeater's input mark sits on its output socket, it pumps the
-- other way). So all inputs face the yard. Until 2026-12-16 water and drain faced the hall's main and sewer.
Sockets.GROUPS = {
  { kind = "power", part = "PowerRepeater", id = "WallPowerSocket", class = "DCTPowerRepeater", y1 = 12.5, count = 8,   -- right of the ops screen
    mark = "Mod_OutdoorArea_Sockets", hall = { "CablePort", "OutputMark" }, yard = { "InputPort", "InputMark" } },
  { kind = "water", part = "WaterRepeater", id = "WallWaterSocket", class = "DCTWaterRepeater", y1 = 612.5, count = 6,  -- right of the sewer
    mark = "Mod_OutdoorArea_Water", hall = { "CablePort", "OutputMark" }, yard = { "InputPort", "InputMark" } },
  { kind = "drain", part = "DrainRepeater", id = "WallDrainSocket", class = "DCTDrainRepeater", y1 = 787.5, count = 6,
    mark = "Mod_OutdoorArea_Drain", hall = { "CablePort", "InputMark" }, yard = { "InputPort", "OutputMark" } },
}
-- 8 power sockets through the office's east wall, south of its door: inputs outside, outputs in the office. The game
-- does not build there (see mains.lua), so they are spawned and registered with the build manager, for free. Not one of
-- the hall's groups (Sockets.fitting leaves it out).
Sockets.OFFICE = { kind = "power", part = "PowerRepeater", id = "WallPowerSocket", class = "DCTPowerRepeater", y1 = -837.5, count = 8,
  mark = "Mod_OutdoorArea_OfficeSockets", hall = { "CablePort", "OutputMark" }, yard = { "InputPort", "InputMark" },
  x = -4540, hall_x = -4553, yard_x = -4527, inside = -4540, office = true }
Sockets.GROUPS[#Sockets.GROUPS + 1] = Sockets.OFFICE
-- Each group has its wall: x of the repeaters, x of the sockets on the inner (hall_x) and outer (yard_x) face, and the
-- middle of the wall (inside). The hall's groups share the east wall.
for _, g in ipairs(Sockets.GROUPS) do
  g.y2 = g.y1 + (g.count - 1) * Sockets.STEP
  g.x, g.hall_x, g.yard_x, g.inside = g.x or Sockets.X, g.hall_x or Sockets.HALL, g.yard_x or Sockets.YARD,
    g.inside or Sockets.INSIDE
end

-- What of a repeater stays visible: only its two sockets with their marks. The game switches the status light on
-- and off by itself (seen in game, 2026-12-16), so the body is also hidden in game, which it leaves alone, and moved
-- into the middle of the wall.
local BODY = { ArtMesh = true, StatusLed = true, StatusText = true, ScreenBezel = true, Screen = true, Box = true,
  Lid = true, StackCollar = true, AlarmLight = true, WorkEffect = true, HeatEffect = true }

-- Also false for an object that was destroyed: IsValid() still accepts those for up to a minute.
local function valid(o) return o ~= nil and DCT.valid(o) == true end

-- The groups that fit on the east wall of a hall whose wall ends at y = wall_end (the smaller halls are shorter).
function Sockets.fitting(wall_end)
  local list = {}
  for _, g in ipairs(Sockets.GROUPS) do
    if not g.office and (not wall_end or g.y2 + Sockets.STEP + 30 <= wall_end) then list[#list + 1] = g end
  end
  return list
end

-- The group and the index of the place a repeater stands on, or nil if it is not one of ours.
function Sockets.index(actor)
  local ok, name = pcall(function() return actor:GetClass():GetFName():ToString() end)
  if not ok then return nil end
  local p
  for _, g in ipairs(Sockets.GROUPS) do
    if name:find(g.part, 1, true) then
      p = p or actor:K2_GetActorLocation()
      if math.abs(p.X - g.x) <= 1 then
        local i = (p.Y - g.y1) / Sockets.STEP
        local k = math.floor(i + 0.5)
        if math.abs(i - k) * Sockets.STEP <= 1 and k >= 0 and k < g.count then return g, k + 1 end
      end
    end
  end
end

local function put(c, g, x, yaw)
  c:K2_SetRelativeLocation({ X = x - g.x, Y = 0, Z = Sockets.HEIGHT }, false, {}, false)
  c:K2_SetRelativeRotation({ Pitch = 0, Yaw = yaw, Roll = 0 }, false, {}, false)
end

-- Hides the box and moves the sockets through the wall. Returns true for a repeater of ours.
function Sockets.dress(actor)
  local g = Sockets.index(actor)
  if not g then return false end
  local root = actor:K2_GetRootComponent()
  for i = 0, root:GetNumChildrenComponents() - 1 do
    local c = root:GetChildComponent(i)
    if valid(c) and BODY[c:GetFName():ToString()] then
      c:SetVisibility(false, true)
      c:SetHiddenInGame(true, true)
      pcall(function() c:SetCollisionEnabled(0) end)
      local l = c.RelativeLocation
      c:K2_SetRelativeLocation({ X = g.inside - g.x, Y = 0, Z = l.Z }, false, {}, false)
    end
  end
  for _, n in ipairs(g.yard) do put(actor[n], g, g.yard_x, 0) end      -- faces the yard (or the office's grounds)
  for _, n in ipairs(g.hall) do put(actor[n], g, g.hall_x, 180) end    -- faces the hall (or into the office)
  return true
end

function Sockets.dressed(actor)
  local g = Sockets.index(actor)
  local ok, done = pcall(function()
    return math.abs(actor[g.yard[1]]:K2_GetComponentLocation().X - g.yard_x) < 1 and actor.StatusLed.bHiddenInGame
  end)
  return ok and done == true
end

-- Our repeaters of one group, by place: { [1] = actor, ... }.
function Sockets.find(g)
  local found = {}
  for _, a in ipairs(DCT.find_all(g.class)) do
    if valid(a) then
      local h, i = Sockets.index(a)
      if h == g then found[i] = a end
    end
  end
  return found
end

function Sockets.count(g)
  local n = 0
  for _ in pairs(Sockets.find(g)) do n = n + 1 end
  return n
end

-- The mod's own buildables of the connections (each id once).
function Sockets.ids()
  local ids, seen = {}, {}
  for _, g in ipairs(Sockets.GROUPS) do
    if not seen[g.id] then seen[g.id] = true; ids[#ids + 1] = g.id end
  end
  return ids
end

-- The definition the connections of a group are built as, or nil while the ModKit has not made it yet.
function Sockets.def(g)
  return DCT.buildable and DCT.buildable(g.id) or nil
end

function Sockets.ready()
  for _, g in ipairs(Sockets.GROUPS) do if not Sockets.def(g) then return false end end
  return true
end

-- Host only: asks the game to build the repeaters of a group that are missing, like the player would in grid mode.
-- They cost the game's normal price. Returns how many were asked for.
function Sockets.place(pc, g)
  local def = Sockets.def(g)
  if not def then error(g.id .. " is not ready", 0) end
  local builder = pc:GetBuilder()
  local have, sent = Sockets.find(g), 0
  Mains.unlocked(def, function()
    for i = 1, g.count do
      if not have[i] then
        builder:ServerRequestPlace(def, { Rotation = { X = 0, Y = 0, Z = 0, W = 1 },
          Translation = { X = g.x, Y = g.y1 + (i - 1) * Sockets.STEP, Z = 0.6 }, Scale3D = { X = 1, Y = 1, Z = 1 } },
          GRID_MODE, nil, nil, 0)
        sent = sent + 1
      end
    end
  end)
  return sent
end

-- Host only: spawns the missing repeaters of a group at their places on a floor at z and registers them with the build
-- manager as built, for free, so the game saves them with their cables. Returns how many.
function Sockets.register(world, g, z)
  local def = Sockets.def(g)
  if not def then error(g.id .. " is not ready", 0) end
  local ksl = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
  local cls = ksl:Conv_SoftClassReferenceToClass(def.ActorClass)
  if not valid(cls) then error("no class for the " .. g.part, 0) end
  local manager
  for _, a in ipairs(DCT.find_all("BaquBuildManager")) do if valid(a) then manager = a end end
  if not manager then error("no build manager", 0) end
  local have, n = Sockets.find(g), 0
  for i = 1, g.count do
    if not have[i] then
      local a = world:SpawnActor(cls, { X = g.x, Y = g.y1 + (i - 1) * Sockets.STEP, Z = z }, { Pitch = 0, Yaw = 0, Roll = 0 })
      if not valid(a) then error("could not create the " .. g.part, 0) end
      local ok, e = pcall(function() manager:RegisterExistingActor(a, def, nil, 0) end)
      if not ok then a:K2_DestroyActor(); error(e, 0) end
      Sockets.dress(a)
      n = n + 1
    end
  end
  return n
end

-- Host only: connections from before 0.7.2 were built as the game's own repeaters, which can be sold. The build manager
-- keeps a definition with each built thing; for ours it is switched to the mod's own buildable, so the game saves them
-- as that from now on, with their cables. Returns how many were switched and how many would not take it.
function Sockets.adopt(manager)
  local mine, switched, failed = {}, 0, 0
  for _, g in ipairs(Sockets.GROUPS) do
    local def = Sockets.def(g)
    if def then mine[g] = def end
  end
  manager.Placed:ForEach(function(_, e)
    local entry = e:get()
    local actor = entry.Actor
    if not valid(actor) then return end
    local g = Sockets.index(actor)
    local def = g and mine[g]
    if not def then return end
    local now = entry.Definition
    if valid(now) and now:GetFullName() == def:GetFullName() then return end
    entry.Definition = def
    local back = entry.Definition
    if valid(back) and back:GetFullName() == def:GetFullName() then switched = switched + 1 else failed = failed + 1 end
  end)
  return switched, failed
end

return Sockets
