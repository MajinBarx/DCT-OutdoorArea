-- A second water main and a second sewer at the back fence of the yard. The ones in the hall stay.
--
-- The game saves cables to its own water main and sewer by their names in the map. An object that a mod spawns gets
-- another name every time, so its cables would be lost on loading. So both are new buildables (buildables/mains.json,
-- copies of the water and drain repeater) whose build definition places the game's own water main or sewer: the
-- game then saves them like anything that was built, with their cables. The mod places them once after the purchase,
-- for free. They can't be built from the menu (unlocked at level 99); the game checks that level for the mod's own
-- request too ("Requires level 99", seen in game 2026-12-16), so it is lowered for that one request.
local Mains = {}

Mains.LIST = {
  -- x, y: the places the game accepts on its grid, with yaw 180 (facing the hall like theirs). The grid goes by the
  -- object's own size, so the two differ (tried in game, 2026-12-16).
  { id = "OutdoorWaterMain", class = "/Script/AITycoon.DCTWaterMain", x = 2890, y = 1112.5 },
  { id = "OutdoorSewer", class = "/Script/AITycoon.DCTSewer", x = 2892.5, y = 912.5 },
}
Mains.MARK = "Mod_OutdoorArea_Mains"
-- The office's network hub: the same idea, with the game's network hub. The build checks refuse it on the ops screen's
-- console (not on the grid, not on the ground, space blocked), so it is spawned there and handed to the build manager.
Mains.HUB = { id = "OfficeNetworkHub", class = "/Script/AITycoon.DCTNetworkHub" }
Mains.BACK = { x1 = 2895, x2 = 2912, y1 = 830, y2 = 1195, z2 = 260 }   -- a wall behind both, in front of the fence
local GRID_MODE = 1
local KSL = "/Script/Engine.Default__KismetSystemLibrary"
local PROGRESSION = "/Game/DCT/Data/DA_DCT_Progression.DA_DCT_Progression"

-- Also false for an object that was destroyed: IsValid() still accepts those for up to a minute.
local function valid(o) return o ~= nil and DCT.valid(o) == true end

-- Points the build definitions at the game's water main and sewer, and lets them stand outside the build zone.
-- The ModKit may make the definitions anew (when the build catalog loads again), so this runs again and again.
-- Returns how many definitions are ready.
function Mains.prepare(list)
  if not DCT.buildable then return 0 end
  local ksl = StaticFindObject(KSL)
  if not valid(ksl) then return 0 end
  local n = 0
  for _, m in ipairs(list or Mains.LIST) do
    local def = DCT.buildable(m.id)
    local class = StaticFindObject(m.class)
    if def and valid(class) then
      local now = ksl:Conv_SoftClassReferenceToClass(def.ActorClass)
      if not (valid(now) and now:GetFullName() == class:GetFullName()) then
        local soft = ksl:Conv_ClassToSoftClassReference(class)
        local back = ksl:Conv_SoftClassReferenceToClass(soft)
        -- Check before writing: a wrong value in a soft reference could crash the game.
        if not (valid(back) and back:GetFullName() == class:GetFullName()) then error("no reference to " .. m.class, 0) end
        def.ActorClass = soft
        DCT.log("%s places %s", m.id, m.class)
      end
      if DCT.get(def, "Placement.bIgnoreZones") ~= true then DCT.set(def, "Placement.bIgnoreZones", true) end
      n = n + 1
    end
  end
  return n
end

function Mains.placed(m)
  local list = DCT.placed and DCT.placed(m.id) or {}
  return #list
end

-- The unlock row of a build definition, or nil.
local function unlock_row(def)
  local ksl, prog = StaticFindObject(KSL), StaticFindObject(PROGRESSION)
  local ok, row = pcall(function()
    local rows = prog.BuildableUnlocks
    for i = 1, #rows do
      local o = ksl:Conv_SoftObjectReferenceToObject(rows[i].Definition)
      if valid(o) and o:GetFullName() == def:GetFullName() then return rows[i] end
    end
  end)
  return ok and row or nil
end

-- Runs fn while the game lets the host build def from any distance and at any level. The game only builds within 8 m
-- of the player (BaquBuildSettings.MaxBuildDistance, read on every request), and the mod's own buildables are unlocked
-- at level 99 so that nobody builds them from the menu.
function Mains.unlocked(def, fn)
  local s = StaticFindObject("/Script/BaquBuild.Default__BaquBuildSettings")
  local was = valid(s) and s.MaxBuildDistance
  if was then s.MaxBuildDistance = 1000000 end
  local row = unlock_row(def)
  local level = row and row.Level
  if level then row.Level = 1 end
  local ok, e = pcall(fn)
  if level then row.Level = level end
  if was then s.MaxBuildDistance = was end
  if not ok then error(e, 0) end
end

-- Host only: asks the game to place m at x, y, turned by yaw (0 or 180), for free and from any distance.
function Mains.request(pc, m, x, y, yaw)
  local def = DCT.buildable(m.id)
  if not def then error(m.id .. " is not ready", 0) end
  local builder = pc:GetBuilder()
  local rot = yaw == 180 and { X = 0, Y = 0, Z = 1, W = 0 } or { X = 0, Y = 0, Z = 0, W = 1 }
  Mains.unlocked(def, function()
    builder:ServerRequestPlace(def, { Rotation = rot, Translation = { X = x, Y = y, Z = 0.6 }, Scale3D = { X = 1, Y = 1, Z = 1 } },
      GRID_MODE, nil, nil, 0)
  end)
end

-- What the mod places can't be sold (also not by "Sell all", which leaves what isn't removable) and can't be moved:
-- the wall connections, the yard's water main and sewer, the office's hub. Returns how many definitions are ready.
function Mains.protect(ids)
  local n = 0
  for _, id in ipairs(ids) do
    local def = DCT.buildable and DCT.buildable(id)
    if def then
      if def.bRemovable ~= false then def.bRemovable = false end
      if def.bMovable ~= false then def.bMovable = false end
      if DCT.get(def, "Placement.bIgnoreZones") ~= true then DCT.set(def, "Placement.bIgnoreZones", true) end
      n = n + 1
    end
  end
  return n
end

-- Host only: spawns m at x, y, z, turned by yaw, and registers it with the build manager as a built m, for free. The
-- game then saves it like anything built, cables included.
function Mains.register(world, m, x, y, z, yaw)
  local def = DCT.buildable(m.id)
  if not def then error(m.id .. " is not ready", 0) end
  local manager
  for _, a in ipairs(DCT.find_all("BaquBuildManager")) do if valid(a) then manager = a end end
  if not manager then error("no build manager", 0) end
  local a = world:SpawnActor(StaticFindObject(m.class), { X = x, Y = y, Z = z }, { Pitch = 0, Yaw = yaw, Roll = 0 })
  if not valid(a) then error("could not create " .. m.class, 0) end
  local ok, e = pcall(function() manager:RegisterExistingActor(a, def, nil, 0) end)
  if not ok then a:K2_DestroyActor(); error(e, 0) end
  return a
end

-- Host only: asks the game to place the missing yard mains. Returns how many were asked for.
function Mains.place(pc)
  local n = 0
  for _, m in ipairs(Mains.LIST) do
    if Mains.placed(m) == 0 then Mains.request(pc, m, m.x, m.y, 180); n = n + 1 end
  end
  return n
end

-- The game keeps one water budget, on its own water main: it counts the coolers on both mains there (seen in game,
-- 2026-12-16: the hall's main counted a cooler that only hangs on the yard's main), and the yard's main stays at
-- 0 L/min and shows CLOSED. Host only: shows the same budget on the yard's main. Clients get it by replication.
local BUDGET = { "WantedLPerMin", "BudgetLPerMin", "Pressure", "Coolers", "TowerCoolers", "StoppedTowerCoolers",
  "WornTowerCoolers" }
function Mains.mirror()
  local game, ours = nil, {}
  for _, a in ipairs(DCT.placed and DCT.placed("OutdoorWaterMain") or {}) do ours[#ours + 1] = a end
  if #ours == 0 then return 0 end
  for _, a in ipairs(DCT.find_all("DCTWaterMain")) do
    local mine = false
    for _, o in ipairs(ours) do if o == a or (valid(o) and o:GetFullName() == a:GetFullName()) then mine = true end end
    if not mine and valid(a) then game = a end
  end
  if not game then return 0 end
  local from = game.Budget
  for _, o in ipairs(ours) do
    if valid(o) then
      local to, changed = o.Budget, false
      for _, k in ipairs(BUDGET) do
        if to[k] ~= from[k] then to[k] = from[k]; changed = true end
      end
      if changed then pcall(function() o:OnRep_Budget() end) end
    end
  end
  return #ours
end

return Mains
