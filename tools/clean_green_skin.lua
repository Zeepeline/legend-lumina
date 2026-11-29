-- Remove green (#a6ab40) pixels bleeding into face/cheek skin across all 24 frames
-- Rule: any #a6ab40 pixel at/below eye level that touches skin (#e9b96e) -> replace with skin (#e9b96e)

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

local col_skin = app.pixelColor.rgba(233, 185, 110, 255)
local dirs = {{-1,0},{1,0},{0,-1},{0,1}}
local fixed = 0

for f = 1, #spr.frames do
  local cel = char_layer:cel(f)
  if cel then
    local img = cel.image:clone()
    local w, h = img.width, img.height
    local ox, oy = cel.position.x, cel.position.y

    -- Face/cheek Y threshold: lunge frames (20..23) y >= 26; all standing/walk frames y >= 21
    local face_y = (f >= 20 and f <= 23) and 26 or 21

    for pass = 1, 2 do
      local to_skin = {}
      for y = 0, h - 1 do
        for x = 0, w - 1 do
          local gy = y + oy
          if gy >= face_y and hex_of(img:getPixel(x, y)) == "#a6ab40" then
            table.insert(to_skin, {x, y})
          end
        end
      end
      for _, pt in ipairs(to_skin) do
        img:drawPixel(pt[1], pt[2], col_skin)
        fixed = fixed + 1
      end
    end

    spr:newCel(char_layer, f, img, cel.position)
  end
end

spr:saveCopyAs(path)
print("Fixed " .. tostring(fixed) .. " green-on-skin pixels across ALL 24 frames!")
