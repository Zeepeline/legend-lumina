-- Clean remaining mixed-color spots on atk1_down (frames 19..24) in hero_combat_v2.aseprite:
-- 1. Remove stray hair-green (#a6ab40) pixels below the neck (y >= 33) -> replace with neighbor tunic/apron color
-- 2. Remove stray maroon (#541920 / #a3291c) pixels inside upper hair (y <= 21 on F20..23, y <= 17 on F19/F24) -> #a6ab40
-- 3. Reconnect small transparent gap between back thigh and tunic on F20, F22, F23

local path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_combat_v2.aseprite"
local spr = app.open(path)
if not spr then error("Failed to open " .. path) end

local char_layer = nil
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Character" then char_layer = lyr end
end

local function hex_of(px)
  if app.pixelColor.rgbaA(px) < 128 then return nil end
  return string.format("#%02x%02x%02x",
    app.pixelColor.rgbaR(px),
    app.pixelColor.rgbaG(px),
    app.pixelColor.rgbaB(px))
end

local col_hair  = app.pixelColor.rgba(166, 171, 64, 255)
local col_skin  = app.pixelColor.rgba(233, 185, 110, 255)
local col_tunic = app.pixelColor.rgba(163, 41, 28, 255)
local col_dark  = app.pixelColor.rgba(84, 25, 32, 255)
local col_black = app.pixelColor.rgba(6, 1, 5, 255)

local fixed = 0

for f = 1, #spr.frames do
  local cel = char_layer:cel(f)
  if cel then
    local img = cel.image:clone()
    local w, h = img.width, img.height
    local ox, oy = cel.position.x, cel.position.y

    local hair_y_max = (f >= 20 and f <= 23) and 25 or 19

    for y = 0, h - 1 do
      for x = 0, w - 1 do
        local gx, gy = x + ox, y + oy
        local hx = hex_of(img:getPixel(x, y))
        if hx then
          -- 1. Stray hair-green below neck (gy >= 33)
          if hx == "#a6ab40" and gy >= 33 then
            img:drawPixel(x, y, col_skin)
            fixed = fixed + 1
          -- 2. Stray maroon inside hair region (gy <= hair_y_max, gx >= 22)
          elseif (hx == "#541920" or hx == "#a3291c") and gy <= hair_y_max and gx >= 22 then
            img:drawPixel(x, y, col_hair)
            fixed = fixed + 1
          end
        end
      end
    end

    -- 3. Reconnect small back-thigh gap on lunge frames (F20, F22, F23)
    if f == 20 or f == 22 or f == 23 then
      for gy = 43, 47 do
        for gx = 19, 25 do
          local lx, ly = gx - ox, gy - oy
          if lx >= 0 and lx < w and ly >= 0 and ly < h then
            if not hex_of(img:getPixel(lx, ly)) then
              -- Fill if flanked by character pixels nearby
              local has_left, has_right = false, false
              for dx = 1, 4 do
                if lx - dx >= 0 and hex_of(img:getPixel(lx - dx, ly)) then has_left = true end
                if lx + dx < w and hex_of(img:getPixel(lx + dx, ly)) then has_right = true end
              end
              if has_left and has_right then
                img:drawPixel(lx, ly, col_dark)
                fixed = fixed + 1
              end
            end
          end
        end
      end
    end

    spr:newCel(char_layer, f, img, cel.position)
  end
end

spr:saveCopyAs(path)
print("Fixed " .. tostring(fixed) .. " mixed-color / thigh-gap pixels on atk1_down!")
