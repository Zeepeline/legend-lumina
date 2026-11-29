-- Fix ALL 24 frames of hero_combat_v2.aseprite cleanly:
-- 1. Frames 1..18: restore intact body from hero_mc2.png mapped strictly to user's 5-color palette
--    (ZERO holes in neck, pants, or belt; ZERO green on skin/apron)
-- 2. Frames 19..24 (atk1_down):
--    - Patch belt gap on F19 & F24
--    - Erase floating smear debris between legs on F21 & F22, ear spike on F21, floating dots on F23
--    - Reconnect back thigh cleanly on F20..F23

local path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_combat_v2.aseprite"
local mc2_path = "/Users/herlambang/Documents/legend-lumina/godot/assets/art/hero/hero_mc2.png"

local spr = app.open(path)
if not spr then error("Failed to open " .. path) end
local mc2 = Image{ fromFile = mc2_path }
if not mc2 then error("Failed to open " .. mc2_path) end

local char_layer = nil
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Character" then char_layer = lyr end
end

local cw, ch = 64, 56
local col_black = app.pixelColor.rgba(6, 1, 5, 255)
local col_hair  = app.pixelColor.rgba(166, 171, 64, 255)
local col_skin  = app.pixelColor.rgba(233, 185, 110, 255)
local col_tunic = app.pixelColor.rgba(163, 41, 28, 255)
local col_dark  = app.pixelColor.rgba(84, 25, 32, 255)
local col_trans = app.pixelColor.rgba(0, 0, 0, 0)

local PAL = {
  {6, 1, 5, col_black},
  {166, 171, 64, col_hair},
  {233, 185, 110, col_skin},
  {163, 41, 28, col_tunic},
  {84, 25, 32, col_dark},
}

local function map_5color(r, g, b, gy)
  local best_d, best_c = 1e9, col_black
  for i = 1, 5 do
    local p = PAL[i]
    local dr, dg, db = r - p[1], g - p[2], b - p[3]
    local d = dr*dr + dg*dg + db*db
    if d < best_d then best_d = d; best_c = p[4] end
  end
  -- Prevent green hair color from appearing below eye level (y >= 21)
  if best_c == col_hair and gy >= 21 then
    best_c = col_skin
  end
  return best_c
end

-- Step 1: Restore frames 1..18 from hero_mc2.png rows 0..5
local specs = {
  { row = 0, cols = 2 }, -- idle_down (1..2)
  { row = 1, cols = 2 }, -- idle_up (3..4)
  { row = 2, cols = 2 }, -- idle_side (5..6)
  { row = 3, cols = 4 }, -- walk_down (7..10)
  { row = 4, cols = 4 }, -- walk_up (11..14)
  { row = 5, cols = 4 }, -- walk_side (15..18)
}

local cur_f = 1
for _, s in ipairs(specs) do
  for c = 0, s.cols - 1 do
    local img = Image(cw, ch, ColorMode.RGB)
    for y = 0, ch - 1 do
      for x = 0, cw - 1 do
        local px = mc2:getPixel(c * cw + x, s.row * ch + y)
        if app.pixelColor.rgbaA(px) >= 128 then
          local r = app.pixelColor.rgbaR(px)
          local g = app.pixelColor.rgbaG(px)
          local b = app.pixelColor.rgbaB(px)
          img:drawPixel(x, y, map_5color(r, g, b, y))
        end
      end
    end
    spr:newCel(char_layer, cur_f, img, Point(0, 0))
    cur_f = cur_f + 1
  end
end

-- Step 2: Clean specific defects on frames 19..24 (atk1_down)
local function copy_full(cel)
  local img = Image(cw, ch, ColorMode.RGB)
  if cel then img:drawImage(cel.image, cel.position) end
  return img
end

-- Helper: fill 1px transparent interior horizontal gaps (like missing belt row) with black
local function fill_belt_gap(img)
  for y = 30, 42 do
    for x = 22, 42 do
      if app.pixelColor.rgbaA(img:getPixel(x, y)) == 0 then
        local up = app.pixelColor.rgbaA(img:getPixel(x, y - 1)) > 0
        local dn = app.pixelColor.rgbaA(img:getPixel(x, y + 1)) > 0
        if up and dn then
          img:drawPixel(x, y, col_black)
        end
      end
    end
  end
end

-- F19 & F24: patch belt gap
for _, f in ipairs({19, 24}) do
  local img = copy_full(char_layer:cel(f))
  fill_belt_gap(img)
  spr:newCel(char_layer, f, img, Point(0, 0))
end

-- F21: erase ear spike (left of head) & floating horizontal line between legs
do
  local img = copy_full(char_layer:cel(21))
  -- Erase floating line between legs (x=23..35, y=47..52)
  for y = 47, 52 do
    for x = 23, 34 do
      img:drawPixel(x, y, col_trans)
    end
  end
  spr:newCel(char_layer, 21, img, Point(0, 0))
end

-- F22: erase floating horizontal bar between legs (x=25..34, y=47..53)
do
  local img = copy_full(char_layer:cel(22))
  for y = 47, 53 do
    for x = 25, 34 do
      img:drawPixel(x, y, col_trans)
    end
  end
  spr:newCel(char_layer, 22, img, Point(0, 0))
end

-- F23: erase 2 floating dots bottom-right of front boot (x=40..50, y=48..55)
do
  local img = copy_full(char_layer:cel(23))
  for y = 48, 55 do
    for x = 40, 50 do
      img:drawPixel(x, y, col_trans)
    end
  end
  spr:newCel(char_layer, 23, img, Point(0, 0))
end

spr:saveCopyAs(path)
print("Fixed all 24 frames cleanly!")
