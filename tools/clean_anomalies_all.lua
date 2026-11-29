-- Clean 1-pixel and 2-pixel isolated color anomalies across all 24 frames
-- on Character layer of hero_combat_v2.aseprite (strictly preserves #060105 eyes/outline & #ffffff blade)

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

local function col_of(hex)
  return app.pixelColor.rgba(
    tonumber(hex:sub(2,3), 16),
    tonumber(hex:sub(4,5), 16),
    tonumber(hex:sub(6,7), 16),
    255)
end

local total_fixed = 0
local dirs = {{-1,0},{1,0},{0,-1},{0,1}}

for f = 1, #spr.frames do
  local cel = char_layer:cel(f)
  if cel then
    local img = cel.image:clone()
    local w, h = img.width, img.height

    -- Run 2 passes to catch 1px and 2px isolated outlier specks
    for pass = 1, 2 do
      local grid = {}
      for y = 0, h - 1 do
        grid[y] = {}
        for x = 0, w - 1 do
          grid[y][x] = hex_of(img:getPixel(x, y))
        end
      end

      for y = 0, h - 1 do
        for x = 0, w - 1 do
          local c = grid[y][x]
          -- Never touch outline/eyes (#060105) or sword blade (#ffffff)
          if c and c ~= "#060105" and c ~= "#ffffff" then
            local same_cnt = 0
            local counts = {}
            local other_cnt = 0
            for _, d in ipairs(dirs) do
              local nx, ny = x + d[1], y + d[2]
              if nx >= 0 and nx < w and ny >= 0 and ny < h then
                local nc = grid[ny][nx]
                if nc == c then
                  same_cnt = same_cnt + 1
                elseif nc and nc ~= "#060105" and nc ~= "#ffffff" then
                  counts[nc] = (counts[nc] or 0) + 1
                  other_cnt = other_cnt + 1
                end
              end
            end
            -- Isolated 1px dot surrounded by >=2 non-outline pixels of another color
            if same_cnt == 0 and other_cnt >= 2 then
              local best_c, best_n = c, 0
              for k, v in pairs(counts) do
                if v > best_n then best_c, best_n = k, v end
              end
              if best_c ~= c then
                img:drawPixel(x, y, col_of(best_c))
                total_fixed = total_fixed + 1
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
print("Cleaned " .. tostring(total_fixed) .. " anomalous pixels across all 24 frames!")
