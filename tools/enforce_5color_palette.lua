-- Enforce user's exact 5-color palette on Character layer across all 24 frames:
-- Any pixel outside the 5-color palette:
--   - #ffffff (white) -> transparent
--   - other out-of-palette colors (e.g. #43556d) -> #060105 (black)

local path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_combat_v2.aseprite"
local spr = app.open(path)
if not spr then error("Failed to open " .. path) end

local char_layer = nil
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Character" then char_layer = lyr end
end

local ALLOWED = {
  ["#060105"] = true,
  ["#a6ab40"] = true,
  ["#e9b96e"] = true,
  ["#a3291c"] = true,
  ["#541920"] = true,
}

local col_black = app.pixelColor.rgba(6, 1, 5, 255)
local col_trans = app.pixelColor.rgba(0, 0, 0, 0)

local to_black, to_trans = 0, 0

for f = 1, #spr.frames do
  local cel = char_layer:cel(f)
  if cel then
    local img = cel.image:clone()
    for y = 0, img.height - 1 do
      for x = 0, img.width - 1 do
        local px = img:getPixel(x, y)
        local a = app.pixelColor.rgbaA(px)
        if a > 0 then
          if a < 128 then
            img:drawPixel(x, y, col_trans)
            to_trans = to_trans + 1
          else
            local r = app.pixelColor.rgbaR(px)
            local g = app.pixelColor.rgbaG(px)
            local b = app.pixelColor.rgbaB(px)
            local hx = string.format("#%02x%02x%02x", r, g, b)
            if not ALLOWED[hx] then
              if r > 240 and g > 240 and b > 240 then
                img:drawPixel(x, y, col_trans)
                to_trans = to_trans + 1
              else
                img:drawPixel(x, y, col_black)
                to_black = to_black + 1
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
print("Done! Out-of-palette pixels: " .. tostring(to_black) .. " -> #060105 (black), " .. tostring(to_trans) .. " -> transparent")
