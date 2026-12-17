-- A city skyline far away, all round the Datacenter: only a backdrop inside the painted sky, nothing to walk to.
-- Two rings of towers between the edge of the lawn and the sky, the far one lighter, as if in haze. The shapes are
-- made by the caller's function (ctx.shape), so this file only knows where they go.
local Skyline = {}

Skyline.NEAR = 11000                     -- cm from the middle of the sky to the front of the near ring
Skyline.FAR = 11800                      -- ... of the far ring
Skyline.DEPTH = 300
Skyline.TOP = 12900                      -- nothing reaches the sky's plates (radius 13000)

-- Paints: { r, g, b }. The far ring is paler, the near ring has glass in front.
Skyline.PAINT = {
  far = { { 0.42, 0.52, 0.64 }, { 0.46, 0.56, 0.68 }, { 0.40, 0.49, 0.61 } },
  near = { { 0.27, 0.33, 0.42 }, { 0.31, 0.37, 0.46 }, { 0.24, 0.30, 0.38 }, { 0.34, 0.39, 0.47 } },
  glass = { 0.52, 0.66, 0.80 },
  roof = { 0.20, 0.24, 0.30 },
}

local function paints(list)
  local out = {}
  for i, c in ipairs(list) do out[i] = { c[1], c[2], c[3] } end
  return out
end

-- ctx: shape(mesh, x, y, z, size, paint, rot) -> component; center { x, y }; ground (z of the lawn's top);
-- gaps: list of { angle, half } in degrees where the near ring leaves room (a road into town).
-- Returns the towers: { x, y, angle, r, w, h, ring }.
function Skyline.build(ctx)
  local P = Skyline.PAINT
  local far, near, glass, roof = paints(P.far), paints(P.near), { P.glass[1], P.glass[2], P.glass[3] }, { P.roof[1], P.roof[2], P.roof[3] }
  local seed = 4242                                      -- the same town every time
  local function random(a, b)
    seed = (seed * 16807) % 2147483647
    return a + (b - a) * seed / 2147483647
  end
  local function pick(list) return list[1 + math.floor(random(0, #list - 0.001))] end
  local function in_gap(deg)
    for _, g in ipairs(ctx.gaps or {}) do
      local d = (deg - g.angle + 540) % 360 - 180
      if math.abs(d) < g.half then return true end
    end
    return false
  end
  local C, g0, towers = ctx.center, ctx.ground, {}
  local function lit(c) c:SetLightingChannels(true, false, true) end   -- like the clouds: the sky's lamp too

  -- One tower: its front faces the middle. r: the radius of its front.
  local function tower(deg, r, w, h, paint, ring)
    local rad = math.rad(deg)
    local cx, cy = math.cos(rad), math.sin(rad)
    local mid = r + Skyline.DEPTH / 2
    local rot = { Pitch = 0, Yaw = deg, Roll = 0 }
    lit(ctx.shape("Cube", C.x + mid * cx, C.y + mid * cy, g0 + h / 2, { Skyline.DEPTH, w, h }, paint, rot))
    towers[#towers + 1] = { x = C.x + r * cx, y = C.y + r * cy, angle = deg, r = r, w = w, h = h, ring = ring }
    return rad, cx, cy
  end

  -- the far ring: tall and pale
  local deg = 0
  while deg < 360 do
    local w = random(500, 1100)
    local step = math.deg(w / Skyline.FAR) + random(0.3, 1.6)
    local h = random(1100, 3900)
    if random(0, 1) < 0.12 then h = random(3900, 4200) end
    tower(deg, Skyline.FAR, w, h, pick(far), "far")
    deg = deg + step
  end

  -- the near ring: lower and darker, with glass strips and flat roofs; leaves room where a road leads into town
  deg = random(0, 2)
  while deg < 360 do
    local w = random(450, 1000)
    local step = math.deg(w / Skyline.NEAR) + random(1.2, 4.5)
    if not in_gap(deg) and not in_gap(deg + math.deg(w / 2 / Skyline.NEAR)) and not in_gap(deg - math.deg(w / 2 / Skyline.NEAR)) then
      local h = random(500, 2300)
      local rad, cx, cy = tower(deg, Skyline.NEAR, w, h, pick(near), "near")
      local tx, ty = -cy, cx                               -- along the front
      local n = w > 700 and 3 or 2
      for k = 1, n do
        local off = (k - (n + 1) / 2) * w / (n + 0.6)
        local x, y = C.x + (Skyline.NEAR - 3) * cx + off * tx, C.y + (Skyline.NEAR - 3) * cy + off * ty
        lit(ctx.shape("Cube", x, y, g0 + h / 2 + 40, { 6, w / (n + 1.6), h - 240 }, glass, { Pitch = 0, Yaw = deg, Roll = 0 }))
      end
      local mid = Skyline.NEAR + Skyline.DEPTH / 2
      lit(ctx.shape("Cube", C.x + mid * cx, C.y + mid * cy, g0 + h + 20, { Skyline.DEPTH - 60, w - 60, 40 }, roof, { Pitch = 0, Yaw = deg, Roll = 0 }))
      if h > 1800 and random(0, 1) < 0.5 then              -- an aerial on some of the tall ones
        lit(ctx.shape("Cylinder", C.x + mid * cx, C.y + mid * cy, g0 + h + 40 + 200, { 14, 14, 400 }, roof))
      end
    end
    deg = deg + step
  end
  return towers
end

return Skyline
