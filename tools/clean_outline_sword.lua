-- Clean hollow sword outlines (F19, F24) and double-thick/dangling outer black pixels
-- on Character layer of atk1_down (frames 19..24) in hero_combat_v2.aseprite.
-- Rule: any #060105 pixel with ZERO colored (non-black) pixels in its 8-neighborhood
-- is either a hollow sword outline or a double-outline jaggy -> erase to transparent!

local path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_combat_v2.aseprite"
local spr = app.open(path)
if not spr then error("Failed to open " .. path) end

local char_layer = nil
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Character" then char_layer = lyr end
end

local col_trans = app.pixelColor.rgba(0, 0, 0, 0)
local total_erased = 0

local function is_black(px)
  if app.pixelColor.rgbaA(px) < 128 then return false end
  return app.pixelColor.rgbaR(px) == 6 and app.pixelColor.rgbaG(px) == 1 and app.pixelColor.rgbaB(px) == 5
end

local function is_colored(px)
  return app.pixelColor.rgbaA(px) >= 128 and not is_black(px)
end

for f = 1, #spr.frames do
  local cel = char_layer:cel(f)
  if cel then
    local img = cel.image:clone()
    local w, h = img.width, img.height
    local to_erase = {}

    for y = 0, h - 1 do
      for x = 0, w - 1 do
        local px = img:getPixel(x, y)
        if is_black(px) then
          local touches_color = false
          for dy = -1, 1 do
            for dx = -1, 1 do
              if not (dx == 0 and dy == 0) then
                local nx, ny = x + dx, y + dy
                if nx >= 0 and nx < w and ny >= 0 and ny < h then
                  if is_colored(img:getPixel(nx, ny)) then
                    touches_color = true
                    break
                  end
                end
              end
            end
            if touches_color then break end
          end
          if not touches_color then
            table.insert(to_erase, {x, y})
          end
        end
      end
    end

    for _, pt in ipairs(to_erase) do
      img:drawPixel(pt[1], pt[2], col_trans)
      total_erased = total_erased + 1
    end
    spr:newCel(char_layer, f, img, cel.position)
  end
end

spr:saveCopyAs(path)
print("Erased " .. tostring(total_erased) .. " hollow-sword / double-outline pixels on atk1_down!")
