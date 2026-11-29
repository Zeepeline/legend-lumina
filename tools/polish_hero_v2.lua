-- Fix both user-reported issues directly in hero_combat_v2.aseprite:
-- 1. Fill missing Character pixels under Smear_VFX (frames 20, 21, 22) using frame 23's intact lunge body
-- 2. Scale atk1_down (frames 19..24) up uniformly to match idle_down's exact height (~47px, feet at y=55)
-- 3. Keep 6-color character palette + crisp #060105 outline + separate Smear_VFX layer

local path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_combat_v2.aseprite"
local spr = app.open(path)
if not spr then error("Failed to open " .. path) end

local char_layer = nil
local smear_layer = nil
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Character" then char_layer = lyr end
  if lyr.name == "Smear_VFX" then smear_layer = lyr end
end

local cw, ch = spr.width, spr.height
local col_outline = app.pixelColor.rgba(6, 1, 5, 255)

local function copy_to_full(cel)
  local img = Image(cw, ch, ColorMode.RGB)
  if cel then
    img:drawImage(cel.image, cel.position)
  end
  return img
end

-- Step 1: Extract Frame 23's intact lunge body (excluding its white sword blade at x>=35, y>=41)
local f23_body = copy_to_full(char_layer:cel(23))
for y = 41, ch - 1 do
  for x = 35, cw - 1 do
    local px = f23_body:getPixel(x, y)
    if app.pixelColor.rgbaA(px) > 0 then
      local r, g, b = app.pixelColor.rgbaR(px), app.pixelColor.rgbaG(px), app.pixelColor.rgbaB(px)
      if (r > 240 and g > 240 and b > 240) or (x >= 37 and y >= 43) then
        f23_body:drawPixel(x, y, app.pixelColor.rgba(0, 0, 0, 0))
      end
    end
  end
end

-- Fill holes in Character layer on frames 20, 21, 22 using f23_body
for f = 20, 22 do
  local c_img = copy_to_full(char_layer:cel(f))
  local filled = Image(cw, ch, ColorMode.RGB)
  -- Draw intact f23_body first, then overlay frame's own Character pixels on top
  filled:drawImage(f23_body, Point(0, 0))
  filled:drawImage(c_img, Point(0, 0))
  spr:newCel(char_layer, f, filled, Point(0, 0))
end

-- Step 2: Uniformly scale frames 19..24 (Character & Smear_VFX) by 1.24x around (cx=32, foot_y=47 -> 55)
local SCALE = 1.24
local function scale_image(src)
  local dst = Image(cw, ch, ColorMode.RGB)
  for y = 0, ch - 1 do
    for x = 0, cw - 1 do
      -- Map destination (x, y) back to source coords anchored at (32, 47) -> (32, 55)
      local sx = math.floor((x - 32) / SCALE + 32 + 0.5)
      local sy = math.floor((y - 55) / SCALE + 47 + 0.5)
      if sx >= 0 and sx < cw and sy >= 0 and sy < ch then
        local px = src:getPixel(sx, sy)
        if app.pixelColor.rgbaA(px) > 0 then
          dst:drawPixel(x, y, px)
        end
      end
    end
  end
  return dst
end

for f = 19, 24 do
  local c_scaled = scale_image(copy_to_full(char_layer:cel(f)))
  local s_scaled = scale_image(copy_to_full(smear_layer:cel(f)))
  spr:newCel(char_layer, f, c_scaled, Point(0, 0))
  spr:newCel(smear_layer, f, s_scaled, Point(0, 0))
end

spr:saveCopyAs(path)
print("Restored intact Character under Smear_VFX and matched scale to idle_down!")
