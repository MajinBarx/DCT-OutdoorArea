-- Live view through the doorway: each face of the doorway gets a flat panel that shows what a camera behind it sees.
-- The camera sits at the player's eye, looks straight through the wall and uses an off-axis projection whose window
-- is exactly the door opening. Its near plane is the cut: everything between the eye and the cut, such as the hall's
-- wall, is left out.
--
-- The idea and the projection come from the mod "The Office" by p0st21 (MIT License,
-- https://github.com/p0st21/DCT-TheOffice, see LICENSE-TheOffice.txt). Here it is turned to the east wall, where the doorway faces along X.
local Portal = {}

Portal.RANGE = 1500        -- cameras only run while the player is this close to the door (cm)
Portal.MIN = 5             -- ... and at least this far in front of the panel
local UNLIT = "/Engine/EngineMaterials/Widget3DPassThrough_Opaque_OneSided.Widget3DPassThrough_Opaque_OneSided"

local function valid(o)
  if o == nil then return false end
  local ok, r = pcall(function() return o:IsValid() end)
  return ok and r == true
end

-- An off-axis perspective (UE's reversed Z, row vectors): the window l..r, b..t lies at distance dist in front of the
-- eye; nothing nearer than near is drawn.
function Portal.matrix(dist, near, l, r, b, t)
  local A, B = 2 * dist / (r - l), 2 * dist / (t - b)
  local C, D = -(r + l) / (r - l), -(t + b) / (t - b)
  return { XPlane = { X = A, Y = 0, Z = 0, W = 0 }, YPlane = { X = 0, Y = B, Z = 0, W = 0 },
    ZPlane = { X = C, Y = D, Z = 0, W = 1 }, WPlane = { X = 0, Y = 0, Z = near, W = 0 } }
end

-- The window of the door, seen from eye: left, right, bottom, top, relative to the eye. side = 1: the viewer is in
-- the hall and looks east (+X), so +Y is on the right. side = -1: the viewer is in the yard and looks west.
function Portal.window(door, side, eye)
  local b, t = door.z1 - eye.Z, door.z2 - eye.Z
  if side > 0 then return door.y1 - eye.Y, door.y2 - eye.Y, b, t end
  return eye.Y - door.y2, eye.Y - door.y1, b, t
end

-- One side of the doorway. o: { world, door = { y1, y2, z1, z2 }, side, plane = x of the panel, cut = x of the near
-- plane, view = how far the camera sees, list = actors to remove later, leaf = what shows while the camera rests,
-- hide_actors = actors this camera leaves out, pixels = height of the picture }.
function Portal.create(o)
  local d = o.door
  local K = StaticFindObject("/Script/Engine.Default__KismetRenderingLibrary")
  local height = o.pixels or 1024
  local width = math.floor(height * (d.y2 - d.y1) / (d.z2 - d.z1) + 0.5)
  local rt = K:CreateRenderTarget2D(o.world, width, height, 2, { R = 0, G = 0, B = 0, A = 1 }, false, false)
  if not valid(rt) then error("no render target", 0) end

  local cam = o.world:SpawnActor(StaticFindObject("/Script/Engine.SceneCapture2D"),
    { X = o.plane - 300 * o.side, Y = (d.y1 + d.y2) / 2, Z = 160 }, { Pitch = 0, Yaw = 0, Roll = 0 })
  if not valid(cam) then error("no camera", 0) end
  o.list[#o.list + 1] = cam
  cam:K2_SetActorRotation({ Pitch = 0, Yaw = o.side > 0 and 0 or 180, Roll = 0 }, false)
  local c = cam.CaptureComponent2D
  c.TextureTarget = rt
  c.CaptureSource = 2                                     -- final colour, as the player sees it
  c.bUseCustomProjectionMatrix = true
  c.bCaptureEveryFrame = false
  c.bCaptureOnMovement = false
  pcall(function() c.MaxViewDistanceOverride = o.view end)

  local panel = o.world:SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),
    { X = o.plane, Y = (d.y1 + d.y2) / 2, Z = (d.z1 + d.z2) / 2 }, { Pitch = 0, Yaw = 0, Roll = 0 })
  if not valid(panel) then error("no panel", 0) end
  o.list[#o.list + 1] = panel
  local m = panel.StaticMeshComponent
  m:SetMobility(2)
  m:SetStaticMesh(StaticFindObject("/Engine/BasicShapes/Plane.Plane"))
  m:SetCollisionEnabled(0)
  m:SetCastShadow(false)
  local mat = m:CreateDynamicMaterialInstance(0, StaticFindObject(UNLIT), FName("None"))
  if not valid(mat) then error("no panel material", 0) end
  mat:SetTextureParameterValue(FName("SlateUI"), rt)
  -- The plane faces up. Roll 90 stands it up facing +Y (as in The Office); the yaw turns it to face the viewer,
  -- with the picture's left on the viewer's left.
  panel:K2_SetActorRotation({ Pitch = 0, Yaw = o.side > 0 and 90 or -90, Roll = 90 }, false)
  panel:SetActorScale3D({ X = (d.y2 - d.y1) / 100, Y = (d.z2 - d.z1) / 100, Z = 1 })

  local v = { cam = cam, panel = panel, comp = c, rt = rt, door = d, side = o.side, plane = o.plane, cut = o.cut,
    leaf = o.leaf or {}, on = false }
  Portal.show(v, false)
  return v
end

-- Things that no camera may see: the panels of both sides, and the painted view of the other side.
function Portal.hide(views, actors)
  for _, v in ipairs(views) do
    for _, a in ipairs(actors) do pcall(function() v.comp:HideActorComponents(a, false) end) end
    for _, w in ipairs(views) do pcall(function() v.comp:HideActorComponents(w.panel, false) end) end
  end
end

-- on: the live picture; off: the painted view (o.leaf). The panel holds the last picture, so it is hidden while the
-- camera rests.
function Portal.show(v, on)
  pcall(function() v.panel:SetActorHiddenInGame(not on) end)
  for _, a in ipairs(v.leaf) do pcall(function() a:SetActorHiddenInGame(on) end) end
end

-- Every frame: the camera of the side the player is on follows the eye; the other one rests.
function Portal.update(views, eye, look)
  for _, v in ipairs(views) do
    if valid(v.cam) then
      local d = v.door
      local dist = (v.plane - eye.X) * v.side               -- in front of this panel
      local mx, my = v.plane - eye.X, (d.y1 + d.y2) / 2 - eye.Y
      local far = mx * mx + my * my > Portal.RANGE * Portal.RANGE
      local facing = look.X * mx + look.Y * my > 0          -- the door is in front of the player
      local on = dist > Portal.MIN and not far and facing
      if on ~= v.on then
        v.on = on
        v.comp.bCaptureEveryFrame = on
        if not on then Portal.show(v, false); v.shown = nil end
      end
      if on then
        local near = (v.cut - eye.X) * v.side
        v.comp.CustomProjectionMatrix = Portal.matrix(dist, near, Portal.window(d, v.side, eye))
        v.cam:K2_SetActorLocation({ X = eye.X, Y = eye.Y, Z = eye.Z }, false, {}, false)
        -- The panel comes back one frame after the camera starts, so it never shows the picture from last time.
        v.shown = (v.shown or 0) + 1
        if v.shown == 2 then Portal.show(v, true) end
      end
    end
  end
end

return Portal
