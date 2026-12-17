-- The grounds of the office: firm lawn between the west yard and the office, a fence around it, a car park on the
-- yard's side of the office, and a park with trees, a pond, benches, flowers, paths and lamps. Built with the office
-- and gone with it. Blocks and shapes are made by the caller's functions (ctx), so this file only knows where they go.
local Letters = require("letters")
local Office = require("office")
local Park = {}

-- the fenced grounds; their east side is the west yard's back fence (x -3930), north and south they run on
Park.AREA = { x1 = -7600, x2 = -3930, y1 = -2900, y2 = 1300 }
-- the car park: two rows of 8 bays, 2.5 m wide and 5 m deep, with an aisle between them
Park.LOT = { x1 = -6450, x2 = -4450, y1 = -2750, y2 = -1200 }
Park.ROW = { north = { -1700, -1200 }, aisle = { -2250, -1700 }, south = { -2750, -2250 } }
Park.ROAD = { y1 = -2225, y2 = -1725 }            -- from the aisle west, through the fence (with a barrier)
Park.POND = { x = -6620, y = -180, sx = 560, sy = 900 }
-- paths, top at 4.2: none of them overlap another (they would flicker)
Park.PATHS = {
  { -4430, -990, -4270, -342 },                    -- from the walkway south, along the car park
  { -4430, -2750, -4270, -1150 },
  { -7160, -1150, -4270, -990 },                   -- along the office's south side, west to the park
  { -7160, -990, -7000, 560 },                     -- past the pond
  { -7160, 560, -4270, 720 },                      -- along the office's north side
  { -4430, -58, -4270, 560 },                      -- back to the walkway
}
local GROUND_TOP, LOT_TOP, PATH_TOP = 3, 4.5, 4.2

local GRASS = { 0.14, 0.32, 0.07 }
local ASPHALT, LINE, KERB = { 0.075, 0.08, 0.085 }, { 0.85, 0.85, 0.82 }, { 0.5, 0.5, 0.48 }
local PAVING, SOIL, STONE, WATER = { 0.46, 0.44, 0.40 }, { 0.23, 0.15, 0.09 }, { 0.42, 0.42, 0.42 }, { 0.05, 0.26, 0.5 }
local BARK, LEAVES, PINE, BUSH = { 0.22, 0.14, 0.08 }, { { 0.10, 0.30, 0.06 }, { 0.16, 0.36, 0.07 }, { 0.08, 0.24, 0.05 } },
  { 0.05, 0.19, 0.08 }, { 0.09, 0.26, 0.06 }
local STEEL, WOOD, GLASS, RUBBER = { 0.18, 0.19, 0.2 }, { 0.36, 0.22, 0.11 }, { 0.04, 0.06, 0.08 }, { 0.03, 0.03, 0.03 }
local LAMP, SIGN, WHITE, RED, YELLOW = { 3, 2.6, 1.8 }, { 0.05, 0.25, 1.2 }, { 2.5, 2.5, 2.5 }, { 0.6, 0.05, 0.04 },
  { 0.8, 0.6, 0.05 }
local CARS = { { 0.55, 0.06, 0.05 }, { 0.06, 0.17, 0.45 }, { 0.8, 0.8, 0.78 }, { 0.45, 0.47, 0.5 }, { 0.04, 0.04, 0.045 },
  { 0.75, 0.55, 0.05 }, { 0.1, 0.3, 0.18 } }
local FLOWERS = { { 0.8, 0.08, 0.1 }, { 0.9, 0.75, 0.1 }, { 0.85, 0.4, 0.65 }, { 0.9, 0.9, 0.9 }, { 0.45, 0.2, 0.75 } }

-- trees: x, y, kind (1 broad, 2 pine)
Park.TREES = {
  { -7400, -2650, 2 }, { -7400, -1400, 1 }, { -7400, -700, 2 }, { -7400, 0, 1 }, { -7400, 700, 2 }, { -7380, 1150, 1 },
  { -6800, 1050, 1 }, { -6200, 1100, 2 }, { -5600, 1060, 1 }, { -5000, 1100, 1 }, { -4600, 1050, 2 }, { -4150, 1100, 1 },
  { -4100, 300, 1 }, { -4100, -700, 2 }, { -4100, -1400, 1 }, { -4100, -2000, 1 }, { -4100, -2650, 2 },
  { -6300, -2840, 1 }, { -5800, -2840, 1 }, { -5300, -2840, 1 }, { -4800, -2840, 1 },
  { -6800, -2650, 1 }, { -6900, -1450, 2 },
}
-- lamps: x, y, with a real light
Park.LAMPS = { { -4250, -650, true }, { -4250, -1650, true }, { -4250, -2450, false }, { -6480, -1450, false },
  { -6480, -2500, true }, { -7180, -300, true }, { -7180, 500, false }, { -5300, 740, false } }
-- parked cars: row, bay (1..8), colour
Park.CARS = { { "north", 1, 1 }, { "north", 2, 3 }, { "north", 4, 2 }, { "north", 5, 4 }, { "north", 7, 5 },
  { "south", 2, 6 }, { "south", 3, 3 }, { "south", 6, 7 }, { "south", 8, 1 } }
Park.BENCHES = { { -6965, -480, 0 }, { -6965, 140, 0 }, { -5650, 765, 270 }, { -5050, 765, 270 } }

-- Everything that stands and can be bumped into, as boxes { x1, y1, x2, y2 }: for the tests and the veto.
function Park.solids()
  local list = {}
  for _, t in ipairs(Park.TREES) do list[#list + 1] = { t[1] - 15, t[2] - 15, t[1] + 15, t[2] + 15 } end
  for _, l in ipairs(Park.LAMPS) do list[#list + 1] = { l[1] - 8, l[2] - 8, l[1] + 8, l[2] + 8 } end
  for _, c in ipairs(Park.CARS) do
    local x, y = Park.bay(c[1], c[2])
    list[#list + 1] = { x - 92, y - 217, x + 92, y + 217 }
  end
  return list
end

-- The middle of a bay.
function Park.bay(row, i)
  local r = Park.ROW[row]
  return Park.LOT.x1 + 125 + (i - 1) * 250, (r[1] + r[2]) / 2
end

-- ctx: block(x1, y1, z1, x2, y2, z2, color, solid) -> actor; shape(mesh, x, y, z, size, paint, rot) for looks only;
-- glow(x1, y1, z1, x2, y2, z2, color); light(x, y, z) or nil; fence(x1, y1, x2, y2); scenery: the lawn is painted
-- already (then the ground is invisible).
function Park.build(ctx)
  local b, s, A, L = ctx.block, ctx.shape, Park.AREA, Park.LOT
  local paints = {}
  local function p(c) local key = table.concat(c, ",") paints[key] = paints[key] or { c[1], c[2], c[3] } return paints[key] end

  -- ground you can stand on; the scenery's lawn above the void is only paint
  b(A.x1, A.y1, -17, A.x2, A.y2, GROUND_TOP, not ctx.scenery and GRASS or nil)

  -- the fence: west (open for the road, but nobody gets through), south, north, and east south of the yard
  ctx.fence(A.x1 - 10, A.y1 - 10, A.x1, Park.ROAD.y1)
  ctx.fence(A.x1 - 10, Park.ROAD.y2, A.x1, A.y2 + 10)
  b(A.x1 - 10, Park.ROAD.y1, 0, A.x1, Park.ROAD.y2, 900, nil)
  ctx.fence(A.x1, A.y1 - 10, A.x2, A.y1)
  ctx.fence(A.x1, A.y2, A.x2, A.y2 + 10)
  ctx.fence(A.x2 - 10, A.y1, A.x2, -1690)                          -- into the yard's corner, no gap

  -- the car park
  b(L.x1, L.y1, -17, L.x2, L.y2, LOT_TOP, ASPHALT)
  for _, row in ipairs({ "north", "south" }) do
    local r = Park.ROW[row]
    for i = 0, 8 do
      local x = L.x1 + i * 250
      b(x - 5, r[1] + 20, LOT_TOP, x + 5, r[2] - 20, LOT_TOP + 0.4, LINE, false)
    end
  end
  local mid = (Park.ROW.aisle[1] + Park.ROW.aisle[2]) / 2
  for x = L.x1 + 100, L.x2 - 250, 300 do b(x, mid - 5, LOT_TOP, x + 150, mid + 5, LOT_TOP + 0.4, LINE, false) end
  b(L.x1 - 15, L.y2, -17, L.x2 + 15, L.y2 + 15, 12, KERB, false)                        -- kerbs, open to the road
  b(L.x1 - 15, L.y1 - 15, -17, L.x2 + 15, L.y1, 12, KERB, false)
  b(L.x2, L.y1, -17, L.x2 + 15, L.y2, 12, KERB, false)
  b(L.x1 - 15, L.y1, -17, L.x1, Park.ROAD.y1, 12, KERB, false)
  b(L.x1 - 15, Park.ROAD.y2, -17, L.x1, L.y2, 12, KERB, false)

  -- the road to the gate in the west fence, and on into the land if that is painted
  b(A.x1, Park.ROAD.y1, -17, L.x1 - 15, Park.ROAD.y2, LOT_TOP, ASPHALT)
  if ctx.scenery then b(A.x1 - 2400, Park.ROAD.y1, -1, A.x1, Park.ROAD.y2, LOT_TOP, ASPHALT, false) end
  local rmid = (Park.ROAD.y1 + Park.ROAD.y2) / 2
  for x = (ctx.scenery and A.x1 - 2350 or A.x1 + 50), L.x1 - 200, 300 do
    b(x, rmid - 5, LOT_TOP, x + 150, rmid + 5, LOT_TOP + 0.4, LINE, false)
  end
  -- the barrier: a post beside the road and a red and white arm across it, inside the fence
  local bx = A.x1 + 40
  b(bx - 15, Park.ROAD.y1 - 45, 0, bx + 15, Park.ROAD.y1 - 15, 110, YELLOW, true)
  local n = 0
  for y = Park.ROAD.y1 - 15, Park.ROAD.y2 - 50, 50 do
    n = n + 1
    b(bx - 4, y, 92, bx + 4, y + 50, 102, n % 2 == 1 and RED or LINE, false)
  end

  -- the sign "P" at the car park's corner, read from the walkway (looking west)
  local sy = L.y2 - 40
  s("Cylinder", -4245, sy, 150, { 8, 8, 300 }, p(STEEL))
  ctx.glow(-4253, sy - 40, 250, -4247, sy + 40, 330, SIGN)
  local boxes, dots = Letters.boxes("P")
  local d = math.min(50 / dots, 60 / 7)
  for _, q in ipairs(boxes) do
    local u1, u2 = -(q[1] + q[3] - dots / 2) * d, -(q[1] - dots / 2) * d
    ctx.glow(-4246.6, sy + u1, 290 - 3.5 * d + q[2] * d, -4246, sy + u2, 290 - 3.5 * d + (q[2] + q[4]) * d, WHITE)
  end

  -- parked cars, nose to the aisle
  for _, c in ipairs(Park.CARS) do
    local x, y = Park.bay(c[1], c[2])
    local nose = c[1] == "north" and -1 or 1
    local body = p(CARS[c[3]])
    local z = LOT_TOP
    s("Cube", x, y, z + 50, { 180, 430, 55 }, body)
    s("Cube", x, y - nose * 25, z + 101, { 162, 230, 48 }, p(GLASS))
    s("Cube", x, y - nose * 25, z + 128, { 150, 210, 6 }, body)
    for _, wx in ipairs({ -84, 84 }) do
      for _, wy in ipairs({ -140, 140 }) do
        s("Cylinder", x + wx, y + wy, z + 31, { 62, 62, 22 }, p(RUBBER), { Pitch = 90, Yaw = 0, Roll = 0 })
      end
      local fy = y + nose * 215.5
      ctx.glow(x + wx * 0.75 - 18, fy - 1.5, z + 56, x + wx * 0.75 + 18, fy + 1.5, z + 68, LAMP)
      s("Cube", x + wx * 0.75, y - nose * 215, z + 62, { 36, 4, 10 }, p(RED))
    end
    b(x - 92, y - 217, z, x + 92, y + 217, z + 131, nil)
  end

  -- paths
  for _, q in ipairs(Park.PATHS) do b(q[1], q[2], -17, q[3], q[4], PATH_TOP, PAVING, false) end

  -- the pond: a stone rim, water, a few lily pads
  local P = Park.POND
  s("Cylinder", P.x, P.y, 4.5, { P.sx + 50, P.sy + 50, 3 }, p(STONE))         -- 3 .. 6: a ring around the water
  s("Cylinder", P.x, P.y, 4.75, { P.sx, P.sy, 3.5 }, p(WATER))              -- 3 .. 6.5
  for i, o in ipairs({ { -120, 200 }, { 90, -260 }, { 140, 120 }, { -60, -90 } }) do
    s("Cylinder", P.x + o[1], P.y + o[2], 6.8, { 40 + i * 6, 40 + i * 6, 0.6 }, p(LEAVES[2]))
  end

  -- trees: a trunk to bump into, and a crown
  local seed = 11
  local function random(a, c) seed = (seed * 16807) % 2147483647 return a + (c - a) * seed / 2147483647 end
  for i, t in ipairs(Park.TREES) do
    local x, y = t[1], t[2]
    if t[3] == 2 then
      s("Cylinder", x, y, 60, { 26, 26, 120 }, p(BARK))
      s("Cone", x, y, 220, { 230, 230, 260 }, p(PINE))
      s("Cone", x, y, 380, { 170, 170, 220 }, p(PINE))
    else
      local h = random(210, 260)
      s("Cylinder", x, y, h / 2, { 30, 30, h }, p(BARK))
      local leaf = p(LEAVES[i % 3 + 1])
      s("Sphere", x, y, h + 60, { 280, 280, 220 }, leaf)
      s("Sphere", x + random(-60, 60), y + random(-60, 60), h + 140, { 200, 200, 170 }, leaf)
      s("Sphere", x + random(-80, 80), y + random(-80, 80), h + 20, { 180, 180, 140 }, leaf)
    end
    b(x - 15, y - 15, 0, x + 15, y + 15, 300, nil)
  end

  -- bushes along the north fence, between the trees
  for x = A.x1 + 300, A.x2 - 300, 300 do
    local free = true
    for _, t in ipairs(Park.TREES) do if math.abs(t[1] - x) < 160 and t[2] > 900 then free = false end end
    if free then s("Sphere", x + random(-40, 40), A.y2 - 70, 45, { random(120, 170), random(110, 150), 100 }, p(BUSH)) end
  end

  -- flower beds on both sides of the office's door
  local fx1, fx2 = Office.ROOM.x2 + 25, Office.ROOM.x2 + 95
  for _, r in ipairs({ { -620, -380 }, { -20, 460 } }) do        -- south of it the wall has power sockets
    b(fx1, r[1], -17, fx2, r[2], 6, SOIL, false)
    local k = 0
    for y = r[1] + 25, r[2] - 20, 38 do
      for _, x in ipairs({ fx1 + 18, fx2 - 18 }) do
        k = k + 1
        s("Sphere", x, y + (k % 2) * 12, 16, { 22, 22, 20 }, p(FLOWERS[k % #FLOWERS + 1]))
      end
    end
  end

  -- benches: seat, back and two legs; yaw 0 faces east (+X), 270 faces south (-Y)
  for _, q in ipairs(Park.BENCHES) do
    local x, y = q[1], q[2]
    if q[3] == 0 then
      s("Cube", x, y, 45, { 45, 170, 6 }, p(WOOD))
      s("Cube", x - 22, y, 75, { 5, 170, 40 }, p(WOOD))
      for _, o in ipairs({ -70, 70 }) do s("Cube", x - 5, y + o, 21, { 40, 6, 42 }, p(STEEL)) end
      b(x - 25, y - 85, 0, x + 23, y + 85, 95, nil)
    else
      s("Cube", x, y, 45, { 170, 45, 6 }, p(WOOD))
      s("Cube", x, y + 22, 75, { 170, 5, 40 }, p(WOOD))
      for _, o in ipairs({ -70, 70 }) do s("Cube", x + o, y + 5, 21, { 6, 40, 42 }, p(STEEL)) end
      b(x - 85, y - 23, 0, x + 85, y + 25, 95, nil)
    end
  end

  -- lamps along the paths, some with real light
  for _, l in ipairs(Park.LAMPS) do
    s("Cylinder", l[1], l[2], 200, { 12, 12, 400 }, p(STEEL))
    ctx.glow(l[1] - 20, l[2] - 20, 400, l[1] + 20, l[2] + 20, 412, LAMP)
    b(l[1] - 8, l[2] - 8, 0, l[1] + 8, l[2] + 8, 400, nil)
    if l[3] and ctx.light then ctx.light(l[1], l[2], 390) end
  end
end

return Park
