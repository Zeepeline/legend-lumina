-- Quick-Fix Hand-Crafted 50°: assets/art/props/village_week/fence_broken.png (46x18)
-- Jalankan via: /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_fix_fence_broken.lua
-- 0 .py, 0 #000000, 0 semi-alpha, <= 10 warna diskrit tajam Village (#360501 outline).

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local TARGET = ROOT .. "/godot/assets/art/props/village_week/fence_broken.png"
local MASTER = ROOT .. "/tools/art/buildings_50deg/fence_broken.aseprite"
local PROOF  = ROOT .. "/docs/previews/buildings_50deg_batch7/fix_fence_broken_before_after.png"

local pc = app.pixelColor
local C_OUT     = pc.rgba(54, 5, 1, 255)      -- #360501 Village outline
local C_WOOD_D  = pc.rgba(103, 56, 39, 255)   -- dark oak
local C_WOOD_M  = pc.rgba(154, 92, 48, 255)   -- mid oak
local C_WOOD_L  = pc.rgba(196, 134, 76, 255)  -- lit oak
local C_WOOD_HI = pc.rgba(226, 174, 112, 255) -- top bevel / splinter wood
local C_IRON    = pc.rgba(84, 88, 98, 255)    -- rusty nail head

local function px(img, x, y, c)
  if x >= 0 and x < img.width and y >= 0 and y < img.height then img:drawPixel(x, y, c) end
end
local function rect(img, x0, y0, w, h, c)
  for y = y0, y0 + h - 1 do for x = x0, x0 + w - 1 do px(img, x, y, c) end end
end

local function load_png(path)
  local spr = app.open(path)
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1, Point(0, 0))
  spr:close()
  return img
end

local function count_colors(img)
  local seen, n, semi, blk = {}, 0, 0, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local c = img:getPixel(x, y)
      local a = pc.rgbaA(c)
      if a > 0 then
        if a < 255 then semi = semi + 1 end
        local r, g, b = pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)
        if r == 0 and g == 0 and b == 0 and a == 255 then blk = blk + 1 end
        local k = r * 65536 + g * 256 + b
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n, semi, blk
end

-- Snapshot BEFORE
local before_img = load_png(TARGET)
local bef_c = count_colors(before_img)

-- Build crisp 46x18 50° Village broken wooden fence
local img = Image(46, 18, ColorMode.RGB)

-- Helper: sturdy vertical fence post (7px wide, x0..x0+6, y=1..17)
local function draw_post(x0)
  rect(img, x0 + 1, 0, 5, 1, C_OUT)
  rect(img, x0, 1, 7, 16, C_OUT)
  -- Rounded wooden cap highlight
  rect(img, x0 + 1, 1, 5, 2, C_WOOD_HI)
  rect(img, x0 + 1, 3, 5, 1, C_WOOD_D)
  -- Vertical oak grain face
  rect(img, x0 + 1, 4, 2, 12, C_WOOD_L)
  rect(img, x0 + 3, 4, 2, 12, C_WOOD_M)
  rect(img, x0 + 5, 4, 1, 12, C_WOOD_D)
  -- Grounded base trim
  rect(img, x0 + 1, 15, 5, 1, C_WOOD_D)
end

-- Left post (x=0..6) & Right post (x=39..45)
draw_post(0)
draw_post(39)

-- Left snapped upper rail stub (x=6..13, y=4..8) with jagged splinter end
rect(img, 6, 4, 7, 5, C_OUT)
rect(img, 6, 5, 6, 1, C_WOOD_HI)
rect(img, 6, 6, 7, 1, C_WOOD_L)
rect(img, 6, 7, 5, 1, C_WOOD_D)
px(img, 13, 6, C_OUT); px(img, 12, 5, C_OUT); px(img, 11, 7, C_OUT)
px(img, 5, 6, C_IRON) -- nail on post

-- Left snapped lower rail stub (x=6..12, y=10..14)
rect(img, 6, 10, 6, 5, C_OUT)
rect(img, 6, 11, 5, 1, C_WOOD_L)
rect(img, 6, 12, 6, 1, C_WOOD_M)
rect(img, 6, 13, 4, 1, C_WOOD_D)
px(img, 12, 12, C_OUT)
px(img, 5, 12, C_IRON)

-- Right snapped upper rail stub (x=33..39, y=4..8)
rect(img, 33, 4, 7, 5, C_OUT)
rect(img, 34, 5, 6, 1, C_WOOD_HI)
rect(img, 33, 6, 7, 1, C_WOOD_L)
rect(img, 35, 7, 5, 1, C_WOOD_D)
px(img, 32, 6, C_OUT)
px(img, 40, 6, C_IRON)

-- Fallen broken wooden rail plank resting diagonally across the center gap (from ground x=12,y=15 up to right lower rail x=39,y=10)
for step = 0, 26 do
  local bx = 12 + step
  local by = math.floor(14 - (step * 4.2 / 26.0) + 0.5)
  rect(img, bx, by - 1, 2, 5, C_OUT)
end
for step = 0, 26 do
  local bx = 12 + step
  local by = math.floor(14 - (step * 4.2 / 26.0) + 0.5)
  px(img, bx, by, C_WOOD_HI)
  px(img, bx, by + 1, C_WOOD_L)
  px(img, bx, by + 2, C_WOOD_D)
end
-- Crisp wood-splinter chip lying near left base (x=10..13, y=16..17)
rect(img, 9, 15, 5, 3, C_OUT)
rect(img, 10, 16, 3, 1, C_WOOD_L)
-- Re-stamp iron nail where fallen plank still hangs on right post
px(img, 40, 12, C_IRON)

-- Save in-place PNG + master .aseprite
local s = Sprite(img.width, img.height, ColorMode.RGB)
s.cels[1].image:drawImage(img, Point(0, 0))
s:saveCopyAs(TARGET)
s:saveCopyAs(MASTER)
s:close()

local aft_c, semi, blk = count_colors(img)

-- Build Before vs After proof sheet (4x zoom + 1x)
local sw, sh = 290, 190
local sheet = Image(sw, sh, ColorMode.RGB)
local bg1, bg2 = pc.rgba(107, 158, 75, 255), pc.rgba(98, 146, 68, 255)
for y = 0, sh - 1, 16 do
  for x = 0, sw - 1, 16 do
    local ch = ((math.floor(x / 16) + math.floor(y / 16)) % 2 == 0)
    rect(sheet, x, y, math.min(16, sw - x), math.min(16, sh - y), ch and bg1 or bg2)
  end
end
local function blit_s(src, dx, dy, sc)
  for y = 0, src.height - 1 do
    for x = 0, src.width - 1 do
      local c = src:getPixel(x, y)
      if pc.rgbaA(c) > 0 then rect(sheet, dx + x * sc, dy + y * sc, sc, sc, c) end
    end
  end
end
rect(sheet, 0, 93, sw, 3, C_OUT)
blit_s(before_img, 18, 12, 4)
blit_s(img,        18, 106, 4)
blit_s(before_img, 224, 38, 1)
blit_s(img,        224, 132, 1)

local ps = Sprite(sw, sh, ColorMode.RGB)
ps.cels[1].image:drawImage(sheet, Point(0, 0))
ps:saveCopyAs(PROOF)
ps:close()

print(string.format("FENCE_FIX_DONE 46x18 %dw -> %dw (semi=%d blk=%d)", bef_c, aft_c, semi, blk))
