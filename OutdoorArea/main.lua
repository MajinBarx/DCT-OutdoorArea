-- Outdoor Area: a yard behind the east wall, for power equipment.
--
-- Measured 2026-12-13: all four halls share the inner face of the east wall (x = 1000, 30 cm thick), and
-- the level's own ground reaches to x = 3000. So the yard stays in place when the company moves.
-- The game refuses parts outside its build zone unless Placement.bIgnoreZones is set on their
-- definition. The mod sets it for power equipment only, so nothing else can be built outside.
--
-- Co-op: everybody needs the mod. The host buys, pays and saves. The game copies its list of XP marks to all
-- players, so each guest sees the purchase there and builds the same yard on their own PC. Nothing else is sent.
local Hint = require("hint")
local Letters = require("letters")
local Portal = require("portal")
local Sockets = require("sockets")
local Mains = require("mains")
local Card = require("card")
local cfg = DCT.config({ price = 45000000, buy_key = "E", lights = true, scenery = true, sign = true, live = true, sockets = true, mains = true, lang = "auto" })

local MARK = "Mod_OutdoorArea"     -- kept in the save's own list of XP marks
local FLOOR = 0.6                  -- floor height of the halls
local WALL = { x = 1015, half = 15 }
local DOOR = { y = -1360, half = 70, height = 230 }     -- in the east wall of the Datacenter hall, the only hall it has
local YARD = { x1 = 1030, x2 = 2930, y1 = -1700, y2 = 1300 }

local PARTS = {
  "DieselGenerator", "GasGenerator", "GasTurbine", "MicroReactor", "MiniReactor",
  "Substation", "HVCombiner", "MVCombiner", "MVSwitchgear", "Transformer", "TransformerLarge", "Ups", "UpsLarge",
  "HVRepeater", "MVRepeater", "PowerRepeater", "PowerCombiner", "PowerJunction",
  "PowerDistributor", "PowerDistributor3", "PowerDistributor8", "PowerDistributor12",
  -- cooling and water
  "Chiller", "CoolingPump", "AirRepeater", "BufferTank", "CoolantDistributionUnit", "CoolingTower", "CryoPlant",
  "ImmersionTank", "CoolantCombiner", "CoolantJunction", "CoolantManifold", "CoolantManifold3", "CoolantManifold8",
  "CoolantManifold12", "DrainCollector", "DrainCollector3", "DrainCollector8", "DrainCollector12", "DrainJunction",
  "DrainRepeater", "ReverseOsmosis", "WaterCombiner", "WaterFilter", "WaterJunction", "WaterManifold",
  "WaterManifold3", "WaterManifold8", "WaterManifold12", "WaterRepeater", "WaterTreatment", "PipeShelf", "PipeShelf_1x1",
  "CableShelf", "CableShelf_1x1", "ShieldBlock", "ShieldPost",
}

local TEXT = {
  en = { offer = "Buy Outdoor Area", sure = "Confirm purchase",
         poor = "Not enough money for the Outdoor Area", done = "The outdoor area is yours. Its door is in the east wall.",
         failed = "The outdoor area could not be opened. Nothing was charged.", sign = "OUTDOOR AREA", price = "$%s", press = "PRESS %s",
         guest = "Only the host can buy the Outdoor Area", opened = "The outdoor area is open.", guest_sign = { "HOST", "BUYS" },
         sockets_done = "New connections in the wall: %s.", power = "%d power right of the ops screen",
         water = "%d water", drain = "%d drain right of the sewer", also = " and ",
         mains_done = "A second water main and sewer stand at the back fence of the yard.",
         sockets_failed = "The wall connections could not be built: %s",
         door_sign = "OUTDOOR", card_title = "Outdoor Area",
         card_meta = "A fenced yard behind the east wall of the Datacenter hall, for power, cooling and water equipment. " ..
           "With power, water and drain connections through the wall and a second water main and sewer.",
         card_yours = "Yours. The door is in the east wall of the Datacenter hall. It opens when somebody comes near.",
         card_moved = "Yours. The door opens again once your company works in the Datacenter hall.",
         card_needs = "Needs the Datacenter hall", card_host = "Host only", card_buy = "Buy $%s", card_confirm = "Confirm $%s",
         card_owned = "Owned", keep_free = "Keep the door free", only_yard = "Only inside the Outdoor Area" },
  de = { offer = "Außenbereich kaufen", sure = "Kauf bestätigen",
         poor = "Nicht genug Geld für den Außenbereich", done = "Der Außenbereich gehört dir. Die Tür ist in der Ostwand.",
         failed = "Der Außenbereich konnte nicht geöffnet werden. Es wurde nichts bezahlt.", sign = "AUSSENBEREICH", price = "%s $", press = "TASTE %s",
         guest = "Nur der Host kann den Außenbereich kaufen", opened = "Der Außenbereich ist offen.", guest_sign = { "HOST", "KAUFT" },
         sockets_done = "Neue Anschlüsse in der Wand: %s.", power = "%d Strom rechts vom Ops-Bildschirm",
         water = "%d Wasser", drain = "%d Abwasser rechts vom Abfluss", also = " und ",
         mains_done = "Ein zweiter Water Main und Sewer stehen am hinteren Zaun im Hof.",
         sockets_failed = "Die Wandanschlüsse konnten nicht gebaut werden: %s",
         door_sign = "AUSSEN", card_title = "Außenbereich",
         card_meta = "Ein eingezäunter Hof hinter der Ostwand der Datacenter-Halle, für Strom, Kühlung und Wasser. " ..
           "Mit Strom-, Wasser- und Abwasseranschlüssen durch die Wand und einem zweiten Water Main und Sewer.",
         card_yours = "Gehört dir. Die Tür ist in der Ostwand der Datacenter-Halle. Sie öffnet sich, wenn jemand davorsteht.",
         card_moved = "Gehört dir. Die Tür öffnet sich wieder, sobald deine Firma in der Datacenter-Halle arbeitet.",
         card_needs = "Braucht die Datacenter-Halle", card_host = "Nur der Host", card_buy = "Kaufen: %s $", card_confirm = "Bestätigen: %s $",
         card_owned = "Gekauft", keep_free = "Die Tür freihalten", only_yard = "Nur im Außenbereich" },
}
local language = TEXT[cfg.lang] and cfg.lang
if not language then                 -- "auto": like the game
  local ok, s = pcall(DCT.language)
  language = ok and TEXT[s] and s or "en"
end
local T = TEXT[language]
local price = math.floor(math.max(0, tonumber(cfg.price) or 45000000))

-- Also false for an object that was destroyed: IsValid() still accepts those for up to a minute.
local function valid(o) return o ~= nil and DCT.valid(o) == true end

-- Cheap, for what runs every frame on our own actors.
local function exists(o)
  if o == nil then return false end
  local ok, r = pcall(function() return o:IsValid() end)
  return ok and r == true
end

local function money(n)
  local s = tostring(n):reverse():gsub("(%d%d%d)", "%1" .. (language == "de" and "." or ",")):reverse()
  return (s:gsub("^[.,]", ""))
end

-- After a load, the game state and player of the previous world stay in memory for up to a minute, and
-- DCT.game_state() / DCT.player() can return those. So both are matched to the world that is ready.
local ready_world, ready_at = nil, 0
DCT.on("map_loaded", function() ready_world = nil end)
DCT.on("game_ready", function(gs) ready_world, ready_at = gs:GetFullName(), os.clock() + 1 end)

local function current_game()
  if not ready_world or os.clock() < ready_at then return nil end
  for _, gs in ipairs(DCT.find_all("DCTGameState")) do
    if gs:GetFullName() == ready_world then return gs end
  end
end

-- The host has a controller for every player, so only the one of this PC counts.
local function is_local(pc)
  local ok, r = pcall(function() return pc:IsLocalPlayerController() end)
  return not ok or r == true
end

local function current_player(gs)
  local world = gs:GetWorld():GetAddress()
  for _, pc in ipairs(DCT.find_all("DCTPlayerController")) do
    local w = pc:GetWorld()
    if valid(w) and w:GetAddress() == world and is_local(pc) and valid(pc.Pawn) then return pc end
  end
end

-- True in single player and for the host. A guest only has a copy of the game state.
local function is_host(gs)
  local ok, r = pcall(function() return gs:HasAuthority() end)
  if ok and type(r) == "boolean" then return r end
  return DCT.has_authority()
end

-- Everything below belongs to one loaded world. Never touch it after another save was loaded.
local S = { world = nil }
local function reset(world)
  S = { world = world, halls = {}, confirm_until = 0, waited = 0 }
  Hint.reset()
  Card.reset()
end

-- Ownership ---------------------------------------------------------------------

local function marks(gs) return gs:GetProgression().XPMarks end

local function has_mark(gs, mark)
  local found = false
  marks(gs):ForEach(function(_, e) if e:get():ToString() == mark then found = true end end)
  return found
end

local function add_mark(gs, mark)
  local list = marks(gs)
  list[list:GetArrayNum() + 1] = FName(mark)
  return has_mark(gs, mark)
end

local function owned(gs) return has_mark(gs, MARK) end
local function set_owned(gs) return add_mark(gs, MARK) end

-- Yard ----------------------------------------------------------------------------

local function class(path)
  local c = StaticFindObject(path)
  if not valid(c) then error(path .. " not found", 0) end
  return c
end

local function spawn(path, x, y, z)
  local a = S.world_obj:SpawnActor(class(path), { X = x, Y = y, Z = z }, { Pitch = 0, Yaw = 0, Roll = 0 })
  if not valid(a) then error("could not create " .. path, 0) end
  S.actors[#S.actors + 1] = a
  return a
end

-- A block from corner to corner. color = nil: invisible. solid = false: no collision.
local function block(x1, y1, z1, x2, y2, z2, color, solid)
  local a = spawn("/Script/Engine.StaticMeshActor", (x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2)
  local c = a.StaticMeshComponent
  c:SetMobility(2)
  c:SetStaticMesh(class("/Engine/BasicShapes/Cube.Cube"))
  a:SetActorScale3D({ X = (x2 - x1) / 100, Y = (y2 - y1) / 100, Z = (z2 - z1) / 100 })
  c:SetCollisionEnabled(solid == false and 0 or 3)
  if color then
    local m = c:CreateDynamicMaterialInstance(0, class("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"), FName("None"))
    if valid(m) then m:SetVectorParameterValue(FName("Color"), { R = color[1], G = color[2], B = color[3], A = 1 }) end
  else
    a:SetActorHiddenInGame(true)
  end
  return a
end

local GROUND, STEEL, YELLOW = { 0.16, 0.17, 0.18 }, { 0.32, 0.35, 0.38 }, { 0.9, 0.55, 0.05 }
local WATER, DRAIN = { 0.05, 0.4, 0.95 }, { 0.55, 0.33, 0.12 }    -- like the game's water main and sewer

-- Scenery -----------------------------------------------------------------------------
-- A painted dome instead of the engine's sky atmosphere: that one would also tint the sunlight in the hall.

local SKY, CLOUD, GRASS, BLADE = { 0.26, 0.54, 0.82 }, { 0.70, 0.72, 0.75 }, { 0.14, 0.32, 0.07 }, { 0.18, 0.42, 0.08 }
local DOME = { x = 1000, y = -200, r = 13000 }

-- A shape without collision or shadow that other things are not lit by. paint: one material shared by many shapes.
local function shape(mesh, x, y, z, size, paint, rot)
  local a = spawn("/Script/Engine.StaticMeshActor", x, y, z)
  local c = a.StaticMeshComponent
  c:SetMobility(2)
  c:SetCollisionEnabled(0)
  c:SetCastShadow(false)
  c:SetAffectDynamicIndirectLighting(false)
  c:SetAffectDistanceFieldLighting(false)
  c:SetStaticMesh(class("/Engine/BasicShapes/" .. mesh .. "." .. mesh))
  a:SetActorScale3D({ X = size[1] / 100, Y = size[2] / 100, Z = size[3] / 100 })
  if rot then a:K2_SetActorRotation(rot, false) end     -- SpawnActor of UE4SS mixes up pitch and roll
  if not valid(paint.material) then
    paint.material = c:CreateDynamicMaterialInstance(0, class("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"), FName("None"))
    paint.material:SetVectorParameterValue(FName("Color"), { R = paint[1], G = paint[2], B = paint[3], A = 1 })
  else
    c:SetMaterial(0, paint.material)
  end
  return c, a
end

local function build_scenery()
  local function paint(c) return { c[1], c[2], c[3] } end
  local sky, cloud, grass, blade = paint(SKY), paint(CLOUD), paint(GRASS), paint(BLADE)

  local seed = 7                                        -- the same clouds and grass every time
  local function random(a, b)
    seed = (seed * 16807) % 2147483647
    return a + (b - a) * seed / 2147483647
  end

  for i = 1, 9 do
    local angle, far = math.rad(i * 40 + random(-12, 12)), random(6500, 9000)
    local x, y, z = DOME.x + far * math.cos(angle), DOME.y + far * math.sin(angle), random(3200, 5200)
    for k = -1, 1 do
      local s = k == 0 and 1 or 0.65
      local puff = shape("Sphere", x - math.sin(angle) * k * 700, y + math.cos(angle) * k * 700, z - (1 - s) * 200,
        { 1700 * s, 1700 * s, 560 * s }, cloud)
      puff:SetLightingChannels(true, false, true)       -- the sky's lamp shines on them too
    end
  end

  -- Grass around the yard. It leaves out the ground of the largest hall.
  local function lawn(x1, y1, x2, y2) shape("Cube", (x1 + x2) / 2, (y1 + y2) / 2, -7, { x2 - x1, y2 - y1, 20 }, grass) end
  local edge = 12000
  lawn(YARD.x2 + 10, -edge, edge, edge)
  lawn(YARD.x1, YARD.y2 + 10, YARD.x2 + 10, edge)
  lawn(YARD.x1, -edge, YARD.x2 + 10, YARD.y1 - 10)
  lawn(-edge, 1600, YARD.x1, edge)
  lawn(-edge, -edge, YARD.x1, -2000)

  for _ = 1, 70 do
    local x, y
    repeat x, y = random(YARD.x1 + 40, YARD.x2 + 900), random(YARD.y1 - 900, YARD.y2 + 900)
    until x > YARD.x2 + 40 or y < YARD.y1 - 40 or y > YARD.y2 + 40
    local h, turn = random(25, 55), random(0, 360)
    for k = -1, 1, 2 do
      shape("Cone", x + k * 4, y + k * 3, 3 + h * 0.45, { 9, 9, h }, blade, { Pitch = k * 14, Yaw = turn, Roll = 0 })
    end
  end

  -- The inside of a sphere stays black, so the dome is made of plates that face the yard. Their own lamp in
  -- the middle lights nothing but them: they share a lighting channel that the game's things are not in.
  local step = 18
  local half = math.tan(math.rad(step / 2))
  local crooked = 0
  for e = 0, 90, step do
    local up = math.rad(e)
    local n = e == 90 and 1 or math.ceil(360 / step * math.cos(up))
    local low = math.cos(math.rad(math.max(0, e - step / 2))) / math.cos(math.rad(step / 2))
    local w = e == 90 and half or math.tan(math.pi / n) * low
    for k = 1, n do
      local yaw = 360 * k / n
      local a = math.rad(yaw)
      local plate, actor = shape("Cube", DOME.x + DOME.r * math.cos(up) * math.cos(a), DOME.y + DOME.r * math.cos(up) * math.sin(a),
        DOME.r * math.sin(up), { 100, 2.1 * w * DOME.r, 2.1 * half * DOME.r }, sky, { Pitch = e, Yaw = yaw, Roll = 0 })
      plate:SetLightingChannels(false, false, true)
      local f = actor:GetActorForwardVector()
      if f.X * math.cos(up) * math.cos(a) + f.Y * math.cos(up) * math.sin(a) + f.Z * math.sin(up) < 0.999 then crooked = crooked + 1 end
    end
  end
  if crooked > 0 then DCT.warn("%d plates of the sky are crooked", crooked) end
  local lamp = spawn("/Script/Engine.PointLight", DOME.x, DOME.y, 0).PointLightComponent
  lamp:SetMobility(2)
  lamp:SetLightingChannels(false, false, true)          -- first, so it never shines into the hall
  lamp:SetAffectTranslucentLighting(false)
  lamp:SetAffectGlobalIllumination(false)
  lamp:SetIndirectLightingIntensity(0)
  lamp:SetVolumetricScatteringIntensity(0)
  lamp:SetSpecularScale(0)
  lamp:SetCastShadows(false)
  lamp:SetAttenuationRadius(DOME.r * 3)
  lamp:SetIntensity(9000000)
end

local function build_fence(x1, y1, x2, y2)
  block(x1, y1, 0, x2, y2, 900, nil)                                          -- nobody gets over it
  for _, z in ipairs({ 25, 95, 165, 235 }) do block(x1, y1, z, x2, y2, z + 8, STEEL, false) end
  local len = math.max(x2 - x1, y2 - y1)
  local n = math.ceil(len / 300)
  for i = 0, n do
    local px = x2 - x1 > y2 - y1 and x1 + (x2 - x1) * i / n or (x1 + x2) / 2
    local py = x2 - x1 > y2 - y1 and (y1 + y2) / 2 or y1 + (y2 - y1) * i / n
    block(px - 7, py - 7, 0, px + 7, py + 7, 260, STEEL, false)
  end
end

-- The hall is one 3D model whose data the game does not keep readable, so the wall can't be cut visibly.
-- Instead, both sides of the doorway show a painted view: flat blocks, placed as an eye 1.65 m high and 3 m
-- in front of the doorway would see the real thing.
local EYE, DISTANCE = 165, 300

local function paint(front, side)
  local a, b = DOOR.y - DOOR.half, DOOR.y + DOOR.half
  local function rect(layer, y1, z1, y2, z2, color)      -- higher layers lie in front, all behind the frame
    local x = front + side * layer * 0.6
    local back = front - side * (3 - layer * 0.5)        -- no two layers share a plane, or they would flicker
    block(math.min(x, back), math.max(y1, a), math.max(z1, FLOOR), math.max(x, back), math.min(y2, b), math.min(z2, DOOR.height), color, false)
  end
  local function seen(depth)                             -- height and width on the doorway for something behind it
    local f = DISTANCE / (DISTANCE + depth)
    return function(z) return EYE + (z - EYE) * f end, f
  end
  return rect, seen, a, b
end

local function paint_yard()                              -- seen from the hall: ground, fence, sky
  local rect, seen, a, b = paint(996, -1)
  local z, f = seen(YARD.x2 - WALL.x - WALL.half)
  rect(0, a, FLOOR, b, DOOR.height, cfg.scenery and { 0.05, 0.14, 0.22 } or { 0, 0, 0 })
  if cfg.scenery then rect(1, a, z(0), b, seen(DOME.r)(0), GRASS) end
  rect(1, a, FLOOR, b, z(0), { 0.10, 0.11, 0.12 })
  rect(2, a, seen(250)(0), b, seen(900)(0), { 0.12, 0.131, 0.142 })     -- under the floodlights
  for _, h in ipairs({ 25, 95, 165, 235 }) do rect(2, a, z(h), b, z(h) + 2, STEEL) end
  local step = 300 * f
  for i = -math.floor(DOOR.half / step), math.floor(DOOR.half / step) do
    rect(3, DOOR.y + i * step - 1.5, z(0), DOOR.y + i * step + 1.5, z(260), STEEL)
  end
end

local function paint_hall()                              -- seen from the yard: floor, far wall with light strip
  local rect, seen, a, b = paint(1034, 1)
  local z = seen(1500)                                   -- bright colours, because little light falls on this side
  rect(0, a, FLOOR, b, DOOR.height, { 0.05, 0.06, 0.10 })
  rect(1, a, FLOOR, b, z(0), { 0.38, 0.28, 0.39 })
  rect(1, a, z(0), b, z(430), { 0.13, 0.13, 0.22 })
  rect(2, a, z(60), b, z(60) + 2, { 0.6, 1, 1 })
end

-- The actors that fn() adds to S.actors.
local function made_by(fn)
  local first = #S.actors + 1
  fn()
  local list = {}
  for i = first, #S.actors do list[#list + 1] = S.actors[i] end
  return list
end

-- With the live view, the painted views only show while its camera rests: from far away or from the side.
local function build_live_view(hall_side, yard_side)
  local door = { y1 = DOOR.y - DOOR.half, y2 = DOOR.y + DOOR.half, z1 = FLOOR, z2 = DOOR.height }
  local ok, e = pcall(function()
    local views = {
      -- From the hall: the panel in front of the painted view; the cut behind the yard's outer wall.
      Portal.create({ world = S.world_obj, door = door, side = 1, plane = 997, cut = 1035.5, view = 2 * DOME.r,
        list = S.actors, leaf = hall_side }),
      -- From the yard: the hall is what we want to see, so the cut lies just in front of the hall's inner face.
      Portal.create({ world = S.world_obj, door = door, side = -1, plane = 1035, cut = 999.5, view = 2 * DOME.r,
        list = S.actors, leaf = yard_side }),
    }
    local painted = {}
    for _, a in ipairs(hall_side) do painted[#painted + 1] = a end
    for _, a in ipairs(yard_side) do painted[#painted + 1] = a end
    Portal.hide(views, painted)
    S.views = views
  end)
  if not ok then
    S.views = nil
    DCT.warn("no live view, the doorway stays painted: %s", tostring(e))
    for _, a in ipairs(hall_side) do pcall(function() a:SetActorHiddenInGame(false) end) end
    for _, a in ipairs(yard_side) do pcall(function() a:SetActorHiddenInGame(false) end) end
  end
end

-- For each row of connections a plate behind it and a sign above it, on both faces of the wall. No collision.
local SIGNS = { power = { Letters.BOLT, YELLOW }, water = { Letters.DROP, WATER }, drain = { Letters.DROP, DRAIN } }
local function build_socket_signs()
  local dark = { 0.02, 0.02, 0.025 }
  for _, g in ipairs(Sockets.fitting(S.wall_end)) do
    local y1, y2 = g.y1 - Sockets.STEP / 2 + 2, g.y2 + Sockets.STEP / 2 - 2
    local z1, z2 = FLOOR + Sockets.HEIGHT - 14, FLOOR + Sockets.HEIGHT + 14
    local glyph, color = SIGNS[g.kind][1], SIGNS[g.kind][2]
    for _, f in ipairs({ { back = 999.8, front = 998.6, out = -1 }, { back = 1033.2, front = 1034.4, out = 1 } }) do
      local x1, x2 = math.min(f.back, f.front), math.max(f.back, f.front)
      block(x1, y1, z1, x2, y2, z2, dark, false)
      -- the sign in block dots, the right way round from the side the face looks to
      local boxes, dots = Letters.boxes(glyph)
      local d = 6
      local lx1, lx2 = f.front + f.out * 0.1, f.front + f.out * 0.8
      if lx1 > lx2 then lx1, lx2 = lx2, lx1 end
      local mid, bottom = (y1 + y2) / 2, z2 + 8
      for _, q in ipairs(boxes) do
        local u1, u2 = (q[1] - dots / 2) * d, (q[1] + q[3] - dots / 2) * d
        if f.out > 0 then u1, u2 = -u2, -u1 end            -- from the hall, +Y is on the right; from the yard, on the left
        block(lx1, mid + u1, bottom + q[2] * d, lx2, mid + u2, bottom + (q[2] + q[4]) * d, color, false)
      end
    end
  end
end

local function build_yard()
  S.actors = {}
  S.views = nil
  -- Not movable: on a movable floor, the game sends positions relative to the floor, and the host doesn't know the
  -- floor of a guest. The guest would be thrown back all the time.
  block(1000, YARD.y1, FLOOR - 20, YARD.x2, YARD.y2, FLOOR, GROUND).StaticMeshComponent:SetMobility(1)
  build_fence(YARD.x2, YARD.y1, YARD.x2 + 10, YARD.y2)
  build_fence(YARD.x1, YARD.y1 - 10, YARD.x2, YARD.y1)
  build_fence(YARD.x1, YARD.y2, YARD.x2, YARD.y2 + 10)
  if cfg.mains then                                       -- a wall for the second water main and sewer to hang on
    local b = Mains.BACK
    block(b.x1, b.y1, FLOOR, b.x2, b.y2, b.z2, { 0.55, 0.56, 0.58 }, true)
  end
  if cfg.sockets then
    local ok, e = pcall(build_socket_signs)               -- only looks
    if not ok then DCT.warn("no socket signs: %s", tostring(e)) end
  end
  if cfg.scenery then
    local ok, e = pcall(build_scenery)                  -- only looks, so the yard works without it
    if not ok then DCT.warn("scenery incomplete: %s", tostring(e)) end
  end
  if cfg.lights then
    for _, y in ipairs({ -1200, -200, 800 }) do
      local l = spawn("/Script/Engine.PointLight", 2200, y, 600)
      local c = l.PointLightComponent
      c:SetMobility(2)
      c:SetCastShadows(false)
      c:SetAttenuationRadius(1150)         -- ends before the hall
      c:SetIntensity(60000)
    end
  end
end

-- Door ------------------------------------------------------------------------------------
-- An industrial sliding door on both faces of the wall. The hall can't be cut, so on its side everything stands in
-- front of the wall's inner face (x = 1000), the leaf even in front of the painted view and the live view.

local SLIDE = 2 * DOOR.half + 12                          -- how far the leaf runs to the side (+Y) when open
local FRAME, LEAF, RIB, DARK = { 0.05, 0.05, 0.055 }, { 0.36, 0.40, 0.44 }, { 0.26, 0.29, 0.32 }, { 0.02, 0.02, 0.025 }
local GLASS, HANDLE, GREEN, WHITE = { 0.03, 0.08, 0.12 }, { 0.72, 0.74, 0.77 }, { 0.02, 0.38, 0.16 }, { 0.92, 0.94, 0.95 }
local FACES = { hall = { base = 999.8, dir = -1 }, yard = { base = 1033, dir = 1 } }

-- Block letters on a face of the wall, the right way round from the side the face looks to.
local function letters(box, face, text, mid, zc, width, height, d1, d2, color)
  local boxes, dots = Letters.boxes(text)
  local d = math.min(width / dots, height / 7)
  local bottom = zc - 3.5 * d
  for _, q in ipairs(boxes) do
    local u1, u2 = (q[1] - dots / 2) * d, (q[1] + q[3] - dots / 2) * d
    if FACES[face].dir > 0 then u1, u2 = -u2, -u1 end    -- from the yard, +Y is on the left
    box(d1, d2, mid + u1, bottom + q[2] * d, mid + u2, bottom + (q[2] + q[4]) * d, color)
  end
end

-- One face of the door. moving: a list that gets the parts of the leaf (nil: a door that stays shut).
-- Returns the face's box function: box(d1, d2, y1, z1, y2, z2, color), d = cm in front of the wall.
local function door_face(face, moving, sign, sign_width)
  local f = FACES[face]
  local a, b, top = DOOR.y - DOOR.half, DOOR.y + DOOR.half, DOOR.height
  local function box(d1, d2, y1, z1, y2, z2, color)
    local x1, x2 = f.base + f.dir * d1, f.base + f.dir * d2
    return block(math.min(x1, x2), y1, z1, math.max(x1, x2), y2, z2, color, false)
  end
  -- frame with hazard stripes, the rail above it and a green sign on top
  box(0, 8, a - 14, FLOOR, a, top + 14, FRAME)
  box(0, 8, b, FLOOR, b + 14, top + 14, FRAME)
  box(0, 8, a, top, b, top + 14, FRAME)
  for z = FLOOR + 10, top - 22, 40 do
    box(8, 8.6, a - 13, z, a - 1, z + 20, YELLOW)
    box(8, 8.6, b + 1, z, b + 13, z + 20, YELLOW)
  end
  for y = a - 3, b - 17, 40 do box(8, 8.6, y, top + 2, y + 20, top + 12, YELLOW) end
  box(9, 15, a - 14, top + 16, b + SLIDE + 14, top + 24, FRAME)
  box(15, 16, b + SLIDE + 10, top + 8, b + SLIDE + 14, top + 24, FRAME)          -- end stop
  if sign then
    local w = sign_width or 2 * DOOR.half
    box(0, 2, DOOR.y - w / 2, top + 30, DOOR.y + w / 2, top + 58, GREEN)
    letters(box, face, sign, DOOR.y, top + 44, w - 14, 18, 2, 2.6, WHITE)
  end
  -- the leaf
  local first = #S.actors + 1
  box(9.5, 13.5, a - 4, FLOOR + 0.5, b + 4, top + 8, LEAF)
  for z = 34, top - 12, 32 do box(13.5, 14.2, a - 2, z, b + 2, z + 3, RIB) end
  box(13.5, 14.1, a - 2, FLOOR + 0.5, b + 2, 26, RIB)                            -- kick plate
  box(13.5, 14.8, DOOR.y - 26, 146, DOOR.y + 26, 204, FRAME)                     -- window
  box(14.8, 15.2, DOOR.y - 22, 150, DOOR.y + 22, 200, GLASS)
  box(13.5, 17, a + 9, 88, a + 13, 92, HANDLE)
  box(13.5, 17, a + 9, 128, a + 13, 132, HANDLE)
  box(16, 18, a + 9, 88, a + 13, 132, HANDLE)
  for _, y in ipairs({ a + 18, b - 22 }) do box(10.5, 14.5, y, top + 6, y + 4, top + 17, FRAME) end   -- hangers
  if moving then
    for i = first, #S.actors do
      local p = S.actors[i]:K2_GetActorLocation()
      moving[#moving + 1] = { a = S.actors[i], x = p.X, y = p.Y, z = p.Z }
    end
  end
  return box
end

local function remove_door()
  if not S.door then return end
  S.views = nil
  for _, a in ipairs(S.door.actors or {}) do if valid(a) then a:K2_DestroyActor() end end
  S.door = nil
end

-- "open": the door and the doorway, in the Datacenter hall. "shut": only the yard's outer wall, without a gap.
local function build_door(kind)
  remove_door()
  local yard = S.actors
  S.actors = {}
  local door = { kind = kind, moving = {}, open = 0 }
  local ok, e = pcall(function()
    if kind == "shut" then
      block(1031, YARD.y1, 0, 1033, YARD.y2, 900, STEEL)
      return
    end
    local a, b = DOOR.y - DOOR.half, DOOR.y + DOOR.half
    block(1031, YARD.y1, 0, 1033, a, 900, STEEL)
    block(1031, b, 0, 1033, YARD.y2, 900, STEEL)
    block(1031, a, DOOR.height, 1033, b, 900, STEEL)
    door_face("hall", door.moving, T.door_sign)
    door_face("yard", door.moving, T.door_sign)
    local hall_side, yard_side = made_by(paint_yard), made_by(paint_hall)
    if cfg.live then build_live_view(hall_side, yard_side) end
  end)
  door.actors, S.actors, S.door = S.actors, yard, door
  if not ok then error(e, 0) end
end

-- Slides the leaf: open while somebody (a player or staff) is near the door on either side.
local function move_door(dt)
  local d = S.door
  if not d or d.kind ~= "open" then return end
  local want = 0
  for _, p in ipairs(S.pawns or {}) do
    if valid(p) then
      local q = p:K2_GetActorLocation()
      if q.X > 720 and q.X < 1330 and math.abs(q.Y - DOOR.y) < DOOR.half + 160 then want = 1; break end
    end
  end
  if d.open == want then return end
  d.open = want > d.open and math.min(1, d.open + dt / 1.1) or math.max(0, d.open - dt / 1.1)
  local s = d.open * d.open * (3 - 2 * d.open)
  for _, m in ipairs(d.moving) do
    if exists(m.a) then m.a:K2_SetActorLocation({ X = m.x, Y = m.y + SLIDE * s, Z = m.z }, false, {}, false) end
  end
end

-- Building -------------------------------------------------------------------------------
-- The game asks before every placement. Nothing may block the door or the path of its leaf, on either side, and the
-- parts that the yard allows outside the game's build zones may stand east of the hall only inside the yard.

local IS_PART = {}
for _, name in ipairs(PARTS) do IS_PART["DA_Build_" .. name] = true end
local FREE = 150                                         -- cm kept free in front of the door, on both sides

local function overlaps(x1, y1, x2, y2, a1, b1, a2, b2) return x1 < a2 and x2 > a1 and y1 < b2 and y2 > b1 end

local function veto(request)
  local door = S.dc and (S.built or S.offer)              -- the door, or the closed one with the price
  if not door and not S.built then return nil end
  local t = request.Transform.Translation
  local x, y = t.X, t.Y
  local def = request.Definition
  local half = 30                                         -- without a footprint: about the smallest part
  local name
  if valid(def) then
    pcall(function()
      local e = def.FootprintExtent
      half = math.max(half, math.abs(e.X), math.abs(e.Y))
    end)
    name = def:GetFName():ToString()
  end
  local a, b = DOOR.y - DOOR.half - 30, DOOR.y + DOOR.half + 30
  local x1, y1, x2, y2 = x - half, y - half, x + half, y + half
  if door and (overlaps(x1, y1, x2, y2, 1000 - FREE, a, 1000, b) or overlaps(x1, y1, x2, y2, 1030, a, 1030 + FREE, b)
    or overlaps(x1, y1, x2, y2, 1000 - 25, a, 1000, b + SLIDE + 20) or overlaps(x1, y1, x2, y2, 1030, a, 1055, b + SLIDE + 20)) then
    return T.keep_free
  end
  if name and IS_PART[name] and S.built and x > WALL.x + WALL.half
    and not (x > YARD.x1 and x < YARD.x2 and y > YARD.y1 and y < YARD.y2) then
    return T.only_yard
  end
end

DCT.on_can_place(veto)

local function remove_yard()
  remove_door()
  for _, a in ipairs(S.actors or {}) do if valid(a) then a:K2_DestroyActor() end end
  S.actors, S.built, S.views = nil, false, nil
end

-- Before the purchase -----------------------------------------------------------------
-- A closed gate where the doorway will be, with a sign above it, so that everybody finds the place.

local function build_offer(host)
  local box = door_face("hall", nil, T.sign, 2 * DOOR.half + 60)
  -- the price on the closed leaf, under its window. The price of the host counts, and a guest doesn't know it.
  box(14.5, 15.2, DOOR.y - 58, 84, DOOR.y + 58, 140, DARK)
  letters(box, "hall", host and T.price:format(money(price)) or T.guest_sign[1], DOOR.y, 123, 104, 20, 15.2, 15.8, YELLOW)
  letters(box, "hall", host and T.press:format(tostring(cfg.buy_key)) or T.guest_sign[2], DOOR.y, 99, 104, 16, 15.2, 15.8, YELLOW)
end

local function remove_offer()
  for _, o in ipairs(S.offer or {}) do if valid(o) then o:K2_DestroyActor() end end
  S.offer = nil
end

local function show_offer(on, host)
  if not on then
    if S.offer then remove_offer() end
    return
  end
  if S.offer or S.no_offer then return end
  local yard = S.actors
  S.actors = {}
  local ok, e = pcall(build_offer, host)
  S.offer, S.actors = S.actors, yard
  if not ok then                                          -- the yard can still be bought without it
    S.no_offer = true
    remove_offer()
    DCT.warn("no sign: %s", tostring(e))
  else DCT.log("sign built, %d objects", #S.offer) end
end

-- Doorway ---------------------------------------------------------------------------

-- The east wall of the hall in use: the only collision box at x = 1015 that is switched on.
local function east_wall()
  for _, loc in ipairs(DCT.find_all("DCTLocation")) do
    local hit
    loc.Walls:ForEach(function(_, e)
      local c = e:get()
      if valid(c) and c:GetCollisionEnabled() ~= 0 and math.abs(c:K2_GetComponentLocation().X - WALL.x) < 1 then hit = hit or c end
    end)
    if hit then return hit, loc end
  end
end

local function wall_box(loc, like, y1, y2, z1, z2)
  if y2 - y1 < 1 or z2 - z1 < 1 then return end
  local o = loc:K2_GetActorLocation()
  local at = { Rotation = { X = 0, Y = 0, Z = 0, W = 1 }, Scale3D = { X = 1, Y = 1, Z = 1 },
    Translation = { X = WALL.x - o.X, Y = (y1 + y2) / 2 - o.Y, Z = (z1 + z2) / 2 - o.Z } }
  local c = loc:AddComponentByClass(class("/Script/Engine.BoxComponent"), false, at, false)
  if not valid(c) then error("could not create a wall part", 0) end
  c:SetBoxExtent({ X = WALL.half, Y = (y2 - y1) / 2, Z = (z2 - z1) / 2 }, true)
  c:SetCollisionObjectType(like:GetCollisionObjectType())
  for ch = 0, 31 do c:SetCollisionResponseToChannel(ch, like:GetCollisionResponseToChannel(ch)) end
  c:SetCollisionEnabled(3)
  return c
end

local function parts_on(hall, on)
  for _, c in ipairs(hall.parts) do if valid(c) then c:SetCollisionEnabled(on and 3 or 0) end end
end

-- Every hall's wall back to how the game made it: no doorway.
local function shut_walls()
  for _, h in pairs(S.halls) do
    if valid(h.wall) then h.wall:SetBoxExtent(h.size, true) end
    parts_on(h, false)
  end
  S.open = nil
end

-- Three parts around the doorway take over from the wall. The game switches the wall of the hall in use on
-- again at any time, so it stays on, but shrunk to a sliver inside one of the parts. That way it never blocks
-- the doorway, and it still tells which hall is in use.
local function open_wall()
  local wall, loc = east_wall()
  if not wall then return end
  local id = loc:GetFullName()
  local hall = S.halls[id]
  if not hall then
    local p, e = wall:K2_GetComponentLocation(), wall:GetScaledBoxExtent()
    local a, b, bottom, top = DOOR.y - DOOR.half, DOOR.y + DOOR.half, p.Z - e.Z, p.Z + e.Z
    if p.Y > a - 1 and p.Y < b + 1 then error("the middle of the wall is in the doorway", 0) end
    hall = { wall = wall, size = { X = e.X, Y = e.Y, Z = e.Z }, parts = {} }
    S.halls[id] = hall
    hall.parts[1] = wall_box(loc, wall, p.Y - e.Y, a, bottom, top)
    hall.parts[2] = wall_box(loc, wall, b, p.Y + e.Y, bottom, top)
    hall.parts[3] = wall_box(loc, wall, a, b, DOOR.height, top)
  end
  if wall:GetScaledBoxExtent().Y > 2 then wall:SetBoxExtent({ X = hall.size.X, Y = 1, Z = 1 }, true) end
  if S.open == id then return end
  for other, h in pairs(S.halls) do parts_on(h, other == id) end
  S.open = id
  DCT.log("doorway opened in %s", id:match("[^.]+$"))
end

-- Definitions are loaded late and reloaded with the world, so they are looked up by name every time.
local function allow_parts(on)
  local n = 0
  for _, name in ipairs(PARTS) do
    local path = "/Game/DCT/Data/DA_Build_" .. name
    local def = DCT.object(path .. ".DA_Build_" .. name)
    if def then
      n = n + 1
      if DCT.get(def, "Placement.bIgnoreZones") ~= on then DCT.set(def, "Placement.bIgnoreZones", on) end
    end
  end
  return n
end

local function close_all()
  remove_yard()
  shut_walls()
  allow_parts(false)
end

local function open_all()
  if not S.built then
    build_yard()
    S.built = true
    DCT.log("yard built, %d objects", #S.actors)
  end
  local kind = S.dc and "open" or "shut"                  -- the door only fits the Datacenter hall
  if not S.door or S.door.kind ~= kind then
    build_door(kind)
    DCT.log("door %s, %d objects", kind, #S.door.actors)
  end
  if S.dc then open_wall() elseif S.open then shut_walls() end
  local n = allow_parts(true)
  if n ~= S.count then S.count = n; DCT.log("%d of %d parts allowed outside", n, #PARTS) end
end

-- News in the game's notification corner, on this PC. Also seen while a menu is open, e.g. after buying from the card.
local function say(s, kind) DCT.toast(s, kind or "info") end

-- Wall sockets --------------------------------------------------------------------------

-- The game doesn't save the moved sockets, so each repeater of ours is dressed as soon as it starts, also on guests.
if DCT.on_begin_play then DCT.on_begin_play(function(a) if cfg.sockets then Sockets.dress(a) end end) end

local last_build = nil                                    -- the game's answer to the last build request
DCT.hook("/Script/BaquBuild.BaquBuilderComponent:ClientBuildResult", function(_, ok, _, reason)
  local r = ""
  pcall(function() r = reason:get():ToString() end)
  last_build = { ok = ok:get(), reason = r }
end)

local function sockets_tick(gs, pc, host)
  local groups = Sockets.fitting(S.wall_end)
  for _, g in ipairs(groups) do
    for _, a in pairs(Sockets.find(g)) do
      if not Sockets.dressed(a) then Sockets.dress(a) end
    end
  end
  if not host or not pc or S.sockets_tried or not S.built then return end
  S.sockets_tried = true
  local todo = {}
  for _, g in ipairs(groups) do if not has_mark(gs, g.mark) then todo[#todo + 1] = g end end
  if #todo == 0 then return end
  local world = S.world
  last_build = nil
  for _, g in ipairs(todo) do DCT.log("asked the game to build %d %s connections", Sockets.place(pc, g), g.kind) end
  DCT.after(1500, function()
    if S.world ~= world then return end
    local done, missing = {}, {}
    for _, g in ipairs(todo) do
      local n = 0
      for _, a in pairs(Sockets.find(g)) do n = n + 1; Sockets.dress(a) end
      if n == g.count then
        add_mark(gs, g.mark)
        done[#done + 1] = T[g.kind]:format(n)
        DCT.log("%s connections ready", g.kind)
      else
        missing[#missing + 1] = ("%d of %d %s"):format(n, g.count, g.kind)
      end
    end
    if #missing > 0 then
      local why = last_build and last_build.reason ~= "" and last_build.reason or "?"
      DCT.warn("wall connections missing: %s: %s", table.concat(missing, ", "), why)
      say(T.sockets_failed:format(why), "error")
    else
      local list = done[#done]
      if #done > 1 then list = table.concat(done, ", ", 1, #done - 1) .. T.also .. list end
      say(T.sockets_done:format(list), "success")
    end
  end)
end

-- Second water main and sewer ------------------------------------------------------------

DCT.every(1000, function()                                -- also in the main menu, before a save loads
  if not cfg.mains then return end
  local ok, e = pcall(Mains.prepare)
  if not ok and S.mains_error ~= e then S.mains_error = e; DCT.warn("yard water main: %s", tostring(e)) end
end)

local function mains_tick(gs, pc, host)
  if not host or not pc or S.mains_tried or not S.built or has_mark(gs, Mains.MARK) then return end
  if Mains.prepare() < #Mains.LIST then return end       -- not ready yet: try again
  S.mains_tried = true
  local world = S.world                                   -- last_build stays: it may hold the wall's answer
  DCT.log("asked the game to place %d yard mains", Mains.place(pc))
  DCT.after(1500, function()
    if S.world ~= world then return end
    local n = 0
    for _, m in ipairs(Mains.LIST) do if Mains.placed(m) > 0 then n = n + 1 end end
    if n == #Mains.LIST then
      add_mark(gs, Mains.MARK)
      say(T.mains_done, "success")
      DCT.log("yard mains ready")
    else
      local why = last_build and last_build.reason ~= "" and last_build.reason or "?"
      DCT.warn("only %d of %d yard mains were placed: %s", n, #Mains.LIST, why)
      say(T.sockets_failed:format(why), "error")
    end
  end)
end

-- Buying ------------------------------------------------------------------------------

local function can_afford() return (DCT.money() or 0) >= price end

-- E is also the game's key for using things, and the ops screen is next to the gate. So, like the game's own
-- prompts, the gate only counts while the player looks at it from close by.
local function looks_at_gate(pc)
  local ok, hit = pcall(function()
    local cam = pc.PlayerCameraManager
    local p, r = cam:GetCameraLocation(), cam:GetCameraRotation()
    local pitch, yaw = math.rad(r.Pitch), math.rad(r.Yaw)
    local dx, dy, dz = math.cos(pitch) * math.cos(yaw), math.cos(pitch) * math.sin(yaw), math.sin(pitch)
    if dx < 0.05 then return false end
    local t = (986 - p.X) / dx                            -- where the view meets the closed door
    if t < 0 or t > 450 then return false end
    local y, z = p.Y + dy * t, p.Z + dz * t
    return math.abs(y - DOOR.y) < DOOR.half + 30 and z > 0 and z < DOOR.height + 60
  end)
  if ok then return hit end
  if not S.no_aim then S.no_aim = true; DCT.warn("view not readable, the gate counts from anywhere near it: %s", tostring(hit)) end
  return true
end

local function near_door(pc)
  local pawn = pc.Pawn
  if not S.dc or not valid(pawn) then return false end
  local p = pawn:K2_GetActorLocation()
  return p.X > 600 and p.X < 1000 and math.abs(p.Y - DOOR.y) < 300 and looks_at_gate(pc)
end

-- At the door with the key, or with the button on the card in the Locations page.
local function buy(from_card)
  local gs = current_game()
  if not gs or S.world ~= ready_world or S.failed or not S.dc then return end
  local pc = current_player(gs)
  if not pc then return end
  if not is_host(gs) or owned(gs) or not (from_card or near_door(pc)) then return end
  if not can_afford() then return end
  if os.clock() > S.confirm_until then S.confirm_until = os.clock() + 6; return end
  S.confirm_until = 0
  show_offer(false)
  -- Open first, then charge: nobody pays for a yard that could not be created.
  local ok, e = pcall(open_all)
  if ok and S.open and (price == 0 or DCT.spend_money(price, "location")) then
    if not set_owned(gs) then DCT.warn("the purchase could not be stored in the save") end
    say(T.done, "success")
    DCT.log("bought for %d", price)
  else
    S.failed = true
    pcall(close_all)
    DCT.warn("not opened: %s", tostring(e))
    say(T.failed, "error")
  end
end

DCT.key(cfg.buy_key, function() buy(false) end)
DCT.key("LEFT_MOUSE_BUTTON", function() if Card.button_hovered() then buy(true) end end)

local function card_state(gs, host, mine)
  local t = { title = T.card_title, meta = T.card_meta, enabled = false }
  if mine then
    t.meta, t.button = S.dc and T.card_yours or T.card_moved, T.card_owned
  elseif not S.dc then t.button = T.card_needs
  elseif not host then t.button = T.card_host
  else
    t.button = (os.clock() < S.confirm_until and T.card_confirm or T.card_buy):format(money(price))
    t.enabled = can_afford()
  end
  return t
end

-- Main loop -----------------------------------------------------------------------------

local function tick()
  local gs = current_game()
  local id = gs and ready_world
  if id ~= S.world then reset(id); DCT.log("world: %s", tostring(id and id:match("[^.]+$"))) end
  if not gs or S.failed then return end
  S.world_obj = gs:GetWorld()
  if not S.hall then                                     -- a guest gets the hall in use a moment later
    local wall, loc = east_wall()
    if not wall then return end
    S.hall = true
    S.wall_end = 281                                     -- the end of the shortest hall's east wall, if unknown
    pcall(function() local o, e = {}, {}; loc:GetActorBounds(false, o, e, false); S.wall_end = o.Y + e.Y end)
    S.host = is_host(gs)
    DCT.log("playing as %s", S.host and "host" or "guest")
  end
  local wall, loc = east_wall()                          -- the company can move to another hall at any time
  if wall then
    local dc = loc:GetFName():ToString():find("Datacenter") ~= nil
    if dc ~= S.dc then S.dc = dc; DCT.log("hall: %s", loc:GetFName():ToString()) end
  end
  S.pawns = DCT.find_all("Pawn")
  local mine, host = owned(gs), S.host
  local ok_card, e_card = pcall(Card.update, card_state(gs, host, mine))
  if not ok_card and S.card_error ~= e_card then S.card_error = e_card; DCT.warn("card: %s", tostring(e_card)) end
  if mine then
    local ok, e = pcall(open_all)
    if not ok then S.failed = true; pcall(close_all); error(e, 0) end   -- once, not twice a second
    if not host and S.waited > 4 then say(T.opened, "success") end              -- the host bought it just now
    S.waited = 0
  else
    S.waited = S.waited + 1
    if S.count ~= 0 then allow_parts(false); S.count = 0 end
  end
  show_offer(cfg.sign and not mine and S.dc, host)
  local pc = current_player(gs)
  S.pc = pc
  if mine and cfg.sockets then
    local ok, e = pcall(sockets_tick, gs, pc, host)
    if not ok and S.sockets_error ~= e then S.sockets_error = e; DCT.warn("wall sockets: %s", tostring(e)) end
  end
  if mine and cfg.mains and host then pcall(Mains.mirror) end
  if mine and cfg.mains then
    local ok, e = pcall(mains_tick, gs, pc, host)
    if not ok and S.mains_error ~= e then S.mains_error = e; DCT.warn("yard water main: %s", tostring(e)) end
  end
  if not pc then return end
  local msg
  if not mine and near_door(pc) then
    local cost = T.price:format(money(price))
    if not host then msg = { text = T.guest }
    elseif not can_afford() then msg = { text = T.poor, sub = cost }
    else msg = { key = tostring(cfg.buy_key), text = os.clock() < S.confirm_until and T.sure or T.offer, sub = cost } end
  end
  Hint.show(pc, msg)
end

-- The door moves and the live view follows the player's eye every frame.
local last_frame = os.clock()
DCT.every(1, function()
  local now = os.clock()
  local dt = math.min(0.1, now - last_frame)
  last_frame = now
  if not S.built or S.world ~= ready_world then return end
  local ok_door, e_door = pcall(move_door, dt)
  if not ok_door and S.door_error ~= e_door then S.door_error = e_door; DCT.warn("door: %s", tostring(e_door)) end
  if not S.views then return end
  local ok, e = pcall(function()
    local pc = S.pc
    if not valid(pc) then return end
    local cam = pc.PlayerCameraManager
    local yaw = math.rad(cam:GetCameraRotation().Yaw)
    Portal.update(S.views, cam:GetCameraLocation(), { X = math.cos(yaw), Y = math.sin(yaw) })
  end)
  if not ok and S.view_error ~= e then S.view_error = e; DCT.warn("live view: %s", tostring(e)) end
end)

DCT.every(500, function()
  local ok, e = pcall(tick)
  if not ok and S.error ~= e then S.error = e; DCT.warn("%s", tostring(e)) end
end)
