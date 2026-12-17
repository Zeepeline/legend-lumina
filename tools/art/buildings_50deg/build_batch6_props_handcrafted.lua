-- ============================================================================
-- Legenda Lumina — Batch 6 Hand-Crafted 50° Orthogonal City/Garrison Structure Props
-- Merombak 5 prop struktur aktif paling buram (927–1.914 warna resize AI & off-angle)
-- menjadi pixel art 50° tajam gaya Village (<= 28 warna diskrit, outline #360501, 0 .py):
--   1. sp_b_gar_supply.png    (64x61) : 1.914 -> <=26 warna (Peti + Karung + Tong + Panji Garnisun)
--   2. sp_b_gar_rack.png      (64x56) : 1.755 -> <=20 warna (Rak Tombak, Halberd, & Pedang 50°)
--   3. sp_b_gar_barricade.png (72x48) : 1.613 -> <=20 warna (Barikade Kayu 50° Datar + Karung Pasir)
--   4. sp_b_gar_hayrack.png   (76x45) : 1.137 -> <=24 warna (Naungan Kayu/Jerami 50° Datar + Rak Bilah)
--   5. sp_b_acad_crates.png   (46x30) :   927 -> <=22 warna (Keranjang Gulungan + Peti + Tong Akademi)
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local BLD_DIR   = BASE .. "/godot/assets/art/buildings"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch6"

local function c(r, g, b, a) return Color{ r = r, g = g, b = b, a = a or 255 } end

local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),       -- #360501 outline Village
  WOOD_D2   = c(93, 34, 20),     -- #5d2214
  WOOD_D1   = c(108, 56, 36),    -- #6c3824
  WOOD_M1   = c(134, 78, 46),    -- #864e2e
  WOOD_M2   = c(162, 98, 56),    -- #a26238
  WOOD_L1   = c(186, 128, 82),   -- #ba8052
  WOOD_HI   = c(212, 162, 114),  -- #d4a272
  SACK_D    = c(146, 118, 86),
  SACK_M    = c(186, 158, 118),
  SACK_L    = c(218, 194, 152),
  SACK_HI   = c(242, 224, 188),
  HAY_D     = c(174, 126, 44),
  HAY_M     = c(216, 168, 66),
  HAY_HI    = c(244, 212, 108),
  IRON_D    = c(68, 74, 86),
  IRON_M    = c(118, 126, 140),
  IRON_L    = c(172, 182, 196),
  IRON_HI   = c(222, 230, 238),
  RED_D     = c(126, 36, 30),
  RED_M     = c(186, 62, 46),
  RED_L     = c(218, 96, 74),
  BLUE_D    = c(44, 82, 116),
  BLUE_M    = c(68, 120, 164),
  BLUE_L    = c(104, 164, 200),
  GOLD_D    = c(174, 112, 38),
  GOLD_M    = c(218, 156, 62),
  GOLD_HI   = c(246, 208, 112),
  STONE_D   = c(90, 86, 90),
  STONE_L   = c(154, 146, 138),
  ROOF_D    = c(148, 50, 24),
  ROOF_M    = c(196, 85, 44),
  ROOF_HI   = c(227, 145, 99),
}

local function px(img, x, y, col)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, col) end
end
local function rect(img, x, y, w, h, col)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(img, i, j, col) end end
end
local function hline(img, x, y, w, col) rect(img, x, y, w, 1, col) end
local function vline(img, x, y, h, col) rect(img, x, y, 1, h, col) end
local function box(img, x, y, w, h, fill, out)
  rect(img, x, y, w, h, fill)
  hline(img, x, y, w, out); hline(img, x, y + h - 1, w, out)
  vline(img, x, y, h, out); vline(img, x + w - 1, y, h, out)
end

-- Helper: Peti kayu 50° tajam dengan tutup atas 50° + rangka & palang diagonal
local function draw_crate(img, x, y, w, h, top_h)
  top_h = top_h or 5
  -- Tutup atas 50° (lebih terang)
  box(img, x, y, w, top_h, C.WOOD_L1, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WOOD_HI)
  hline(img, x + 1, y + math.floor(top_h / 2), w - 2, C.WOOD_M1)
  -- Muka depan peti
  local fy = y + top_h - 1
  local fh = h - top_h + 1
  box(img, x, fy, w, fh, C.WOOD_D1, C.OUT)
  -- Rangka pinggir muka depan
  rect(img, x + 1, fy + 1, w - 2, 2, C.WOOD_M2)
  rect(img, x + 1, fy + fh - 3, w - 2, 2, C.WOOD_M1)
  rect(img, x + 1, fy + 1, 2, fh - 2, C.WOOD_M2)
  rect(img, x + w - 3, fy + 1, 2, fh - 2, C.WOOD_M1)
  -- Papan dalam
  box(img, x + 3, fy + 3, w - 6, fh - 6, C.WOOD_M1, C.WOOD_D2)
  -- Palang diagonal bersih
  local inner_w = w - 8
  local inner_h = fh - 8
  if inner_w >= 4 and inner_h >= 4 then
    for i = 0, inner_h - 1 do
      local dx = math.floor(i * (inner_w - 1) / math.max(1, inner_h - 1))
      px(img, x + 4 + dx, fy + 4 + i, C.WOOD_L1)
      if dx + 1 < inner_w then px(img, x + 5 + dx, fy + 4 + i, C.WOOD_D2) end
    end
  end
end

-- Helper: Tong kayu 50° ringkas (lebar 14..16, tinggi 16..20)
local function draw_small_barrel(img, x, y, w, h)
  for dy = 0, h - 1 do
    local inset = (dy == 0 or dy == h - 1) and 2 or ((dy == 1 or dy == h - 2) and 1 or 0)
    local x0, x1 = x + inset, x + w - 1 - inset
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or dy == 0 or dy == h - 1 then
        px(img, cx, y + dy, C.OUT)
      elseif dy <= 3 then
        px(img, cx, y + dy, (dy == 3) and C.OUT or ((dy == 1) and C.WOOD_HI or C.WOOD_L1))
      elseif dy == 6 or dy == h - 5 then
        px(img, cx, y + dy, (cx < x + 3 or cx > x + w - 4) and C.IRON_D or C.IRON_L)
      elseif dy == 7 or dy == h - 4 then
        px(img, cx, y + dy, C.IRON_D)
      else
        local col = C.WOOD_M2
        if cx <= x0 + 1 or cx >= x1 - 1 then col = C.WOOD_D2
        elseif cx >= x + math.floor(w * 0.35) and cx <= x + math.floor(w * 0.55) then col = C.WOOD_L1 end
        if (cx - x) % 4 == 0 then col = C.WOOD_D1 end
        px(img, cx, y + dy, col)
      end
    end
  end
end

-- Helper: Karung goni gembung 50°
local function draw_sack(img, x, y, w, h)
  -- Mulut ikatan atas
  local mx = x + math.floor(w / 2) - 2
  box(img, mx, y, 5, 3, C.SACK_L, C.OUT)
  hline(img, mx + 1, y + 1, 3, C.SACK_HI)
  hline(img, mx, y + 3, 5, C.WOOD_D1) -- tali ikat
  -- Badan karung membulat
  for dy = 4, h - 1 do
    local inset = (dy == 4 or dy == h - 1) and 2 or ((dy == 5 or dy == h - 2) and 1 or 0)
    local x0, x1 = x + inset, x + w - 1 - inset
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or dy == 4 or dy == h - 1 then
        px(img, cx, y + dy, C.OUT)
      else
        local col = C.SACK_M
        if dy <= 7 and cx < x1 - 2 then col = C.SACK_L end
        if dy == 5 and cx > x0 + 1 and cx < x1 - 3 then col = C.SACK_HI end
        if dy >= h - 3 or cx >= x1 - 2 then col = C.SACK_D end
        px(img, cx, y + dy, col)
      end
    end
  end
end

-- Helper: Karung pasir tidur (sandbag) 50°
local function draw_sandbag(img, x, y, w, h)
  for dy = 0, h - 1 do
    local inset = (dy == 0 or dy == h - 1) and 2 or ((dy == 1) and 1 or 0)
    local x0, x1 = x + inset, x + w - 1 - inset
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or dy == 0 or dy == h - 1 then
        px(img, cx, y + dy, C.OUT)
      elseif dy == 1 then px(img, cx, y + dy, C.SACK_HI)
      elseif dy <= math.floor(h / 2) then px(img, cx, y + dy, C.SACK_L)
      elseif dy == h - 2 then px(img, cx, y + dy, C.SACK_D)
      else px(img, cx, y + dy, C.SACK_M) end
    end
  end
end

-- Helper: Pedang baja 50° tegak (lebar gagang 9 px, tinggi 34 px)
local function draw_upright_sword(img, cx, top_y, blade_h)
  -- Pommel & pegangan
  box(img, cx - 2, top_y, 5, 4, C.GOLD_M, C.OUT); px(img, cx, top_y + 1, C.GOLD_HI)
  box(img, cx - 1, top_y + 3, 3, 5, C.WOOD_D1, C.OUT)
  -- Crossguard emas
  box(img, cx - 4, top_y + 7, 9, 3, C.GOLD_M, C.OUT); hline(img, cx - 3, top_y + 8, 7, C.GOLD_HI)
  -- Bilah baja tajam mengkilap
  box(img, cx - 2, top_y + 10, 5, blade_h, C.IRON_L, C.OUT)
  vline(img, cx - 1, top_y + 11, blade_h - 2, C.IRON_HI)
  vline(img, cx + 1, top_y + 11, blade_h - 2, C.IRON_M)
end

-- Helper: Tombak 50° tegak
local function draw_spear(img, cx, top_y, total_h)
  -- Mata tombak baja runcing
  px(img, cx, top_y, C.OUT)
  hline(img, cx - 1, top_y + 1, 3, C.OUT); px(img, cx, top_y + 1, C.IRON_HI)
  hline(img, cx - 2, top_y + 2, 5, C.OUT); px(img, cx - 1, top_y + 2, C.IRON_HI); px(img, cx, top_y + 2, C.IRON_L); px(img, cx + 1, top_y + 2, C.IRON_M)
  for dy = 3, 9 do
    px(img, cx - 2, top_y + dy, C.OUT); px(img, cx + 2, top_y + dy, C.OUT)
    px(img, cx - 1, top_y + dy, C.IRON_HI); px(img, cx, top_y + dy, C.IRON_L); px(img, cx + 1, top_y + dy, C.IRON_M)
  end
  hline(img, cx - 2, top_y + 10, 5, C.OUT)
  box(img, cx - 1, top_y + 10, 3, 3, C.IRON_D, C.OUT)
  -- Gagang kayu panjang
  box(img, cx - 1, top_y + 12, 3, total_h - 12, C.WOOD_M2, C.OUT)
  vline(img, cx, top_y + 13, total_h - 14, C.WOOD_L1)
end

local function count_colors(img)
  local seen, n = {}, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 128 then
        local k = app.pixelColor.rgbaR(p)*65536 + app.pixelColor.rgbaG(p)*256 + app.pixelColor.rgbaB(p)
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n
end

local before_imgs = {}
local after_imgs  = {}
local report      = {}

local function capture_before(name)
  local im = Image{ fromFile = "/tmp/batch6_before/" .. name .. ".png" }
  before_imgs[name] = { img = im, nc = count_colors(im) }
end

local function save_prop(name, img)
  local spr = Sprite(img.width, img.height, ColorMode.RGB)
  spr.layers[1].name = "Prop"
  spr:newCel(spr.layers[1], 1, img, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")
  img:saveAs(BLD_DIR .. "/" .. name .. ".png")
  img:saveAs(PROOF_DIR .. "/" .. name .. "_after.png")
  local nc = count_colors(img)
  after_imgs[name] = { img = img, nc = nc }
  local bnc = before_imgs[name].nc
  local line = string.format("%-22s %2dx%-2d | BEFORE=%4d colors -> AFTER=%2d colors (-%.1f%%)",
    name, img.width, img.height, bnc, nc, (1.0 - nc / bnc) * 100.0)
  table.insert(report, line)
  print(line)
  spr:close()
end

-- Tangkap semua versi BEFORE sebelum menimpa
for _, nm in ipairs({ "sp_b_gar_supply", "sp_b_gar_rack", "sp_b_gar_barricade", "sp_b_gar_hayrack", "sp_b_acad_crates" }) do
  capture_before(nm)
end

-- =========================================================================
-- 1. SP_B_GAR_SUPPLY (64x61) — Tumpukan Logistik & Panji Garnisun 50°
-- =========================================================================
local img_sup = Image(64, 61, ColorMode.RGB); img_sup:clear(C.CLEAR)
do
  -- Baris belakang: peti atas (kiri-tengah) & tong belakang kanan
  draw_crate(img_sup, 14, 21, 18, 18, 5)
  draw_crate(img_sup, 30, 23, 15, 16, 4)
  draw_small_barrel(img_sup, 42, 26, 15, 18)
  -- Baris depan: peti lebar kiri + peti kanan + tong depan kanan
  draw_crate(img_sup, 2, 35, 24, 20, 6)
  draw_crate(img_sup, 25, 36, 17, 17, 5)
  draw_small_barrel(img_sup, 40, 35, 16, 19)
  -- 2 Karung gandum gembung di depan tengah
  draw_sack(img_sup, 28, 41, 12, 16)
  draw_sack(img_sup, 18, 44, 13, 16)
  -- Tiang Panji Garnisun Lumina (merah-biru) di sisi kanan (x=47..62, y=1..57)
  box(img_sup, 50, 52, 10, 5, C.STONE_L, C.OUT); hline(img_sup, 51, 55, 8, C.STONE_D) -- alas batu
  box(img_sup, 53, 5, 4, 48, C.WOOD_D1, C.OUT); vline(img_sup, 54, 6, 46, C.WOOD_L1)   -- tiang kayu
  -- Palang atas + finial emas
  box(img_sup, 46, 5, 18, 3, C.WOOD_D1, C.OUT); hline(img_sup, 47, 6, 16, C.GOLD_HI)
  box(img_sup, 53, 1, 4, 4, C.GOLD_M, C.OUT); px(img_sup, 54, 2, C.GOLD_HI)
  -- Kain panji belah dua (merah kiri, biru kanan) dengan ujung ekor burung layang-layang!
  for dy = 0, 17 do
    local y = 8 + dy
    for dx = 0, 13 do
      local x = 48 + dx
      -- Potongan V di bawah panji (dy >= 14)
      local cut = (dy >= 14) and (dx >= 7 - (dy - 14) and dx <= 6 + (dy - 14))
      if not cut then
        if dx == 0 or dx == 13 or dy == 0 then
          px(img_sup, x, y, C.OUT)
        elseif (dy >= 13) and (dx == 6 - (dy - 13) or dx == 7 + (dy - 13) or dy == 17) then
          px(img_sup, x, y, C.OUT)
        elseif dx < 7 then
          px(img_sup, x, y, (dx <= 2) and C.RED_L or ((dx == 6) and C.RED_D or C.RED_M))
        else
          px(img_sup, x, y, (dx <= 9) and C.BLUE_L or ((dx == 12) and C.BLUE_D or C.BLUE_M))
        end
      end
    end
  end
  -- Gesper emas kecil di tengah atas panji
  box(img_sup, 53, 8, 4, 4, C.GOLD_M, C.OUT); px(img_sup, 54, 9, C.GOLD_HI)
end
save_prop("sp_b_gar_supply", img_sup)

-- =========================================================================
-- 2. SP_B_GAR_RACK (64x56) — Rak Senjata Garnisun 50° Tajam
-- =========================================================================
local img_rack = Image(64, 56, ColorMode.RGB); img_rack:clear(C.CLEAR)
do
  -- Papan alas & palang horizontal belakang rak (y=24..28 & y=46..50)
  box(img_rack, 4, 47, 56, 5, C.WOOD_D1, C.OUT); hline(img_rack, 5, 48, 54, C.WOOD_M2)
  box(img_rack, 4, 24, 56, 5, C.WOOD_D1, C.OUT); hline(img_rack, 5, 25, 54, C.WOOD_L1)
  -- 3 Tombak tajam di kiri (x=10, 17, 32)
  draw_spear(img_rack, 10, 2, 50)
  draw_spear(img_rack, 17, 6, 46)
  draw_spear(img_rack, 32, 6, 46)
  -- 1 Halberd gagah di tengah-kiri (x=25)
  draw_spear(img_rack, 25, 4, 48)
  -- Bilah kapak halberd mengkilap di kiri poros x=25
  for dy = 0, 10 do
    local y = 9 + dy
    local w_b = (dy >= 2 and dy <= 8) and 6 or 4
    for dx = 1, w_b do
      local col = (dx == w_b or dy == 0 or dy == 10) and C.OUT or ((dx == w_b - 1) and C.IRON_HI or C.IRON_L)
      px(img_rack, 24 - dx, y, col)
    end
  end
  px(img_rack, 27, 13, C.OUT); px(img_rack, 28, 13, C.IRON_L); px(img_rack, 29, 13, C.OUT) -- paku belakang halberd
  -- 2 Pedang Broadsword tegak di kanan (x=42, x=52): crossguard emas rapi di atas palang, bilah berakhir rapi di atas palang bawah!
  draw_upright_sword(img_rack, 42, 14, 24)
  draw_upright_sword(img_rack, 52, 14, 24)
  -- Palang penahan depan (menjaga senjata di dalam rak!)
  box(img_rack, 4, 25, 56, 4, C.WOOD_M2, C.OUT); hline(img_rack, 5, 26, 54, C.WOOD_HI)
  box(img_rack, 4, 47, 56, 4, C.WOOD_M2, C.OUT); hline(img_rack, 5, 48, 54, C.WOOD_L1)
  -- 2 Tiang samping kokoh kiri (x=1..6) & kanan (x=57..62)
  for _, tx in ipairs({ 1, 57 }) do
    box(img_rack, tx, 17, 6, 37, C.WOOD_M1, C.OUT)
    vline(img_rack, tx + 1, 18, 35, C.WOOD_HI)
    vline(img_rack, tx + 4, 18, 35, C.WOOD_D2)
    hline(img_rack, tx + 1, 18, 4, C.WOOD_HI)
  end
end
save_prop("sp_b_gar_rack", img_rack)

-- =========================================================================
-- 3. SP_B_GAR_BARRICADE (72x48) — Barikade 50° DATAR + Karung Pasir + Tiang Latihan
--    (MEMPERBAIKI barikade miring off-angle lama -> datar horizontal 50°!)
-- =========================================================================
local img_bar = Image(72, 48, ColorMode.RGB); img_bar:clear(C.CLEAR)
do
  -- Barikade kayu datar 50° di sisi kiri (x=2..34, y=16..44)
  -- Palang penghubung belakang
  box(img_bar, 2, 24, 32, 4, C.WOOD_D1, C.OUT); hline(img_bar, 3, 25, 30, C.WOOD_M2)
  box(img_bar, 2, 36, 32, 4, C.WOOD_D1, C.OUT); hline(img_bar, 3, 37, 30, C.WOOD_M2)
  -- 5 Patok kayu runcing vertikal sejajar rata 50° (0 miring isometrik!)
  for i = 0, 4 do
    local sx = 3 + i * 6
    local sy = (i % 2 == 0) and 17 or 15
    local sh = 45 - sy
    -- Ujung runcing atas
    px(img_bar, sx + 2, sy, C.OUT)
    hline(img_bar, sx + 1, sy + 1, 3, C.OUT); px(img_bar, sx + 2, sy + 1, C.WOOD_HI)
    box(img_bar, sx, sy + 2, 5, sh - 2, C.WOOD_M2, C.OUT)
    vline(img_bar, sx + 1, sy + 3, sh - 4, C.WOOD_HI)
    vline(img_bar, sx + 3, sy + 3, sh - 4, C.WOOD_D1)
  end
  -- Palang ikat depan (tali/kayu)
  hline(img_bar, 3, 26, 30, C.SACK_L); hline(img_bar, 3, 27, 30, C.OUT)

  -- Tiang gantung kanan (x=62..68, y=2..43) + karung gantung di atas karung pasir
  box(img_bar, 62, 2, 6, 41, C.WOOD_M1, C.OUT)
  vline(img_bar, 63, 3, 39, C.WOOD_HI); vline(img_bar, 66, 3, 39, C.WOOD_D2)
  -- Lengan kait atas + karung gantung (x=51..62, y=7..24)
  box(img_bar, 55, 6, 8, 3, C.WOOD_D1, C.OUT)
  vline(img_bar, 57, 9, 4, C.SACK_L)
  draw_sack(img_bar, 51, 10, 11, 14)

  -- Tumpukan 5 karung pasir 50° kokoh di kanan-tengah (x=32..69, y=26..46)
  draw_sandbag(img_bar, 38, 27, 15, 10)
  draw_sandbag(img_bar, 51, 26, 16, 11)
  draw_sandbag(img_bar, 32, 35, 14, 11)
  draw_sandbag(img_bar, 44, 34, 15, 12)
  draw_sandbag(img_bar, 56, 35, 14, 11)
end
save_prop("sp_b_gar_barricade", img_bar)

-- =========================================================================
-- 4. SP_B_GAR_HAYRACK (76x45) — Naungan Kayu/Jerami 50° DATAR + Rak Senjata Kanan
--    (MEMPERBAIKI atap miring isometrik & pedang melayang!)
-- =========================================================================
local img_hay = Image(76, 45, ColorMode.RGB); img_hay:clear(C.CLEAR)
do
  -- Sisi Kiri (x=2..28, y=2..43): Naungan kayu bakar & jerami DATAR 50° (0 sudut isometrik!)
  -- 2 Tiang penyangga belakang
  box(img_hay, 4, 14, 4, 28, C.WOOD_D2, C.OUT)
  box(img_hay, 22, 14, 4, 28, C.WOOD_D2, C.OUT)
  -- Tumpukan batang kayu bakar bawah (y=29..42)
  for ly = 30, 38, 4 do
    for lx = 5, 21, 5 do
      box(img_hay, lx, ly, 5, 5, C.WOOD_L1, C.OUT)
      px(img_hay, lx + 2, ly + 2, C.WOOD_D1)
    end
  end
  -- Tumpukan jerami emas hangat berkubah organik di atas kayu bakar (y=17..31)
  for dy = 0, 13 do
    local inset = (dy == 0) and 6 or ((dy == 1) and 4 or ((dy <= 3) and 2 or 0))
    local x0, x1 = 5 + inset, 25 - inset
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or dy == 0 or dy == 13 then
        px(img_hay, cx, 17 + dy, C.OUT)
      else
        local col = (dy <= 4) and C.HAY_HI or ((dy >= 10) and C.HAY_D or C.HAY_M)
        if (cx + dy) % 3 == 0 and dy > 1 and dy < 12 then col = C.HAY_HI end
        px(img_hay, cx, 17 + dy, col)
      end
    end
  end
  -- Helai jerami kecil mencuat alami di puncak
  px(img_hay, 11, 16, C.HAY_HI); px(img_hay, 15, 16, C.HAY_HI); px(img_hay, 19, 16, C.HAY_M)
  -- 2 Tiang depan kokoh + atap genteng terakota datar 50°!
  box(img_hay, 3, 12, 4, 31, C.WOOD_M1, C.OUT); vline(img_hay, 4, 13, 29, C.WOOD_HI)
  box(img_hay, 23, 12, 4, 31, C.WOOD_M1, C.OUT); vline(img_hay, 24, 13, 29, C.WOOD_HI)
  box(img_hay, 1, 3, 28, 10, C.ROOF_M, C.OUT)
  hline(img_hay, 2, 4, 26, C.ROOF_HI); hline(img_hay, 2, 11, 26, C.ROOF_D)
  for tx = 6, 26, 5 do vline(img_hay, tx, 4, 8, C.ROOF_D) end
  box(img_hay, 1, 11, 28, 3, C.WOOD_D1, C.OUT); hline(img_hay, 2, 12, 26, C.WOOD_M2)

  -- Sisi Kanan (x=33..73, y=8..44): Rak Senjata 50° Ringkas (2 tombak + 2 pedang + 1 perisai kayu, 0 bilah melayang!)
  box(img_hay, 36, 21, 34, 4, C.WOOD_D1, C.OUT)
  box(img_hay, 36, 37, 34, 4, C.WOOD_D1, C.OUT)
  draw_spear(img_hay, 43, 4, 38)
  draw_spear(img_hay, 49, 6, 36)
  draw_upright_sword(img_hay, 57, 12, 17)
  draw_upright_sword(img_hay, 65, 12, 17)
  -- Palang depan rak
  box(img_hay, 36, 22, 34, 3, C.WOOD_M2, C.OUT); hline(img_hay, 37, 23, 32, C.WOOD_HI)
  box(img_hay, 36, 38, 34, 3, C.WOOD_M2, C.OUT)
  -- Tiang kiri & kanan rak
  for _, tx in ipairs({ 34, 68 }) do
    box(img_hay, tx, 15, 5, 29, C.WOOD_M1, C.OUT)
    vline(img_hay, tx + 1, 16, 27, C.WOOD_HI)
  end
end
save_prop("sp_b_gar_hayrack", img_hay)

-- =========================================================================
-- 5. SP_B_ACAD_CRATES (46x30) — Keranjang Gulungan + Peti + Tong Akademi 50°
-- =========================================================================
local img_ac = Image(46, 30, ColorMode.RGB); img_ac:clear(C.CLEAR)
do
  -- Peti belakang kanan-tengah
  draw_crate(img_ac, 22, 1, 15, 16, 4)
  -- Peti utama depan tengah (dengan lembar perkamen rapi di atasnya!)
  draw_crate(img_ac, 14, 11, 17, 18, 5)
  box(img_ac, 16, 9, 11, 5, C.SACK_HI, C.OUT)
  hline(img_ac, 18, 11, 6, C.WOOD_D1); px(img_ac, 24, 11, C.RED_M) -- catatan & segel lilin merah
  -- Keranjang anyaman kiri dengan 2 gulungan perkamen mencuat rapi!
  -- 2 Gulungan perkamen (berdiri sedikit miring alami di dalam keranjang)
  box(img_ac, 3, 9, 4, 9, C.SACK_HI, C.OUT); px(img_ac, 4, 12, C.RED_M)
  box(img_ac, 8, 7, 4, 11, C.SACK_HI, C.OUT); px(img_ac, 9, 11, C.BLUE_M)
  -- Badan keranjang bundar
  box(img_ac, 1, 16, 13, 13, C.WOOD_M2, C.OUT)
  hline(img_ac, 2, 17, 11, C.WOOD_HI)
  for wy = 19, 27, 3 do hline(img_ac, 2, wy, 11, C.WOOD_D1) end
  for wx = 4, 10, 3 do vline(img_ac, wx, 18, 10, C.WOOD_D2) end
  -- Tong kayu ringkas di kanan
  draw_small_barrel(img_ac, 31, 12, 14, 17)
end
save_prop("sp_b_acad_crates", img_ac)

-- =========================================================================
-- BUKTI VISUAL PERBANDINGAN BEFORE (BLUR 927–1914 WARNA) vs AFTER (50° <=26 WARNA)
-- =========================================================================
local names = { "sp_b_gar_supply", "sp_b_gar_rack", "sp_b_gar_barricade", "sp_b_gar_hayrack", "sp_b_acad_crates" }
local pad = 14
local tw, mh = pad, 0
for _, nm in ipairs(names) do
  local im = after_imgs[nm].img
  tw = tw + im.width + pad
  if im.height > mh then mh = im.height end
end

local cmp = Image(tw, pad * 3 + mh * 2, ColorMode.RGB)
cmp:clear(c(122, 152, 88))
-- Baris 1: BEFORE (blurry AI), Baris 2: AFTER (50° hand-crafted tajam!)
local cx = pad
for _, nm in ipairs(names) do
  local bi = before_imgs[nm].img
  local ai = after_imgs[nm].img
  cmp:drawImage(bi, Point(cx, pad + mh - bi.height))
  cmp:drawImage(ai, Point(cx, pad * 2 + mh * 2 - ai.height))
  cx = cx + ai.width + pad
end
cmp:saveAs(PROOF_DIR .. "/comparison_before_after_batch6.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 6 City/Garrison Props Color Analysis (Before vs After)\n")
  f:write("=============================================================================\n")
  for _, line in ipairs(report) do f:write(line .. "\n") end
  f:close()
end

print("BATCH6_PROPS_HANDCRAFTED_OK")
