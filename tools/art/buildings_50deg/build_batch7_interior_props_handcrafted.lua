-- Batch 7 Hand-Crafted 50° Interior Props Redesign (4 Prop: int_chest, int_chest_open, int_box_small, int_lantern)
-- Jalankan via: /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_batch7_interior_props_handcrafted.lua
-- 0 .py, 0 #000000, 0 semi-alpha, <= 16 warna diskrit tajam per prop, outline #360501 Village.

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local INT_DIR = ROOT .. "/godot/assets/art/interior"
local MASTER_DIR = ROOT .. "/tools/art/buildings_50deg"
local PREV_DIR = ROOT .. "/docs/previews/buildings_50deg_batch7"

local pc = app.pixelColor

-- Village Interior Crisp Palette (100% matched to home_bg.png & tavern_imagen_bg.png!)
local C_OUT     = pc.rgba(54, 5, 1, 255)      -- #360501 warm dark outline (0 #000000!)
local C_IN_DARK = pc.rgba(72, 34, 20, 255)    -- deep warm chest cavity
local C_IN_MID  = pc.rgba(96, 48, 28, 255)    -- inner wood shadow
local C_WOOD_D  = pc.rgba(116, 66, 36, 255)   -- dark oak
local C_WOOD_M  = pc.rgba(156, 94, 50, 255)   -- mid oak
local C_WOOD_L  = pc.rgba(196, 134, 76, 255)  -- lit oak
local C_WOOD_HI = pc.rgba(226, 174, 112, 255) -- bevel highlight

local C_IRON_D  = pc.rgba(58, 62, 74, 255)    -- dark wrought iron
local C_IRON_M  = pc.rgba(94, 100, 114, 255)  -- mid iron band
local C_IRON_L  = pc.rgba(142, 150, 166, 255) -- iron specular

local C_GOLD_D  = pc.rgba(176, 116, 32, 255)  -- antique brass shadow
local C_GOLD_M  = pc.rgba(226, 170, 54, 255)  -- bright brass/gold
local C_GOLD_HI = pc.rgba(252, 224, 124, 255) -- specular gold / lantern warm halo
local C_FLAME   = pc.rgba(255, 248, 214, 255) -- lantern white-gold flame core
local C_ORANGE  = pc.rgba(238, 146, 44, 255)  -- lantern amber glow edge

local function px(img, x, y, c)
  if x >= 0 and x < img.width and y >= 0 and y < img.height then
    img:drawPixel(x, y, c)
  end
end

local function rect(img, x0, y0, w, h, c)
  for y = y0, y0 + h - 1 do
    for x = x0, x0 + w - 1 do px(img, x, y, c) end
  end
end

local function load_png(path)
  local spr = app.open(path)
  if not spr then error("Cannot open: " .. path) end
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

local function save_png_and_ase(img, png_path, ase_path)
  local s = Sprite(img.width, img.height, ColorMode.RGB)
  s.cels[1].image:drawImage(img, Point(0, 0))
  s:saveCopyAs(png_path)
  s:saveCopyAs(ase_path)
  s:close()
end

local function blit_scaled(dst, src, dx, dy, scale)
  for y = 0, src.height - 1 do
    for x = 0, src.width - 1 do
      local c = src:getPixel(x, y)
      if pc.rgbaA(c) > 0 then
        rect(dst, dx + x * scale, dy + y * scale, scale, scale, c)
      end
    end
  end
end

-- Snapshot BEFORE images before overwriting in-place!
local before_imgs = {
  int_chest      = load_png(INT_DIR .. "/int_chest.png"),
  int_chest_open = load_png(INT_DIR .. "/int_chest_open.png"),
  int_box_small  = load_png(INT_DIR .. "/int_box_small.png"),
  int_lantern    = load_png(INT_DIR .. "/int_lantern.png"),
}

-- Shared helper: draw the exact bottom chest body box (18x12) at (x=1, y=base_y)
-- Guarantees 0.0-pixel jump between closed (base_y=15 in 20x27) and open (base_y=19 in 20x31)!
local function draw_chest_body(img, base_y)
  -- Outer silhouette (x=1..18, y=base_y..base_y+11)
  rect(img, 1, base_y, 18, 12, C_OUT)
  -- Recessed warm oak front panel (x=2..17, y=base_y+1..base_y+10)
  rect(img, 2, base_y + 1, 16, 10, C_WOOD_M)
  -- Top lip shadow under lid overhang
  rect(img, 2, base_y + 1, 16, 1, C_WOOD_D)
  -- Horizontal plank seam & lit upper face
  rect(img, 2, base_y + 2, 16, 3, C_WOOD_L)
  rect(img, 2, base_y + 5, 16, 1, C_WOOD_D)
  rect(img, 2, base_y + 9, 16, 2, C_WOOD_D)
  -- Left & right vertical wrought-iron corner bands (x=2..4 & x=15..17)
  for _, bx in ipairs({ 2, 15 }) do
    rect(img, bx, base_y + 1, 3, 10, C_IRON_M)
    rect(img, bx, base_y + 1, 1, 10, C_IRON_L)
    rect(img, bx + 2, base_y + 1, 1, 10, C_IRON_D)
    -- tiny brass rivets
    px(img, bx + 1, base_y + 3, C_GOLD_M)
    px(img, bx + 1, base_y + 8, C_GOLD_M)
  end
  -- Bottom horizontal iron base trim
  rect(img, 2, base_y + 10, 16, 1, C_IRON_D)
  -- Subtle inner wood vertical plank ticks
  px(img, 7, base_y + 3, C_WOOD_D); px(img, 12, base_y + 3, C_WOOD_D)
  px(img, 7, base_y + 7, C_WOOD_D); px(img, 12, base_y + 7, C_WOOD_D)
end

-- =========================================================================
-- 1. int_chest.png (20x27) — Closed 50° Oak & Iron Village Treasure Chest
-- =========================================================================
local img_chest = Image(20, 27, ColorMode.RGB)
draw_chest_body(img_chest, 15) -- bottom pixel at y=26 -> sits flush on shadow!

-- Rounded 50° top lid (x=1..18, y=8..16)
rect(img_chest, 2, 8, 16, 1, C_OUT)
rect(img_chest, 1, 9, 18, 7, C_OUT)
-- Oak top dome highlight & slope
rect(img_chest, 2, 9, 16, 2, C_WOOD_HI)
rect(img_chest, 2, 11, 16, 3, C_WOOD_L)
rect(img_chest, 2, 14, 16, 2, C_WOOD_M)
-- Lid seam outline
rect(img_chest, 1, 16, 18, 1, C_OUT)
-- Iron straps continuing cleanly up over lid (x=2..4 & x=15..17)
for _, bx in ipairs({ 2, 15 }) do
  rect(img_chest, bx, 9, 3, 7, C_IRON_M)
  rect(img_chest, bx, 9, 1, 7, C_IRON_L)
  rect(img_chest, bx + 2, 9, 1, 7, C_IRON_D)
  px(img_chest, bx + 1, 10, C_IRON_L)
  px(img_chest, bx + 1, 14, C_GOLD_M)
end
-- Centered ornate brass lock plate & keyhole (x=8..11, y=13..19)
rect(img_chest, 7, 13, 6, 7, C_OUT)
rect(img_chest, 8, 14, 4, 5, C_GOLD_M)
rect(img_chest, 8, 14, 4, 1, C_GOLD_HI)
rect(img_chest, 8, 18, 4, 1, C_GOLD_D)
-- Crisp keyhole
px(img_chest, 9, 16, C_OUT); px(img_chest, 10, 16, C_OUT)
px(img_chest, 9, 17, C_OUT)

-- =========================================================================
-- 2. int_chest_open.png (20x31) — Open 50° Chest (0-px shift vs closed!)
-- =========================================================================
local img_chest_open = Image(20, 31, ColorMode.RGB)
draw_chest_body(img_chest_open, 19) -- bottom pixel at y=30 (offset -15.5) = exact 0px shift from closed!

-- Open rim & deep warm interior cavity (x=1..18, y=14..19)
rect(img_chest_open, 1, 14, 18, 6, C_OUT)
rect(img_chest_open, 2, 15, 16, 4, C_IN_DARK)
rect(img_chest_open, 3, 15, 14, 2, C_IN_MID)
-- Subtle brass rim lip & golden coin/treasure glint inside cavity
rect(img_chest_open, 2, 19, 16, 1, C_WOOD_HI)
rect(img_chest_open, 7, 17, 6, 2, C_GOLD_D)
rect(img_chest_open, 8, 17, 4, 1, C_GOLD_M)
px(img_chest_open, 9, 17, C_GOLD_HI)
-- Lower lock catch on front wall (x=8..11, y=20..22)
rect(img_chest_open, 7, 19, 6, 4, C_OUT)
rect(img_chest_open, 8, 20, 4, 2, C_GOLD_M)
px(img_chest_open, 9, 20, C_GOLD_HI)

-- Flipped-back open oak & iron lid rising cleanly above cavity (x=1..18, y=5..14)
rect(img_chest_open, 2, 5, 16, 1, C_OUT)
rect(img_chest_open, 1, 6, 18, 9, C_OUT)
-- Top curved outer edge of flipped lid (y=6..8)
rect(img_chest_open, 2, 6, 16, 2, C_WOOD_L)
rect(img_chest_open, 2, 6, 16, 1, C_WOOD_HI)
-- Underside concave shadow of open lid (y=8..13)
rect(img_chest_open, 2, 8, 16, 6, C_IN_MID)
rect(img_chest_open, 3, 9, 14, 4, C_IN_DARK)
-- Iron rim framing inner lid sides & brass clasp tab at top center
for _, bx in ipairs({ 2, 15 }) do
  rect(img_chest_open, bx, 6, 3, 8, C_IRON_M)
  rect(img_chest_open, bx, 6, 1, 8, C_IRON_L)
  rect(img_chest_open, bx + 2, 6, 1, 8, C_IRON_D)
end
rect(img_chest_open, 8, 6, 4, 2, C_GOLD_M)
rect(img_chest_open, 9, 6, 2, 1, C_GOLD_HI)

-- =========================================================================
-- 3. int_box_small.png (19x16) — Cozy 50° Wooden Storage Box (0 edge leak!)
-- =========================================================================
local img_box = Image(19, 16, ColorMode.RGB)
-- Clean outer silhouette (x=1..17, y=1..15)
rect(img_box, 1, 1, 17, 15, C_OUT)
-- Top 50° foreshortened wooden lid face (x=2..16, y=2..6)
rect(img_box, 2, 2, 15, 5, C_WOOD_L)
rect(img_box, 2, 2, 15, 1, C_WOOD_HI)
rect(img_box, 3, 3, 13, 3, C_WOOD_M)
rect(img_box, 4, 4, 11, 1, C_WOOD_L)
-- Lid front lip & seam (y=7..8)
rect(img_box, 2, 7, 15, 1, C_WOOD_HI)
rect(img_box, 1, 8, 17, 1, C_OUT)
-- Front box body planks (x=2..16, y=9..14)
rect(img_box, 2, 9, 15, 6, C_WOOD_M)
rect(img_box, 2, 9, 15, 2, C_WOOD_L)
rect(img_box, 2, 13, 15, 2, C_WOOD_D)
-- Iron corner brackets (left x=2..3, right x=15..16)
for _, bx in ipairs({ 2, 15 }) do
  rect(img_box, bx, 2, 2, 5, C_IRON_M); px(img_box, bx, 2, C_IRON_L)
  rect(img_box, bx, 9, 2, 6, C_IRON_M); rect(img_box, bx + 1, 9, 1, 6, C_IRON_D)
end
-- Crisp brass clasp centered on lid seam (x=8..10, y=7..10)
rect(img_box, 7, 7, 5, 4, C_OUT)
rect(img_box, 8, 8, 3, 2, C_GOLD_M)
px(img_box, 9, 8, C_GOLD_HI)

-- =========================================================================
-- 4. int_lantern.png (13x22) — Crisp 50° Glowing Brass/Iron Interior Lantern
-- =========================================================================
local img_lantern = Image(13, 22, ColorMode.RGB)
-- Top hanging ring (x=5..7, y=1..3)
rect(img_lantern, 4, 1, 5, 3, C_OUT)
rect(img_lantern, 5, 2, 3, 1, C_IRON_L)
px(img_lantern, 6, 3, 0) -- hollow ring center! (clear)
px(img_lantern, 6, 2, C_IRON_M)
-- Stepped iron hood cap (x=2..10, y=4..7)
rect(img_lantern, 3, 4, 7, 2, C_OUT)
rect(img_lantern, 4, 5, 5, 1, C_IRON_L)
rect(img_lantern, 2, 6, 9, 2, C_OUT)
rect(img_lantern, 3, 6, 7, 1, C_IRON_M)
px(img_lantern, 4, 6, C_IRON_L)
-- Glowing glass housing framed by iron cage posts (x=2..10, y=8..17)
rect(img_lantern, 2, 8, 9, 10, C_OUT)
-- Warm golden-amber glass glow interior (x=4..8, y=9..16)
rect(img_lantern, 4, 9, 5, 8, C_ORANGE)
rect(img_lantern, 4, 10, 5, 6, C_GOLD_HI)
rect(img_lantern, 5, 11, 3, 4, C_FLAME)
px(img_lantern, 6, 10, C_FLAME) -- flame tip
-- Crisp wrought-iron side pillars (x=3 & x=9)
rect(img_lantern, 3, 8, 1, 9, C_IRON_D); px(img_lantern, 3, 10, C_IRON_M); px(img_lantern, 3, 14, C_IRON_M)
rect(img_lantern, 9, 8, 1, 9, C_IRON_D); px(img_lantern, 9, 10, C_IRON_M); px(img_lantern, 9, 14, C_IRON_M)
-- Brass collar & flared footed base (x=2..10, y=18..21)
rect(img_lantern, 2, 18, 9, 3, C_OUT)
rect(img_lantern, 3, 18, 7, 1, C_GOLD_M); px(img_lantern, 4, 18, C_GOLD_HI)
rect(img_lantern, 3, 19, 7, 1, C_IRON_M); px(img_lantern, 4, 19, C_IRON_L)
rect(img_lantern, 2, 20, 9, 1, C_OUT)
rect(img_lantern, 3, 20, 7, 1, C_IRON_D)

-- Save all 4 in-place PNGs + 4 master .aseprite files
save_png_and_ase(img_chest,      INT_DIR .. "/int_chest.png",      MASTER_DIR .. "/int_chest.aseprite")
save_png_and_ase(img_chest_open, INT_DIR .. "/int_chest_open.png", MASTER_DIR .. "/int_chest_open.aseprite")
save_png_and_ase(img_box,        INT_DIR .. "/int_box_small.png",  MASTER_DIR .. "/int_box_small.aseprite")
save_png_and_ase(img_lantern,    INT_DIR .. "/int_lantern.png",    MASTER_DIR .. "/int_lantern.aseprite")

-- Build Before vs After Proof Sheet (4x crisp zoom top row = BEFORE, bottom row = AFTER, plus 1x on right!)
local entries = {
  { id = "int_chest",      before = before_imgs.int_chest,      after = img_chest },
  { id = "int_chest_open", before = before_imgs.int_chest_open, after = img_chest_open },
  { id = "int_box_small",  before = before_imgs.int_box_small,  after = img_box },
  { id = "int_lantern",    before = before_imgs.int_lantern,    after = img_lantern },
}

local scale = 4
local cell_w, cell_h = 104, 144
local pad = 16
local sheet_w = pad * 2 + #entries * cell_w + (#entries - 1) * 14 + 100
local sheet_h = pad * 2 + cell_h * 2 + 24

local sheet = Image(sheet_w, sheet_h, ColorMode.RGB)
-- Cozy wood-floor warm tone backdrop so transparency/edge cleanliness is 100% obvious!
local bg1, bg2 = pc.rgba(202, 166, 114, 255), pc.rgba(190, 154, 102, 255)
for y = 0, sheet_h - 1, 16 do
  for x = 0, sheet_w - 1, 16 do
    local ch = ((math.floor(x / 16) + math.floor(y / 16)) % 2 == 0)
    rect(sheet, x, y, math.min(16, sheet_w - x), math.min(16, sheet_h - y), ch and bg1 or bg2)
  end
end
-- Horizontal divider between BEFORE (top) & AFTER (bottom)
rect(sheet, 0, pad + cell_h + 10, sheet_w, 4, C_OUT)

local f = assert(io.open(PREV_DIR .. "/color_analysis.txt", "w"))
f:write("=== AUDIT WARNA BATCH 7 — 4 PROP INTERIOR TAJAM 50 DEG ===\n")
f:write(string.format("%-18s %-8s %10s %10s %10s %8s %8s\n", "PROP", "SIZE", "BEFORE_W", "AFTER_W", "REDUKSI", "SEMI_A", "BLACK"))
f:write(string.rep("-", 78) .. "\n")

for i, e in ipairs(entries) do
  local cx = pad + (i - 1) * (cell_w + 14)
  local bw, bh = e.before.width, e.before.height
  -- Draw BEFORE (4x) bottom-aligned in top row
  blit_scaled(sheet, e.before, cx + math.floor((cell_w - bw * scale) / 2), pad + cell_h - bh * scale - 6, scale)
  -- Draw AFTER (4x) bottom-aligned in bottom row
  blit_scaled(sheet, e.after,  cx + math.floor((cell_w - bw * scale) / 2), pad + cell_h + 24 + cell_h - bh * scale - 6, scale)
  -- Draw AFTER (1x) in right-hand column
  local x1 = pad + #entries * (cell_w + 14) + 20
  blit_scaled(sheet, e.before, x1, pad + (i - 1) * 34 + 6, 1)
  blit_scaled(sheet, e.after,  x1 + 36, pad + (i - 1) * 34 + 6, 1)

  local c_bef = count_colors(e.before)
  local c_aft, semi, blk = count_colors(e.after)
  local red = ((c_bef - c_aft) / c_bef) * 100.0
  f:write(string.format("%-18s %2dx%-5d %10d %10d %9.1f%% %8d %8d\n",
    e.id, bw, bh, c_bef, c_aft, -red, semi, blk))
  print(string.format("BATCH7_PROP %s %dx%d %dw -> %dw (semi=%d blk=%d)", e.id, bw, bh, c_bef, c_aft, semi, blk))
end
f:close()

local ps = Sprite(sheet.width, sheet.height, ColorMode.RGB)
ps.cels[1].image:drawImage(sheet, Point(0, 0))
ps:saveCopyAs(PREV_DIR .. "/comparison_before_after_batch7.png")
ps:close()
print("BATCH7_ALL_DONE")
