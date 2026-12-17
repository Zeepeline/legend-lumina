-- ============================================================================
-- Legenda Lumina — Batch 1 V2 Hand-Crafted 50° Orthogonal Building Redesign
-- Dibangun dari KOMPONEN HAND-CRAFTED ASLI proyek (godot/assets/art/buildings/layered/)
-- meniru bentuk arsitektur nyata hasil riset Google:
--   1. gatehouse      : Medieval Barbican Gatehouse (Menara Kembar + Portcullis + Merlon)
--   2. gar_hall       : Medieval Garrison Command Hall (Sayap Batu + Menara Lonceng)
--   3. gar_barracks   : Medieval Stone-Base Soldiers Bunkhouse (Panjang Atap Limas)
--   4. gar_barracks2  : Medieval Asymmetrical L-Wing Watch Barracks
--   5. barak_bayaran  : Rugged Mercenary Outpost Hall (Kayu Gelap + Papan Kontrak)
--   6. garden_shed    : Cozy Medieval Potting & Garden Shed (Pot Terakota + Sulur Ivy)
-- ============================================================================

local BASE = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local SRC_DIR = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch1"

local function c(r, g, b, a)
  return Color{ r = r, g = g, b = b, a = a or 255 }
end

local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),       -- #360501 outline Village
  DARK_OUT  = c(46, 30, 34),     -- #2e1e22
  WALL      = c(230, 204, 167),  -- #e6cca7
  WALL_SH   = c(214, 184, 146),  -- #d6b892
  WALL_HI   = c(254, 238, 216),  -- #feeed8
  WOOD_D2   = c(93, 34, 20),     -- #5d2214
  WOOD_D1   = c(103, 56, 39),    -- #673827
  WOOD_M1   = c(112, 70, 46),    -- #70462e
  WOOD_M2   = c(157, 85, 50),    -- #9d5532
  WOOD_L1   = c(160, 106, 81),   -- #a06a51
  WOOD_HI   = c(178, 138, 107),  -- #b28a6b
  ROOF_D2   = c(143, 48, 21),    -- #8f3015
  ROOF_D1   = c(169, 67, 34),    -- #a94322
  ROOF_M    = c(196, 85, 44),    -- #c4552c
  ROOF_L1   = c(213, 111, 77),   -- #d56f4d
  ROOF_HI   = c(227, 145, 99),   -- #e39163
  STONE_D   = c(74, 70, 72),     -- #4a4648
  STONE_G   = c(110, 104, 106),  -- #6e686a
  STONE_B   = c(116, 87, 74),    -- #74574a
  STONE_L   = c(162, 152, 142),
  GLASS_D   = c(44, 85, 110),
  GLASS_M   = c(66, 134, 166),
  GLASS_L   = c(104, 180, 204),
  GLASS_HI  = c(146, 204, 216),
  LEAF_D    = c(61, 91, 30),
  LEAF_L    = c(125, 146, 85),
  GOLD_M    = c(213, 143, 58),
  GOLD_HI   = c(242, 198, 104),
  RED_D     = c(126, 36, 30),
  RED_M     = c(186, 62, 46),
  BLUE_D    = c(44, 82, 120),
  BLUE_M    = c(66, 122, 174),
  IRON_D    = c(58, 60, 68),
  IRON_M    = c(96, 100, 110),
  IRON_L    = c(140, 144, 154),
}

local function load_img(name)
  return Image{ fromFile = LAYER_DIR .. "/" .. name }
end

-- Muat semua aset hand-crafted asli proyek sebagai sumber komponen 1:1
local SRC = {
  arka_pf = load_img("house_arka_porch_floor.png"),
  arka_bd = load_img("house_arka_body.png"),
  arka_fr = load_img("house_arka_front_railing.png"),
  arka_rf = load_img("house_arka_roof.png"),

  cot_pf  = load_img("house_cottage_porch_floor.png"),
  cot_bd  = load_img("house_cottage_body.png"),
  cot_fr  = load_img("house_cottage_front_railing.png"),
  cot_rf  = load_img("house_cottage_roof.png"),

  inn_pf  = load_img("inn_porch_floor.png"),
  inn_bd  = load_img("inn_body.png"),
  inn_fr  = load_img("inn_front_railing.png"),
  inn_rf  = load_img("inn_roof.png"),

  acad_pf = load_img("acad_main_porch_floor.png"),
  acad_bd = load_img("acad_main_body.png"),
  acad_fr = load_img("acad_main_front_railing.png"),
  acad_rf = load_img("acad_main_roof.png"),

  man_pf  = load_img("perm_manor_porch_floor.png"),
  man_bd  = load_img("perm_manor_body.png"),
  man_rf  = load_img("perm_manor_roof.png"),

  cat_bd  = load_img("perm_cathedral_body.png"),
  cat_rf  = load_img("perm_cathedral_roof.png"),

  blk_pf  = load_img("kbw_blacksmith_porch_floor.png"),
  blk_bd  = load_img("kbw_blacksmith_body.png"),
  blk_rf  = load_img("kbw_blacksmith_roof.png"),

  crp_pf  = load_img("kbw_carpenter_porch_floor.png"),
  crp_bd  = load_img("kbw_carpenter_body.png"),
  crp_rf  = load_img("kbw_carpenter_roof.png"),

  wrh_pf  = load_img("kbw_warehouse_porch_floor.png"),
  wrh_bd  = load_img("kbw_warehouse_body.png"),
  wrh_rf  = load_img("kbw_warehouse_roof.png"),
}

local function px(img, x, y, col)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then
    img:drawPixel(x, y, col)
  end
end

local function rect(img, x, y, w, h, col)
  for j = y, y + h - 1 do
    for i = x, x + w - 1 do px(img, i, j, col) end
  end
end

local function hline(img, x, y, w, col) rect(img, x, y, w, 1, col) end
local function vline(img, x, y, h, col) rect(img, x, y, 1, h, col) end

local function box(img, x, y, w, h, fill, out)
  rect(img, x, y, w, h, fill)
  hline(img, x, y, w, out); hline(img, x, y + h - 1, w, out)
  vline(img, x, y, h, out); vline(img, x + w - 1, y, h, out)
end

-- Salin sub-persegi panjang 1:1 (tanpa resize, murni piksel hand-crafted!)
local function blit(dst, src, sx, sy, sw, sh, dx, dy, flip_x, recolor_fn)
  for j = 0, sh - 1 do
    local src_y = sy + j
    local dst_y = dy + j
    if src_y >= 0 and src_y < src.height and dst_y >= 0 and dst_y < dst.height then
      for i = 0, sw - 1 do
        local src_x = sx + (flip_x and (sw - 1 - i) or i)
        local dst_x = dx + i
        if src_x >= 0 and src_x < src.width and dst_x >= 0 and dst_x < dst.width then
          local p = src:getPixel(src_x, src_y)
          local a = app.pixelColor.rgbaA(p)
          if a > 128 then
            local r = app.pixelColor.rgbaR(p)
            local g = app.pixelColor.rgbaG(p)
            local b = app.pixelColor.rgbaB(p)
            if recolor_fn then
              r, g, b = recolor_fn(r, g, b, src_x, src_y)
            end
            dst:drawPixel(dst_x, dst_y, Color{ r = r, g = g, b = b, a = 255 })
          end
        end
      end
    end
  end
end

-- Salin seluruh gambar 1:1 pada offset (dx, dy)
local function blit_all(dst, src, dx, dy, recolor_fn)
  blit(dst, src, 0, 0, src.width, src.height, dx, dy, false, recolor_fn)
end

-- Recolor genteng biru (acad_main) -> terakota Village hangat (menjaga outline/kayu/emas!)
local function blue_to_terracotta(r, g, b)
  if b > r + 18 and b > 75 then
    local lum = (0.299 * r + 0.587 * g + 0.114 * b)
    if lum < 75 then return 120, 42, 22
    elseif lum < 105 then return 158, 58, 28
    elseif lum < 135 then return 192, 82, 42
    elseif lum < 168 then return 214, 112, 74
    else return 230, 152, 102
    end
  end
  return r, g, b
end

-- Hapus piksel warna hijau/pink bunga kotak bunga di area tertentu agar terasa militer
local function draw_banner(img, x, y, w, h, fill, hi)
  rect(img, x, y, w, h - 4, fill)
  vline(img, x + 2, y + 2, h - 7, hi)
  hline(img, x, y, w, C.OUT)
  vline(img, x, y, h - 4, C.OUT)
  vline(img, x + w - 1, y, h - 4, C.OUT)
  for dy = 0, 4 do
    for dx = dy, w - 1 - dy do
      px(img, x + dx, y + h - 5 + dy, (dx == dy or dx == w - 1 - dy) and C.OUT or fill)
    end
  end
  -- Emblem kuningan kecil di tengah panji
  rect(img, x + math.floor(w / 2) - 1, y + math.floor(h * 0.35), 3, 4, C.GOLD_HI)
  px(img, x + math.floor(w / 2), y + math.floor(h * 0.35) + 1, C.GOLD_M)
end

local function draw_notice_board(img, x, y, w, h)
  box(img, x, y, w, h, C.WOOD_D1, C.OUT)
  box(img, x + 2, y + 2, w - 4, h - 4, C.WOOD_M2, C.WOOD_D2)
  -- Dua selebaran kertas kontrak buronan
  box(img, x + 4, y + 4, 8, 10, C.WALL_HI, C.OUT)
  hline(img, x + 6, y + 7, 4, C.WOOD_D2); hline(img, x + 6, y + 10, 4, C.WOOD_D2)
  px(img, x + 8, y + 5, C.RED_M)
  box(img, x + w - 12, y + 6, 8, 9, C.WALL, C.OUT)
  hline(img, x + w - 10, y + 9, 4, C.WOOD_D2); hline(img, x + w - 10, y + 12, 4, C.WOOD_D2)
  px(img, x + w - 8, y + 7, C.RED_M)
end

local function draw_terracotta_pot(img, x, y, with_plant)
  if with_plant then
    -- Daun rimbun kecil di atas pot
    rect(img, x - 1, y - 6, 10, 5, C.LEAF_D)
    rect(img, x, y - 7, 8, 4, C.LEAF_L)
    px(img, x + 2, y - 8, C.LEAF_L); px(img, x + 5, y - 8, C.LEAF_D)
    px(img, x + 3, y - 6, C.GOLD_HI)
    hline(img, x, y - 8, 8, C.OUT)
  end
  box(img, x - 1, y - 1, 10, 3, C.ROOF_L1, C.OUT)
  box(img, x, y + 2, 8, 6, C.ROOF_M, C.OUT)
  vline(img, x + 1, y + 3, 4, C.ROOF_HI)
  vline(img, x + 6, y + 3, 4, C.ROOF_D2)
end

local function draw_ivy(img, x, y)
  local pts = {
    {0,0},{1,0},{2,1},{0,2},{1,2},{3,2},{2,3},{4,3},{1,4},{2,5},{3,5},
    {0,6},{1,7},{2,7},{1,9},{2,10},{0,11},{1,12},{2,13},{1,15},{0,16},
    {3,1},{4,0},{5,1},{6,2},{5,3},{7,1},{4,5},{5,6},{3,8},{4,9}
  }
  for i, p in ipairs(pts) do
    local col = (i % 3 == 0) and C.LEAF_L or C.LEAF_D
    px(img, x + p[1], y + p[2], col)
    px(img, x + p[1] + 1, y + p[2] + 1, C.LEAF_D)
  end
end

local function make_4layer(name, w, h, build_fn)
  local spr = Sprite(w, h, ColorMode.RGB)
  local l_pf = spr.layers[1]; l_pf.name = "PorchFloor"
  local l_bd = spr:newLayer(); l_bd.name = "Body"
  local l_fr = spr:newLayer(); l_fr.name = "FrontRailing"
  local l_rf = spr:newLayer(); l_rf.name = "Roof"

  local imgs = {}
  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    local im = Image(w, h, ColorMode.RGB); im:clear(C.CLEAR)
    imgs[lyr.name] = im
  end

  build_fn(imgs.PorchFloor, imgs.Body, imgs.FrontRailing, imgs.Roof, w, h)

  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    spr:newCel(lyr, 1, imgs[lyr.name], Point(0, 0))
  end

  spr:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")
  imgs.PorchFloor:saveAs(LAYER_DIR .. "/" .. name .. "_porch_floor.png")
  imgs.Body:saveAs(LAYER_DIR .. "/" .. name .. "_body.png")
  imgs.FrontRailing:saveAs(LAYER_DIR .. "/" .. name .. "_front_railing.png")
  imgs.Roof:saveAs(LAYER_DIR .. "/" .. name .. "_roof.png")

  local comp = Image(w, h, ColorMode.RGB); comp:clear(C.CLEAR)
  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    comp:drawImage(imgs[lyr.name], Point(0, 0))
  end
  comp:saveAs(PROOF_DIR .. "/" .. name .. "_composite.png")

  local sheet = Image(w * 4 + 30, h + 20, ColorMode.RGB)
  sheet:clear(c(240, 235, 224))
  for idx, k in ipairs({ "PorchFloor", "Body", "FrontRailing", "Roof" }) do
    local ox = 6 + (idx - 1) * (w + 6)
    rect(sheet, ox - 1, 9, w + 2, h + 2, C.WALL_SH)
    rect(sheet, ox, 10, w, h, c(228, 222, 210))
    sheet:drawImage(imgs[k], Point(ox, 10))
  end
  sheet:saveAs(PROOF_DIR .. "/" .. name .. "_4layers.png")
  spr:close()
  return comp
end

-- =========================================================================
-- 1. GATEHOUSE (264x240) — Medieval Barbican Gatehouse
--    Komponen asli: perm_manor_roof (menara piramida biru berfinial emas),
--    perm_cathedral_body (batu kapur organik + pondasi batu lumut + jendela gotik),
--    perm_manor_body (lengkungan gerbang batu tebal + lentera jaga gantung),
--    acad_main_porch_floor (jalan batu datar), plus portcullis & merlons benteng!
-- =========================================================================
local comp_gatehouse = make_4layer("gatehouse", 264, 240, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: lantai jalan batu datar di lorong tengah (dari acad_main_porch_floor)
  blit(pf, SRC.acad_pf, 114, 276, 96, 36, 84, 198)

  -- Body: Dua menara batu kokoh kiri (x=14..88) & kanan (x=176..250)
  -- Pakai tekstur BATU KAPUR POLOS BERSIH dari acad_main_porch_floor (x=18..98, y=262..292) yang di-tint kapur hangat!
  local function fill_limestone(img, x, y, ww, hh)
    for py = 0, hh - 1, 24 do
      local sh = math.min(24, hh - py)
      local ox = ((math.floor(py / 24)) % 2) * 14
      for px_i = 0, ww - 1, 56 do
        local sw = math.min(56, ww - px_i)
        blit(img, SRC.acad_pf, 18 + ox, 263, sw, sh, x + px_i, y + py, false, function(r, g, b)
          -- Cerahkan sedikit ke nuansa batu kapur hangat perm_cathedral
          return math.min(248, math.floor(r * 1.18 + 14)),
                 math.min(234, math.floor(g * 1.16 + 10)),
                 math.min(204, math.floor(b * 1.10 + 4))
        end)
      end
    end
  end

  for _, tx in ipairs({ 14, 176 }) do
    fill_limestone(bd, tx + 4, 114, 66, 90)
    -- Pilaster batu vertikal di sudut kiri & kanan menara (asli perm_cathedral_body x=52..62)
    blit(bd, SRC.cat_bd, 52, 152, 10, 56, tx, 154)
    blit(bd, SRC.cat_bd, 52, 152, 10, 56, tx + 64, 154)
    blit(bd, SRC.cat_bd, 52, 152, 10, 46, tx, 112)
    blit(bd, SRC.cat_bd, 52, 152, 10, 46, tx + 64, 112)
    -- Fondasi batu lumut gelap asli perm_cathedral (y=194..209)
    blit(bd, SRC.cat_bd, 10, 194, 42, 16, tx, 200)
    blit(bd, SRC.cat_bd, 108, 194, 42, 16, tx + 32, 200)
    -- Tutup tepi luar menara & sabuk pemisah lantai
    vline(bd, tx, 112, 104, C.OUT)
    vline(bd, tx + 73, 112, 104, C.OUT)
    box(bd, tx - 2, 156, 78, 5, C.WOOD_M1, C.OUT)
    hline(bd, tx - 1, 157, 76, C.WOOD_HI)
    -- SATU jendela gotik lengkung bersih di tengah lantai 2 menara (recolor kaca merah -> biru langit!)
    blit(bd, SRC.cat_bd, 20, 160, 22, 34, tx + 26, 118, false, function(r, g, b)
      if r > 160 and g < 110 and b < 110 then return 66, 134, 166 end
      return r, g, b
    end)
    -- SATU celah panah benteng (arrow slit) di tengah lantai 1 menara
    box(bd, tx + 33, 170, 8, 22, C.DARK_OUT, C.OUT)
    vline(bd, tx + 36, 172, 18, C.STONE_D)
    hline(bd, tx + 31, 178, 12, C.OUT)
    hline(bd, tx + 32, 179, 10, C.DARK_OUT)
  end
  -- Lentera jaga gantung asli perm_manor di sisi dalam lorong kiri & kanan!
  blit(bd, SRC.man_bd, 88, 160, 14, 24, 84, 168)
  blit(bd, SRC.man_bd, 124, 160, 14, 24, 166, 168)

  -- Roof:
  -- 1) Tembok jembatan batu tengah POLOS BERSIH + gigi benteng
  fill_limestone(rf, 86, 86, 92, 74)
  -- Gigi benteng (5 merlon + celah crenel)
  for mx = 86, 164, 18 do
    box(rf, mx, 74, 13, 14, C.WALL, C.OUT)
    hline(rf, mx + 1, 75, 11, C.WALL_HI)
    hline(rf, mx + 1, 86, 11, C.WALL_SH)
  end
  -- Sabuk machicolation batu di bawah parapet
  box(rf, 84, 106, 96, 6, C.STONE_G, C.OUT)
  hline(rf, 85, 107, 94, C.WALL)
  for bx = 90, 170, 12 do
    box(rf, bx, 112, 6, 5, C.STONE_D, C.OUT)
  end

  -- 2) Pelengkung batu tebal gerbang asli perm_manor di bagian tengah lorong (y=130..162)
  -- Potong bagian lubang lengkung agar bawahnya transparan (pemain berjalan di bawahnya!)
  rect(rf, 96, 140, 72, 24, C.CLEAR)
  -- Gambar lengkungan batu voussoir kokoh + jeruji besi portcullis menggantung!
  local cx, arch_y, rx_a, ry_a = 132, 158, 40, 22
  for x = 88, 176 do
    local nx = (x - cx) / rx_a
    if math.abs(nx) <= 1.0 then
      local top_in = arch_y - math.floor(math.sqrt(math.max(0, 1.0 - nx * nx)) * ry_a)
      -- Hapus dinding di dalam lubang lorong
      for py = top_in, 166 do px(rf, x, py, C.CLEAR) end
      -- Batu voussoir melengkung di atas lubang
      for t = 0, 6 do
        local col = (t == 0 or t == 6) and C.OUT or ((t == 1) and C.WALL_HI or ((t == 5) and C.STONE_D or C.STONE_L))
        if ((x - 88) % 10 == 0) and t > 0 and t < 6 then col = C.STONE_B end
        px(rf, x, top_in - t, col)
      end
      -- Jeruji besi portcullis (gigi runcing menggantung 10px di bagian atas lorong!)
      if (x - 94) % 9 == 0 and x >= 96 and x <= 168 then
        vline(rf, x, top_in, 12, C.OUT)
        vline(rf, x + 1, top_in, 11, C.IRON_L)
        px(rf, x, top_in + 12, C.IRON_D)
      end
    end
  end
  -- Palang horizontal portcullis
  hline(rf, 96, 143, 72, C.OUT); hline(rf, 96, 144, 72, C.IRON_M); hline(rf, 96, 145, 72, C.OUT)

  -- 3) Perisai lambang Kota Lumina di atas pelengkung tengah
  box(rf, 121, 117, 22, 18, C.RED_D, C.OUT)
  box(rf, 123, 119, 18, 14, C.RED_M, C.GOLD_HI)
  vline(rf, 132, 121, 10, C.GOLD_HI); hline(rf, 127, 126, 11, C.GOLD_HI)

  -- 4) DUA ATAP MENARA PIRAMIDA BIRU-SABAK ASLI perm_manor_roof (bersih tanpa sisa pagar emas!)
  blit(rf, SRC.man_rf, 4, 48, 67, 73, 12, 42)
  blit(rf, SRC.man_rf, 153, 48, 67, 73, 185, 42)
  -- Pertegas balok eave bawah kedua menara agar menyatu rapi ke badan batu
  box(rf, 10, 113, 82, 4, C.WOOD_D1, C.OUT)
  box(rf, 172, 113, 82, 4, C.WOOD_D1, C.OUT)
end)

-- =========================================================================
-- 2. GAR_HALL (277x279) — Medieval Garrison Command Hall
--    Berbasis inn hand-crafted asli (3 sayap, atap terakota, 2 cerobong berukir),
--    diubah karakternya jadi Markas Garnisun:
--    - Menara lonceng pengawas di puncak tengah (dari acad_main_roof recolor terakota!)
--    - Dinding lantai 1 batu benteng abu-abu (dari kbw_warehouse_body)
--    - Pintu ganda besi berat + panji merah & biru garnisun!
-- =========================================================================
local comp_gar_hall = make_4layer("gar_hall", 277, 279, function(pf, bd, fr, rf, w, h)
  -- PorchFloor & FrontRailing: pakai lantai batu & pagar kokoh dari inn
  blit_all(pf, SRC.inn_pf, 0, 0)
  blit_all(fr, SRC.inn_fr, 0, 0)

  -- Body: mulai dari inn_body (sayap + pelana tengah menjorok), ganti lantai 1 jadi batu benteng bersih
  blit_all(bd, SRC.inn_bd, 0, 0)
  -- Tutup penuh lantai 1 sayap kiri & kanan dengan batu benteng abu-abu POLOS (tanpa tiang x=12!)
  for sx = 16, 78, 12 do
    blit(bd, SRC.wrh_bd, 15, 86, 12, 48, sx, 176)
  end
  for sx = 192, 254, 12 do
    blit(bd, SRC.wrh_bd, 15, 86, 12, 48, sx, 176)
  end
  -- SATU jendela batu benteng bersih di tengah sayap kiri & kanan
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 40, 188)
  blit(bd, SRC.wrh_bd, 111, 96, 24, 24, 212, 188)
  -- Ganti pintu tengah jadi pintu ganda berpelat besi kokoh dari kbw_warehouse
  blit(bd, SRC.wrh_bd, 58, 86, 40, 48, 118, 187)
  -- Dua panji garnisun (biru kiri, merah kanan) di tiang depan markas
  draw_banner(bd, 97, 190, 12, 26, C.BLUE_M, C.GLASS_L)
  draw_banner(bd, 168, 190, 12, 26, C.RED_M, C.ROOF_HI)

  -- Roof: atap terakota organik asli inn_roof + menara lonceng duduk mantap di atas bubungan!
  blit_all(rf, SRC.inn_rf, 0, 26)
  -- Menara lonceng + penunjuk angin dari acad_main_roof duduk rata di bubungan (dy=14)
  blit(rf, SRC.acad_rf, 142, 6, 42, 50, 118, 14, false, blue_to_terracotta)
end)

-- =========================================================================
-- 3. GAR_BARRACKS (224x176) — Medieval Stone-Base Soldiers Bunkhouse
--    Bentuk hasil riset Google: Barak panjang rendah-kokoh utilitarian beratap
--    limas batu sabak gelap + pelana terakota (asli kbw_warehouse!), diperlebar
--    mulus jadi bunkhouse prajurit + 2 cerobong batu & bangku kayu serdadu!
-- =========================================================================
local comp_gar_barracks = make_4layer("gar_barracks", 224, 176, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: lantai batu kokoh kbw_warehouse diperlebar mulus
  blit(pf, SRC.wrh_pf, 6, 121, 74, 36, 10, 134)
  blit(pf, SRC.wrh_pf, 40, 121, 74, 36, 76, 134)
  blit(pf, SRC.wrh_pf, 76, 121, 75, 36, 140, 134)

  -- Body: dinding panjang 1,5 lantai (batu abu-abu bawah + papan kayu atas kbw_warehouse!)
  blit(bd, SRC.wrh_bd, 7, 41, 56, 94, 14, 58)
  blit(bd, SRC.wrh_bd, 52, 41, 52, 94, 86, 58)
  blit(bd, SRC.wrh_bd, 92, 41, 56, 94, 154, 58)
  -- Tutup celah sambungan antar blok dengan batu & papan kayu bersih
  blit(bd, SRC.wrh_bd, 12, 56, 20, 79, 68, 73)
  blit(bd, SRC.wrh_bd, 12, 56, 20, 79, 136, 73)
  -- Bersihkan bekas kait katrol di bawah jendela loteng tengah dengan papan kayu & balok bersih
  blit(bd, SRC.wrh_bd, 12, 62, 32, 22, 96, 80)
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 100, 73)
  -- Tambah jendela barak kiri & kanan di papan kayu atas
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 34, 72)
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 166, 72)
  -- Tutup jendela bawah kanan di belakang bangku kayu agar dinding batu utuh, lalu pasang bangku serdadu!
  blit(bd, SRC.wrh_bd, 12, 88, 38, 44, 158, 106)
  blit(bd, SRC.crp_bd, 98, 92, 42, 20, 158, 132)
  -- Panji biru kecil di sebelah pintu ganda besi
  draw_banner(bd, 74, 108, 10, 22, C.BLUE_M, C.GLASS_L)

  -- Roof: atap limas batu sabak gelap murni (potong bagian sabak murni tanpa sisi oranye!) + 1 pelana terakota tengah
  blit(rf, SRC.wrh_rf, 5, 4, 48, 62, 12, 20)
  blit(rf, SRC.wrh_rf, 26, 4, 27, 62, 58, 20)
  blit(rf, SRC.wrh_rf, 104, 4, 27, 62, 139, 20)
  blit(rf, SRC.wrh_rf, 104, 4, 46, 62, 166, 20)
  -- Pelana terakota tengah asli kbw_warehouse
  blit(rf, SRC.wrh_rf, 50, 4, 56, 58, 84, 20)
  -- Dua cerobong perapian barak asli house_cottage_roof
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 42, 0)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 148, 0)
end)

-- =========================================================================
-- 4. GAR_BARRACKS2 (236x204) — Medieval Asymmetrical L-Wing Watch Barracks
--    Bentuk hasil riset Google: Siluet ASIMETRIS! Sayap kiri bertingkat berdormer
--    (dari house_cottage hand-crafted + dinding batu bawah bersih) + sayap kanan
--    1 lantai rendah ruang logistik & perlengkapan (dari kbw_carpenter hand-crafted)!
-- =========================================================================
local comp_gar_barracks2 = make_4layer("gar_barracks2", 236, 204, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: lantai batu sepanjang kedua sayap
  blit(pf, SRC.acad_pf, 14, 276, 110, 34, 10, 166)
  blit(pf, SRC.acad_pf, 198, 276, 110, 34, 116, 166)

  -- Body Sayap Kanan (rendah 1 lantai dari kbw_carpenter_body, x=118..226)
  blit(bd, SRC.crp_bd, 40, 68, 110, 44, 118, 134)
  -- Body Sayap Kiri (tinggi, plester kayu house_cottage + fondasi batu abu-abu utuh tanpa tumpukan!)
  blit(bd, SRC.cot_bd, 11, 140, 116, 51, 10, 127)
  -- Ganti seluruh panel kiri lantai 1 (x=22..96) dengan dinding batu abu-abu POLOS (tanpa tiang x=12) + 1 jendela bersih!
  for sx = 22, 90, 12 do
    blit(bd, SRC.wrh_bd, 15, 86, 12, 48, sx, 130)
  end
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 46, 140)
  -- Balok kayu atas & tiang pembatas rapi
  box(bd, 18, 127, 100, 4, C.WOOD_M1, C.OUT)
  -- Panji merah garnisun di tiang penghubung
  draw_banner(bd, 114, 140, 10, 22, C.RED_M, C.ROOF_HI)

  -- Roof Sayap Kanan (atap rendah ber-dormer kecil dari kbw_carpenter_roof!)
  blit(rf, SRC.crp_rf, 44, 4, 107, 64, 120, 74)
  -- Roof Sayap Kiri (turun harmonis dengan pangkas tipis bagian atas tak berdormer)
  blit(rf, SRC.cot_rf, 1, 20, 116, 120, 6, 14)
  -- Lis tepi kanan atap kiri supaya rapi menyambung
  blit(rf, SRC.cot_rf, 186, 24, 13, 115, 118, 18)
end)

-- =========================================================================
-- 5. BARAK_BAYARAN (172x176) — Rugged Mercenary Outpost Hall
--    Bentuk hasil riset Google: Markas tentara bayaran kayu gelap & batu kasar
--    (dari kbw_blacksmith hand-crafted!), tanpa tungku pandai besi — diganti
--    papan kontrak buronan di atas dinding kayu-batu bersih!
-- =========================================================================
local comp_barak = make_4layer("barak_bayaran", 172, 176, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: lantai batu asli kbw_blacksmith
  blit_all(pf, SRC.blk_pf, 2, 6)

  -- Body: dinding kayu gelap & batu asli kbw_blacksmith
  blit_all(bd, SRC.blk_bd, 2, 6)
  -- Ganti tungku api di sisi kiri (x=32..70, y=106..149) dengan dinding kayu & pondasi batu rata dari kanan!
  blit(bd, SRC.blk_bd, 116, 106, 38, 43, 32, 106)
  draw_notice_board(bd, 38, 114, 26, 20)
  -- Tambah panji merah gelap di samping pintu ganda besi
  draw_banner(bd, 72, 112, 9, 20, C.RED_D, C.RED_M)

  -- Roof: atap kayu gelap & terakota + cerobong batu kokoh asli kbw_blacksmith_roof!
  blit_all(rf, SRC.blk_rf, 2, 6)
end)

-- =========================================================================
-- 6. GARDEN_SHED (148x148) — Cozy Medieval Potting & Garden Shed
--    Bentuk hasil riset Google: Gudang kebun mungil asimetris berbahan kayu-plester
--    & batu asli proyek, atap miring terakota organik, serambi kayu bakar kanan,
--    pot tanah liat berdaun & sulur ivy hijau — TANPA pagar tambahan!
-- =========================================================================
local comp_shed = make_4layer("garden_shed", 148, 148, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: pijakan batu sederhana di bawah pintu (asli kbw_carpenter_porch_floor)
  blit(pf, SRC.crp_pf, 10, 104, 104, 26, 12, 112)

  -- Body: dinding mungil kayu-plester & batu rata sejajar di bawah (y=126)
  blit(bd, SRC.crp_bd, 7, 68, 52, 44, 14, 83)
  blit(bd, SRC.cot_bd, 100, 140, 62, 51, 56, 76)
  -- Samakan tinggi dinding atas & balok atap
  box(bd, 12, 75, 108, 5, C.WOOD_M1, C.OUT)
  hline(bd, 13, 76, 106, C.WOOD_HI)
  -- Sulur ivy merambat alami di pojok kiri dinding (khas garden shed!)
  draw_ivy(bd, 16, 79)
  -- Dua pot tanah liat terakota di bawah jendela kiri
  draw_terracotta_pot(bd, 22, 119, true)
  draw_terracotta_pot(bd, 34, 121, false)

  -- Serambi kayu bakar samping kanan (x=118..140, rapat & menyatu dengan atap!)
  rect(bd, 120, 96, 18, 28, C.WOOD_D2)
  for ly = 100, 120, 5 do
    for lx = 121, 133, 5 do
      box(bd, lx, ly, 5, 5, C.WOOD_HI, C.OUT)
      px(bd, lx + 2, ly + 2, C.WOOD_D1)
    end
  end
  box(bd, 118, 92, 23, 4, C.WOOD_M2, C.OUT)
  box(bd, 137, 94, 4, 32, C.WOOD_M1, C.OUT)

  -- Roof: atap terakota organik hand-painted dari potongan bersih kanan house_cottage_roof!
  -- (area kanan house_cottage_roof x=96..198 bersih tanpa dormer, y=28..140!)
  blit(rf, SRC.cot_rf, 1, 28, 12, 56, 8, 24)
  blit(rf, SRC.cot_rf, 98, 28, 90, 56, 20, 24)
  blit(rf, SRC.cot_rf, 184, 28, 15, 56, 108, 24)
  -- Eave kayu bawah rapi
  box(rf, 8, 76, 115, 5, C.WOOD_D1, C.OUT)
  hline(rf, 9, 77, 113, C.WOOD_M2)
  -- Atap kecil peneduh serambi kayu bakar di sisi kanan
  blit(rf, SRC.cot_rf, 130, 54, 24, 26, 118, 70)
  box(rf, 116, 68, 28, 5, C.WOOD_M2, C.OUT)
  hline(rf, 117, 69, 26, C.WOOD_HI)
  box(rf, 118, 92, 24, 4, C.WOOD_D1, C.OUT)
  vline(rf, 118, 72, 22, C.OUT); vline(rf, 141, 72, 22, C.OUT)
end)

-- =========================================================================
-- BUKTI WAJIB #1: Perbandingan 1:1 Berdampingan vs Patokan Village
-- =========================================================================
local function composite_of(pf, bd, fr, rf)
  local out = Image(pf.width, pf.height, ColorMode.RGB); out:clear(C.CLEAR)
  out:drawImage(pf, Point(0, 0)); out:drawImage(bd, Point(0, 0))
  out:drawImage(fr, Point(0, 0)); out:drawImage(rf, Point(0, 0))
  return out
end

local ref_arka = composite_of(SRC.arka_pf, SRC.arka_bd, SRC.arka_fr, SRC.arka_rf)
local ref_cot  = composite_of(SRC.cot_pf,  SRC.cot_bd,  SRC.cot_fr,  SRC.cot_rf)

local pad = 16
local r1 = { ref_arka, ref_cot, comp_gar_hall, comp_gatehouse }
local r2 = { comp_gar_barracks, comp_gar_barracks2, comp_barak, comp_shed }

local function rm(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do tw = tw + im.width + pad; if im.height > mh then mh = im.height end end
  return tw, mh
end

local w1, h1 = rm(r1); local w2, h2 = rm(r2)
local cw = math.max(w1, w2)
local ch = pad + h1 + pad + h2 + pad
local cmp = Image(cw, ch, ColorMode.RGB)
cmp:clear(c(122, 152, 88))

local function place_row(items, ry, rh)
  local cx = pad
  for _, im in ipairs(items) do
    cmp:drawImage(im, Point(cx, ry + rh - im.height))
    cx = cx + im.width + pad
  end
end
place_row(r1, pad, h1)
place_row(r2, pad + h1 + pad, h2)
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_vs_village.png")
print("BATCH1_V2_HANDCRAFTED_OK")
