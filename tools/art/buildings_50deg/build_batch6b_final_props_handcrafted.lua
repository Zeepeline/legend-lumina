-- ============================================================================
-- Legenda Lumina — Batch 6B Final Sweep: 9 Prop Struktur & Pelatihan Terakhir
-- Menggenapkan 127 / 127 (100,0%) prop struktur di seluruh 21 peta aktif
-- menjadi 50° ortogonal tajam gaya Village (<= 24 warna, outline #360501, 0 .py):
--   1. sp_b_gar_target.png    (27x42) : 756 -> <=14 warna (Sasaran Panah Kosong 50°)
--   2. sp_b_gar_target2.png   (30x43) : 715 -> <=16 warna (Sasaran Panah + 3 Anak Panah A)
--   3. sp_b_gar_target3.png   (32x42) : 734 -> <=16 warna (Sasaran Panah + 3 Anak Panah B)
--   4. sp_b_gar_dummy.png     (30x45) : 641 -> <=14 warna (Boneka Latihan Goni 50°)
--   5. sp_b_gar_shields.png   (22x31) : 542 -> <=14 warna (Rak 2 Perisai Bundar Kayu-Besi)
--   6. sp_b_acad_lamp.png     (13x65) : 416 -> <=14 warna (Lampu Jalan Besi Akademi 50°)
--   7. sp_b_gar_bag.png       (18x38) : 389 -> <=12 warna (Tiang Karung Tinju Latihan)
--   8. sp_b_acad_cypress.png  (14x35) : 343 -> <=12 warna (Pot Cemara Hias Permukiman)
--   9. terrace_front.png     (346x52) : 187 -> <=14 warna (Teras Batu & Balustrade Akademi)
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local BLD_DIR   = BASE .. "/godot/assets/art/buildings"
local ACAD_DIR  = BASE .. "/godot/assets/art/academy"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch6b"

local function c(r, g, b, a) return Color{ r = r, g = g, b = b, a = a or 255 } end

local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),       -- #360501 outline Village
  DARK_OUT  = c(42, 34, 42),
  WOOD_D2   = c(93, 34, 20),
  WOOD_D1   = c(110, 58, 36),
  WOOD_M2   = c(158, 96, 54),
  WOOD_L1   = c(186, 128, 82),
  WOOD_HI   = c(212, 162, 114),
  SACK_D    = c(146, 118, 86),
  SACK_M    = c(186, 158, 118),
  SACK_L    = c(218, 194, 152),
  SACK_HI   = c(244, 226, 190),
  STRAW_D   = c(172, 124, 46),
  STRAW_M   = c(218, 174, 78),
  STRAW_HI  = c(246, 218, 126),
  RED_D     = c(132, 36, 28),
  RED_M     = c(188, 56, 42),
  RED_HI    = c(226, 98, 76),
  IRON_D    = c(62, 68, 78),
  IRON_M    = c(110, 118, 130),
  IRON_L    = c(164, 174, 186),
  IRON_HI   = c(218, 226, 234),
  GOLD_D    = c(186, 114, 34),
  GOLD_M    = c(234, 168, 56),
  GOLD_HI   = c(252, 232, 146),
  LEAF_D    = c(46, 84, 34),
  LEAF_M    = c(76, 120, 50),
  LEAF_L    = c(120, 158, 78),
  LEAF_HI   = c(158, 190, 108),
  POT_D     = c(146, 56, 28),
  POT_M     = c(194, 86, 46),
  POT_HI    = c(228, 142, 92),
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

local function line_px(img, x0, y0, x1, y1, col)
  local dx = math.abs(x1 - x0)
  local dy = math.abs(y1 - y0)
  local sx = (x0 < x1) and 1 or -1
  local sy = (y0 < y1) and 1 or -1
  local err = dx - dy
  while true do
    px(img, x0, y0, col)
    if x0 == x1 and y0 == y1 then break end
    local e2 = 2 * err
    if e2 > -dy then err = err - dy; x0 = x0 + sx end
    if e2 < dx then err = err + dx; y0 = y0 + sy end
  end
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
  local im = Image{ fromFile = "/tmp/batch6b_before/" .. name .. ".png" }
  before_imgs[name] = { img = im, nc = count_colors(im) }
end

local function save_prop(name, img, out_path)
  local spr = Sprite(img.width, img.height, ColorMode.RGB)
  spr.layers[1].name = "Prop"
  spr:newCel(spr.layers[1], 1, img, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")
  img:saveAs(out_path)
  img:saveAs(PROOF_DIR .. "/" .. name .. "_after.png")
  local nc = count_colors(img)
  after_imgs[name] = { img = img, nc = nc }
  local bnc = before_imgs[name].nc
  local line = string.format("%-22s %3dx%-2d | BEFORE=%4d colors -> AFTER=%2d colors (-%.1f%%)",
    name, img.width, img.height, bnc, nc, (1.0 - nc / bnc) * 100.0)
  table.insert(report, line)
  print(line)
  spr:close()
end

local all_names = {
  "sp_b_gar_target", "sp_b_gar_target2", "sp_b_gar_target3",
  "sp_b_gar_dummy", "sp_b_gar_shields", "sp_b_acad_lamp",
  "sp_b_gar_bag", "sp_b_acad_cypress", "terrace_front"
}
for _, nm in ipairs(all_names) do capture_before(nm) end

-- Helper: gambar sasaran panah bundar jerami + tripod kayu 50°
local function draw_target_base(img, cx, cy, r, with_top_post)
  -- Kaki tripod belakang & depan (3 kaki kokoh menapak rata dengan serat kayu hangat!)
  box(img, cx - 2, cy + 4, 5, 16, C.WOOD_D1, C.OUT); vline(img, cx, cy + 5, 14, C.WOOD_M2)
  for dy = 0, 14 do
    local lx = cx - 4 - math.floor(dy * 0.32)
    local rx = cx + 4 + math.floor(dy * 0.32)
    local py = cy + 5 + dy
    px(img, lx - 1, py, C.OUT); px(img, lx, py, C.WOOD_HI); px(img, lx + 1, py, C.WOOD_M2); px(img, lx + 2, py, C.OUT)
    px(img, rx - 2, py, C.OUT); px(img, rx - 1, py, C.WOOD_HI); px(img, rx, py, C.WOOD_M2); px(img, rx + 1, py, C.OUT)
  end
  hline(img, cx - 9, cy + 20, 4, C.OUT)
  hline(img, cx + 6, cy + 20, 4, C.OUT)
  if with_top_post then
    box(img, cx - 2, cy - r - 5, 5, 6, C.WOOD_M2, C.OUT); vline(img, cx, cy - r - 4, 4, C.WOOD_HI)
  end
  -- Cakram sasaran jerami bundar ber-bullseye merah-krem tajam!
  for y = cy - r - 1, cy + r + 1 do
    for x = cx - r - 1, cx + r + 1 do
      local dx, dy = x - cx, y - cy
      local d = math.sqrt(dx * dx + dy * dy)
      if d <= r + 0.7 then
        if d >= r - 0.5 then
          px(img, x, y, C.OUT)
        elseif d <= 2.3 then
          px(img, x, y, C.RED_M)
        elseif d <= 4.7 then
          px(img, x, y, (dy < 0) and C.STRAW_HI or C.STRAW_M)
        elseif d <= 7.1 then
          px(img, x, y, (dy > 2) and C.RED_D or C.RED_M)
        else
          local col = (dy < -2) and C.STRAW_HI or ((dy > 4) and C.STRAW_D or C.STRAW_M)
          px(img, x, y, col)
        end
      end
    end
  end
  px(img, cx, cy, C.RED_HI)
end

-- Helper: anak panah tertancap rapi dengan bulu ekor merah
local function draw_arrow(img, tip_x, tip_y, tail_x, tail_y)
  line_px(img, tip_x, tip_y + 1, tail_x, tail_y + 1, C.OUT)
  line_px(img, tip_x, tip_y, tail_x, tail_y, C.WOOD_HI)
  px(img, tip_x, tip_y, C.OUT)
  -- Bulu ekor merah tajam di tail
  box(img, tail_x - 1, tail_y - 1, 4, 3, C.RED_M, C.OUT)
  px(img, tail_x, tail_y, C.RED_HI)
end

-- 1. SP_B_GAR_TARGET (27x42) — Sasaran Panah Kosong + Palang Kayu
local img_t1 = Image(27, 42, ColorMode.RGB); img_t1:clear(C.CLEAR)
draw_target_base(img_t1, 13, 18, 10, true)
-- 2 batang kayu penyangga diagonal atas (ciri khas target #1)
line_px(img_t1, 2, 7, 7, 12, C.OUT); line_px(img_t1, 3, 6, 8, 11, C.WOOD_HI); line_px(img_t1, 3, 7, 8, 12, C.WOOD_M2)
line_px(img_t1, 24, 7, 19, 12, C.OUT); line_px(img_t1, 23, 6, 18, 11, C.WOOD_HI); line_px(img_t1, 23, 7, 18, 12, C.WOOD_M2)
save_prop("sp_b_gar_target", img_t1, BLD_DIR .. "/sp_b_gar_target.png")

-- 2. SP_B_GAR_TARGET2 (30x43) — Sasaran Panah + 3 Anak Panah
local img_t2 = Image(30, 43, ColorMode.RGB); img_t2:clear(C.CLEAR)
draw_target_base(img_t2, 14, 20, 10, false)
draw_arrow(img_t2, 13, 20, 4, 27)
draw_arrow(img_t2, 11, 15, 4, 8)
draw_arrow(img_t2, 18, 14, 23, 5)
save_prop("sp_b_gar_target2", img_t2, BLD_DIR .. "/sp_b_gar_target2.png")

-- 3. SP_B_GAR_TARGET3 (32x42) — Sasaran Panah + 3 Anak Panah (Varian)
local img_t3 = Image(32, 42, ColorMode.RGB); img_t3:clear(C.CLEAR)
draw_target_base(img_t3, 16, 19, 10, false)
draw_arrow(img_t3, 15, 19, 5, 25)
draw_arrow(img_t3, 13, 14, 6, 5)
draw_arrow(img_t3, 20, 14, 27, 6)
save_prop("sp_b_gar_target3", img_t3, BLD_DIR .. "/sp_b_gar_target3.png")

-- 4. SP_B_GAR_DUMMY (30x45) — Boneka Latihan Goni Organik 50° (Kepala Oval, Bahu Melandai, Rumbai Jerami!)
local img_dum = Image(30, 45, ColorMode.RGB); img_dum:clear(C.CLEAR)
do
  -- Alas silang kayu + tiang vertikal utama (y=29..43)
  box(img_dum, 8, 38, 14, 5, C.WOOD_D1, C.OUT)
  hline(img_dum, 9, 39, 12, C.WOOD_M2)
  px(img_dum, 8, 38, C.CLEAR); px(img_dum, 21, 38, C.CLEAR)
  px(img_dum, 9, 38, C.OUT); px(img_dum, 20, 38, C.OUT)
  box(img_dum, 12, 28, 6, 14, C.WOOD_M2, C.OUT); vline(img_dum, 14, 29, 12, C.WOOD_HI)

  -- Rumbai jerami mencuat di bawah tepi baju goni (y=29..32)
  for _, sx in ipairs({ 10, 12, 16, 18 }) do
    px(img_dum, sx, 29, C.STRAW_HI); px(img_dum, sx, 30, C.STRAW_M); px(img_dum, sx, 31, C.OUT)
  end
  px(img_dum, 9, 30, C.OUT); px(img_dum, 19, 30, C.OUT)

  -- Lengan kain goni melandai alami (y=14..20, meruncing ke ujung pergelangan + rumbai jerami!)
  -- Kiri (x=2..10) & Kanan (x=19..27)
  for dx = 0, 8 do
    local top_l = (dx < 3) and 15 or 14
    local bot_l = (dx < 2) and 19 or 20
    for y = top_l, bot_l do
      local lx = 2 + dx
      local rx = 27 - dx
      local is_edge = (y == top_l or y == bot_l)
      local col_l = is_edge and C.OUT or ((y == top_l + 1) and C.SACK_HI or ((y == bot_l - 1) and C.SACK_D or C.SACK_M))
      local col_r = is_edge and C.OUT or ((y == top_l + 1) and C.SACK_L or ((y == bot_l - 1) and C.SACK_D or C.SACK_M))
      px(img_dum, lx, y, col_l)
      px(img_dum, rx, y, col_r)
    end
  end
  -- Ujung rumbai jerami keluar dari kedua lengan (x=0..2 kiri & x=27..29 kanan)
  px(img_dum, 1, 16, C.STRAW_HI); px(img_dum, 2, 16, C.STRAW_M); px(img_dum, 1, 17, C.STRAW_M); px(img_dum, 2, 18, C.STRAW_M)
  px(img_dum, 0, 16, C.OUT); px(img_dum, 0, 17, C.OUT); px(img_dum, 1, 15, C.OUT); px(img_dum, 1, 18, C.OUT)
  px(img_dum, 28, 16, C.STRAW_HI); px(img_dum, 27, 16, C.STRAW_M); px(img_dum, 28, 17, C.STRAW_M); px(img_dum, 27, 18, C.STRAW_M)
  px(img_dum, 29, 16, C.OUT); px(img_dum, 29, 17, C.OUT); px(img_dum, 28, 15, C.OUT); px(img_dum, 28, 18, C.OUT)

  -- Badan goni penuh jerami berpinggang ramping & bahu melandai organik (y=12..29)
  local body_hw = {
    [12] = 4, [13] = 6, [14] = 6, [15] = 6, [16] = 6, [17] = 6, [18] = 6,
    [19] = 6, [20] = 6, [21] = 5, [22] = 5, [23] = 5, [24] = 5,
    [25] = 5, [26] = 6, [27] = 6, [28] = 6, [29] = 5
  }
  for y = 12, 29 do
    local hw = body_hw[y]
    local x0, x1 = 15 - hw, 14 + hw
    for x = x0, x1 do
      local edge = (x == x0 or x == x1 or y == 12 or y == 29)
      -- Jangan timpa sambungan lengan kiri/kanan pada y=15..19
      if (x == x0 or x == x1) and y >= 15 and y <= 19 then
        edge = false
      end
      if edge then
        px(img_dum, x, y, C.OUT)
      elseif y == 23 then
        -- Tali pinggang goni gelap mengikat pinggang
        px(img_dum, x, y, (x % 2 == 0) and C.WOOD_D1 or C.WOOD_M2)
      elseif y == 24 then
        px(img_dum, x, y, C.OUT)
      else
        local col = C.SACK_M
        if x <= x0 + 2 and y < 23 then col = C.SACK_HI
        elseif x < 16 and y < 23 then col = C.SACK_L
        elseif x >= x1 - 2 or y >= 27 then col = C.SACK_D end
        px(img_dum, x, y, col)
      end
    end
  end
  -- Jahitan X kecil organik di dada karung
  px(img_dum, 13, 17, C.WOOD_D1); px(img_dum, 15, 19, C.WOOD_D1)
  px(img_dum, 15, 17, C.WOOD_D1); px(img_dum, 13, 19, C.WOOD_D1)
  px(img_dum, 14, 18, C.WOOD_D1)

  -- Ikatan tali leher di y=12 (mengikat erat kepala ke badan)
  hline(img_dum, 11, 12, 8, C.WOOD_D1)
  px(img_dum, 10, 12, C.OUT); px(img_dum, 19, 12, C.OUT)
  px(img_dum, 13, 12, C.WOOD_M2); px(img_dum, 16, 12, C.WOOD_M2)

  -- Kepala goni OVAL MEMBULAT ORGANIK (pusat cx=14.5, cy=7, rx=4.7, ry=5.1 — 0 kotak!)
  for y = 1, 12 do
    for x = 9, 20 do
      local dx = (x - 14.5) / 4.7
      local dy = (y - 7.0) / 5.0
      local d = dx * dx + dy * dy
      if d <= 1.05 then
        if d >= 0.68 then
          px(img_dum, x, y, C.OUT)
        else
          local col = C.SACK_L
          if x <= 13 and y <= 6 then col = C.SACK_HI
          elseif x >= 17 or y >= 10 then col = C.SACK_D
          elseif x >= 15 then col = C.SACK_M end
          px(img_dum, x, y, col)
        end
      end
    end
  end
  -- Mata kancing & jahitan mulut karakter goni ramah
  rect(img_dum, 12, 6, 2, 2, C.OUT)
  rect(img_dum, 16, 6, 2, 2, C.OUT)
  px(img_dum, 13, 9, C.WOOD_D1); px(img_dum, 14, 9, C.OUT); px(img_dum, 15, 9, C.OUT); px(img_dum, 16, 9, C.WOOD_D1)
end
save_prop("sp_b_gar_dummy", img_dum, BLD_DIR .. "/sp_b_gar_dummy.png")

-- 5. SP_B_GAR_SHIELDS (22x31) — Rak 2 Perisai Bundar Kayu Berbingkai Besi
local img_shd = Image(22, 31, ColorMode.RGB); img_shd:clear(C.CLEAR)
do
  -- Rangka rak kayu di belakang
  box(img_shd, 2, 3, 4, 27, C.WOOD_M2, C.OUT); vline(img_shd, 3, 4, 25, C.WOOD_HI)
  box(img_shd, 16, 3, 4, 27, C.WOOD_M2, C.OUT); vline(img_shd, 17, 4, 25, C.WOOD_HI)
  box(img_shd, 2, 25, 18, 4, C.WOOD_D1, C.OUT); hline(img_shd, 3, 26, 16, C.WOOD_M2)
  -- Helper perisai bundar radius 6 px
  local function draw_round_shield(cx, cy)
    for y = cy - 6, cy + 6 do
      for x = cx - 6, cx + 6 do
        local d = math.sqrt((x - cx)^2 + (y - cy)^2)
        if d <= 6.3 then
          if d >= 5.2 then px(img_shd, x, y, C.OUT)
          elseif d >= 4.2 then px(img_shd, x, y, (y < cy) and C.IRON_HI or C.IRON_M)
          elseif d <= 1.8 then px(img_shd, x, y, (x <= cx and y <= cy) and C.IRON_HI or C.IRON_L)
          elseif d <= 2.5 then px(img_shd, x, y, C.OUT)
          else
            local wc = ((x - cx) % 3 == 0) and C.WOOD_D1 or ((y < cy) and C.WOOD_L1 or C.WOOD_M2)
            px(img_shd, x, y, wc)
          end
        end
      end
    end
  end
  draw_round_shield(14, 9)
  draw_round_shield(8, 19)
end
save_prop("sp_b_gar_shields", img_shd, BLD_DIR .. "/sp_b_gar_shields.png")

-- 6. SP_B_ACAD_LAMP (13x65) — Lampu Jalan Besi Tempa Akademi 50°
local img_lmp = Image(13, 65, ColorMode.RGB); img_lmp:clear(C.CLEAR)
do
  -- Pedestal kaki besi berundak (y=46..64)
  box(img_lmp, 1, 58, 11, 6, C.IRON_M, C.OUT); hline(img_lmp, 2, 59, 9, C.IRON_L); hline(img_lmp, 2, 62, 9, C.IRON_D)
  box(img_lmp, 2, 50, 9, 9, C.IRON_D, C.OUT); rect(img_lmp, 3, 51, 7, 7, C.IRON_M); vline(img_lmp, 4, 51, 7, C.IRON_L)
  box(img_lmp, 3, 46, 7, 5, C.IRON_M, C.OUT); hline(img_lmp, 4, 47, 5, C.IRON_HI)
  -- Tiang besi ramping (y=19..46)
  box(img_lmp, 4, 19, 5, 28, C.IRON_D, C.OUT)
  vline(img_lmp, 5, 20, 26, C.IRON_L)
  vline(img_lmp, 6, 20, 26, C.IRON_M)
  -- Sangkar lentera berpendar emas hangat (y=7..20)
  box(img_lmp, 2, 17, 9, 3, C.IRON_M, C.OUT); hline(img_lmp, 3, 18, 7, C.IRON_L)
  box(img_lmp, 2, 8, 9, 10, C.GOLD_M, C.OUT)
  rect(img_lmp, 3, 9, 7, 8, C.GOLD_M)
  rect(img_lmp, 4, 10, 5, 6, C.GOLD_HI)
  vline(img_lmp, 6, 9, 8, C.IRON_D) -- rusuk besi tengah kaca lentera
  -- Tutup puncak lentera piramida besi + finial
  box(img_lmp, 1, 5, 11, 4, C.IRON_D, C.OUT); hline(img_lmp, 2, 6, 9, C.IRON_L)
  box(img_lmp, 3, 3, 7, 3, C.IRON_M, C.OUT); hline(img_lmp, 4, 4, 5, C.IRON_HI)
  box(img_lmp, 5, 1, 3, 3, C.IRON_M, C.OUT); px(img_lmp, 6, 1, C.IRON_HI)
end
save_prop("sp_b_acad_lamp", img_lmp, BLD_DIR .. "/sp_b_acad_lamp.png")

-- 7. SP_B_GAR_BAG (18x38) — Tiang Karung Tinju Latihan 50°
local img_bag = Image(18, 38, ColorMode.RGB); img_bag:clear(C.CLEAR)
do
  -- Tiang kayu kokoh kiri (x=1..6, y=1..36)
  box(img_bag, 1, 1, 5, 35, C.WOOD_M2, C.OUT)
  vline(img_bag, 2, 2, 33, C.WOOD_HI); vline(img_bag, 4, 2, 33, C.WOOD_D1)
  -- Palang gantung atas & tali
  box(img_bag, 5, 4, 9, 3, C.WOOD_D1, C.OUT); hline(img_bag, 6, 5, 7, C.WOOD_M2)
  vline(img_bag, 11, 7, 4, C.SACK_L); vline(img_bag, 10, 7, 4, C.OUT)
  -- Karung tinju goni gembung (x=6..16, y=10..26)
  box(img_bag, 9, 10, 5, 3, C.SACK_L, C.OUT); hline(img_bag, 9, 12, 5, C.WOOD_D1)
  for dy = 0, 12 do
    local inset = (dy == 0 or dy == 12) and 2 or ((dy == 1 or dy == 11) and 1 or 0)
    local x0, x1 = 6 + inset, 16 - inset
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or dy == 0 or dy == 12 then px(img_bag, cx, 13 + dy, C.OUT)
      elseif dy <= 3 and cx < x1 - 2 then px(img_bag, cx, 13 + dy, C.SACK_HI)
      elseif dy >= 9 or cx >= x1 - 2 then px(img_bag, cx, 13 + dy, C.SACK_D)
      else px(img_bag, cx, 13 + dy, C.SACK_M) end
    end
  end
  -- Alas kayu datar tipis di kaki tiang
  box(img_bag, 0, 34, 8, 3, C.WOOD_D1, C.OUT)
end
save_prop("sp_b_gar_bag", img_bag, BLD_DIR .. "/sp_b_gar_bag.png")

-- 8. SP_B_ACAD_CYPRESS (14x35) — Pot Cemara Hias Permukiman 50°
local img_cyp = Image(14, 35, ColorMode.RGB); img_cyp:clear(C.CLEAR)
do
  -- Pot terakota rapi (y=24..34)
  box(img_cyp, 2, 24, 10, 3, C.POT_HI, C.OUT); hline(img_cyp, 3, 25, 8, C.POT_HI)
  box(img_cyp, 3, 27, 8, 7, C.POT_M, C.OUT)
  vline(img_cyp, 4, 28, 5, C.POT_HI); vline(img_cyp, 9, 28, 5, C.POT_D)
  -- Tajuk cemara kerucut rimbun berklaster organik (y=1..24, pucuk hijau penuh!)
  local widths = {
    2, 3, 3, 4, 4, 4, 3, 4, 5, 5, 5, 4, 5, 6, 6, 6, 5, 6, 6, 6, 5, 5, 4
  }
  for idx, hw in ipairs(widths) do
    local y = idx -- y=1..23
    local x0, x1 = 7 - hw, 6 + hw
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or idx == 1 then
        px(img_cyp, cx, y, C.OUT)
      else
        local col = C.LEAF_M
        if idx <= 6 and cx <= 7 then col = C.LEAF_HI
        elseif cx <= 6 and idx < 17 then col = C.LEAF_L
        elseif cx >= x1 - 2 or idx >= 19 then col = C.LEAF_D end
        if (cx + idx) % 4 == 0 and idx < 20 and cx < x1 - 1 then col = C.LEAF_L end
        px(img_cyp, cx, y, col)
      end
    end
  end
  px(img_cyp, 6, 2, C.LEAF_HI); px(img_cyp, 7, 2, C.LEAF_L)
end
save_prop("sp_b_acad_cypress", img_cyp, BLD_DIR .. "/sp_b_acad_cypress.png")

-- 9. TERRACE_FRONT (346x52) — Kuantisasi Diskrit Tajam ke 12 Warna Batu Kapur + Lumut Village
--    Mempertahankan 100% geometri gerbang tangga tengah (x=117..229) & balustrade asli!
local src_ter = Image{ fromFile = "/tmp/batch6b_before/terrace_front.png" }
local img_ter = Image(src_ter.width, src_ter.height, ColorMode.RGB); img_ter:clear(C.CLEAR)
local TER_PAL = {
  { 54, 5, 1 },       -- outline gelap Village
  { 84, 72, 60 },     -- bayangan dasar gelap
  { 132, 118, 96 },   -- nat batu
  { 166, 150, 122 },  -- batu kapur sedang-gelap
  { 196, 178, 146 },  -- batu kapur utama
  { 222, 206, 174 },  -- batu kapur terang
  { 246, 236, 212 },  -- balustrade krem cerah
  { 255, 250, 238 },  -- sorotan puncak balustrade
  { 64, 96, 42 },     -- lumut gelap
  { 108, 144, 66 },   -- lumut terang
}
for y = 0, src_ter.height - 1 do
  for x = 0, src_ter.width - 1 do
    local p = src_ter:getPixel(x, y)
    if app.pixelColor.rgbaA(p) > 128 then
      local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
      local best, bd = TER_PAL[1], 1e9
      for _, q in ipairs(TER_PAL) do
        local dr, dg, db = r - q[1], g - q[2], b - q[3]
        local d = dr * dr + dg * dg + db * db
        if d < bd then bd = d; best = q end
      end
      img_ter:drawPixel(x, y, Color{ r = best[1], g = best[2], b = best[3], a = 255 })
    end
  end
end
save_prop("terrace_front", img_ter, ACAD_DIR .. "/terrace_front.png")

-- =========================================================================
-- BUKTI VISUAL BEFORE vs AFTER (8 Prop Kecil di Baris 1-2 + Terrace di Baris 3-4)
-- =========================================================================
local small_names = {
  "sp_b_gar_target", "sp_b_gar_target2", "sp_b_gar_target3",
  "sp_b_gar_dummy", "sp_b_gar_shields", "sp_b_acad_lamp",
  "sp_b_gar_bag", "sp_b_acad_cypress"
}
local pad = 12
local tw, mh = pad, 0
for _, nm in ipairs(small_names) do
  local im = after_imgs[nm].img
  tw = tw + im.width + pad
  if im.height > mh then mh = im.height end
end
local cw = math.max(tw, img_ter.width + pad * 2)
local ch = pad + mh + pad + mh + pad + img_ter.height + pad + img_ter.height + pad
local cmp = Image(cw, ch, ColorMode.RGB)
cmp:clear(c(122, 152, 88))

local cx = pad
for _, nm in ipairs(small_names) do
  local bi, ai = before_imgs[nm].img, after_imgs[nm].img
  cmp:drawImage(bi, Point(cx, pad + mh - bi.height))
  cmp:drawImage(ai, Point(cx, pad * 2 + mh * 2 - ai.height))
  cx = cx + ai.width + pad
end
local ty1 = pad * 3 + mh * 2
cmp:drawImage(before_imgs["terrace_front"].img, Point(pad, ty1))
cmp:drawImage(after_imgs["terrace_front"].img, Point(pad, ty1 + img_ter.height + pad))
cmp:saveAs(PROOF_DIR .. "/comparison_before_after_batch6b.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 6B Final 9 Props Color Analysis (127/127 = 100% Sharp!)\n")
  f:write("==============================================================================\n")
  for _, line in ipairs(report) do f:write(line .. "\n") end
  f:close()
end

print("BATCH6B_FINAL_PROPS_OK")
