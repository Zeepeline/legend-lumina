-- build_monsters_p1.lua
-- SW-V1 (P1): Perombakan 9 Monster Non-Humanoid & Bos Ratu Jamur Legenda Lumina
-- Gaya: Cozy Storybook Action-RPG 50 deg (selaras esh_ember_slime.png & esh_golem.png)
-- Jalankan: /opt/homebrew/bin/aseprite -b --script tools/art/monsters/build_monsters_p1.lua

local root = app.params["root"] or "/Users/herlambang/Documents/legend-lumina"
local pc = app.pixelColor

local function hex(s)
  local h = s:gsub("#", "")
  local r = tonumber(h:sub(1, 2), 16)
  local g = tonumber(h:sub(3, 4), 16)
  local b = tonumber(h:sub(5, 6), 16)
  return pc.rgba(r, g, b, 255)
end

local function makePal(def)
  local p = {}
  for k, v in pairs(def) do
    p[k] = hex(v)
  end
  return p
end

-- ============================================================================
-- Buffer Cell Drawing Library (terisolasi per sel -> 0% piksel bocor antar sel)
-- ============================================================================
local Cell = {}
Cell.__index = Cell

function Cell.new(w, h)
  local self = setmetatable({ w = w, h = h, px = {} }, Cell)
  return self
end

function Cell:key(x, y)
  return y * self.w + x
end

function Cell:set(x, y, c)
  x = math.floor(x + 0.5)
  y = math.floor(y + 0.5)
  if x >= 0 and x < self.w and y >= 0 and y < self.h then
    self.px[y * self.w + x] = c
  end
end

function Cell:get(x, y)
  if x < 0 or x >= self.w or y < 0 or y >= self.h then return nil end
  return self.px[y * self.w + x]
end

function Cell:clear(x, y)
  x = math.floor(x + 0.5)
  y = math.floor(y + 0.5)
  if x >= 0 and x < self.w and y >= 0 and y < self.h then
    self.px[y * self.w + x] = nil
  end
end

function Cell:rect(x0, y0, w, h, c)
  for y = math.floor(y0 + 0.5), math.floor(y0 + h - 0.5) do
    for x = math.floor(x0 + 0.5), math.floor(x0 + w - 0.5) do
      self:set(x, y, c)
    end
  end
end

function Cell:ellipse(cx, cy, rx, ry, c)
  if rx <= 0 or ry <= 0 then return end
  local x0 = math.max(0, math.floor(cx - rx - 1))
  local x1 = math.min(self.w - 1, math.ceil(cx + rx + 1))
  local y0 = math.max(0, math.floor(cy - ry - 1))
  local y1 = math.min(self.h - 1, math.ceil(cy + ry + 1))
  for y = y0, y1 do
    local dy = (y - cy) / ry
    for x = x0, x1 do
      local dx = (x - cx) / rx
      if dx * dx + dy * dy <= 1.0 then
        self:set(x, y, c)
      end
    end
  end
end

-- Shaded ellipse with top-left directional cozy storybook ramp (4 tones: d, m, b, h)
function Cell:shadedEllipse(cx, cy, rx, ry, ramp, lx, ly)
  lx = lx or -0.42
  ly = ly or -0.52
  local x0 = math.max(0, math.floor(cx - rx - 1))
  local x1 = math.min(self.w - 1, math.ceil(cx + rx + 1))
  local y0 = math.max(0, math.floor(cy - ry - 1))
  local y1 = math.min(self.h - 1, math.ceil(cy + ry + 1))
  for y = y0, y1 do
    local dy = (y - cy) / ry
    for x = x0, x1 do
      local dx = (x - cx) / rx
      local d2 = dx * dx + dy * dy
      if d2 <= 1.0 then
        local z = math.sqrt(math.max(0.0, 1.0 - d2))
        local dot = dx * lx + dy * ly + z * 0.72
        local c = ramp[2]
        if dot > 0.78 and ramp[4] then
          c = ramp[4]
        elseif dot > 0.44 and ramp[3] then
          c = ramp[3]
        elseif dot < 0.08 then
          c = ramp[1]
        end
        self:set(x, y, c)
      end
    end
  end
end

-- Squircle / blob with organic top/bottom taper and clean flat-rounded base (no bottom nub!)
function Cell:shadedBlob(cx, cy, rx, ry, ramp, topTaper, botFlat, lx, ly)
  topTaper = topTaper or 0.0
  botFlat = botFlat or 0.0
  lx = lx or -0.40
  ly = ly or -0.55
  local maxBotY = math.floor(cy + ry * (1.0 - botFlat * 0.25) + 0.5)
  local x0 = math.max(0, math.floor(cx - rx - 2))
  local x1 = math.min(self.w - 1, math.ceil(cx + rx + 2))
  local y0 = math.max(0, math.floor(cy - ry - 2))
  local y1 = math.min(self.h - 1, math.min(maxBotY, math.ceil(cy + ry + 2)))
  for y = y0, y1 do
    local rawDy = (y - cy) / ry
    if rawDy >= -1.02 and rawDy <= 1.02 then
      local dy = rawDy
      local wFactor = 1.0 + dy * topTaper
      if dy > 0 and botFlat > 0 then
        -- Smooth squircle curve near bottom so base sits flat & crisp without a 1px center nub
        dy = dy * (1.0 + botFlat * 0.55 * dy * dy)
      end
      if wFactor > 0.15 then
        local erx = rx * wFactor
        for x = x0, x1 do
          local dx = (x - cx) / erx
          local d2 = dx * dx + dy * dy
          if d2 <= 1.0 then
            local z = math.sqrt(math.max(0.0, 1.0 - d2))
            local dot = dx * lx + dy * ly + z * 0.70
            local c = ramp[2]
            if dot > 0.76 and ramp[4] then
              c = ramp[4]
            elseif dot > 0.42 and ramp[3] then
              c = ramp[3]
            elseif dot < 0.06 then
              c = ramp[1]
            end
            self:set(x, y, c)
          end
        end
      end
    end
  end
end

-- Tapered thick line / capsule (great for vines, roots, arms, flame tongues)
function Cell:capsule(x0, y0, x1, y1, r0, r1, c)
  local steps = math.max(4, math.ceil(math.sqrt((x1 - x0)^2 + (y1 - y0)^2) * 2.5))
  for i = 0, steps do
    local t = i / steps
    local x = x0 + (x1 - x0) * t
    local y = y0 + (y1 - y0) * t
    local r = r0 + (r1 - r0) * t
    self:ellipse(x, y, r, r, c)
  end
end

-- Shaded capsule (draws shadow base + offset highlight core)
function Cell:shadedCapsule(x0, y0, x1, y1, r0, r1, cDark, cMid, cLight)
  self:capsule(x0, y0, x1, y1, r0, r1, cDark)
  if r0 > 1.0 or r1 > 1.0 then
    self:capsule(x0 - 0.4, y0 - 0.5, x1 - 0.4, y1 - 0.5, math.max(0.5, r0 * 0.72), math.max(0.5, r1 * 0.72), cMid)
  end
  if cLight and (r0 > 1.4 or r1 > 1.4) then
    self:capsule(x0 - 0.7, y0 - 0.8, x1 - 0.7, y1 - 0.8, math.max(0.4, r0 * 0.38), math.max(0.4, r1 * 0.38), cLight)
  end
end

-- Quadratic Bezier curve capsule
function Cell:bezierCapsule(x0, y0, cx, cy, x1, y1, r0, r1, c)
  local steps = 28
  for i = 0, steps do
    local t = i / steps
    local u = 1 - t
    local x = u * u * x0 + 2 * u * t * cx + t * t * x1
    local y = u * u * y0 + 2 * u * t * cy + t * t * y1
    local r = r0 + (r1 - r0) * t
    self:ellipse(x, y, r, r, c)
  end
end

function Cell:line(x0, y0, x1, y1, c)
  x0 = math.floor(x0 + 0.5)
  y0 = math.floor(y0 + 0.5)
  x1 = math.floor(x1 + 0.5)
  y1 = math.floor(y1 + 0.5)
  local dx = math.abs(x1 - x0)
  local sx = x0 < x1 and 1 or -1
  local dy = -math.abs(y1 - y0)
  local sy = y0 < y1 and 1 or -1
  local err = dx + dy
  while true do
    self:set(x0, y0, c)
    if x0 == x1 and y0 == y1 then break end
    local e2 = 2 * err
    if e2 >= dy then err = err + dy; x0 = x0 + sx end
    if e2 <= dx then err = err + dx; y0 = y0 + sy end
  end
end

-- Polygon fill (scanline)
function Cell:poly(pts, c)
  local minY, maxY = self.h - 1, 0
  for _, p in ipairs(pts) do
    if p[2] < minY then minY = math.floor(p[2]) end
    if p[2] > maxY then maxY = math.ceil(p[2]) end
  end
  minY = math.max(0, minY)
  maxY = math.min(self.h - 1, maxY)
  local n = #pts
  for y = minY, maxY do
    local nodes = {}
    local j = n
    for i = 1, n do
      local yi, yj = pts[i][2], pts[j][2]
      local xi, xj = pts[i][1], pts[j][1]
      if (yi < y and yj >= y) or (yj < y and yi >= y) then
        local ix = xi + (y - yi) / (yj - yi) * (xj - xi)
        table.insert(nodes, ix)
      end
      j = i
    end
    table.sort(nodes)
    for k = 1, #nodes, 2 do
      if nodes[k + 1] then
        local xStart = math.max(0, math.ceil(nodes[k] - 0.49))
        local xEnd = math.min(self.w - 1, math.floor(nodes[k + 1] + 0.49))
        for x = xStart, xEnd do
          self:set(x, y, c)
        end
      end
    end
  end
end

-- Clean 4-neighbor outer silhouette outline (respects cell bounds!)
function Cell:outline(outCol)
  local toDraw = {}
  local dirs = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }
  for y = 0, self.h - 1 do
    for x = 0, self.w - 1 do
      if not self:get(x, y) then
        for _, d in ipairs(dirs) do
          if self:get(x + d[1], y + d[2]) then
            table.insert(toDraw, { x, y })
            break
          end
        end
      end
    end
  end
  for _, pt in ipairs(toDraw) do
    self:set(pt[1], pt[2], outCol)
  end
end

-- Draw cute eyes helper (normal, fierce, wide, hurt, blink)
function Cell:drawEyes(lx, ly, rx, ry, mode, cDark, cBright, cGlint, cBlush)
  if mode == "hurt" then
    -- > < eyes
    self:set(lx - 1, ly - 1, cDark)
    self:set(lx, ly, cDark)
    self:set(lx - 1, ly + 1, cDark)
    self:set(rx + 1, ly - 1, cDark)
    self:set(rx, ly, cDark)
    self:set(rx + 1, ly + 1, cDark)
  elseif mode == "wide" then
    self:rect(lx - 1, ly - 1, 2, 3, cDark)
    self:rect(rx, ly - 1, 2, 3, cDark)
    if cGlint then
      self:set(lx - 1, ly - 1, cGlint)
      self:set(rx, ly - 1, cGlint)
    end
  elseif mode == "fierce" then
    self:rect(lx - 1, ly, 2, 2, cDark)
    self:rect(rx, ly, 2, 2, cDark)
    if cBright then
      self:set(lx, ly + 1, cBright)
      self:set(rx, ly + 1, cBright)
    end
    if cGlint then
      self:set(lx - 1, ly, cGlint)
      self:set(rx + 1, ly, cGlint)
    end
  else
    -- normal expressive 2px tall shiny eyes
    self:set(lx, ly, cDark)
    self:set(lx, ly + 1, cDark)
    self:set(rx, ry, cDark)
    self:set(rx, ry + 1, cDark)
    if cGlint then
      self:set(lx, ly, cGlint)
      self:set(rx, ry, cGlint)
    end
  end
  if cBlush and mode ~= "fierce" then
    self:set(lx - 2, ly + 2, cBlush)
    self:set(rx + 2, ry + 2, cBlush)
  end
end

-- Blit cell into target Aseprite image
function Cell:blitTo(img, ox, oy)
  for y = 0, self.h - 1 do
    for x = 0, self.w - 1 do
      local c = self:get(x, y)
      if c then
        img:drawPixel(ox + x, oy + y, c)
      end
    end
  end
end

-- Build a full 4x6 spritesheet, save .aseprite & .png, and run strict audit
local function buildSheet(name, cw, ch, drawFrameFn)
  local cols, rows = 4, 6
  local sw, sh = cw * cols, ch * rows
  local spr = Sprite(sw, sh, ColorMode.RGB)
  local img = spr.cels[1].image
  spr.layers[1].name = name

  for row = 0, rows - 1 do
    for col = 0, cols - 1 do
      local cell = Cell.new(cw, ch)
      drawFrameFn(cell, row, col, cw, ch)
      cell:blitTo(img, col * cw, row * ch)
    end
  end

  -- Built-in strict pixel audit
  local colors = {}
  local colorCount = 0
  local semiAlpha = 0
  local pureBlack = 0
  local nonEmpty = 0
  for y = 0, sh - 1 do
    for x = 0, sw - 1 do
      local px = img:getPixel(x, y)
      local a = pc.rgbaA(px)
      if a > 0 then
        nonEmpty = nonEmpty + 1
        if a < 255 then semiAlpha = semiAlpha + 1 end
        local r, g, b = pc.rgbaR(px), pc.rgbaG(px), pc.rgbaB(px)
        if r == 0 and g == 0 and b == 0 then pureBlack = pureBlack + 1 end
        local k = string.format("%02x%02x%02x", r, g, b)
        if not colors[k] then
          colors[k] = true
          colorCount = colorCount + 1
        end
      end
    end
  end

  local asePath = root .. "/tools/art/monsters/" .. name .. ".aseprite"
  local pngPath = root .. "/godot/assets/art/monsters/" .. name .. ".png"
  spr:saveAs(asePath)
  spr:saveCopyAs(pngPath)
  spr:close()
  print(string.format("BUILT %-16s %3dx%3d (cell %2dx%2d) colors=%2d semiAlpha=%d pureBlack=%d px=%d",
    name, sw, sh, cw, ch, colorCount, semiAlpha, pureBlack, nonEmpty))
end

-- ============================================================================
-- 1. esh_squeen.png — BOS RATU JAMUR HUTAN DALAM (48x48, 4x6 = 192x288)
-- ============================================================================
local P_SQUEEN = makePal({
  out   = "#231728", -- deep plum-ink outline
  cap0  = "#3f1d59", -- deepest cap shadow
  cap1  = "#632e85", -- cap shadow
  cap2  = "#8e44b5", -- cap mid violet
  cap3  = "#b966db", -- cap bright orchid
  cap4  = "#e09ef5", -- cap rim highlight
  gill0 = "#66466e", -- deep under-cap gill
  gill1 = "#a685ad", -- mid gill
  gill2 = "#dcc4e0", -- bright gill rim
  stem0 = "#85708a", -- stem shadow
  stem1 = "#b4a0b8", -- stem mid
  stem2 = "#dfd1e0", -- stem light
  stem3 = "#f7eff5", -- stem highlight
  gold0 = "#c9852e", -- royal gold shade
  gold1 = "#f5c756", -- royal gold bright
  gold2 = "#fff5bd", -- spore crystal core glow
  lav   = "#d8a8ff", -- glowing lavender spore crystal
})

local function drawSqueen(c, row, col)
  local cx = 24
  local baseY = 44 -- ground baseline inside 48x48
  local capY = 21
  local capRx, capRy = 18.5, 11.2
  local stemRx, stemRy = 9.5, 10.5
  local stemX, capX = cx, cx
  local armSpread = 0
  local armLift = 0
  local eyeMode = "royal"
  local glowLevel = 0
  local sporeBurst = 0
  local crownYOff = 0
  local tilt = 0

  if row == 0 then
    -- IDLE: regal breathing + floating gentle spore motes
    local breath = ({ 0, 1, 0, -1 })[col + 1]
    capY = 21 + breath * 0.8
    capRx = 18.5 - breath * 0.4
    capRy = 11.2 + breath * 0.3
    armLift = breath * 0.8
  elseif row == 1 then
    -- MOVE: bouncy majestic mushroom waddle-hop
    local hopY   = ({ 0, -3.5, -1.5, 0.5 })[col + 1]
    local sx     = ({ -1.2, 0.4, 1.4, 0.0 })[col + 1]
    local sq     = ({ 1.0, -1.2, -0.4, 1.4 })[col + 1]
    baseY = 44 + hopY
    capY = 21 + hopY + sq * 0.9
    capRx = 18.5 + sq * 0.9
    capRy = 11.2 - sq * 0.6
    stemRx = 9.5 + sq * 0.6
    stemX = cx + sx * 0.6
    capX = cx + sx
    armLift = -hopY * 0.6
    tilt = sx * 0.7
  elseif row == 2 then
    -- WIND: compresses wide & low, crown + spots + eyes blaze with violet-gold energy
    local charge = col + 1
    capY = 22 + charge * 0.9
    capRx = 18.5 + charge * 0.75
    capRy = 11.0 - charge * 0.45
    stemRx = 9.5 + charge * 0.45
    stemRy = 10.5 - charge * 0.4
    armSpread = charge * 0.8
    armLift = -charge * 1.1
    glowLevel = charge
    eyeMode = "blaze"
  elseif row == 3 then
    -- ATK: springs tall & unleashes radiant violet-gold spore wave!
    local burst = ({ 1, 2, 3, 2 })[col + 1]
    local lift  = ({ -3.0, -4.0, -2.0, -0.5 })[col + 1]
    baseY = 44 + (col == 1 and -1.5 or 0)
    capY = 19.5 + lift * 0.6
    capRx = 19.8 + (col == 1 and 1.2 or 0)
    capRy = 11.8 + (col == 0 and 0.6 or 0)
    stemRx = 9.0
    stemRy = 11.5
    armSpread = 3.2 - col * 0.4
    armLift = -3.8 + col * 0.6
    glowLevel = 4 - math.floor(col * 0.5)
    sporeBurst = col + 1
    eyeMode = "blaze"
  elseif row == 4 then
    -- HURT: startled knockback lean left, cap tilts, squinted eyes
    local rec = ({ -2.5, -1.8, -0.8, 0 })[col + 1]
    capX = cx + rec
    stemX = cx + rec * 0.6
    capY = 21.5 + (col < 2 and -1.0 or 0.5)
    tilt = rec * 0.9
    armLift = -2.5 + col * 0.6
    eyeMode = (col < 2) and "hurt" or "royal"
    crownYOff = (col < 2) and -1 or 0
  elseif row == 5 then
    -- ALERT: royal hop & cap flare + golden exclamation glint
    local hop = ({ -1.0, -3.5, -1.5, 0.0 })[col + 1]
    baseY = 44 + hop
    capY = 20.5 + hop
    capRx = 19.2 + (col == 1 and 1.0 or 0)
    armLift = hop * 0.8
    eyeMode = "wide"
    glowLevel = (col == 1 or col == 2) and 2 or 1
  end

  local stemCy = baseY - stemRy + 1.5

  -- 1. Little mycelium vine-arms (behind stem edge)
  local armY = stemCy - 1 + armLift * 0.5
  c:shadedCapsule(stemX - stemRx + 1, armY + 1, stemX - stemRx - 3.5 - armSpread, armY - 1.5 + armLift, 2.2, 1.4, P_SQUEEN.stem0, P_SQUEEN.stem1, P_SQUEEN.stem2)
  c:shadedCapsule(stemX + stemRx - 1, armY + 1, stemX + stemRx + 3.5 + armSpread, armY - 1.5 + armLift, 2.2, 1.4, P_SQUEEN.stem0, P_SQUEEN.stem1, P_SQUEEN.stem2)

  -- 2. Sturdy royal mushroom stem with subtle roots at base
  c:shadedBlob(stemX, stemCy, stemRx, stemRy, { P_SQUEEN.stem0, P_SQUEEN.stem1, P_SQUEEN.stem2, P_SQUEEN.stem3 }, 0.16, 0.25)
  -- Ground root toes for 50 deg grounding
  c:ellipse(stemX - 6.5, baseY - 1.5, 3.2, 1.8, P_SQUEEN.stem0)
  c:ellipse(stemX - 6.8, baseY - 2.0, 2.2, 1.1, P_SQUEEN.stem1)
  c:ellipse(stemX + 6.5, baseY - 1.5, 3.2, 1.8, P_SQUEEN.stem0)
  c:ellipse(stemX + 6.2, baseY - 2.0, 2.2, 1.1, P_SQUEEN.stem1)
  -- Ruffled collar below cap
  local collarY = capY + capRy - 3.5
  c:ellipse(stemX, collarY + 2, stemRx + 2.2, 3.0, P_SQUEEN.gill0)
  c:ellipse(stemX, collarY + 1.5, stemRx + 1.6, 2.2, P_SQUEEN.gill1)
  for i = -3, 3 do
    c:set(stemX + i * 3, collarY + 3.2, P_SQUEEN.gill2)
  end

  -- 3. Expressive royal eyes on the upper stem
  local eyeY = collarY + 6.4
  if eyeMode == "hurt" then
    local hy = eyeY + 1.0
    c:set(stemX - 5, hy - 1, P_SQUEEN.out); c:set(stemX - 4, hy, P_SQUEEN.out); c:set(stemX - 3, hy, P_SQUEEN.out); c:set(stemX - 5, hy + 1, P_SQUEEN.out)
    c:set(stemX + 5, hy - 1, P_SQUEEN.out); c:set(stemX + 4, hy, P_SQUEEN.out); c:set(stemX + 3, hy, P_SQUEEN.out); c:set(stemX + 5, hy + 1, P_SQUEEN.out)
    c:set(stemX - 4, hy - 1, P_SQUEEN.cap0)
    c:set(stemX + 4, hy - 1, P_SQUEEN.cap0)
  elseif eyeMode == "blaze" then
    -- Glowing royal gold eyes with dark regal brow
    c:rect(stemX - 5.5, eyeY - 1, 3.5, 2.5, P_SQUEEN.out)
    c:rect(stemX + 2.0, eyeY - 1, 3.5, 2.5, P_SQUEEN.out)
    c:rect(stemX - 5.0, eyeY, 2.5, 1.5, P_SQUEEN.gold1)
    c:rect(stemX + 2.5, eyeY, 2.5, 1.5, P_SQUEEN.gold1)
    c:set(stemX - 4, eyeY, P_SQUEEN.gold2)
    c:set(stemX + 3, eyeY, P_SQUEEN.gold2)
  elseif eyeMode == "wide" then
    c:rect(stemX - 5.0, eyeY - 1, 3.0, 3.0, P_SQUEEN.out)
    c:rect(stemX + 2.0, eyeY - 1, 3.0, 3.0, P_SQUEEN.out)
    c:rect(stemX - 4.5, eyeY - 0.5, 2.0, 2.0, P_SQUEEN.gold1)
    c:rect(stemX + 2.5, eyeY - 0.5, 2.0, 2.0, P_SQUEEN.gold1)
    c:set(stemX - 4, eyeY - 1, P_SQUEEN.gold2)
    c:set(stemX + 3, eyeY - 1, P_SQUEEN.gold2)
  else
    -- Royal sharp golden eyes
    c:rect(stemX - 5.0, eyeY - 0.5, 3.0, 2.2, P_SQUEEN.out)
    c:rect(stemX + 2.0, eyeY - 0.5, 3.0, 2.2, P_SQUEEN.out)
    c:rect(stemX - 4.5, eyeY, 2.0, 1.5, P_SQUEEN.gold0)
    c:rect(stemX + 2.5, eyeY, 2.0, 1.5, P_SQUEEN.gold0)
    c:set(stemX - 4, eyeY, P_SQUEEN.gold1)
    c:set(stemX + 3, eyeY, P_SQUEEN.gold1)
    c:set(stemX - 5, eyeY - 1, P_SQUEEN.out) -- regal brow
    c:set(stemX + 5, eyeY - 1, P_SQUEEN.out)
  end

  -- 4. Underside pleated gills (visible beneath scalloped cap lip!)
  c:ellipse(capX, capY + capRy * 0.42, capRx * 0.96, capRy * 0.46, P_SQUEEN.gill0)
  c:ellipse(capX, capY + capRy * 0.35, capRx * 0.88, capRy * 0.36, P_SQUEEN.gill1)
  for gx = -14, 14, 4 do
    c:line(capX + gx, capY + capRy * 0.15, capX + gx * 1.05, capY + capRy * 0.65, P_SQUEEN.gill0)
  end

  -- 5. Grand Royal Violet-Magenta Mushroom Cap Dome
  local x0 = math.max(1, math.floor(capX - capRx - 1))
  local x1 = math.min(46, math.ceil(capX + capRx + 1))
  local y0 = math.max(1, math.floor(capY - capRy - 2))
  local y1 = math.min(45, math.ceil(capY + capRy * 0.52))
  for y = y0, y1 do
    local dy = (y - (capY + 1)) / capRy
    for x = x0, x1 do
      local dx = (x - capX) / capRx
      -- Scalloped wavy lower cap rim
      local wave = math.sin(dx * 7.5 + tilt * 0.3) * 0.10
      local rimCut = 0.38 + wave
      -- Dome shape slightly fuller on top, flared gracefully at rim
      local rxAdj = (dy > -0.1) and (1.0 + (dy + 0.1) * 0.14) or 1.0
      local ndx = dx / rxAdj
      local d2 = ndx * ndx + dy * dy
      if d2 <= 1.0 and dy <= rimCut then
        local z = math.sqrt(math.max(0.0, 1.0 - d2))
        local dot = ndx * -0.42 + dy * -0.56 + z * 0.72
        local colPx = P_SQUEEN.cap2
        if dot > 0.78 then
          colPx = P_SQUEEN.cap4
        elseif dot > 0.46 then
          colPx = P_SQUEEN.cap3
        elseif dot < 0.02 or dy > rimCut - 0.13 then
          colPx = P_SQUEEN.cap0
        elseif dot < 0.22 then
          colPx = P_SQUEEN.cap1
        end
        c:set(x, y, colPx)
      end
    end
  end

  -- 6. Glowing crystal-spore spots across the cap
  local spotColOuter = (glowLevel >= 2) and P_SQUEEN.gold1 or P_SQUEEN.lav
  local spotColCore  = (glowLevel >= 2) and P_SQUEEN.gold2 or P_SQUEEN.stem3
  local spots = {
    { -11, -2.5, 2.3, 1.8 },
    {  -5, -6.0, 2.6, 2.0 },
    {   4, -5.5, 2.4, 1.9 },
    {  11, -2.0, 2.2, 1.7 },
    {   0,  0.2, 2.8, 2.0 },
    { -14,  1.8, 1.6, 1.3 },
    {  14,  1.8, 1.6, 1.3 },
  }
  for _, sp in ipairs(spots) do
    c:ellipse(capX + sp[1], capY + sp[2], sp[3], sp[4], spotColOuter)
    c:ellipse(capX + sp[1] - 0.4, capY + sp[2] - 0.4, sp[3] * 0.55, sp[4] * 0.55, spotColCore)
  end

  -- 7. Regal 3-Pronged Golden Spore Crown atop the cap!
  local crY = capY - capRy + 1.2 + crownYOff
  local crX = capX + tilt * 0.6
  -- Crown base band
  c:rect(crX - 5.5, crY - 0.5, 11.0, 2.5, P_SQUEEN.gold0)
  c:rect(crX - 4.5, crY - 0.5, 9.0, 1.5, P_SQUEEN.gold1)
  -- Three crown spires
  c:poly({ { crX - 5, crY }, { crX - 6.5, crY - 4.5 }, { crX - 2.5, crY - 0.5 } }, P_SQUEEN.gold0)
  c:line(crX - 5.5, crY - 3.5, crX - 4.0, crY, P_SQUEEN.gold1)
  c:poly({ { crX + 5, crY }, { crX + 6.5, crY - 4.5 }, { crX + 2.5, crY - 0.5 } }, P_SQUEEN.gold0)
  c:line(crX + 5.0, crY - 3.0, crX + 4.0, crY, P_SQUEEN.gold1)
  c:poly({ { crX - 2.5, crY }, { crX, crY - 6.2 }, { crX + 2.5, crY } }, P_SQUEEN.gold1)
  c:line(crX - 0.5, crY - 5.2, crX - 0.5, crY - 0.5, P_SQUEEN.gold2)
  -- Central amethyst gem on crown
  c:rect(crX - 1.0, crY - 1.5, 2.0, 2.0, P_SQUEEN.cap3)
  c:set(crX - 0.5, crY - 1.5, P_SQUEEN.gold2)

  -- Clean 1px plum-ink silhouette outline around the boss body!
  c:outline(P_SQUEEN.out)

  -- 8. Post-outline crisp spore particles & attack wave VFX
  if row == 0 then
    local p1 = ({ -1, 0, 1, 0 })[col + 1]
    c:set(capX - 20, capY + 2 + p1, P_SQUEEN.lav)
    c:set(capX + 20, capY - 2 - p1, P_SQUEEN.gold2)
    if col % 2 == 1 then c:set(crX, crY - 8, P_SQUEEN.gold2) end
  elseif row == 2 then
    -- Rising charging spore motes
    local r = 19 - col * 2
    local angs = { -2.4, -1.7, -1.0, -0.4, 0.2, 2.9 }
    for idx, a in ipairs(angs) do
      local ang = a + col * 0.25
      local sx = capX + math.cos(ang) * (r + 3)
      local sy = capY - 2 + math.sin(ang) * (r * 0.65)
      local sc = (idx % 2 == 0) and P_SQUEEN.gold2 or P_SQUEEN.lav
      c:set(sx, sy, sc)
      if col >= 2 then c:set(sx + 1, sy, P_SQUEEN.gold1) end
    end
  elseif row == 3 then
    -- Dramatic radiating purple-gold spore burst wave (clean outer halo without muddying cap!)
    local rad = 18.5 + sporeBurst * 1.4
    for i = 0, 11 do
      local ang = (i / 12.0) * math.pi * 2.0 + col * 0.24
      local sx = capX + math.cos(ang) * math.min(22, rad)
      local sy = capY + 2 + math.sin(ang) * math.min(20, rad * 0.80)
      if sx >= 1 and sx <= 46 and sy >= 1 and sy <= 46 then
        local colA = (i % 2 == 0) and P_SQUEEN.gold1 or P_SQUEEN.cap3
        local colB = (i % 2 == 0) and P_SQUEEN.gold2 or P_SQUEEN.lav
        c:ellipse(sx, sy, 1.4, 1.3, colA)
        c:set(sx, sy, colB)
      end
    end
  elseif row == 4 and col < 2 then
    c:set(capX + 16, capY - 8 + col * 2, P_SQUEEN.lav)
    c:set(capX + 19, capY - 5 + col * 2, P_SQUEEN.gold2)
  elseif row == 5 and (col == 1 or col == 2) then
    -- Alert royal golden ! sparkle above crown
    c:rect(crX - 0.5, math.max(1, crY - 10), 1.5, 3.0, P_SQUEEN.gold2)
    c:set(crX, math.max(4, crY - 6), P_SQUEEN.gold1)
  end
end

-- ============================================================================
-- 2. esh_ghost.png — ROH LENTERA / ARWAH KABUT HUTAN (52x48, 4x6 = 208x288)
-- ============================================================================
local P_GHOST = makePal({
  out   = "#1b2638", -- deep twilight navy outline
  void  = "#211c3a", -- deep hood interior shadow
  clk0  = "#2d3461", -- deepest cloak fold
  clk1  = "#455087", -- cloak shadow
  clk2  = "#6674b3", -- cloak mid indigo
  clk3  = "#94a3db", -- cloak light lavender
  clk4  = "#c7d1f7", -- cloak highlight rim
  mist0 = "#4ea8bd", -- spectral teal mist
  mist1 = "#8ce8ed", -- bright cyan glow
  mist2 = "#e6fffc", -- pure spectral core
  lan0  = "#7d492a", -- bronze lantern dark
  lan1  = "#c77a38", -- bronze lantern warm
  amb1  = "#f7be4f", -- warm amber flame
  amb2  = "#fff5b5", -- lantern/eye warm core
})

local function drawGhost(c, row, col)
  local cx = 24
  local cy = 22
  local leanX = 0
  local tailSwing = 0
  local lanX, lanY = 36, 25
  local auraR = 0
  local atkWave = 0
  local eyeMode = "calm"

  if row == 0 then
    -- IDLE: gentle hovering float, undulating cloak & swinging spirit lantern
    local bob = ({ 0, -1.5, 0, 1.2 })[col + 1]
    cy = 22 + bob
    tailSwing = ({ -2.0, 0.5, 2.0, -0.5 })[col + 1]
    lanX = 36 + ({ 0, 1, 0, -1 })[col + 1]
    lanY = 25 + bob + ({ 0, -0.8, 0.4, 0.8 })[col + 1]
  elseif row == 1 then
    -- MOVE: graceful forward glide facing right, cloak streams left
    local bob = ({ -1.2, 0.5, -1.0, 0.8 })[col + 1]
    cx = 26
    cy = 21.5 + bob
    leanX = 3.5
    tailSwing = -4.5 + ({ -1.2, 0.6, 1.5, -0.4 })[col + 1]
    lanX = 40 + ({ 0.5, 1.2, 0.5, -0.5 })[col + 1]
    lanY = 23.5 + bob
  elseif row == 2 then
    -- WIND: coils back & raises spirit lantern high to gather cyan-amber energy
    local ch = col + 1
    cx = 22 - ch * 0.8
    cy = 21 - ch * 0.5
    leanX = -2.0 - ch * 0.5
    tailSwing = -2.0 + ch * 1.2
    lanX = 34 + ch * 0.5
    lanY = 21 - ch * 1.6
    auraR = 2.0 + ch * 1.4
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: lunges right thrusting lantern & unleashing spectral cyan-gold crescent burst!
    local lunge = ({ 2.5, 4.2, 3.0, 1.0 })[col + 1]
    cx = 21 + lunge * 0.7
    cy = 22 - (col == 1 and 1.0 or 0)
    leanX = lunge * 0.85
    tailSwing = -5.5 - col * 0.8
    lanX = math.min(39, 32 + lunge * 1.1)
    lanY = 22 + (col == 1 and -1.0 or 0.5)
    atkWave = col + 1
    eyeMode = "fierce"
  elseif row == 4 then
    -- HURT: knocked back left, hood jolts, eyes squint
    local rec = ({ -4.0, -3.0, -1.5, 0 })[col + 1]
    cx = 23 + rec
    cy = 22 + (col < 2 and -1.2 or 0.5)
    leanX = rec * 0.7
    tailSwing = 3.0 - col * 0.8
    lanX = 34 + rec
    lanY = 20 + col * 1.2
    eyeMode = (col < 2) and "hurt" or "calm"
  elseif row == 5 then
    -- ALERT: surprised upward float-hop, wide bright eyes, lantern flares
    local hop = ({ -1.5, -4.0, -2.0, -0.5 })[col + 1]
    cy = 22 + hop
    tailSwing = ({ -1.5, 2.0, -1.0, 0.5 })[col + 1]
    lanX = 37
    lanY = 22 + hop
    auraR = (col == 1 or col == 2) and 3.5 or 1.5
    eyeMode = "wide"
  end

  -- 1. Graceful unified ethereal mist tail (1 flowing S-curve ghostly hem + soft trailing wisps, NOT squid legs!)
  local hemY = cy + 12
  local tailTipX = math.max(4, cx - 3 + tailSwing - leanX * 1.1)
  local tailTipY = math.min(45, hemY + 11.5)
  local midCtrlX = (cx + tailTipX) * 0.5 + math.sin(col * 1.57) * 2.5
  local midCtrlY = (hemY + tailTipY) * 0.5
  -- Main tapering spectral shroud tail
  c:bezierCapsule(cx - 1, hemY - 2, midCtrlX, midCtrlY, tailTipX, tailTipY, 6.8, 1.2, P_GHOST.clk1)
  c:bezierCapsule(cx - 1, hemY, midCtrlX + 0.5, midCtrlY + 0.5, tailTipX, tailTipY, 5.0, 1.0, P_GHOST.mist0)
  c:bezierCapsule(cx, hemY + 1, midCtrlX + 0.5, midCtrlY + 0.2, tailTipX + 0.5, tailTipY - 1.5, 3.0, 0.7, P_GHOST.mist1)
  -- Soft secondary wispy edge curl on left & right of hem
  c:bezierCapsule(cx - 7, hemY - 1, cx - 9 + tailSwing * 0.5, hemY + 4, math.max(3, cx - 10 + tailSwing * 0.9 - leanX * 0.6), math.min(43, hemY + 6.5), 2.5, 0.8, P_GHOST.mist0)
  c:bezierCapsule(cx + 5, hemY - 1, cx + 5 + tailSwing * 0.3, hemY + 3.5, cx + 3 + tailSwing * 0.6, math.min(42, hemY + 6.0), 2.2, 0.8, P_GHOST.mist0)

  -- 2. Layered flowing indigo-lavender spirit cloak body
  local cloakPts = {
    { cx - 8 - leanX * 0.3, cy - 3 },
    { cx + 7 + leanX * 0.4, cy - 3 },
    { cx + 11 + leanX * 0.2, hemY - 1 },
    { cx + 6 + tailSwing * 0.4, hemY + 3 },
    { cx + 1 + tailSwing * 0.5, hemY },
    { cx - 4 + tailSwing * 0.5, hemY + 4 },
    { cx - 10 + tailSwing * 0.5 - leanX * 0.5, hemY + 1 },
    { cx - 12 - leanX * 0.6, cy + 5 },
  }
  c:poly(cloakPts, P_GHOST.clk1)
  -- Shaded mantle & drapery folds
  c:shadedBlob(cx, cy + 4, 9.5, 9.0, { P_GHOST.clk0, P_GHOST.clk1, P_GHOST.clk2, P_GHOST.clk3 }, 0.35, 0.0)
  -- Draped shoulder capelet (cozy storybook layered cloth!)
  c:shadedEllipse(cx, cy - 1.5, 9.8, 4.6, { P_GHOST.clk1, P_GHOST.clk2, P_GHOST.clk3, P_GHOST.clk4 })
  -- Vertical cloak fold shadows
  c:bezierCapsule(cx - 4, cy + 2, cx - 5 + tailSwing * 0.2, cy + 8, cx - 5 + tailSwing * 0.4, hemY + 1, 1.2, 0.8, P_GHOST.clk0)
  c:bezierCapsule(cx + 3, cy + 2, cx + 4 + tailSwing * 0.2, cy + 7, cx + 4 + tailSwing * 0.3, hemY, 1.1, 0.7, P_GHOST.clk0)
  -- Luminous cyan inner hem trim
  c:bezierCapsule(cx - 8 + tailSwing * 0.3, hemY + 1, cx + tailSwing * 0.3, hemY + 2, cx + 8 + tailSwing * 0.2, hemY, 1.1, 0.9, P_GHOST.mist1)

  -- 3. Pointed Cozy Forest-Spirit Hood (sweeping gently backward to top-left)
  local hx = cx + 1 + leanX * 0.35
  local hy = cy - 9.0
  -- Curved pointed hood tail
  c:bezierCapsule(hx - 2, hy - 5, hx - 10 - leanX * 0.3, hy - 8, hx - 13 - leanX * 0.5, hy - 1 + tailSwing * 0.2, 4.2, 1.2, P_GHOST.clk1)
  c:bezierCapsule(hx - 2, hy - 5.5, hx - 9 - leanX * 0.3, hy - 8.5, hx - 12 - leanX * 0.5, hy - 2 + tailSwing * 0.2, 2.5, 0.7, P_GHOST.clk3)
  -- Hood dome
  c:shadedEllipse(hx, hy, 8.5, 7.6, { P_GHOST.clk0, P_GHOST.clk2, P_GHOST.clk3, P_GHOST.clk4 })
  -- Hood opening shadow void (facing 3/4 right)
  c:ellipse(hx + 2.5, hy + 1.2, 5.2, 5.4, P_GHOST.void)
  -- Highlight rim along hood edge
  c:bezierCapsule(hx + 3, hy - 5.2, hx + 8.0, hy - 2.0, hx + 7.2, hy + 4.0, 1.0, 0.8, P_GHOST.clk4)

  -- 4. Expressive glowing eyes inside the hood void
  local ex1, ex2, ey = hx + 1.2, hx + 5.2, hy + 1.2
  if eyeMode == "hurt" then
    c:set(ex1 - 1, ey - 1, P_GHOST.amb2); c:set(ex1, ey, P_GHOST.amb2); c:set(ex1 - 1, ey + 1, P_GHOST.amb2)
    c:set(ex2 + 1, ey - 1, P_GHOST.amb2); c:set(ex2, ey, P_GHOST.amb2); c:set(ex2 + 1, ey + 1, P_GHOST.amb2)
  elseif eyeMode == "fierce" then
    c:rect(ex1 - 0.5, ey, 2.2, 2.0, P_GHOST.mist1)
    c:rect(ex2 - 0.5, ey, 2.2, 2.0, P_GHOST.mist1)
    c:set(ex1, ey, P_GHOST.mist2)
    c:set(ex2, ey, P_GHOST.mist2)
  elseif eyeMode == "wide" then
    c:rect(ex1 - 0.5, ey - 1, 2.0, 3.0, P_GHOST.amb1)
    c:rect(ex2 - 0.5, ey - 1, 2.0, 3.0, P_GHOST.amb1)
    c:set(ex1, ey - 1, P_GHOST.amb2)
    c:set(ex2, ey - 1, P_GHOST.amb2)
  else
    c:rect(ex1 - 0.5, ey - 0.5, 2.0, 2.2, P_GHOST.amb1)
    c:rect(ex2 - 0.5, ey - 0.5, 2.0, 2.2, P_GHOST.amb1)
    c:set(ex1, ey - 0.5, P_GHOST.amb2)
    c:set(ex2, ey - 0.5, P_GHOST.amb2)
  end

  -- 5. Extended sleeve reaching toward the hanging Spirit Lantern
  c:shadedCapsule(cx + 5, cy + 1, lanX - 3.5, lanY - 4.0, 3.2, 2.0, P_GHOST.clk0, P_GHOST.clk2, P_GHOST.clk3)
  -- Little hanging bronze lantern
  c:line(lanX - 2.5, lanY - 4.0, lanX, lanY - 3.5, P_GHOST.lan1) -- handle
  c:rect(lanX - 2.5, lanY - 3.0, 5.5, 1.5, P_GHOST.lan0) -- top cap
  c:rect(lanX - 2.5, lanY - 1.5, 5.5, 5.5, P_GHOST.amb1) -- warm glowing glass
  c:rect(lanX - 1.5, lanY - 0.5, 3.5, 3.5, (auraR > 0 or atkWave > 0) and P_GHOST.mist2 or P_GHOST.amb2)
  c:rect(lanX - 2.5, lanY + 4.0, 5.5, 1.5, P_GHOST.lan0) -- bottom cap
  c:set(lanX - 2.5, lanY + 0.5, P_GHOST.lan1)
  c:set(lanX + 2.5, lanY + 0.5, P_GHOST.lan1)

  -- Clean twilight-navy silhouette outline
  c:outline(P_GHOST.out)

  -- 6. Post-outline spectral aura & attack surge VFX
  if auraR > 0 then
    for i = 0, 5 do
      local ang = (i / 6.0) * math.pi * 2.0 + col * 0.5
      local sx = lanX + math.cos(ang) * (auraR + 2.5)
      local sy = lanY + 1 + math.sin(ang) * (auraR + 2.0)
      c:set(sx, sy, (i % 2 == 0) and P_GHOST.mist2 or P_GHOST.mist1)
    end
  end
  if atkWave > 0 then
    -- Crisp cyan-white spectral surge crescent extending right from lantern (stays cleanly inside 52x48!)
    local wx = math.min(44, lanX + 2 + atkWave * 1.1)
    local wy = lanY + 1
    for a = -1.15, 1.15, 0.24 do
      local rx = math.min(50, wx + math.cos(a) * (3.6 + atkWave * 0.6))
      local ry = wy + math.sin(a) * (7.2 + atkWave * 1.0)
      c:ellipse(rx, ry, 1.3, 1.3, P_GHOST.mist1)
      c:set(rx, ry, P_GHOST.mist2)
    end
    c:set(math.min(50, wx + 2), wy - 7, P_GHOST.amb2)
    c:set(math.min(50, wx + 2), wy + 7, P_GHOST.amb2)
  end
  if row == 0 then
    -- Gentle floating forest spirit fireflies
    local fx = ({ 10, 11, 12, 11 })[col + 1]
    local fy = ({ 12, 10, 11, 13 })[col + 1]
    c:set(fx, fy, P_GHOST.mist2)
    c:set(lanX + 5, lanY - 5 + (col % 2), P_GHOST.amb2)
  elseif row == 5 and (col == 1 or col == 2) then
    c:rect(hx + 2, math.max(1, hy - 11), 1.5, 3.0, P_GHOST.amb2)
    c:set(hx + 2, math.max(4, hy - 7), P_GHOST.amb1)
  end
end

-- ============================================================================
-- 3. esh_plant.png — FLORA PEMAKAN / RAFFLESIA RIMBA (44x42, 4x6 = 176x252)
-- ============================================================================
local P_PLANT = makePal({
  out    = "#2c170f", -- warm dark bark outline
  root0  = "#5c3e2e", -- earthy root shadow
  root1  = "#875e43", -- earthy root highlight
  leaf0  = "#315731", -- deep moss green
  leaf1  = "#4d8042", -- mid vine green
  leaf2  = "#78b354", -- bright leaf green
  leaf3  = "#b2db74", -- sunlit leaf highlight
  pet0   = "#6b1d37", -- deep burgundy petal
  pet1   = "#a62b4a", -- rich crimson petal
  pet2   = "#db4b5c", -- bright coral-red petal
  pet3   = "#f5877a", -- petal rim highlight
  cream0 = "#e6cfa3", -- warm cream spot/tooth shade
  cream1 = "#fff6de", -- bright tooth/spot
  sp0    = "#8ce03f", -- glowing lime spore
  sp1    = "#f2ff9c", -- bright spore core
})

local function drawPlant(c, row, col)
  local baseX, baseY = 19, 39
  local headX, headY = 26, 15
  local jawOpen = 0.0
  local petalSpread = 1.0
  local sporeCharge = 0
  local sporeShot = 0
  local rootShift = 0
  local droop = 0

  if row == 0 then
    -- IDLE: gentle organic breathing sway
    local sw = ({ 0, 1.0, 0, -1.0 })[col + 1]
    headX = 26 + sw * 0.8
    headY = 15 + ({ 0, 1.0, 0.5, -0.5 })[col + 1]
    jawOpen = ({ 0.2, 0.35, 0.2, 0.1 })[col + 1]
  elseif row == 1 then
    -- MOVE: eager wriggling root-creep & nodding bloom
    local step = ({ -1.2, 0.5, 1.4, -0.3 })[col + 1]
    rootShift = step
    headX = 27 + step * 1.1
    headY = 16 + ({ 0.5, -1.5, 0.5, -1.0 })[col + 1]
    jawOpen = 0.45
  elseif row == 2 then
    -- WIND: coils stalk back, petals flare, bright lime-yellow spore orb charges in maw!
    local ch = col + 1
    headX = 25 - ch * 1.4
    headY = 15 + ch * 0.5
    petalSpread = 1.0 + ch * 0.06
    jawOpen = 0.5 + ch * 0.14
    sporeCharge = ch
  elseif row == 3 then
    -- ATK: snaps lunge right! Chomp & spit glowing spore burst cleanly inside 44x42!
    local snap = ({ 3.5, 5.0, 3.0, 1.0 })[col + 1]
    headX = math.min(30, 24 + snap)
    headY = 16 + (col == 1 and 1.0 or 0)
    petalSpread = 1.10 - col * 0.04
    jawOpen = ({ 1.0, 1.1, 0.7, 0.3 })[col + 1]
    sporeShot = col + 1
  elseif row == 4 then
    -- HURT: whipped backward & drooping
    local rec = ({ -5.0, -3.5, -1.5, 0 })[col + 1]
    headX = 24 + rec
    headY = 17 + (col < 2 and 1.5 or 0.5)
    petalSpread = (col < 2) and 0.80 or 0.92
    droop = (col < 2) and 1 or 0
  elseif row == 5 then
    -- ALERT: springs upright tall, petals pop wide like startled starburst
    local pop = ({ -1.0, -3.0, -1.5, 0 })[col + 1]
    headX = 26
    headY = 14 + pop
    petalSpread = 1.18
    jawOpen = 0.65
  end

  -- 1. Grounded 50 deg gnarled root cluster at bottom
  local roots = {
    { -10, 0, -5, -2.5 },
    {  -5, 1, -2, -2.0 },
    {   4, 1,  2, -2.0 },
    {  10, 0,  6, -2.5 },
  }
  for idx, rt in ipairs(roots) do
    local rx1 = baseX + rt[1] + rootShift * (idx % 2 == 0 and 0.6 or -0.4)
    local ry1 = baseY + rt[2]
    local rcx = baseX + rt[3]
    local rcy = baseY + rt[4]
    c:bezierCapsule(baseX, baseY - 3, rcx, rcy, rx1, ry1, 2.6, 1.3, P_PLANT.root0)
    c:bezierCapsule(baseX, baseY - 3.6, rcx, rcy - 0.6, rx1, ry1 - 0.6, 1.4, 0.6, P_PLANT.root1)
  end
  c:shadedEllipse(baseX, baseY - 3.5, 5.5, 3.0, { P_PLANT.leaf0, P_PLANT.leaf1, P_PLANT.leaf2 })

  -- 2. Plump flanking jungle leaves framing the stem
  local leafBob = math.sin(col * 1.57) * 1.2
  -- Left leaf
  c:bezierCapsule(baseX - 3, baseY - 5, baseX - 11, baseY - 9 + leafBob, baseX - 13, baseY - 5 + leafBob, 2.8, 1.3, P_PLANT.leaf0)
  c:bezierCapsule(baseX - 3, baseY - 5.5, baseX - 10.5, baseY - 9.5 + leafBob, baseX - 12.2, baseY - 5.6 + leafBob, 2.0, 0.8, P_PLANT.leaf2)
  c:line(baseX - 4, baseY - 6, baseX - 10, baseY - 8 + leafBob, P_PLANT.leaf3)
  -- Right leaf
  c:bezierCapsule(baseX + 3, baseY - 5, baseX + 11, baseY - 8 - leafBob, baseX + 13, baseY - 4 - leafBob, 2.8, 1.3, P_PLANT.leaf0)
  c:bezierCapsule(baseX + 3, baseY - 5.5, baseX + 10.5, baseY - 8.5 - leafBob, baseX + 12.2, baseY - 4.6 - leafBob, 2.0, 0.8, P_PLANT.leaf2)
  c:line(baseX + 4, baseY - 6, baseX + 10, baseY - 7 - leafBob, P_PLANT.leaf3)

  -- 3. S-curved mossy vine stalk connecting root base to Rafflesia head
  local ctrlX = math.max(5, baseX - 11 + (headX - 26) * 0.35)
  local ctrlY = (baseY + headY) * 0.5 - 1
  c:bezierCapsule(baseX, baseY - 4, ctrlX, ctrlY, headX - 4, headY + 2, 3.2, 2.7, P_PLANT.leaf0)
  c:bezierCapsule(baseX - 0.5, baseY - 4.5, ctrlX - 0.6, ctrlY - 0.6, headX - 4.5, headY + 1.4, 2.0, 1.7, P_PLANT.leaf1)
  c:bezierCapsule(baseX - 0.8, baseY - 5.0, ctrlX - 1.0, ctrlY - 1.0, headX - 5.0, headY + 0.8, 1.0, 0.9, P_PLANT.leaf2)
  -- Attached little vine thorns directly on the S-curve (no detached dots!)
  local midX = 0.25 * baseX + 0.5 * ctrlX + 0.25 * (headX - 4)
  local midY = 0.25 * (baseY - 4) + 0.5 * ctrlY + 0.25 * (headY + 2)
  c:ellipse(midX - 2.4, midY - 1.5, 1.3, 1.1, P_PLANT.leaf0)
  c:set(midX - 3.0, midY - 2.0, P_PLANT.leaf3)
  c:ellipse(midX - 1.8, midY + 3.0, 1.2, 1.0, P_PLANT.leaf0)
  c:set(midX - 2.4, midY + 3.0, P_PLANT.leaf2)

  -- 4. Vibrant 5-Petal Coral-Crimson Rafflesia Flower Head (high contrast on grass!)
  local petalAngles = { -2.35, -1.25, -0.15, 0.95, 2.15 }
  for idx, a in ipairs(petalAngles) do
    local dist = 6.2 * petalSpread
    local px = headX + math.cos(a) * dist
    local py = headY + math.sin(a) * dist + (droop == 1 and 1.5 or 0)
    local prx = 4.8 * petalSpread
    local pry = 4.3 * petalSpread
    local ramp = (idx <= 2)
      and { P_PLANT.pet1, P_PLANT.pet2, P_PLANT.pet3 }
      or  { P_PLANT.pet0, P_PLANT.pet1, P_PLANT.pet2, P_PLANT.pet3 }
    c:shadedEllipse(px, py, prx, pry, ramp)
    -- Distinctive Rafflesia warm cream spots!
    c:ellipse(px + math.cos(a) * 1.0, py + math.sin(a) * 1.0, 1.2, 1.1, P_PLANT.cream0)
    c:set(px + math.cos(a) * 0.7 - 0.3, py + math.sin(a) * 0.7 - 0.3, P_PLANT.cream1)
  end

  -- 5. Central Carnivorous Maw & Crisp Cream Teeth (tilted right)
  local mx = headX + 1.8
  local my = headY + 0.4
  local mrx = 4.0 + jawOpen * 1.6
  local mry = 4.2 + jawOpen * 1.8
  c:ellipse(mx, my, mrx + 1.2, mry + 1.2, P_PLANT.pet0)
  c:ellipse(mx + 0.4, my, mrx, mry, P_PLANT.out) -- dark throat
  -- Serrated warm-cream teeth around the jaws
  local teethAngles = { -2.2, -1.3, -0.5, 0.5, 1.3, 2.2 }
  for _, ta in ipairs(teethAngles) do
    local tx = mx + 0.4 + math.cos(ta) * (mrx - 0.3)
    local ty = my + math.sin(ta) * (mry - 0.3)
    c:set(tx, ty, P_PLANT.cream1)
    c:set(tx - math.cos(ta) * 0.8, ty - math.sin(ta) * 0.8, P_PLANT.cream0)
  end

  -- 6. Glowing Lime-Yellow Spore Core during wind / atk
  if sporeCharge > 0 then
    local sr = 1.2 + sporeCharge * 0.75
    c:ellipse(mx + 1.0, my, sr, sr, P_PLANT.sp0)
    c:ellipse(mx + 0.8, my - 0.3, sr * 0.55, sr * 0.55, P_PLANT.sp1)
  elseif sporeShot > 0 and sporeShot <= 2 then
    c:ellipse(mx + 1.8, my, 2.5, 2.2, P_PLANT.sp0)
    c:ellipse(mx + 1.8, my, 1.3, 1.2, P_PLANT.sp1)
  end

  -- Clean warm dark-bark silhouette outline
  c:outline(P_PLANT.out)

  -- 7. Post-outline spore sparkles / attack spit / alert glint
  if sporeCharge >= 2 then
    c:set(mx + 6, my - 4 - col, P_PLANT.sp1)
    c:set(mx + 7, my + 4 + col * 0.5, P_PLANT.sp0)
  end
  if sporeShot > 0 then
    local bx = math.min(41, mx + 4 + sporeShot * 2.2)
    c:ellipse(bx, my, 2.0, 1.8, P_PLANT.sp0)
    c:set(bx, my, P_PLANT.sp1)
    c:set(bx - 2, my - 4, P_PLANT.sp1)
    c:set(bx - 1, my + 4, P_PLANT.sp0)
  end
  if row == 4 and col < 2 then
    c:set(headX + 8, headY - 6 + col * 2, P_PLANT.pet3)
    c:set(headX + 10, headY - 2 + col * 2, P_PLANT.cream1)
  elseif row == 5 and (col == 1 or col == 2) then
    -- Crisp alert glints flanking the top-left of bloom without colliding with petal
    c:rect(math.max(2, headX - 12), math.max(1, headY - 10), 1.5, 3.0, P_PLANT.sp1)
    c:set(math.max(2, headX - 12), math.max(4, headY - 6), P_PLANT.sp0)
  end
end

-- ============================================================================
-- 4. esh_wisp.png — LENTERA JIWA / WILL-O'-WISP (34x31, 4x6 = 136x186)
-- ============================================================================
local P_WISP = makePal({
  out   = "#1b2638", -- deep sapphire-ink outline
  iris  = "#203363", -- expressive soul-eye deep indigo
  fl0   = "#2c4c96", -- outer cobalt flame
  fl1   = "#3d7cc7", -- sapphire mid flame
  fl2   = "#52b2e3", -- bright azure flame
  cy1   = "#78ebed", -- bright cyan inner flame
  cy2   = "#c4fcf7", -- pale ice-cyan core
  core  = "#f5ffff", -- luminous white-cyan heart
  gold0 = "#f2b84b", -- warm amber spark rim
  gold  = "#ffe882", -- warm soul-spark accent
  tip   = "#5a63b8", -- violet-indigo flame wisp tip
})

local function drawWisp(c, row, col)
  local cx, cy = 17, 18
  local rx, ry = 7.2, 7.6
  local tailDirX = -1.5
  local tipH = 9.0
  local eyeMode = "calm"
  local flare = 0
  local comet = 0

  if row == 0 then
    -- IDLE: gentle floating flame dance
    cy = 18 + ({ 0, -1.2, 0, 1.0 })[col + 1]
    tailDirX = ({ -2.0, 1.2, 2.2, -1.0 })[col + 1]
    tipH = 9.0 + ({ 0, 1.2, -0.5, 0.8 })[col + 1]
  elseif row == 1 then
    -- MOVE: sleek forward-leaning comet flame streaming left!
    cx = 20
    cy = 17 + ({ -0.8, 0.6, -0.6, 0.8 })[col + 1]
    rx, ry = 8.0, 6.2
    tailDirX = -11.5
    tipH = 4.0
    comet = 1
  elseif row == 2 then
    -- WIND: condenses into blazing orb with bristling energy rays!
    local ch = col + 1
    cx = 16 - ch * 0.5
    cy = 17
    rx = 7.2 + ch * 0.45
    ry = 7.2 + ch * 0.35
    tipH = 8.5 + ch * 0.8
    flare = ch
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: searing blue-cyan comet dash right with blazing ring!
    cx = 21 + ({ 1.0, 2.5, 1.5, 0.0 })[col + 1]
    cy = 16
    rx = 8.5 + (col == 1 and 1.2 or 0)
    ry = 6.2
    tailDirX = -13.5 - col * 0.8
    tipH = 3.5
    comet = 2
    flare = 3
    eyeMode = "fierce"
  elseif row == 4 then
    -- HURT: sputters crookedly left, shrinks slightly, eyes squint
    cx = 15 + ({ -2.0, -1.0, 0, 0.5 })[col + 1]
    cy = 18 + (col < 2 and 1.0 or 0)
    rx, ry = 6.2, 6.5
    tailDirX = 4.0 - col
    tipH = 6.5
    eyeMode = (col < 2) and "hurt" or "calm"
  elseif row == 5 then
    -- ALERT: pops upward with tall startled flame plume!
    local hop = ({ -1.0, -3.0, -1.5, 0 })[col + 1]
    cy = 18 + hop
    rx, ry = 7.4, 8.2
    tipH = 11.2
    tailDirX = ({ -1.0, 1.0, -0.8, 0.5 })[col + 1]
    eyeMode = "wide"
    flare = 2
  end

  -- 1. Outer cobalt-sapphire flame body & dynamic S-curved flame tongues
  if comet > 0 then
    -- Sleek asymmetric S-curved comet flame tail streaming left (no blocky mitten prongs!)
    local wave = math.sin(col * 1.75) * 2.2
    local tipX = math.max(2, cx + tailDirX)
    -- Main gracefully tapering teardrop flame stream
    c:bezierCapsule(cx - 1, cy, cx + tailDirX * 0.45, cy + wave * 0.9, tipX, cy - 1.2 - wave * 0.6, ry * 0.92, 1.0, P_WISP.fl0)
    -- Single curling upper wisp lick trailing back
    c:bezierCapsule(cx - 3, cy - 3.0, cx + tailDirX * 0.42, cy - 5.2 + wave * 0.4, math.max(4, tipX + 3), cy - 4.8 - wave * 0.3, 2.2, 0.7, P_WISP.tip)
    -- Subtle lower trailing flame curl
    c:bezierCapsule(cx - 4, cy + 2.8, cx + tailDirX * 0.35, cy + 4.4 - wave * 0.3, math.max(5, tipX + 5), cy + 3.8 + wave * 0.3, 1.8, 0.6, P_WISP.fl0)
    -- Bright inner azure & cyan comet core stream
    c:bezierCapsule(cx - 1, cy, cx + tailDirX * 0.42, cy + wave * 0.6, math.max(4, tipX + 2), cy - 0.8 - wave * 0.4, ry * 0.60, 0.7, P_WISP.fl2)
    c:bezierCapsule(cx, cy, cx + tailDirX * 0.32, cy + wave * 0.35, math.max(7, tipX + 5), cy - 0.2, ry * 0.38, 0.5, P_WISP.cy1)
  else
    -- Vertical flickering flame tongues curling upward with lively S-curve
    local tipX = cx + tailDirX
    local tipY = math.max(2, cy - ry - tipH * 0.58)
    c:bezierCapsule(cx, cy - 2, cx - tailDirX * 0.45, cy - ry * 0.95, tipX, tipY, rx * 0.80, 0.9, P_WISP.fl0)
    -- Asymmetric side flame licks
    local sideW = math.sin(col * 1.57) * 1.6
    c:bezierCapsule(cx - 4.2, cy - 0.5, cx - 7.5, cy - 4.5 + sideW, cx - 5.2 + sideW, math.max(4, cy - 9.5), 2.3, 0.7, P_WISP.tip)
    c:bezierCapsule(cx + 4.0, cy - 0.5, cx + 7.2, cy - 3.8 - sideW, cx + 5.0 - sideW, math.max(5, cy - 8.5), 2.0, 0.7, P_WISP.fl1)
    -- Inner bright flame tongue
    c:bezierCapsule(cx, cy - 1, cx - tailDirX * 0.25, cy - ry * 0.72, cx + tailDirX * 0.72, tipY + 2.2, rx * 0.52, 0.7, P_WISP.fl2)
  end

  -- 2. Main layered glowing teardrop flame orb
  c:ellipse(cx, cy, rx, ry, P_WISP.fl1)
  c:ellipse(cx + 0.3, cy + 0.2, rx * 0.84, ry * 0.82, P_WISP.fl2)
  c:ellipse(cx + 0.5, cy + 0.3, rx * 0.66, ry * 0.66, P_WISP.cy1)
  c:ellipse(cx + 0.6, cy + 0.4, rx * 0.46, ry * 0.48, P_WISP.cy2)
  c:ellipse(cx + 0.5, cy - 0.5, rx * 0.26, ry * 0.26, P_WISP.core)

  -- 3. Expressive Spirit Core Eyes (cozy magical soul-lantern face!)
  local ex1, ex2, ey = cx - 1.5, cx + 3.0, cy
  if eyeMode == "hurt" then
    c:drawEyes(ex1, ey, ex2, ey, "hurt", P_WISP.iris)
  elseif eyeMode == "fierce" then
    c:rect(ex1 - 0.5, ey - 0.5, 2.0, 2.0, P_WISP.iris)
    c:rect(ex2 - 0.5, ey - 0.5, 2.0, 2.0, P_WISP.iris)
    c:set(ex1, ey - 0.5, P_WISP.gold)
    c:set(ex2, ey - 0.5, P_WISP.gold)
  elseif eyeMode == "wide" then
    c:rect(ex1 - 0.5, ey - 1.0, 2.0, 3.0, P_WISP.iris)
    c:rect(ex2 - 0.5, ey - 1.0, 2.0, 3.0, P_WISP.iris)
    c:set(ex1, ey - 1.0, P_WISP.core)
    c:set(ex2, ey - 1.0, P_WISP.core)
  else
    c:rect(ex1 - 0.5, ey - 0.5, 1.8, 2.4, P_WISP.iris)
    c:rect(ex2 - 0.5, ey - 0.5, 1.8, 2.4, P_WISP.iris)
    c:set(ex1, ey - 0.5, P_WISP.core)
    c:set(ex2, ey - 0.5, P_WISP.core)
  end

  -- Clean sapphire-ink silhouette outline
  c:outline(P_WISP.out)

  -- 4. Post-outline crisp ember sparks & wind/atk glow!
  if row == 0 then
    local a = col * 1.57
    c:set(cx + math.cos(a) * 11, cy - 2 + math.sin(a) * 9, P_WISP.cy2)
    c:set(cx - math.cos(a) * 10, cy - 4 - math.sin(a) * 7, P_WISP.gold)
  elseif row == 1 then
    c:set(4 + col, cy - 5, P_WISP.cy2)
    c:set(7 - col, cy + 5, P_WISP.gold)
  elseif row == 2 then
    for i = 0, 5 do
      local ang = (i / 6.0) * math.pi * 2.0 + col * 0.4
      local sx = cx + math.cos(ang) * (10.5 + flare * 0.6)
      local sy = cy + math.sin(ang) * (9.5 + flare * 0.5)
      c:set(sx, sy, (i % 2 == 0) and P_WISP.gold or P_WISP.core)
    end
  elseif row == 3 then
    -- Blazing discharge sparks around comet head
    c:set(math.min(32, cx + 10), cy - 5, P_WISP.gold0)
    c:set(math.min(32, cx + 10), cy + 5, P_WISP.gold0)
    c:set(math.min(32, cx + 11), cy, P_WISP.gold)
    c:set(5, cy - 6 + col, P_WISP.cy1)
    c:set(6, cy + 6 - col, P_WISP.cy2)
  elseif row == 4 and col < 2 then
    c:set(cx + 8, cy - 6, P_WISP.cy2)
    c:set(cx + 9, cy + 4, P_WISP.gold)
  elseif row == 5 and (col == 1 or col == 2) then
    c:set(cx, 1, P_WISP.gold)
    c:set(cx - 9, cy - 8, P_WISP.core)
    c:set(cx + 9, cy - 8, P_WISP.core)
  end
end

-- ============================================================================
-- 5. bola_lumut.png — BOLA LUMUT HUTAN (24x24, 4x6 = 96x144)
-- ============================================================================
local P_MOSS = makePal({
  out   = "#1f2e22", -- deep forest-ink outline
  m0    = "#305434", -- deep moss shadow
  m1    = "#4b8041", -- mid moss green
  m2    = "#78b54c", -- bright lush moss
  m3    = "#b7e36b", -- sunlit moss highlight
  lf0   = "#3c6e37", -- sprout leaf shadow
  lf1   = "#95d455", -- fresh sprout leaf
  flw0  = "#d95b7a", -- tiny woodland blossom petal
  flw1  = "#ffa6b8", -- blossom highlight
  gold  = "#ffeb82", -- flower center / spore glint
  blush = "#d97b77", -- cozy rosy cheek
  glint = "#f7fff0", -- crisp eye glint
})

local function drawMoss(c, row, col)
  local cx, baseY = 12, 21
  local rx, ry = 7.2, 6.2
  local leafSpread = 0
  local leafUp = 0
  local eyeMode = "normal"
  local rollStep = -1

  if row == 0 then
    -- IDLE: cozy mossy breathing + sprout wiggle
    local b = ({ 0, 0.5, 0, -0.5 })[col + 1]
    rx = 7.2 + b * 0.6
    ry = 6.2 - b * 0.5
    leafSpread = ({ -0.5, 0.5, 0.8, 0.0 })[col + 1]
  elseif row == 1 then
    -- MOVE: joyful squash-and-stretch hop!
    local hop = ({ 0, -3.2, -1.8, 0.5 })[col + 1]
    local sq  = ({ 1.0, -1.0, -0.4, 1.2 })[col + 1]
    baseY = 21 + hop
    rx = 7.2 + sq * 0.8
    ry = 6.2 - sq * 0.7
    leafUp = -hop * 0.4
  elseif row == 2 then
    -- WIND: squashes flat like a coiled spring, eyes narrow, spore motes appear!
    local ch = col + 1
    rx = 7.2 + ch * 0.55
    ry = 6.2 - ch * 0.45
    leafSpread = ch * 0.5
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: dynamic forward tumble-roll lunge!
    rollStep = col
  elseif row == 4 then
    -- HURT: squashed tilt recoil + > < eyes
    cx = 11 + ({ -1.5, -0.8, 0, 0.5 })[col + 1]
    rx = (col < 2) and 7.6 or 7.2
    ry = (col < 2) and 5.5 or 6.2
    eyeMode = (col < 2) and "hurt" or "normal"
  elseif row == 5 then
    -- ALERT: surprised mini hop, leaves pop straight up!
    local hop = ({ -0.8, -3.0, -1.2, 0 })[col + 1]
    baseY = 21 + hop
    rx = 6.8
    ry = 6.6
    leafUp = 1.6
    eyeMode = "wide"
  end

  if rollStep >= 0 then
    -- Dedicated dynamic 4-frame tumble-roll attack!
    local rcx = ({ 11, 13, 15, 13 })[rollStep + 1]
    local rcy = ({ 15, 13.5, 14.5, 15.5 })[rollStep + 1]
    c:shadedBlob(rcx, rcy, 6.6, 6.2, { P_MOSS.m0, P_MOSS.m1, P_MOSS.m2, P_MOSS.m3 }, 0.0, 0.0)
    -- Rotating twin sprout & tiny blossom cleanly orbiting perimeter
    local ang = rollStep * 1.55 - 0.85
    local lx1 = rcx + math.cos(ang - 0.35) * 6.8
    local ly1 = rcy + math.sin(ang - 0.35) * 6.2
    local lx2 = rcx + math.cos(ang + 0.35) * 6.8
    local ly2 = rcy + math.sin(ang + 0.35) * 6.2
    c:ellipse(lx1, ly1, 1.8, 1.5, P_MOSS.lf1)
    c:ellipse(lx2, ly2, 1.8, 1.5, P_MOSS.lf0)
    c:set(lx2, ly2, P_MOSS.lf1)
    -- Tiny blossom rotating along
    local fx = rcx + math.cos(ang + 0.1) * 5.2
    local fy = rcy + math.sin(ang + 0.1) * 4.8
    c:ellipse(fx, fy, 1.4, 1.3, P_MOSS.flw0)
    c:set(fx, fy, P_MOSS.gold)
    if rollStep == 0 or rollStep == 3 then
      c:drawEyes(rcx - 1.5, rcy + 0.5, rcx + 2.5, rcy + 0.5, "fierce", P_MOSS.out, P_MOSS.gold, P_MOSS.glint)
    end
    c:outline(P_MOSS.out)
    -- Crisp trailing speed & spore motes (detached behind roll!)
    local sx0 = math.max(1, rcx - 10)
    c:set(sx0, rcy - 2, P_MOSS.m3); c:set(sx0 + 1, rcy - 2, P_MOSS.m3)
    c:set(sx0 + 1, rcy + 2, P_MOSS.gold)
    c:set(sx0, rcy + 4, P_MOSS.lf1)
    return
  end

  local cy = baseY - ry
  -- Organic fuzzy moss body + side moss tufts
  c:shadedBlob(cx, cy, rx, ry, { P_MOSS.m0, P_MOSS.m1, P_MOSS.m2, P_MOSS.m3 }, 0.14, 0.20)
  c:ellipse(cx - rx + 1.2, cy + 1.5, 2.0, 2.2, P_MOSS.m1)
  c:ellipse(cx + rx - 1.2, cy + 1.5, 2.0, 2.2, P_MOSS.m0)
  -- Sunlit moss crown texture cluster
  c:set(cx - 3, cy - 3, P_MOSS.m3)
  c:set(cx - 2, cy - 4, P_MOSS.m3)
  c:set(cx + 2, cy - 3, P_MOSS.m2)

  -- 2 Fresh Sprouting Leaves on top
  local topY = cy - ry + 1.0
  c:bezierCapsule(cx, topY, cx - 2.8 - leafSpread, topY - 3.5 - leafUp, cx - 4.8 - leafSpread, topY - 2.2 - leafUp * 0.5, 1.7, 0.9, P_MOSS.lf0)
  c:set(cx - 3.0 - leafSpread, topY - 3.0 - leafUp, P_MOSS.lf1)
  c:set(cx - 4.0 - leafSpread, topY - 2.5 - leafUp * 0.6, P_MOSS.m3)

  c:bezierCapsule(cx, topY, cx + 2.8 + leafSpread, topY - 3.8 - leafUp, cx + 4.8 + leafSpread, topY - 2.4 - leafUp * 0.5, 1.7, 0.9, P_MOSS.lf0)
  c:set(cx + 3.0 + leafSpread, topY - 3.2 - leafUp, P_MOSS.lf1)
  c:set(cx + 4.0 + leafSpread, topY - 2.6 - leafUp * 0.6, P_MOSS.m3)

  -- Tiny charming woodland blossom tucked beside sprout!
  local fx, fy = cx + 2.2, topY - 0.5
  c:ellipse(fx, fy, 1.8, 1.6, P_MOSS.flw0)
  c:set(fx - 0.5, fy - 0.5, P_MOSS.flw1)
  c:set(fx + 0.5, fy - 0.5, P_MOSS.flw1)
  c:set(fx, fy, P_MOSS.gold)

  -- Expressive eyes & rosy cheeks
  c:drawEyes(cx - 2.0, cy + 0.5, cx + 2.5, cy + 0.5, eyeMode, P_MOSS.out, P_MOSS.gold, P_MOSS.glint, P_MOSS.blush)

  c:outline(P_MOSS.out)

  -- Post-outline tiny spores on wind / alert glint
  if row == 2 and col >= 1 then
    c:set(cx - 9, cy - 2 - col, P_MOSS.gold)
    c:set(cx + 9, cy - 1 - col, P_MOSS.m3)
  elseif row == 5 and (col == 1 or col == 2) then
    c:set(cx, 1, P_MOSS.gold)
    c:set(cx, 2, P_MOSS.gold)
  end
end

-- ============================================================================
-- 6. gumpal_pasir.png — GUMPAL PASIR PESISIR (24x24, 4x6 = 96x144)
-- ============================================================================
local P_SAND = makePal({
  out    = "#2c170f", -- warm dark umber outline
  s0     = "#875a31", -- deep ochre shadow
  s1     = "#bd8648", -- warm sand mid
  s2     = "#e6b66a", -- golden sand bright
  s3     = "#fae1a5", -- sunlit dune highlight
  grain  = "#fff5d4", -- sparkling sand grain / eye glint
  sh0    = "#b85f5a", -- coral seashell shadow
  sh1    = "#eb8e7f", -- coral seashell mid
  sh2    = "#ffd1bd", -- seashell highlight
  peb    = "#7a7880", -- tiny coastal pebble accent
  blush  = "#d97a66", -- warm rosy cheek
})

local function drawSand(c, row, col)
  local cx, baseY = 12, 21
  local rx, ry = 8.0, 5.8
  local crestX, crestY = 13.5, 10.5
  local shellOffY = 0
  local eyeMode = "normal"
  local waveAtk = 0

  if row == 0 then
    -- IDLE: gentle dune breathing + crest ripple
    local b = ({ 0, 0.5, 0, -0.5 })[col + 1]
    rx = 8.0 + b * 0.6
    ry = 5.8 - b * 0.4
    crestX = 13.5 + ({ -0.6, 0.4, 0.8, -0.2 })[col + 1]
  elseif row == 1 then
    -- MOVE: melts low into a gliding sand wave then surges up!
    local surge = ({ 1.2, -1.0, -0.8, 1.0 })[col + 1]
    rx = 8.0 + surge * 1.1
    ry = 5.8 - surge * 0.9
    baseY = 21 + ({ 0, -2.2, -1.8, 0.2 })[col + 1]
    crestX = 13.5 + ({ -1.5, 1.0, 1.8, -0.5 })[col + 1]
  elseif row == 2 then
    -- WIND: flattens wide gathering golden sand spray (clean cell margin!)
    local ch = col + 1
    rx = 8.0 + ch * 0.42
    ry = 5.6 - ch * 0.40
    crestX = 12.0 - ch * 0.5
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: curling sand-wave surge lunging right!
    waveAtk = col + 1
    local l = ({ 1.0, 2.5, 2.0, 0.5 })[col + 1]
    cx = 12 + l
    rx = 8.4 + (col == 1 and 0.8 or 0)
    ry = 6.0 + (col <= 1 and 0.8 or -0.8)
    crestX = math.min(20, cx + 3.5 + l * 0.5)
    eyeMode = "fierce"
  elseif row == 4 then
    -- HURT: splashes back left, seashell bounces
    cx = 11 + ({ -1.5, -0.8, 0, 0.4 })[col + 1]
    rx = 7.6
    ry = 5.4
    shellOffY = (col < 2) and -1.8 or 0
    eyeMode = (col < 2) and "hurt" or "normal"
  elseif row == 5 then
    -- ALERT: pops tall like a startled mini sandcastle peak!
    local hop = ({ -0.8, -2.5, -1.0, 0 })[col + 1]
    baseY = 21 + hop
    rx = 7.2
    ry = 6.8
    shellOffY = (col == 1) and -1.5 or 0
    eyeMode = "wide"
  end

  local cy = baseY - ry
  crestY = cy - ry + 1.2

  -- Main warm golden sand dune body (broad stable base, soft peak)
  c:shadedBlob(cx, cy + 0.5, rx, ry, { P_SAND.s0, P_SAND.s1, P_SAND.s2, P_SAND.s3 }, 0.32, 0.35)
  -- Soft curling sand crest on top
  if waveAtk > 0 then
    c:bezierCapsule(cx - 1, cy - 3, cx + 3, cy - ry - 2.5, crestX, cy - ry + 0.5, 3.0, 1.3, P_SAND.s2)
    c:bezierCapsule(cx, cy - 3.5, cx + 2.5, cy - ry - 2.8, crestX - 0.5, cy - ry - 0.5, 1.6, 0.7, P_SAND.s3)
  else
    c:shadedEllipse(crestX - 1.0, crestY + 1.2, 3.8, 2.8, { P_SAND.s1, P_SAND.s2, P_SAND.s3 })
  end

  -- Sparkling golden sand grain highlights & subtle wave ripple
  c:set(cx - 4, cy - 1, P_SAND.grain)
  c:set(cx - 2, cy - 3, P_SAND.s3)
  c:set(cx + 4, cy + 2, P_SAND.s0)
  c:set(cx - 5, cy + 2, P_SAND.s0)
  -- Tiny coastal pebble embedded on left flank
  c:ellipse(cx - 5.5, cy + 2.2, 1.4, 1.1, P_SAND.peb)

  -- Cute tiny spiral coral seashell perched on crest!
  local shx, shy = cx - 3.2, crestY + 1.0 + shellOffY
  c:ellipse(shx, shy, 2.3, 1.8, P_SAND.sh0)
  c:ellipse(shx - 0.3, shy - 0.4, 1.7, 1.3, P_SAND.sh1)
  c:set(shx - 0.8, shy - 0.8, P_SAND.sh2)
  c:set(shx + 0.5, shy, P_SAND.sh2)

  -- Expressive shiny eyes & warm blush
  c:drawEyes(cx - 2.0, cy + 1.0, cx + 2.5, cy + 1.0, eyeMode, P_SAND.out, P_SAND.grain, P_SAND.grain, P_SAND.blush)

  c:outline(P_SAND.out)

  -- Post-outline flying sand grains on wind/atk/hurt/alert
  if row == 2 and col >= 1 then
    c:set(math.max(1, cx - 10), baseY - 2 - col, P_SAND.s3)
    c:set(math.min(22, cx + 10), baseY - 3 - col, P_SAND.grain)
  elseif waveAtk > 0 then
    c:set(math.min(22, cx + 9), cy - 3, P_SAND.grain)
    c:set(math.min(22, cx + 10), cy + 1, P_SAND.s3)
    c:set(math.max(1, cx - 9), baseY - 2, P_SAND.s2)
  elseif row == 4 and col < 2 then
    c:set(cx + 8, cy - 4, P_SAND.grain)
    c:set(cx + 9, cy - 1, P_SAND.s3)
  elseif row == 5 and (col == 1 or col == 2) then
    c:set(cx, 1, P_SAND.grain)
    c:set(cx, 2, P_SAND.s3)
  end
end

-- ============================================================================
-- 7. kerikil_hidup.png — ROH BATU KERIKIL HIDUP (24x24, 4x6 = 96x144)
-- ============================================================================
local P_PEBBLE = makePal({
  out   = "#1f202e", -- deep slate-ink outline
  r0    = "#454a5e", -- deep granite shadow
  r1    = "#6a7187", -- mid granite stone
  r2    = "#98a0b5", -- light granite facet
  r3    = "#cfd6e6", -- bright stone ridge
  crv   = "#2c2a3b", -- eye crevice shadow
  moss0 = "#4a7d3c", -- mini moss crown shadow
  moss1 = "#8bc955", -- mini moss crown bright
  amb0  = "#cf7623", -- amber crystal deep
  amb1  = "#fcc74c", -- glowing amber-gold
  amb2  = "#fff7bd", -- bright amber spark core
})

local function drawPebble(c, row, col)
  local cx, baseY = 12, 21
  local rx, ry = 7.4, 6.2
  local glow = 0
  local eyeMode = "normal"
  local slamDust = 0
  local tiltX = 0

  if row == 0 then
    -- IDLE: steady heavy breathing tremor + crystal glint
    local b = ({ 0, 0.3, 0, -0.3 })[col + 1]
    ry = 6.2 - b
    rx = 7.4 + b
    glow = (col == 2) and 1 or 0
  elseif row == 1 then
    -- MOVE: weighty chunky bounce-hop with dust on landing
    local hop = ({ 0, -3.2, -1.6, 0.4 })[col + 1]
    baseY = 21 + hop
    rx = 7.4 + (hop >= 0 and 0.6 or -0.4)
    ry = 6.2 + (hop >= 0 and -0.5 or 0.4)
    tiltX = ({ -0.6, 0.5, 0.8, 0 })[col + 1]
  elseif row == 2 then
    -- WIND: hunches low & vibrates, amber crystal crack blazes intensely!
    local ch = col + 1
    cx = 12 + (col % 2 == 0 and -0.6 or 0.6)
    rx = 7.6 + ch * 0.25
    ry = 5.8 - ch * 0.2
    glow = ch
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: heavy leaping ground-slam!
    local hop = ({ -3.5, -1.5, 0.6, 0.2 })[col + 1]
    baseY = 21 + hop
    cx = 12 + ({ 0, 1.2, 2.0, 1.0 })[col + 1]
    rx = (col == 2) and 8.4 or 7.4
    ry = (col == 2) and 5.2 or 6.4
    glow = 3
    slamDust = (col >= 2) and (col - 1) or 0
    eyeMode = "fierce"
  elseif row == 4 then
    -- HURT: knocked tilted back, chips fly off
    cx = 11 + ({ -1.6, -0.8, 0, 0.4 })[col + 1]
    tiltX = (col < 2) and -1.5 or 0
    eyeMode = (col < 2) and "hurt" or "normal"
  elseif row == 5 then
    -- ALERT: heavy startled hop, amber eyes widen bright!
    local hop = ({ -0.8, -3.0, -1.0, 0 })[col + 1]
    baseY = 21 + hop
    glow = 2
    eyeMode = "wide"
  end

  local cy = baseY - ry
  -- Faceted sturdy round boulder body
  c:shadedBlob(cx, cy, rx, ry, { P_PEBBLE.r0, P_PEBBLE.r1, P_PEBBLE.r2, P_PEBBLE.r3 }, 0.12, 0.28)
  -- Chunky rock facet plane on upper-left & bottom-right bevel
  c:poly({
    { cx - rx + 2, cy - 2 },
    { cx - 1 + tiltX, cy - ry + 1 },
    { cx + 3 + tiltX, cy - ry + 2 },
    { cx - 2, cy - 1 },
  }, P_PEBBLE.r3)
  c:line(cx - 5, cy + 2, cx + 4, cy + 3, P_PEBBLE.r0)

  -- Mini lush moss patch on crown (echoing esh_golem.png!)
  c:ellipse(cx - 2.5 + tiltX, cy - ry + 1.5, 3.2, 1.6, P_PEBBLE.moss0)
  c:ellipse(cx - 2.8 + tiltX, cy - ry + 1.0, 2.4, 1.1, P_PEBBLE.moss1)
  c:set(cx - 4.5 + tiltX, cy - ry + 0.5, P_PEBBLE.moss1)

  -- Glowing Amber-Gold Crystal Gem & Crack on right brow!
  local gx, gy = cx + 3.8 + tiltX * 0.5, cy - 3.2
  local cGem1 = (glow >= 2) and P_PEBBLE.amb2 or P_PEBBLE.amb1
  c:poly({ { gx - 1.5, gy + 1.5 }, { gx + 0.5, gy - 2.2 }, { gx + 2.5, gy + 0.8 } }, P_PEBBLE.amb0)
  c:set(gx + 0.5, gy - 1.0, cGem1)
  c:set(gx + 0.5, gy, P_PEBBLE.amb1)
  if glow >= 1 then
    c:set(gx + 0.5, gy - 1.5, P_PEBBLE.amb2)
    c:set(gx - 0.5, gy + 1.0, P_PEBBLE.amb1) -- glowing crack vein
  end

  -- Dark stone crevice housing expressive glowing amber eyes!
  local ey = cy + 0.5
  c:rect(cx - 4.2, ey - 1.0, 8.8, 3.2, P_PEBBLE.crv)
  if eyeMode == "hurt" then
    c:set(cx - 3, ey - 0.5, P_PEBBLE.amb1); c:set(cx - 2, ey + 0.5, P_PEBBLE.amb1); c:set(cx - 3, ey + 1.5, P_PEBBLE.amb1)
    c:set(cx + 3, ey - 0.5, P_PEBBLE.amb1); c:set(cx + 2, ey + 0.5, P_PEBBLE.amb1); c:set(cx + 3, ey + 1.5, P_PEBBLE.amb1)
  elseif eyeMode == "fierce" then
    c:rect(cx - 3.2, ey, 2.2, 1.6, P_PEBBLE.amb1)
    c:rect(cx + 1.2, ey, 2.2, 1.6, P_PEBBLE.amb1)
    c:set(cx - 2.2, ey, P_PEBBLE.amb2)
    c:set(cx + 2.2, ey, P_PEBBLE.amb2)
  elseif eyeMode == "wide" then
    c:rect(cx - 3.2, ey - 0.5, 2.2, 2.4, P_PEBBLE.amb1)
    c:rect(cx + 1.2, ey - 0.5, 2.2, 2.4, P_PEBBLE.amb1)
    c:set(cx - 2.5, ey - 0.5, P_PEBBLE.amb2)
    c:set(cx + 1.8, ey - 0.5, P_PEBBLE.amb2)
  else
    c:rect(cx - 3.0, ey, 1.8, 2.0, P_PEBBLE.amb0)
    c:rect(cx + 1.5, ey, 1.8, 2.0, P_PEBBLE.amb0)
    c:set(cx - 2.5, ey, P_PEBBLE.amb1)
    c:set(cx + 2.0, ey, P_PEBBLE.amb1)
  end

  c:outline(P_PEBBLE.out)

  -- Post-outline impact dust / sparks
  if row == 1 and (col == 0 or col == 3) then
    c:set(cx - 9, baseY - 1, P_PEBBLE.r2)
    c:set(cx + 9, baseY - 1, P_PEBBLE.r2)
  elseif row == 2 and col >= 1 then
    c:set(gx + 3, math.max(1, gy - 3), P_PEBBLE.amb2)
    c:set(cx - 9, cy - 2, P_PEBBLE.amb1)
  elseif slamDust > 0 then
    -- Heavy ground-slam dust, amber shock sparks & glowing ground crack!
    c:ellipse(math.max(2, cx - 9), baseY - 1, 1.8, 1.3, P_PEBBLE.r2)
    c:ellipse(math.min(21, cx + 9), baseY - 1, 1.8, 1.3, P_PEBBLE.r2)
    c:set(math.max(1, cx - 10), baseY - 4, P_PEBBLE.amb2)
    c:set(math.min(22, cx + 10), baseY - 4, P_PEBBLE.amb2)
    c:line(cx - 4, math.min(22, baseY + 1), cx + 4, math.min(22, baseY + 1), P_PEBBLE.amb1)
    c:set(cx, math.min(22, baseY + 1), P_PEBBLE.amb2)
  elseif row == 4 and col < 2 then
    c:set(cx + 8, cy - 4, P_PEBBLE.r2)
    c:set(cx + 9, cy - 1, P_PEBBLE.amb1)
  elseif row == 5 and (col == 1 or col == 2) then
    c:set(cx, 1, P_PEBBLE.amb2)
    c:set(cx, 2, P_PEBBLE.amb1)
  end
end

-- ============================================================================
-- 8. puding_awan.png — PUDING AWAN PADANG ANGIN (24x24, 4x6 = 96x144)
-- ============================================================================
local P_CLOUD = makePal({
  out   = "#23334d", -- soft sky-navy outline
  c0d   = "#57749e", -- deeper cloud belly shade
  c0    = "#708eb5", -- cool sky-blue under-shadow
  c1    = "#a1c0e0", -- soft cloud mid-blue
  c2    = "#d9ecf7", -- fluffy light cloud
  c3    = "#fffcf2", -- warm creamy cloud highlight
  w0    = "#54b3cc", -- wind-swirl beret mid cyan
  w1    = "#a8eef7", -- wind-swirl bright highlight
  w2    = "#ebffff", -- gust sparkle core
  blush = "#f29ea6", -- cozy peach-pink cheek
  glint = "#ffffff", -- bright eye sparkle
})

local function drawCloud(c, row, col)
  local cx, cy = 12, 14
  local rx, ry = 7.4, 5.2
  local curlSpin = 0
  local eyeMode = "normal"
  local gust = 0

  if row == 0 then
    -- IDLE: buoyant floating squish + spinning mini wind-swirl beret
    local bob = ({ 0, -1.2, -0.4, 0.8 })[col + 1]
    cy = 14 + bob
    rx = 7.4 + (bob > 0 and 0.5 or -0.3)
    ry = 5.2 + (bob > 0 and -0.4 or 0.3)
    curlSpin = col
  elseif row == 1 then
    -- MOVE: airy double-bounce float
    local hop = ({ 0.5, -2.8, -1.2, 0.8 })[col + 1]
    cy = 14 + hop
    rx = 7.4 + (hop > 0 and 0.9 or -0.6)
    ry = 5.2 + (hop > 0 and -0.6 or 0.7)
    curlSpin = col
  elseif row == 2 then
    -- WIND: puffs up plump & round with circling cyan breeze rings!
    local ch = col + 1
    rx = 7.4 + ch * 0.45
    ry = 5.4 + ch * 0.25
    cy = 14.5
    curlSpin = col * 2
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: leans forward exhaling a detached crisp wind-gust wave!
    gust = col + 1
    cx = 9.2 + ({ 0.4, 1.0, 0.7, 0.2 })[col + 1]
    rx = 6.2
    ry = 5.4
    eyeMode = "fierce"
  elseif row == 4 then
    -- HURT: poofs sideways left with startled > < eyes
    cx = 11 + ({ -1.8, -1.0, 0, 0.4 })[col + 1]
    rx = 7.8
    ry = 4.8
    eyeMode = (col < 2) and "hurt" or "normal"
  elseif row == 5 then
    -- ALERT: pops upward fluffy & wide!
    local hop = ({ -1.0, -3.0, -1.4, 0 })[col + 1]
    cy = 14 + hop
    rx = 7.8
    ry = 5.8
    eyeMode = "wide"
  end

  -- 1. Fluffy scalloped cloud-pudding base + 3 soft top puffs
  c:shadedBlob(cx, cy + 1.2, rx, ry, { P_CLOUD.c0, P_CLOUD.c1, P_CLOUD.c2, P_CLOUD.c3 }, 0.05, 0.15)
  c:shadedEllipse(cx - 4.2, cy - 2.0, 3.6, 3.2, { P_CLOUD.c1, P_CLOUD.c2, P_CLOUD.c3 })
  c:shadedEllipse(cx + 4.0, cy - 1.8, 3.5, 3.0, { P_CLOUD.c0, P_CLOUD.c1, P_CLOUD.c2, P_CLOUD.c3 })
  c:shadedEllipse(cx, cy - 3.2, 4.2, 3.5, { P_CLOUD.c1, P_CLOUD.c2, P_CLOUD.c3 })
  -- Extra soft under-belly cloud shadow curve
  c:ellipse(cx, cy + ry - 0.6, rx * 0.72, 1.2, P_CLOUD.c0d)
  c:ellipse(cx, cy + ry - 1.5, rx * 0.70, 1.1, P_CLOUD.c0)

  -- 2. Cute miniature swirling wind-tuft beret on top!
  local wx, wy = cx + ((curlSpin % 2 == 0) and -0.4 or 0.4), cy - ry - 1.8
  c:bezierCapsule(wx - 3.5, wy + 1.0, wx, wy - 2.4, wx + 3.2, wy + 0.2, 1.5, 1.0, P_CLOUD.w0)
  c:bezierCapsule(wx - 2.5, wy + 0.5, wx, wy - 2.0, wx + 2.2, wy - 0.3, 1.0, 0.6, P_CLOUD.w1)
  c:set(wx + 0.8, wy - 1.5, P_CLOUD.w2)

  -- 3. Expressive eyes & cozy peach cheeks
  c:drawEyes(cx - 2.2, cy + 0.5, cx + 2.5, cy + 0.5, eyeMode, P_CLOUD.out, P_CLOUD.w1, P_CLOUD.glint, P_CLOUD.blush)

  c:outline(P_CLOUD.out)

  -- 4. Post-outline breeze trails, wind charge & gust wave!
  if row == 1 then
    c:line(math.max(1, cx - 10), cy + 1, math.max(2, cx - 8), cy + 1, P_CLOUD.w1)
  elseif row == 2 and col >= 1 then
    c:set(math.max(1, cx - 9), cy - 3 + col, P_CLOUD.w2)
    c:set(math.min(22, cx + 9), cy + 2 - col, P_CLOUD.w1)
  elseif gust > 0 then
    -- Detached crisp swirling breeze streaks exhaled to the right (no mug-handle!)
    local gx = math.min(20, cx + 8 + gust * 0.9)
    -- Upper breeze curl
    c:line(gx - 2, cy - 3, gx + 1, cy - 3, P_CLOUD.w1)
    c:set(gx + 2, cy - 4, P_CLOUD.w2)
    -- Middle strong gust wave
    c:line(gx - 1, cy, gx + 2, cy, P_CLOUD.w0)
    c:set(gx + 2, cy - 1, P_CLOUD.w2)
    c:set(gx + 3, cy, P_CLOUD.w1)
    -- Lower breeze streak
    c:line(gx - 2, cy + 3, gx + 1, cy + 3, P_CLOUD.w1)
    c:set(gx + 2, cy + 4, P_CLOUD.w0)
  elseif row == 5 and (col == 1 or col == 2) then
    c:set(cx, 1, P_CLOUD.w2)
    c:set(cx - 8, cy - 5, P_CLOUD.w1)
    c:set(cx + 8, cy - 5, P_CLOUD.w1)
  end
end

-- ============================================================================
-- 9. tetes_air.png — TETES AIR SUNGAI SENJA (24x24, 4x6 = 96x144)
-- ============================================================================
local P_WATER = makePal({
  out   = "#182b47", -- deep ocean-ink outline
  w0d   = "#17426b", -- deepest ocean rim shadow
  w0    = "#1d5885", -- deep azure shadow
  w1    = "#2d8eb8", -- mid crystal turquoise
  w2    = "#5acde0", -- bright aqua
  w3    = "#adf5fa", -- pale translucent rim
  caus  = "#8ef5e6", -- inner refracted caustic glow at bottom!
  foam  = "#d9fffc", -- seafoam crystal sparkle
  spec  = "#ffffff", -- pure glass specular highlight
  drop  = "#42a8d1", -- splash droplet mid
  blush = "#6cd4e8", -- subtle aqua shimmer cheek
})

local function drawWater(c, row, col)
  local cx, baseY = 12, 21
  local rx, ry = 6.8, 6.2
  local tipX, tipY = 12.5, 4.5
  local eyeMode = "normal"
  local splash = 0

  if row == 0 then
    -- IDLE: jiggly crystalline water droplet wobble
    local b = ({ 0, 0.6, 0, -0.5 })[col + 1]
    rx = 6.8 + b * 0.7
    ry = 6.2 - b * 0.5
    tipX = 12.5 + ({ -1.2, 0.4, 1.4, -0.2 })[col + 1]
    tipY = 4.5 + b * 0.8
  elseif row == 1 then
    -- MOVE: stretches tall upward into sleek droplet mid-air, splashes wide on landing!
    local hop = ({ 0.3, -3.2, -1.6, 0.5 })[col + 1]
    baseY = 21 + hop
    rx = ({ 7.6, 5.6, 6.2, 7.8 })[col + 1]
    ry = ({ 5.4, 7.4, 6.8, 5.2 })[col + 1]
    tipX = cx + ({ -1.0, 0.5, 1.2, -0.5 })[col + 1]
    tipY = math.max(2, baseY - ry * 2 - 2.8)
    splash = (col == 0 or col == 3) and 1 or 0
  elseif row == 2 then
    -- WIND: flattens into rippling puddle-dome with rising water beads!
    local ch = col + 1
    rx = 7.0 + ch * 0.65
    ry = 5.8 - ch * 0.55
    tipX = cx
    tipY = baseY - ry * 2 - 1.5
    eyeMode = "fierce"
  elseif row == 3 then
    -- ATK: dynamic 4-frame hydro-bullet splash-crown lunge!
    if col == 0 then
      cx = 10; rx = 7.6; ry = 5.0; tipX = 7.5; tipY = 8.0
    elseif col == 1 then
      cx = 13.5; rx = 7.8; ry = 5.4; tipX = 5.0; tipY = 11.5; splash = 2
    elseif col == 2 then
      cx = 14.5; rx = 7.2; ry = 5.8; tipX = 6.5; tipY = 9.0; splash = 2
    else
      cx = 12.5; rx = 6.8; ry = 6.4; tipX = 10.5; tipY = 5.5; splash = 1
    end
    eyeMode = "fierce"
  elseif row == 4 then
    -- HURT: splashes unevenly left, top tip bends
    cx = 11 + ({ -1.8, -0.9, 0, 0.4 })[col + 1]
    rx = 7.4
    ry = 5.4
    tipX = cx + 4.0
    tipY = 6.5
    eyeMode = (col < 2) and "hurt" or "normal"
  elseif row == 5 then
    -- ALERT: springs tall & narrow with miniature water-crown pop!
    local hop = ({ -0.8, -2.8, -1.2, 0 })[col + 1]
    baseY = 21 + hop
    rx = 5.8
    ry = 7.2
    tipX = cx
    tipY = math.max(2, baseY - ry * 2 - 2.5)
    splash = (col == 1 or col == 2) and 3 or 0
    eyeMode = "wide"
  end

  local cy = baseY - ry

  -- 1. Crystalline teardrop water body
  c:shadedBlob(cx, cy, rx, ry, { P_WATER.w0, P_WATER.w1, P_WATER.w2, P_WATER.w3 }, 0.25, 0.25)
  -- Graceful curving teardrop tip
  c:bezierCapsule(cx, cy - ry + 2.5, (cx + tipX) * 0.5, cy - ry - 1.5, tipX, tipY, rx * 0.52, 1.1, P_WATER.w1)
  c:bezierCapsule(cx - 0.5, cy - ry + 2.0, (cx + tipX) * 0.5 - 0.5, cy - ry - 1.5, tipX - 0.2, tipY + 0.8, rx * 0.34, 0.7, P_WATER.w2)
  c:set(tipX, tipY + 1.0, P_WATER.w3)

  -- 2. Deep base water rim & translucent liquid internal caustic glow (stays neatly inside flat base!)
  c:ellipse(cx, cy + ry * 0.46, rx * 0.68, math.max(0.8, ry * 0.20), P_WATER.w0d)
  c:ellipse(cx + 0.5, cy + ry * 0.34, rx * 0.54, math.max(0.8, ry * 0.22), P_WATER.caus)
  c:ellipse(cx + 0.5, cy + ry * 0.40, rx * 0.34, math.max(0.6, ry * 0.14), P_WATER.foam)

  -- 3. Crisp curved glass-like white specular highlight along upper-left!
  c:bezierCapsule(cx - rx * 0.58, cy - 0.5, cx - rx * 0.45, cy - ry * 0.55, cx - rx * 0.18, cy - ry * 0.72, 0.9, 0.6, P_WATER.spec)
  c:set(cx - rx * 0.52, cy + 1.5, P_WATER.w3)

  -- 4. Expressive shiny navy eyes
  c:drawEyes(cx - 1.8, cy + 0.4, cx + 2.4, cy + 0.4, eyeMode, P_WATER.out, P_WATER.w3, P_WATER.spec, P_WATER.blush)

  c:outline(P_WATER.out)

  -- 5. Post-outline splash crown & flying crystal droplets!
  if row == 2 and col >= 1 then
    c:set(math.max(1, cx - 9), cy - 1 - col, P_WATER.w3)
    c:set(math.min(22, cx + 9), cy - col, P_WATER.spec)
  elseif splash == 1 then
    c:set(math.max(1, cx - 9), baseY - 2, P_WATER.w3)
    c:set(math.min(22, cx + 9), baseY - 2, P_WATER.w3)
  elseif splash == 2 then
    -- Dynamic hydro-splash droplets trailing and spraying forward!
    c:ellipse(math.min(21, cx + 8.5), cy - 2, 1.2, 1.0, P_WATER.w2)
    c:set(math.min(22, cx + 9), cy - 2, P_WATER.spec)
    c:set(math.min(22, cx + 9), cy + 3, P_WATER.w3)
    c:set(math.max(1, cx - 9), cy - 3, P_WATER.drop)
    c:set(math.max(1, cx - 10), cy + 1, P_WATER.w3)
  elseif splash == 3 then
    -- Startled miniature water crown droplets on alert!
    c:set(cx - 4, math.max(1, tipY - 1), P_WATER.spec)
    c:set(cx + 4, math.max(1, tipY - 1), P_WATER.spec)
    c:set(cx, math.max(1, tipY - 3), P_WATER.w3)
  elseif row == 4 and col < 2 then
    c:set(cx + 8, cy - 4, P_WATER.spec)
    c:set(cx + 9, cy - 1, P_WATER.w2)
  end
end

-- ============================================================================
-- Eksekusi Build Seluruh 9 Monster P1
-- ============================================================================
print("=== SW-V1 P1: Membangun 9 Spritesheet Monster Legenda Lumina ===")
buildSheet("esh_squeen",    48, 48, drawSqueen)
buildSheet("esh_ghost",     52, 48, drawGhost)
buildSheet("esh_plant",     44, 42, drawPlant)
buildSheet("esh_wisp",      34, 31, drawWisp)
buildSheet("bola_lumut",    24, 24, drawMoss)
buildSheet("gumpal_pasir",  24, 24, drawSand)
buildSheet("kerikil_hidup", 24, 24, drawPebble)
buildSheet("puding_awan",   24, 24, drawCloud)
buildSheet("tetes_air",     24, 24, drawWater)
print("=== SELESAI SW-V1 P1 ===")
