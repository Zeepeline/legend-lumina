-- ============================================================================
-- Legenda Lumina — Showcase 1:1 Prop & Alam Pasca-Batch 5B (24 Aset + 1:1 Ref)
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_props_nature_showcase.lua
-- Keluaran: docs/previews/buildings_50deg_props_and_nature_showcase.png
-- 100% 1:1 exact pixel (0 resize, 0 blur, 0 .py!).
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local ART_DIR = ROOT .. "/godot/assets/art"
local OUT_PNG = ROOT .. "/docs/previews/buildings_50deg_props_and_nature_showcase.png"

local pc = app.pixelColor

local FONT = {
  ["A"] = {"01110","10001","10001","11111","10001","10001","10001"},
  ["B"] = {"11110","10001","10001","11110","10001","10001","11110"},
  ["C"] = {"01111","10000","10000","10000","10000","10000","01111"},
  ["D"] = {"11110","10001","10001","10001","10001","10001","11110"},
  ["E"] = {"11111","10000","10000","11110","10000","10000","11111"},
  ["F"] = {"11111","10000","10000","11110","10000","10000","10000"},
  ["G"] = {"01111","10000","10000","10111","10001","10001","01110"},
  ["H"] = {"10001","10001","10001","11111","10001","10001","10001"},
  ["I"] = {"11111","00100","00100","00100","00100","00100","11111"},
  ["J"] = {"00111","00010","00010","00010","10010","10010","01100"},
  ["K"] = {"10001","10010","10100","11000","10100","10010","10001"},
  ["L"] = {"10000","10000","10000","10000","10000","10000","11111"},
  ["M"] = {"10001","11011","10101","10101","10001","10001","10001"},
  ["N"] = {"10001","11001","10101","10011","10001","10001","10001"},
  ["O"] = {"01110","10001","10001","10001","10001","10001","01110"},
  ["P"] = {"11110","10001","10001","11110","10000","10000","10000"},
  ["Q"] = {"01110","10001","10001","10001","10101","10010","01101"},
  ["R"] = {"11110","10001","10001","11110","10100","10010","10001"},
  ["S"] = {"01111","10000","10000","01110","00001","00001","11110"},
  ["T"] = {"11111","00100","00100","00100","00100","00100","00100"},
  ["U"] = {"10001","10001","10001","10001","10001","10001","01110"},
  ["V"] = {"10001","10001","10001","10001","10001","01010","00100"},
  ["W"] = {"10001","10001","10001","10101","10101","11011","10001"},
  ["X"] = {"10001","10001","01010","00100","01010","10001","10001"},
  ["Y"] = {"10001","10001","01010","00100","00100","00100","00100"},
  ["Z"] = {"11111","00001","00010","00100","01000","10000","11111"},
  ["0"] = {"01110","10011","10101","10101","11001","10001","01110"},
  ["1"] = {"00100","01100","00100","00100","00100","00100","01110"},
  ["2"] = {"01110","10001","00001","00110","01000","10000","11111"},
  ["3"] = {"11110","00001","00001","01110","00001","00001","11110"},
  ["4"] = {"00010","00110","01010","10010","11111","00010","00010"},
  ["5"] = {"11111","10000","11110","00001","00001","10001","01110"},
  ["6"] = {"01110","10000","11110","10001","10001","10001","01110"},
  ["7"] = {"11111","00001","00010","00100","01000","01000","01000"},
  ["8"] = {"01110","10001","10001","01110","10001","10001","01110"},
  ["9"] = {"01110","10001","10001","01111","00001","00001","01110"},
  ["-"] = {"00000","00000","00000","11111","00000","00000","00000"},
  ["_"] = {"00000","00000","00000","00000","00000","00000","11111"},
  [":"] = {"00000","00100","00100","00000","00100","00100","00000"},
  ["."] = {"00000","00000","00000","00000","00000","01100","01100"},
  [","] = {"00000","00000","00000","00000","00110","00010","00100"},
  ["&"] = {"01100","10010","10100","01000","10101","10010","01101"},
  ["/"] = {"00001","00010","00010","00100","01000","01000","10000"},
  ["("] = {"00010","00100","01000","01000","01000","00100","00010"},
  [")"] = {"01000","00100","00010","00010","00010","00100","01000"},
  ["["] = {"01110","01000","01000","01000","01000","01000","01110"},
  ["]"] = {"01110","00010","00010","00010","00010","00010","01110"},
  ["+"] = {"00000","00100","00100","11111","00100","00100","00000"},
  ["|"] = {"00100","00100","00100","00100","00100","00100","00100"},
  [" "] = {"00000","00000","00000","00000","00000","00000","00000"},
}

local function draw_rect(img, x0, y0, w, h, col)
  local x1 = math.min(img.width - 1, x0 + w - 1)
  local y1 = math.min(img.height - 1, y0 + h - 1)
  for y = math.max(0, y0), y1 do
    for x = math.max(0, x0), x1 do
      img:drawPixel(x, y, col)
    end
  end
end

local function draw_box(img, x0, y0, w, h, border_col)
  draw_rect(img, x0, y0, w, 1, border_col)
  draw_rect(img, x0, y0 + h - 1, w, 1, border_col)
  draw_rect(img, x0, y0, 1, h, border_col)
  draw_rect(img, x0 + w - 1, y0, 1, h, border_col)
end

local function text_width(text, scale)
  scale = scale or 1
  return (#text * 6 - 1) * scale
end

local function draw_text(img, text, x0, y0, col, scale)
  scale = scale or 1
  local s = string.upper(text)
  local cx = x0
  for i = 1, #s do
    local glyph = FONT[s:sub(i, i)] or FONT[" "]
    for r = 1, 7 do
      local row = glyph[r]
      for c = 1, 5 do
        if row:sub(c, c) == "1" then
          for sy = 0, scale - 1 do
            for sx = 0, scale - 1 do
              local px = cx + (c - 1) * scale + sx
              local py = y0 + (r - 1) * scale + sy
              if px >= 0 and px < img.width and py >= 0 and py < img.height then
                img:drawPixel(px, py, col)
              end
            end
          end
        end
      end
    end
    cx = cx + 6 * scale
  end
end

local function draw_text_shadow(img, text, x0, y0, col, shd)
  draw_text(img, text, x0 + 1, y0 + 1, shd, 1)
  draw_text(img, text, x0, y0, col, 1)
end

local function alpha_blend(dst_c, src_c)
  local sa = pc.rgbaA(src_c)
  if sa == 0 then return dst_c end
  if sa == 255 then return src_c end
  local sr, sg, sb = pc.rgbaR(src_c), pc.rgbaG(src_c), pc.rgbaB(src_c)
  local dr, dg, db, da = pc.rgbaR(dst_c), pc.rgbaG(dst_c), pc.rgbaB(dst_c), pc.rgbaA(dst_c)
  local inv = 255 - sa
  local nr = math.floor((sr * sa + dr * inv + 127) / 255)
  local ng = math.floor((sg * sa + dg * inv + 127) / 255)
  local nb = math.floor((sb * sa + db * inv + 127) / 255)
  local na = math.min(255, sa + math.floor((da * inv + 127) / 255))
  return pc.rgba(nr, ng, nb, na)
end

local function blit_image(dst, src, dx, dy)
  for y = 0, src.height - 1 do
    local ty = dy + y
    if ty >= 0 and ty < dst.height then
      for x = 0, src.width - 1 do
        local tx = dx + x
        if tx >= 0 and tx < dst.width then
          local sc = src:getPixel(x, y)
          if pc.rgbaA(sc) > 0 then
            dst:drawPixel(tx, ty, alpha_blend(dst:getPixel(tx, ty), sc))
          end
        end
      end
    end
  end
end

local function load_asset(rel_path, frames)
  local full = ART_DIR .. "/" .. rel_path
  local spr = app.open(full)
  if not spr then error("Gagal membuka aset: " .. full) end
  local raw = Image(spr.width, spr.height, ColorMode.RGB)
  raw:drawSprite(spr, 1, Point(0, 0))
  spr:close()

  local out = raw
  if frames and frames > 1 then
    local fw = math.floor(raw.width / frames)
    out = Image(fw, raw.height, ColorMode.RGB)
    for y = 0, raw.height - 1 do
      for x = 0, fw - 1 do
        out:drawPixel(x, y, raw:getPixel(x, y))
      end
    end
  end

  local seen, n = {}, 0
  for y = 0, raw.height - 1 do
    for x = 0, raw.width - 1 do
      local c = raw:getPixel(x, y)
      if pc.rgbaA(c) > 0 then
        local k = pc.rgbaR(c) * 65536 + pc.rgbaG(c) * 256 + pc.rgbaB(c)
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return out, n
end

local function fill_village_grass(img, x0, y0, w, h)
  local c1 = pc.rgba(107, 158, 75, 255)
  local c2 = pc.rgba(99, 148, 69, 255)
  local tuft = pc.rgba(86, 134, 58, 255)
  local hi = pc.rgba(124, 174, 88, 255)
  for ty = 0, h - 1, 16 do
    for tx = 0, w - 1, 16 do
      local ch = ((math.floor(tx / 16) + math.floor(ty / 16)) % 2 == 0)
      draw_rect(img, x0 + tx, y0 + ty, math.min(16, w - tx), math.min(16, h - ty), ch and c1 or c2)
      local hsh = (tx * 37 + ty * 73) % 29
      if hsh == 3 and tx + 6 < w and ty + 6 < h then
        img:drawPixel(x0 + tx + 4, y0 + ty + 5, tuft)
        img:drawPixel(x0 + tx + 5, y0 + ty + 4, tuft)
        img:drawPixel(x0 + tx + 6, y0 + ty + 5, hi)
      end
    end
  end
end

-- Definisi 4 Baris Rapi: 24 Aset Pasca-Batch 5B + 1 Referensi 1:1 Village
local ROWS = {
  {
    header = "BARIS 1 - BATCH 6: 5 PROP GARNISUN & AKADEMI (1:1 EXACT PIXEL)",
    height = 114,
    items = {
      { label = "ACAD_CRATES",   path = "buildings/sp_b_acad_crates.png" },
      { label = "GAR_BARRICADE", path = "buildings/sp_b_gar_barricade.png" },
      { label = "GAR_HAYRACK",   path = "buildings/sp_b_gar_hayrack.png" },
      { label = "GAR_RACK",      path = "buildings/sp_b_gar_rack.png" },
      { label = "GAR_SUPPLY",    path = "buildings/sp_b_gar_supply.png" },
    },
  },
  {
    header = "BARIS 2 - BATCH 6B: 8 PROP KECIL + TERRACE_FRONT AKADEMI (9 ASET, 1:1)",
    height = 118,
    items = {
      { label = "CYPRESS",       path = "buildings/sp_b_acad_cypress.png" },
      { label = "ACAD_LAMP",     path = "buildings/sp_b_acad_lamp.png" },
      { label = "GAR_BAG",       path = "buildings/sp_b_gar_bag.png" },
      { label = "GAR_DUMMY",     path = "buildings/sp_b_gar_dummy.png" },
      { label = "GAR_SHIELDS",   path = "buildings/sp_b_gar_shields.png" },
      { label = "TARGET_1",      path = "buildings/sp_b_gar_target.png" },
      { label = "TARGET_2",      path = "buildings/sp_b_gar_target2.png" },
      { label = "TARGET_3",      path = "buildings/sp_b_gar_target3.png" },
      { label = "TERRACE_FRONT", path = "academy/terrace_front.png", wide = true },
    },
  },
  {
    header = "BARIS 3 - BATCH 7 INTERIOR (4 PROP) + QUICK-FIX FENCE_BROKEN (5 ASET, 1:1)",
    height = 90,
    items = {
      { label = "INT_CHEST",      path = "interior/int_chest.png" },
      { label = "INT_CHEST_OPEN", path = "interior/int_chest_open.png" },
      { label = "INT_BOX_SMALL",  path = "interior/int_box_small.png" },
      { label = "INT_LANTERN",    path = "interior/int_lantern.png" },
      { label = "FENCE_BROKEN",   path = "props/village_week/fence_broken.png" },
    },
  },
  {
    header = "BARIS 4 - BATCH 8A: 5 POHON RAWA (19W, FRAME 1) VS PATOKAN VILLAGE TREE_TALL (18W, 1:1)",
    height = 178,
    items = {
      { label = "SWAMP_V1",      path = "nature/tree_tall_swamp_sheet.png",       frames = 8 },
      { label = "SWAMP_V2",      path = "nature/tree_tall_swamp_v2_sheet.png",    frames = 8 },
      { label = "SWAMP_V3",      path = "nature/tree_tall_swamp_v3_sheet.png",    frames = 8 },
      { label = "SWAMP_V4",      path = "nature/tree_tall_swamp_v4_sheet.png",    frames = 8 },
      { label = "SWAMP_YOUNG",   path = "nature/tree_tall_swamp_young_sheet.png", frames = 8 },
      { label = "REF_TREE_TALL", path = "nature/tree_tall_sheet.png",             frames = 8, is_ref = true },
    },
  },
}

-- Muat semua aset & hitung dimensi kanvas
local W = 1140
local banner_h = 40
local row_gap = 10
local pad_x = 18
local H = banner_h + 14
for _, row in ipairs(ROWS) do
  for _, it in ipairs(row.items) do
    it.img, it.colors = load_asset(it.path, it.frames)
  end
  H = H + row.height + row_gap
end
H = H + 8

local spr = Sprite(W, H, ColorMode.RGB)
local img = spr.cels[1].image
fill_village_grass(img, 0, banner_h, W, H - banner_h)

-- Banner kayu + emas serasi diorama 50deg
local bg_wood = pc.rgba(46, 31, 21, 255)
local gold_ln = pc.rgba(196, 140, 62, 255)
local gold_tx = pc.rgba(248, 214, 128, 255)
local cream   = pc.rgba(238, 230, 214, 255)
local shd_tx  = pc.rgba(32, 22, 14, 255)
local band_bg = pc.rgba(54, 38, 26, 255)
local ref_bg  = pc.rgba(68, 52, 28, 255)
local ref_bd  = pc.rgba(236, 186, 86, 255)
local card_bd = pc.rgba(72, 112, 52, 255)

draw_rect(img, 0, 0, W, banner_h, bg_wood)
draw_rect(img, 0, banner_h - 2, W, 2, gold_ln)
draw_text(img, "SHOWCASE 1:1 (EXACT PIXEL) - 24 ASET PROP & ALAM PASCA-BATCH 5B (BATCH 6 - 8A)", 16, 8, gold_tx, 1)
draw_text(img, "SEMUA ASET DISAJIKAN 1:1 ASLI DI ATAS RUMPUT VILLAGE + LABEL JUMLAH WARNA DISKRIT AKTUAL (0 RESIZE)", 16, 22, cream, 1)

local cur_y = banner_h + 10
local total_assets = 0

for _, row in ipairs(ROWS) do
  -- Pita judul baris
  draw_rect(img, pad_x, cur_y, W - pad_x * 2, 18, band_bg)
  draw_rect(img, pad_x, cur_y + 17, W - pad_x * 2, 1, gold_ln)
  draw_text(img, row.header, pad_x + 8, cur_y + 5, gold_tx, 1)

  -- Hitung lebar slot proporsional setiap item agar 0 overlap & lapang
  local inner_w = W - pad_x * 2
  local weights = {}
  local sum_w = 0
  for idx, it in ipairs(row.items) do
    local sub = string.format("%dW", it.colors)
    local min_w = math.max(it.img.width + 18, text_width(it.label, 1) + 14, text_width(sub, 1) + 14)
    if it.wide then min_w = it.img.width + 26 end
    weights[idx] = min_w
    sum_w = sum_w + min_w
  end

  local extra = math.max(0, inner_w - sum_w)
  local per_extra = math.floor(extra / #row.items)
  local rem = extra - per_extra * #row.items

  local cx = pad_x
  local floor_y = cur_y + row.height - 24
  for idx, it in ipairs(row.items) do
    if not it.is_ref then total_assets = total_assets + 1 end
    local sw = weights[idx] + per_extra + (idx <= rem and 1 or 0)
    local sy_top = cur_y + 22
    local sh = row.height - 24

    -- Frame tipis untuk patokan Village (REF) agar langsung terlihat beda
    if it.is_ref then
      draw_rect(img, cx + 2, sy_top, sw - 4, sh, ref_bg)
      draw_box(img, cx + 2, sy_top, sw - 4, sh, ref_bd)
    else
      draw_box(img, cx + 2, sy_top, sw - 4, sh, card_bd)
    end

    -- Gambar aset 1:1 tepat menapak garis lantai
    local dx = cx + math.floor((sw - it.img.width) / 2)
    local dy = floor_y - it.img.height
    blit_image(img, it.img, dx, dy)

    -- Label nama & jumlah warna diskrit
    local lbl_w = text_width(it.label, 1)
    local lbl_x = cx + math.floor((sw - lbl_w) / 2)
    draw_text_shadow(img, it.label, lbl_x, floor_y + 4, it.is_ref and gold_tx or cream, shd_tx)

    local meta = string.format("%dx%d | %dW", it.img.width, it.img.height, it.colors)
    local mw = text_width(meta, 1)
    if mw > sw - 6 then
      meta = string.format("%dW", it.colors)
      mw = text_width(meta, 1)
    end
    local mx = cx + math.floor((sw - mw) / 2)
    draw_text_shadow(img, meta, mx, floor_y + 13, gold_tx, shd_tx)

    cx = cx + sw
  end

  cur_y = cur_y + row.height + row_gap
end

spr:saveCopyAs(OUT_PNG)
spr:close()
print(string.format("PROPS_NATURE_SHOWCASE_OK %dx%d assets=%d (+1 ref)", W, H, total_assets))
