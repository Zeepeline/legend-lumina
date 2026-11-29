-- Unify all 24 frames on Character layer in hero_combat_v2.aseprite
-- to the exact 6 strict character colors (+ #ffffff for blade)

local path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_combat_v2.aseprite"
local spr = app.open(path)
if not spr then error("Failed to open " .. path) end

local char_layer = nil
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Character" then char_layer = lyr end
end

local PAL = {
  {6, 1, 5},       -- #060105 outline & eyes
  {166, 171, 64},  -- #a6ab40 hair
  {233, 185, 110}, -- #e9b96e skin & apron
  {163, 41, 28},   -- #a3291c tunic red
  {84, 25, 32},    -- #541920 scarf, belt, boots
  {67, 85, 109},   -- #43556d pants & hair shadow
  {255, 255, 255}, -- #ffffff sword blade
}

local function nearest_pal(r, g, b)
  -- Keep pure white as white; map everything else to the 6 character colors
  if r > 240 and g > 240 and b > 240 then
    return app.pixelColor.rgba(255, 255, 255, 255)
  end
  local best_d = 1e9
  local best = PAL[1]
  for i = 1, 6 do
    local p = PAL[i]
    local dr, dg, db = r - p[1], g - p[2], b - p[3]
    local d = dr*dr + dg*dg + db*db
    if d < best_d then
      best_d = d
      best = p
    end
  end
  return app.pixelColor.rgba(best[1], best[2], best[3], 255)
end

for f = 1, #spr.frames do
  local cel = char_layer:cel(f)
  if cel then
    local img = cel.image:clone()
    for y = 0, img.height - 1 do
      for x = 0, img.width - 1 do
        local px = img:getPixel(x, y)
        if app.pixelColor.rgbaA(px) >= 128 then
          local r = app.pixelColor.rgbaR(px)
          local g = app.pixelColor.rgbaG(px)
          local b = app.pixelColor.rgbaB(px)
          img:drawPixel(x, y, nearest_pal(r, g, b))
        else
          img:drawPixel(x, y, app.pixelColor.rgba(0, 0, 0, 0))
        end
      end
    end
    spr:newCel(char_layer, f, img, cel.position)
  end
end

spr:saveCopyAs(path)
print("Unified all 24 frames to strict 6-color palette!")
