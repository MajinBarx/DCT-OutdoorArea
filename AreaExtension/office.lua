-- The office: a small building on the lawn west of the west yard, through a gate in the yard's back fence and along a
-- walkway. Staff work at the desks the player builds in it. Blocks are made by the caller's functions (ctx), so this
-- file only knows the shapes and where they go.
local Letters = require("letters")
local Office = {}

Office.MARK = "Mod_OutdoorArea_Office"
Office.ROOM = { x1 = -6110, x2 = -4550, y1 = -880, y2 = 480 }     -- inside the walls
Office.GATE = { a = -330, b = -70 }                               -- in the yard's back fence and the office's east wall
Office.WALK = { x1 = -4530, x2 = -3930 }
Office.FLOOR = 3.5                                                -- above the lawn
Office.WEST = -6130                                               -- the outer face of its west wall

local R, G = Office.ROOM, Office.GATE
local T, H = 20, 340                                              -- walls, height
local MID = (G.a + G.b) / 2
local WALL, BASE, CARPET, CEIL = { 0.78, 0.79, 0.80 }, { 0.10, 0.11, 0.13 }, { 0.09, 0.11, 0.15 }, { 0.70, 0.71, 0.72 }
local GLASS, MULLION, PATH, KERB = { 0.04, 0.10, 0.15 }, { 0.12, 0.13, 0.15 }, { 0.42, 0.42, 0.40 }, { 0.30, 0.30, 0.29 }
local ROOF, PANEL, SCREEN, TEXT = { 0.20, 0.21, 0.23 }, { 3, 3, 2.8 }, { 0.01, 0.02, 0.05 }, { 2.5, 2.5, 2.5 }
local BARS = { { 0.1, 1.6, 0.6 }, { 0.1, 0.9, 1.8 }, { 1.8, 1.2, 0.1 }, { 0.1, 1.6, 0.6 }, { 0.1, 0.9, 1.8 } }
local LEAF, EDGE = { 0.06, 0.14, 0.20 }, { 0.55, 0.57, 0.6 }

-- ctx: block(x1, y1, z1, x2, y2, z2, color, solid) -> actor; glow(x1, y1, z1, x2, y2, z2, color) -> actor;
-- light(x, y, z) or nil. Returns the leaves of the door: { a = actor, dir = -1 or 1, y = shut middle }.
function Office.build(ctx)
  local b, f = ctx.block, Office.FLOOR
  local x1, x2, y1, y2 = R.x1 - T, R.x2 + T, R.y1 - T, R.y2 + T
  -- walkway from the yard's gate to the door, with kerbs, a little above the lawn
  b(Office.WALK.x1, G.a, -17, Office.WALK.x2 + 10, G.b, f, PATH)
  b(Office.WALK.x1, G.a - 12, -17, Office.WALK.x2, G.a, f + 4, KERB, false)
  b(Office.WALK.x1, G.b, -17, Office.WALK.x2, G.b + 12, f + 4, KERB, false)
  -- floor, carpet, ceiling and roof
  b(x1, y1, -17, x2, y2, f, BASE)
  b(R.x1, R.y1, f, R.x2, R.y2, f + 0.6, CARPET, false)
  b(R.x1, R.y1, H - 2, R.x2, R.y2, H, CEIL, false)
  b(x1 - 20, y1 - 20, H, x2 + 20, y2 + 20, H + 25, ROOF)
  -- walls: a base band, a window band (100..240) on the long sides and the west side, the rest plain
  local function wall(ax1, ay1, ax2, ay2, windows)
    if not windows then b(ax1, ay1, 0, ax2, ay2, H, WALL); return end
    b(ax1, ay1, 0, ax2, ay2, 100, WALL)
    b(ax1, ay1, 240, ax2, ay2, H, WALL)
    local along = ax2 - ax1 > ay2 - ay1
    local len = along and ax2 - ax1 or ay2 - ay1
    local n = math.floor(len / 200)
    for i = 0, n do
      local s = (along and ax1 or ay1) + len * i / n
      if along then b(s - 6, ay1, 100, s + 6, ay2, 240, MULLION) else b(ax1, s - 6, 100, ax2, s + 6, 240, MULLION) end
    end
    if along then b(ax1, ay1 + 8, 100, ax2, ay2 - 8, 240, GLASS) else b(ax1 + 8, ay1, 100, ax2 - 8, ay2, 240, GLASS) end
  end
  wall(x1, y1, x2, R.y1, true)                                    -- south
  wall(x1, R.y2, x2, y2, true)                                    -- north
  wall(x1, R.y1, R.x1, R.y2, false)                               -- west: the screens hang here
  b(R.x2, R.y1, 0, x2, G.a, H, WALL)                              -- east, around the door
  b(R.x2, G.b, 0, x2, R.y2, H, WALL)
  b(R.x2, G.a, 230, x2, G.b, H, WALL)
  b(R.x2 - 2, G.a - 10, 0, x2 + 2, G.a, 232, MULLION, false)      -- door frame
  b(R.x2 - 2, G.b, 0, x2 + 2, G.b + 10, 232, MULLION, false)
  b(R.x2 - 2, G.a - 10, 230, x2 + 2, G.b + 10, 240, MULLION, false)
  -- the sign above the door, outside
  ctx.glow(x2 + 1, MID - 120, 255, x2 + 3, MID + 120, 300, { 0.02, 0.35, 0.25 })
  local function write(text, mid, zc, width, height, xa, xb, color, toward)
    local boxes, dots = Letters.boxes(text)
    local d = math.min(width / dots, height / 7)
    local bottom = zc - 3.5 * d
    for _, q in ipairs(boxes) do
      local u1, u2 = (q[1] - dots / 2) * d, (q[1] + q[3] - dots / 2) * d
      if toward < 0 then u1, u2 = -u2, -u1 end
      ctx.glow(xa, mid + u1, bottom + q[2] * d, xb, mid + u2, bottom + (q[2] + q[4]) * d, color)
    end
  end
  write("OFFICE", MID, 277, 200, 30, x2 + 3, x2 + 3.6, TEXT, -1)    -- read looking west: left is +Y
  -- light panels in the ceiling and lamps under them
  for _, x in ipairs({ -5800, -5330, -4860 }) do
    for _, y in ipairs({ -560, 160 }) do
      ctx.glow(x - 60, y - 120, H - 4, x + 60, y + 120, H - 2, PANEL)
      if ctx.light then ctx.light(x, y, H - 30) end
    end
  end
  -- two small screens on the west wall, beside the game's ops screen (main.lua puts a copy of it in the middle)
  local sx = R.x1
  for _, y in ipairs({ -760, 360 }) do                            -- two smaller screens beside it
    ctx.block(sx, y - 90, 120, sx + 6, y + 90, 230, MULLION, false)
    ctx.glow(sx + 6, y - 84, 126, sx + 7, y + 84, 224, SCREEN)
    for k = 0, 3 do ctx.glow(sx + 7, y - 70, 140 + k * 22, sx + 7.6, y - 70 + 40 + ((k * 53) % 100), 150 + k * 22, BARS[k + 1]) end
  end
  -- the door: two glass leaves that slide apart
  local leaves = {}
  for _, s in ipairs({ -1, 1 }) do
    local ya, yb = s < 0 and G.a or MID, s < 0 and MID or G.b
    local a = b(R.x2 + 8, ya, f, R.x2 + 12, yb, 230, LEAF, false)
    leaves[#leaves + 1] = { a = a, dir = s, y = (ya + yb) / 2, x = R.x2 + 10, z = (f + 230) / 2 }
    local e = b(R.x2 + 7, s < 0 and MID - 4 or MID, f, R.x2 + 13, s < 0 and MID or MID + 4, 230, EDGE, false)
    leaves[#leaves + 1] = { a = e, dir = s, y = s < 0 and MID - 2 or MID + 2, x = R.x2 + 10, z = (f + 230) / 2 }
  end
  return leaves
end

-- open: 0 shut .. 1 open. Each leaf slides to its side by most of its width.
function Office.slide(leaves, open, exists)
  local s = open * open * (3 - 2 * open)
  local run = (G.b - G.a) / 2 - 12
  for _, l in ipairs(leaves) do
    if exists(l.a) then l.a:K2_SetActorLocation({ X = l.x, Y = l.y + l.dir * run * s, Z = l.z }, false, {}, false) end
  end
end

-- Somebody near the door, inside or out.
function Office.wanted(q) return q.X > -4900 and q.X < -4250 and math.abs(q.Y - MID) < 260 end

-- The copy of the game's ops screen: on the west wall, facing the room, like the hall's on its east wall.
Office.OPS = { x = R.x1 + 9, y = MID, z = 180 }
-- Its network hub: on its console, left of the screen seen from the room, like the hall's first hub.
Office.HUB = { x = R.x1 + 78, y = MID + 90, z = 30 }

function Office.inside(x, y) return x > R.x1 and x < R.x2 and y > R.y1 and y < R.y2 end

-- A footprint in the way of the door, inside the office.
function Office.blocks(x1, y1, x2, y2)
  return x1 < R.x2 and x2 > R.x2 - 150 and y1 < G.b + 30 and y2 > G.a - 30
end

return Office
