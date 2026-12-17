-- The west yard: a second fenced yard behind the west wall of the Datacenter hall, bought on its own. Its door is
-- the hall's steel double door, which swings out into the yard when somebody comes near. Blocks are made by the
-- caller's functions (ctx), so this file only knows the shapes and where they go.
local West = {}

West.MARK = "Mod_OutdoorArea_West"
West.WALL = { x = -2015, half = 15 }                                    -- the hall's west wall (collision box)
West.GATE = { a = -326, b = -74, top = 255 }                            -- the double door, as in shell.lua
West.YARD = { x1 = -3930, x2 = -2030, y1 = -1700, y2 = 1300 }
West.FREE = 150                                                         -- cm kept free in front of the door, inside
-- A gate for lorries in the north fence: only for looks, nobody walks through (the fence's wall stays). It slides
-- open toward the hall while a lorry is near.
West.TRUCK = { a = -3280, b = -2680, top = 250 }
-- The game's freight dock by the west door moves in front of the gate while the yard is there: lorries then come
-- from the north and back up to the gate (tried in game 2026-12-17: the crates land on the pad).
-- A road for the lorries from the gate north into town (only with the scenery; only looks, the lorries drive by
-- themselves). It ends in a gap of the skyline's near ring.
West.ROAD = { x1 = -3250, x2 = -2710, y1 = 1312, y2 = 10690, top = 4.6 }
West.DOCK = { home = { X = -1900, Y = -200, Z = 1, yaw = 180 }, yard = { X = -2980, Y = 1200, Z = 1, yaw = 90 } }

local G, Y = West.GATE, West.YARD
local MID, HALF = (G.a + G.b) / 2, (G.b - G.a) / 2
local OUT = -2030                                                       -- the outer face of the wall: the hinges
local GROUND = { 0.16, 0.17, 0.18 }
local LEAF, EDGE, BAR, DARK = { 0.09, 0.115, 0.15 }, { 0.02, 0.024, 0.032 }, { 0.55, 0.57, 0.6 }, { 0.02, 0.02, 0.025 }
local STEEL, RAIL, YELLOW = { 0.32, 0.35, 0.38 }, { 0.45, 0.48, 0.5 }, { 0.9, 0.55, 0.05 }

-- ctx: block(x1, y1, z1, x2, y2, z2, color, solid) -> actor; fence(x1, y1, x2, y2); lamp(x, y) or nil;
-- floor (height of the halls); gate { a, b } or nil: an opening in the back fence. Returns the swinging parts.
function West.build(ctx)
  local f = ctx.floor
  local parts = {}
  ctx.block(Y.x1, Y.y1, f - 20, -2000, Y.y2, f, GROUND).StaticMeshComponent:SetMobility(1)
  if ctx.gate then                                        -- a gate in the back fence, to the office's walkway
    ctx.fence(Y.x1 - 10, Y.y1, Y.x1, ctx.gate.a)
    ctx.fence(Y.x1 - 10, ctx.gate.b, Y.x1, Y.y2)
  else
    ctx.fence(Y.x1 - 10, Y.y1, Y.x1, Y.y2)
  end
  ctx.fence(Y.x1, Y.y1 - 10, Y.x2, Y.y1)
  local T = West.TRUCK
  ctx.fence(Y.x1, Y.y2, T.a - 12, Y.y2 + 10)
  ctx.fence(T.b + 12, Y.y2, Y.x2, Y.y2 + 10)
  ctx.block(T.a - 12, Y.y2, 0, T.b + 12, Y.y2 + 10, 900, nil)  -- nobody gets out through the gate
  -- posts with yellow caps, a rail outside along the fence, and the sliding leaf
  for _, x in ipairs({ T.a - 24, T.b }) do
    ctx.block(x, Y.y2 - 7, 0, x + 24, Y.y2 + 17, T.top + 30, STEEL, false)
    ctx.block(x - 1, Y.y2 - 8, T.top + 30, x + 25, Y.y2 + 18, T.top + 40, YELLOW, false)
  end
  ctx.block(T.a, Y.y2 + 13, 0, Y.x2 - 30, Y.y2 + 21, 4, STEEL, false)
  local slide = {}
  local function leaf(x1, z1, x2, z2, color)
    local a = ctx.block(x1, Y.y2 + 14, z1, x2, Y.y2 + 20, z2, color, false)
    slide[#slide + 1] = { a = a, x = (x1 + x2) / 2, y = Y.y2 + 17, z = (z1 + z2) / 2 }
  end
  leaf(T.a, 6, T.b, 14, STEEL)                            -- frame
  leaf(T.a, T.top - 8, T.b, T.top, STEEL)
  leaf(T.a, 120, T.b, 128, STEEL)
  leaf(T.a, 14, T.a + 8, T.top - 8, STEEL)
  leaf(T.b - 8, 14, T.b, T.top - 8, STEEL)
  for x = T.a + 30, T.b - 30, 30 do leaf(x - 2, 14, x + 2, T.top - 8, RAIL) end
  local m = (T.a + T.b) / 2
  leaf(m - 70, 150, m + 70, 200, YELLOW)                  -- a warning plate with black stripes
  for k = -2, 2 do leaf(m + k * 28 - 6, 152, m + k * 28 + 6, 198, DARK) end
  parts.truck = slide
  if ctx.lamp then for _, y in ipairs({ -1200, -200, 800 }) do ctx.lamp(-3200, y) end end
  -- the sides of the opening, from the hall to the yard
  ctx.block(OUT, G.a, f, -2000, G.a + 1.5, G.top, EDGE, false)
  ctx.block(OUT, G.b - 1.5, f, -2000, G.b, G.top, EDGE, false)
  ctx.block(OUT, G.a, G.top - 1.5, -2000, G.b, G.top, EDGE, false)

  -- The two leaves, hinged at the outer face. Each part: offsets from its hinge with the door shut.
  local function part(hinge, turn, dx1, dy1, z1, dx2, dy2, z2, color)
    local a = ctx.block(OUT + dx1, hinge + dy1, z1, OUT + dx2, hinge + dy2, z2, color, false)
    parts[#parts + 1] = { a = a, hinge = hinge, turn = turn, cx = (dx1 + dx2) / 2, cy = (dy1 + dy2) / 2, cz = (z1 + z2) / 2 }
  end
  for _, l in ipairs({ { G.a, 1 }, { G.b, -1 } }) do
    local h, s = l[1], l[2]                               -- s: the leaf lies toward +Y (1) or -Y (-1) of its hinge
    local function across(d1, d2) return math.min(s * d1, s * d2), math.max(s * d1, s * d2) end
    local y1, y2 = across(1, HALF - 1)
    part(h, s, 0, y1, f + 0.5, 4, y2, G.top - 1, LEAF)
    y1, y2 = across(25, HALF - 20)
    part(h, s, 4, y1, 118, 6.5, y2, 123, BAR)              -- push bar, on the hall side
    y1, y2 = across(HALF - 18, HALF - 8)
    part(h, s, -2, y1, 100, 0, y2, 140, DARK)              -- pull plate, on the yard side
  end
  return parts
end

-- Puts the parts at `open` (0 shut .. 1 wide open, eased). They swing out, away from the hall.
function West.swing(parts, open, exists)
  local s = open * open * (3 - 2 * open)
  for _, p in ipairs(parts) do
    if exists(p.a) then
      local phi = math.rad(90 * s * p.turn)
      local c, n = math.cos(phi), math.sin(phi)
      p.a:K2_SetActorLocation({ X = OUT + p.cx * c - p.cy * n, Y = p.hinge + p.cx * n + p.cy * c, Z = p.cz }, false, {}, false)
      p.a:K2_SetActorRotation({ Pitch = 0, Yaw = 90 * s * p.turn, Roll = 0 }, false)
    end
  end
end

-- Puts the lorry gate at `open` (0 shut .. 1 open): its leaf slides toward the hall, outside the fence.
function West.slide(slide, open, exists)
  local s = open * open * (3 - 2 * open)
  local d = s * (West.TRUCK.b - West.TRUCK.a + 30)
  for _, p in ipairs(slide or {}) do
    if exists(p.a) then p.a:K2_SetActorLocation({ X = p.x + d, Y = p.y, Z = p.z }, false, {}, false) end
  end
end

-- A lorry near the gate, inside or out.
function West.lorry(q) return math.abs(q.X - (West.TRUCK.a + West.TRUCK.b) / 2) < 900 and math.abs(q.Y - Y.y2) < 2500 end

-- Somebody near the door, on either side.
function West.wanted(q) return q.X > -2330 and q.X < -1700 and math.abs(q.Y - MID) < HALF + 160 end

function West.inside(x, y) return x > Y.x1 and x < Y.x2 and y > Y.y1 and y < Y.y2 end

-- A footprint that blocks the door: in front of it in the hall, or where the leaves swing in the yard.
function West.blocks(x1, y1, x2, y2, outside)
  local a, b = G.a - 30, G.b + 30
  local function over(p1, q1, p2, q2) return x1 < p2 and x2 > p1 and y1 < q2 and y2 > q1 end
  if over(-2000, a, -2000 + West.FREE, b) then return true end
  return outside and over(OUT - HALF - 40, a, OUT, b)
end

return West
