-- ============================================================================
-- Legenda Lumina — Batch 4B-2 Hand-Crafted 50° Ornaments + Camp Tent Redesign
-- Aset:
--   1. fountain.png              (84x85,  <= 32 warna) — Ibu Kota & Road
--   2. sp_b_acad_fountain.png    (64x64,  <= 30 warna) — kgate & kpermukiman
--   3. sp_b_star_pond.png        (124x89, <= 40 warna) — river
--   4. yard_pergola_{body,roof}  (116x108, <= 36 warna) — kpermukiman (2-layer)
--   5. camp_tent_{4 layers}      (96x88,  <= 32 warna) — kgate & kbawah (4-layer)
--
-- Aturan: 100% Aseprite Lua (0 .py), 0 resize referensi, palet Village 50°
-- tajam diskrit (#360501 / #2e1e22 outline), koordinat pancuran presisi
-- terhadap FountainWaterRig.
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local BLD_DIR   = BASE .. "/godot/assets/art/buildings"
local LAYER_DIR = BLD_DIR .. "/layered"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch4b"

local function c(r, g, b, a)
  return Color{ r = r, g = g, b = b, a = a or 255 }
end

-- Palet Diskrit Standar Desa Lumina (maks ~36 warna terukur, 0 gradasi blur)
local C = {
  CLEAR    = c(0, 0, 0, 0),
  OUT      = c(54, 5, 1),        -- #360501 outline hangat Village (kayu/kanvas/daun)
  DARK_OUT = c(46, 30, 34),      -- #2e1e22 outline batu/air hangat

  -- Batu Kapur / Limestone (selaras perm_cathedral & village_well)
  ST_HI    = c(245, 236, 216),   -- #f5ecd8
  ST_L     = c(222, 209, 184),   -- #ded1b8
  ST_M     = c(186, 170, 144),   -- #baaa90
  ST_D     = c(140, 124, 102),   -- #8c7c66
  ST_SH    = c(96, 84, 74),      -- #60544a

  -- Air Jernih & Riak (selaras village_well & GLASS_HI/L)
  FOAM     = c(244, 252, 252),   -- #f4fcfc
  WAT_HI   = c(146, 204, 216),   -- #92ccd8
  WAT_L    = c(100, 176, 200),   -- #64b0c8
  WAT_M    = c(62, 132, 166),    -- #3e84a6
  WAT_D    = c(40, 88, 120),     -- #285878
  WAT_DP   = c(28, 60, 86),      -- #1c3c56

  -- Kayu Village (selaras house_arka & house_cottage)
  WOOD_HI  = c(186, 142, 108),   -- #ba8e6c
  WOOD_L1  = c(160, 106, 81),    -- #a06a51
  WOOD_M2  = c(157, 85, 50),     -- #9d5532
  WOOD_M1  = c(112, 70, 46),     -- #70462e
  WOOD_D1  = c(96, 52, 34),      -- #603422
  WOOD_D2  = c(72, 32, 22),      -- #482016

  -- Kanvas Linen & Lis Kota (camp_tent)
  CAN_HI   = c(248, 238, 216),   -- #f8eed8
  CAN_L    = c(230, 212, 180),   -- #e6d4b4
  CAN_M    = c(200, 178, 142),   -- #c8b28e
  CAN_D    = c(158, 134, 100),   -- #9e8664
  CAN_SH   = c(114, 92, 68),     -- #725c44
  TRIM_HI  = c(116, 152, 184),   -- #7498b8
  TRIM_M   = c(76, 110, 140),    -- #4c6e8c
  TRIM_D   = c(48, 72, 96),      -- #304860
  INTERIOR = c(56, 36, 30),      -- #38241e

  -- Emas & Lentera
  GOLD_HI  = c(246, 206, 116),   -- #f6ce74
  GOLD_M   = c(214, 146, 58),    -- #d6923a
  GOLD_D   = c(156, 98, 36),     -- #9c6224

  -- Dedaunan, Lumut & Mawar/Teratai
  LEAF_HI  = c(134, 184, 76),    -- #86b84c
  LEAF_M   = c(84, 138, 54),     -- #548a36
  LEAF_D   = c(48, 90, 38),      -- #305a26
  LEAF_DP  = c(32, 58, 28),      -- #203a1c
  ROSE_HI  = c(246, 166, 174),   -- #f6a6ae
  ROSE_M   = c(214, 84, 104),    -- #d65468
  ROSE_D   = c(148, 42, 62),     -- #942a3e

  -- Bayangan Tanah Halus & Tanah Padat
  GROUND_M = c(174, 146, 110),
  GROUND_D = c(140, 114, 84),
  SHAD     = c(46, 30, 34, 96),
}

-- ============================================================================
-- Helper Menggambar Piksel Tajam (0 Anti-Aliasing)
-- ============================================================================
local function px(img, x, y, col)
  local ix = math.floor(x + 0.5)
  local iy = math.floor(y + 0.5)
  if ix >= 0 and iy >= 0 and ix < img.width and iy < img.height then
    img:drawPixel(ix, iy, col)
  end
end

local function is_opaque(img, x, y)
  if x < 0 or y < 0 or x >= img.width or y >= img.height then return false end
  return app.pixelColor.rgbaA(img:getPixel(x, y)) > 128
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
  if out then
    hline(img, x, y, w, out); hline(img, x, y + h - 1, w, out)
    vline(img, x, y, h, out); vline(img, x + w - 1, y, h, out)
  end
end

local function fill_ellipse(img, cx, cy, rx, ry, col)
  local x0 = math.floor(cx - rx - 1)
  local x1 = math.ceil(cx + rx + 1)
  local y0 = math.floor(cy - ry - 1)
  local y1 = math.ceil(cy + ry + 1)
  for y = y0, y1 do
    for x = x0, x1 do
      local dx = (x - cx) / rx
      local dy = (y - cy) / ry
      if dx * dx + dy * dy <= 1.0 then
        px(img, x, y, col)
      end
    end
  end
end

local function ring_ellipse(img, cx, cy, rx, ry, col)
  local steps = math.max(32, math.floor((rx + ry) * 6))
  for i = 0, steps - 1 do
    local a = (i / steps) * math.pi * 2.0
    px(img, cx + math.cos(a) * rx, cy + math.sin(a) * ry, col)
  end
end

-- Oktagon 50° rata-depan (front-flat octagonal horizontal cross-section)
local function in_octagon(x, y, cx, cy, rx, ry, cut)
  local dx = math.abs(x - cx) / rx
  local dy = math.abs(y - cy) / ry
  if dx > 1.0 or dy > 1.0 then return false end
  return (dx + dy) <= (2.0 - cut)
end

local function fill_octagon(img, cx, cy, rx, ry, cut, col)
  for y = math.floor(cy - ry - 1), math.ceil(cy + ry + 1) do
    for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
      if in_octagon(x, y, cx, cy, rx, ry, cut) then
        px(img, x, y, col)
      end
    end
  end
end

local function draw_line(img, x0, y0, x1, y1, col)
  local dx = math.abs(x1 - x0)
  local dy = math.abs(y1 - y0)
  local sx = (x0 < x1) and 1 or -1
  local sy = (y0 < y1) and 1 or -1
  local err = dx - dy
  local x, y = x0, y0
  while true do
    px(img, x, y, col)
    if x == x1 and y == y1 then break end
    local e2 = err * 2
    if e2 > -dy then err = err - dy; x = x + sx end
    if e2 < dx then err = err + dx; y = y + sy end
  end
end

-- Tambah outline luar 1-px bersih pada semua piksel non-transparan
local function add_outline(img, out_col)
  local marks = {}
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      if not is_opaque(img, x, y) then
        if is_opaque(img, x - 1, y) or is_opaque(img, x + 1, y)
          or is_opaque(img, x, y - 1) or is_opaque(img, x, y + 1) then
          marks[#marks + 1] = { x, y }
        end
      end
    end
  end
  for _, pt in ipairs(marks) do
    img:drawPixel(pt[1], pt[2], out_col)
  end
end

local function count_unique_colors(img)
  local seen = {}
  local n = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 128 then
        local key = app.pixelColor.rgbaR(p) * 65536 + app.pixelColor.rgbaG(p) * 256 + app.pixelColor.rgbaB(p)
        if not seen[key] then seen[key] = true; n = n + 1 end
      end
    end
  end
  return n
end

local function load_img(path)
  return Image{ fromFile = path }
end

local audit_lines = {
  "=== BATCH 4B-2 COLOR AUDIT (50-DEG HAND-CRAFTED ORNAMENTS + CAMP TENT) ===",
}

local function save_single_sprite(name, w, h, out_png, draw_fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  sp.layers[1].name = "Sprite"
  local img = Image(w, h, ColorMode.RGB)
  img:clear(C.CLEAR)
  draw_fn(img, w, h)
  sp.layers[1]:cel(1).image = img
  sp:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")
  img:saveAs(out_png)
  local nc = count_unique_colors(img)
  audit_lines[#audit_lines + 1] = string.format("%-26s %dx%-4d unique_colors=%d", name, w, h, nc)
  sp:close()
  return img, nc
end

local function save_layered_sprite(name, w, h, layer_defs, out_prefix, also_flat_png)
  local sp = Sprite(w, h, ColorMode.RGB)
  local imgs = {}
  for idx, def in ipairs(layer_defs) do
    local lyr = (idx == 1) and sp.layers[1] or sp:newLayer()
    lyr.name = def.name
    local im = Image(w, h, ColorMode.RGB)
    im:clear(C.CLEAR)
    imgs[def.key] = im
  end
  layer_defs.build(imgs, w, h)
  local comp = Image(w, h, ColorMode.RGB)
  comp:clear(C.CLEAR)
  local parts_str = {}
  for idx, def in ipairs(layer_defs) do
    local im = imgs[def.key]
    local cel = sp.layers[idx]:cel(1)
    if cel then cel.image = im else sp:newCel(sp.layers[idx], 1, im) end
    im:saveAs(out_prefix .. "_" .. def.suffix .. ".png")
    comp:drawImage(im, Point(0, 0))
    parts_str[#parts_str + 1] = string.format("%s=%d", def.key, count_unique_colors(im))
  end
  sp:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")
  if also_flat_png then
    comp:saveAs(also_flat_png)
  end
  local nc = count_unique_colors(comp)
  audit_lines[#audit_lines + 1] = string.format(
    "%-26s %dx%-4d unique_colors=%d (%s)", name, w, h, nc, table.concat(parts_str, " ")
  )
  sp:close()
  return comp, imgs, nc
end

-- ============================================================================
-- 1. FOUNTAIN.PNG (84x85) — Air Mancur Alun-Alun Ibu Kota & Jalan Raya
--    Koordinat FountainWaterRig (offset (0,-42.5) -> img(x,y) = local(x-42, y-85)):
--      - Puncak pancuran: (42, 15)
--      - Mangkuk atas / jets: (30, 24), (42, 27), (56, 24)
--      - Pusat riak kolam: (42, 48), permukaan air y = 39..57
-- ============================================================================
local img_fountain = save_single_sprite("fountain", 84, 85, BLD_DIR .. "/fountain.png", function(img, w, h)
  local cx = 42

  -- 1) Plinth dasar oktagonal bertingkat (y=68..83)
  for y = 69, 82 do
    local t = (y - 69) / 13.0
    for x = 5, 79 do
      if in_octagon(x, y, cx, 67, 37, 16, 0.52) then
        local col = (y >= 80) and C.ST_SH or ((y >= 77) and C.ST_D or C.ST_M)
        if x < 24 then col = (y >= 79) and C.ST_D or C.ST_L end
        if x > 62 then col = C.ST_SH end
        px(img, x, y, col)
      end
    end
  end

  -- 2) Dinding depan bak oktagonal 50° (y=50..78, 3 bidang: bevel kiri, depan datar, bevel kanan)
  for y = 50, 77 do
    for x = 8, 76 do
      if in_octagon(x, y, cx, 57, 34, 21, 0.52) and y >= 50 then
        local col = C.ST_M
        if x < 22 then
          col = C.ST_L
        elseif x > 62 then
          col = C.ST_D
        else
          col = C.ST_M
        end
        if y >= 74 then col = C.ST_D end
        if y == 76 or y == 77 then col = C.ST_SH end
        px(img, x, y, col)
      end
    end
  end

  -- Garis sambungan balok batu ashlar pada dinding depan bak
  for _, row_y in ipairs({ 62, 70 }) do
    for x = 11, 73 do
      if in_octagon(x, row_y, cx, 57, 33, 20, 0.52) then
        px(img, x, row_y, C.ST_SH)
        if row_y + 1 <= 75 then px(img, x, row_y + 1, (x < 24) and C.ST_HI or C.ST_L) end
      end
    end
  end
  -- Sambungan vertikal balok
  for _, vx in ipairs({ 23, 35, 49, 61 }) do
    for y = 56, 62 do px(img, vx, y, C.ST_SH) end
  end
  for _, vx in ipairs({ 17, 29, 42, 55, 67 }) do
    for y = 63, 70 do px(img, vx, y, C.ST_SH) end
  end
  for _, vx in ipairs({ 23, 35, 49, 61 }) do
    for y = 71, 76 do px(img, vx, y, C.ST_SH) end
  end
  -- Relief ukiran berlian halus di panel tengah depan
  box(img, 39, 65, 7, 5, C.ST_L, C.ST_SH)
  px(img, 42, 67, C.ST_HI)

  -- 3) Bibir atas bak batu oktagonal 50° (y=34..60)
  for y = 34, 60 do
    for x = 8, 76 do
      if in_octagon(x, y, cx, 47, 34, 13.5, 0.52) then
        local col = C.ST_L
        if y < 41 then col = C.ST_HI
        elseif y > 54 then col = C.ST_L
        elseif x > 60 then col = C.ST_M
        end
        px(img, x, y, col)
      end
    end
  end
  -- Tepi bawah bibir batu (overhang shadow tajam)
  for x = 10, 74 do
    for y = 55, 61 do
      if in_octagon(x, y, cx, 47, 34, 13.5, 0.52) and not in_octagon(x, y + 1, cx, 47, 34, 13.5, 0.52) then
        px(img, x, y, C.DARK_OUT)
        px(img, x, y - 1, C.ST_D)
      end
    end
  end
  -- Sambungan segmen batu di bibir atas
  for _, seg in ipairs({ {22,35,24,39}, {42,34,42,38}, {62,35,60,39}, {22,55,22,60}, {42,56,42,60}, {62,55,62,60} }) do
    draw_line(img, seg[1], seg[2], seg[3], seg[4], C.ST_D)
  end

  -- 4) Cekungan Air Kolam (pusat (42, 48), selaras FountainWaterRig)
  fill_octagon(img, cx, 47, 28, 10, 0.52, C.DARK_OUT)
  fill_octagon(img, cx, 47.5, 27, 9, 0.52, C.WAT_D)
  fill_octagon(img, cx, 48, 25, 7.5, 0.52, C.WAT_M)
  fill_ellipse(img, cx, 48.5, 20, 5.5, C.WAT_L)
  -- Bayangan bibir atas di bagian utara air
  for x = 22, 62 do
    if in_octagon(x, 40, cx, 47.5, 27, 9, 0.52) then px(img, x, 40, C.WAT_DP) end
  end
  -- Riak air piksel 1-px tajam
  ring_ellipse(img, cx, 48.5, 16, 4.2, C.WAT_HI)
  ring_ellipse(img, cx, 48.5, 10, 2.6, C.WAT_HI)

  -- 5) Pilar Tengah Berukir (y=29..50)
  box(img, 36, 44, 13, 6, C.ST_M, C.DARK_OUT)
  hline(img, 37, 45, 11, C.ST_HI)
  box(img, 38, 32, 9, 13, C.ST_L, C.DARK_OUT)
  vline(img, 39, 33, 11, C.ST_HI)
  vline(img, 42, 33, 11, C.ST_M)
  vline(img, 45, 33, 11, C.ST_D)
  -- Riak buih di pangkal pilar
  hline(img, 35, 50, 15, C.FOAM)
  hline(img, 37, 51, 11, C.WAT_HI)

  -- 6) Mangkuk Tingkat Tengah (y=22..33, jets di x=30, 42, 56 -> y=24..27)
  fill_ellipse(img, cx, 29, 15, 5, C.ST_D)
  fill_ellipse(img, cx, 27, 16, 5, C.ST_M)
  fill_ellipse(img, cx, 25, 16, 4.5, C.ST_HI)
  fill_ellipse(img, cx, 25, 13.5, 3.2, C.WAT_M)
  fill_ellipse(img, cx, 25.5, 10, 2.2, C.WAT_HI)
  -- Garis ukir lekukan mangkuk tengah
  for _, gx in ipairs({ 32, 37, 42, 47, 52 }) do
    vline(img, gx, 28, 4, C.ST_SH)
  end

  -- 7) Leher & Puncak Finial Batu-Emas Berukir di (42, 15)
  box(img, 39, 17, 7, 9, C.ST_L, C.DARK_OUT)
  vline(img, 40, 18, 7, C.ST_HI)
  vline(img, 44, 18, 7, C.ST_D)
  box(img, 37, 15, 11, 3, C.ST_HI, C.DARK_OUT)
  -- Mahkota finial guci emas-batu di (42, 15)
  box(img, 39, 11, 7, 5, C.GOLD_M, C.DARK_OUT)
  hline(img, 40, 12, 5, C.GOLD_HI)
  px(img, 42, 10, C.GOLD_HI); px(img, 41, 10, C.GOLD_M); px(img, 43, 10, C.GOLD_M)

  -- 8) Lengkung Pancuran Air & Tirai Air Tajam (static pixel beauty + menyatu dgn FountainWaterRig)
  -- Pancuran puncak turun ke mangkuk tengah dengan tepi biru air
  draw_line(img, 40, 10, 35, 13, C.WAT_HI); draw_line(img, 35, 13, 32, 23, C.WAT_L)
  draw_line(img, 41, 10, 36, 14, C.FOAM);   draw_line(img, 36, 14, 33, 23, C.WAT_HI)
  draw_line(img, 44, 10, 49, 13, C.WAT_HI); draw_line(img, 49, 13, 52, 23, C.WAT_L)
  draw_line(img, 43, 10, 48, 14, C.FOAM);   draw_line(img, 48, 14, 51, 23, C.WAT_HI)
  px(img, 42, 9, C.FOAM); px(img, 41, 9, C.WAT_HI); px(img, 43, 9, C.WAT_HI)
  -- Aliran limpahan mangkuk tengah -> kolam utama (di x=30, 42, 56 sesuai FountainWaterRig!)
  for _, sx in ipairs({ 30, 42, 55 }) do
    local top_y = (sx == 42) and 27 or 25
    vline(img, sx - 1, top_y + 1, 43 - top_y, C.WAT_M)
    vline(img, sx, top_y, 44 - top_y, C.WAT_HI)
    for sy = top_y + 1, 43, 3 do px(img, sx, sy, C.FOAM) end
    -- Buih percikan di permukaan kolam
    hline(img, sx - 2, 44, 5, C.FOAM)
    hline(img, sx - 1, 45, 3, C.WAT_HI)
  end

  -- Outline luar rapi hangat #2e1e22
  add_outline(img, C.DARK_OUT)
end)

-- ============================================================================
-- 2. SP_B_ACAD_FOUNTAIN.PNG (64x64) — Air Mancur Batu-Kristal Akademi
--    Koordinat FountainWaterRig (_is_acad, offset (0,-32) -> img(x,y) = local(x-32, y-64)):
--      - Puncak kristal: (32, 15)
--      - Jets mangkuk: (18, 25), (32, 27), (45, 25)
--      - Pusat riak kolam: (32, 40)
-- ============================================================================
local img_acad_fnt = save_single_sprite("acad_fountain", 64, 64, BLD_DIR .. "/sp_b_acad_fountain.png", function(img, w, h)
  local cx = 32

  -- 1) Plinth dasar oktagonal (y=52..61)
  fill_octagon(img, cx, 53, 26, 9, 0.50, C.ST_SH)
  fill_octagon(img, cx, 52, 25, 8, 0.50, C.ST_D)

  -- 2) Dinding depan bak batu Akademi (y=41..58)
  for y = 41, 58 do
    for x = 8, 56 do
      if in_octagon(x, y, cx, 46, 24, 12.5, 0.50) then
        local col = C.ST_M
        if x < 18 then col = C.ST_L
        elseif x > 46 then col = C.ST_D
        end
        if y >= 55 then col = C.ST_SH end
        px(img, x, y, col)
      end
    end
  end
  -- Sambungan blok batu
  for x = 11, 53 do
    if in_octagon(x, 51, cx, 46, 23, 12, 0.50) then
      px(img, x, 51, C.ST_SH)
      px(img, x, 52, C.ST_L)
    end
  end
  for _, vx in ipairs({ 19, 28, 36, 45 }) do
    for y = 46, 51 do px(img, vx, y, C.ST_SH) end
  end
  for _, vx in ipairs({ 23, 32, 41 }) do
    for y = 52, 57 do px(img, vx, y, C.ST_SH) end
  end
  -- Aksen lumut taman segar di sudut bawah dinding batu (tajam diskrit!)
  for _, m in ipairs({ {11,53}, {12,54}, {13,54}, {14,55}, {49,54}, {50,53}, {51,54}, {26,56}, {27,56} }) do
    px(img, m[1], m[2], C.LEAF_M)
    px(img, m[1], m[2] - 1, C.LEAF_HI)
    px(img, m[1], m[2] + 1, C.LEAF_D)
  end

  -- 3) Bibir atas bak (y=31..48)
  for y = 31, 48 do
    for x = 8, 56 do
      if in_octagon(x, y, cx, 39.5, 24, 9, 0.50) then
        local col = (y < 36) and C.ST_HI or ((x > 46) and C.ST_M or C.ST_L)
        px(img, x, y, col)
      end
    end
  end
  -- Bayangan bawah bibir
  for x = 10, 54 do
    for y = 45, 49 do
      if in_octagon(x, y, cx, 39.5, 24, 9, 0.50) and not in_octagon(x, y + 1, cx, 39.5, 24, 9, 0.50) then
        px(img, x, y, C.DARK_OUT)
      end
    end
  end

  -- 4) Air Kolam (pusat (32, 40) tepat untuk FountainWaterRig _is_acad)
  fill_octagon(img, cx, 39.5, 19.5, 6.5, 0.50, C.DARK_OUT)
  fill_octagon(img, cx, 40, 18.5, 5.8, 0.50, C.WAT_D)
  fill_ellipse(img, cx, 40.5, 16, 4.6, C.WAT_M)
  fill_ellipse(img, cx, 40.5, 11, 3.2, C.WAT_L)
  ring_ellipse(img, cx, 40.5, 12, 3.4, C.WAT_HI)

  -- 5) Pilar tengah & Mangkuk atas (y=22..42)
  box(img, 28, 30, 9, 11, C.ST_L, C.DARK_OUT)
  vline(img, 29, 31, 9, C.ST_HI)
  vline(img, 35, 31, 9, C.ST_D)
  hline(img, 27, 41, 11, C.FOAM)

  -- Mangkuk lebar (lebar x=17..47 agar jets di 18, 32, 45 tepat di bibirnya!)
  fill_ellipse(img, cx, 28, 14, 4, C.ST_D)
  fill_ellipse(img, cx, 26, 15, 4, C.ST_L)
  fill_ellipse(img, cx, 25, 15, 3.2, C.ST_HI)
  fill_ellipse(img, cx, 25, 12.5, 2.2, C.WAT_M)
  fill_ellipse(img, cx, 25.5, 9, 1.5, C.WAT_HI)

  -- 6) Dudukan Emas & Kristal Lumina Tajam di Puncak (32, 15)
  box(img, 28, 21, 9, 4, C.ST_L, C.DARK_OUT)
  box(img, 29, 19, 7, 3, C.GOLD_M, C.DARK_OUT)
  hline(img, 30, 20, 5, C.GOLD_HI)
  -- Bentuk berlian kristal biru langit (y=11..19, tengah x=32)
  for dy = -4, 3 do
    local hw = 3 - math.floor(math.abs(dy + 0.5) * 0.85)
    for dx = -hw, hw do
      local col = C.WAT_M
      if dx < 0 and dy <= 0 then col = C.FOAM
      elseif dx <= 0 then col = C.WAT_HI
      elseif dy < 0 then col = C.WAT_L
      else col = C.WAT_D
      end
      px(img, cx + dx, 15 + dy, col)
    end
  end

  -- 7) Pancuran air melengkung ke mangkuk & turun ke kolam (x=18, 32, 45)
  draw_line(img, 29, 15, 23, 18, C.FOAM); draw_line(img, 23, 18, 21, 24, C.WAT_HI)
  draw_line(img, 35, 15, 41, 18, C.FOAM); draw_line(img, 41, 18, 43, 24, C.WAT_HI)
  for _, sx in ipairs({ 18, 32, 45 }) do
    local ty = (sx == 32) and 27 or 25
    vline(img, sx, ty, 37 - ty, C.WAT_HI)
    px(img, sx, ty + 2, C.FOAM)
    hline(img, sx - 2, 37, 5, C.FOAM)
  end

  add_outline(img, C.DARK_OUT)
end)

-- ============================================================================
-- 3. SP_B_STAR_POND.PNG (124x89) — Kolam Bintang Batu Tepi Sungai (river.tscn)
--    Menghapus 7.121 warna blur -> <= 36 warna diskrit tajam, outline #2e1e22
-- ============================================================================
local img_star_pond = save_single_sprite("star_pond", 124, 89, BLD_DIR .. "/sp_b_star_pond.png", function(img, w, h)
  local cx, cy = 62, 41

  -- 1) Dinding luar depan kolam oktagonal (y=46..84) memberi ketebalan 50°
  for y = 46, 84 do
    for x = 6, 118 do
      if in_octagon(x, y, cx, 52, 55, 32, 0.56) then
        local col = C.ST_M
        if x < 30 then col = C.ST_L
        elseif x > 94 then col = C.ST_D
        end
        if y >= 79 then col = C.ST_SH
        elseif y >= 74 then col = C.ST_D
        end
        px(img, x, y, col)
      end
    end
  end
  -- Sambungan batu dinding depan (2 baris blok batu rapi)
  for x = 10, 114 do
    if in_octagon(x, 73, cx, 52, 54, 31, 0.56) then
      px(img, x, 73, C.ST_SH)
      px(img, x, 74, C.ST_L)
    end
  end
  for _, vx in ipairs({ 26, 40, 54, 70, 84, 98 }) do
    for y = 66, 73 do
      if in_octagon(vx, y, cx, 52, 54, 31, 0.56) then px(img, vx, y, C.ST_SH) end
    end
  end
  for _, vx in ipairs({ 33, 47, 62, 77, 91 }) do
    for y = 74, 82 do
      if in_octagon(vx, y, cx, 52, 54, 31, 0.56) then px(img, vx, y, C.ST_SH) end
    end
  end

  -- 2) Bibir atas batu gamping oktagonal (y=7..71)
  for y = 7, 71 do
    for x = 6, 118 do
      if in_octagon(x, y, cx, 39, 55, 32, 0.56) then
        local col = C.ST_L
        if y < 20 then col = C.ST_HI
        elseif y > 58 then col = C.ST_L
        elseif x > 92 then col = C.ST_M
        end
        px(img, x, y, col)
      end
    end
  end
  -- Garis bawah bibir batu (overhang shadow)
  for y = 55, 72 do
    for x = 6, 118 do
      if in_octagon(x, y, cx, 39, 55, 32, 0.56) and not in_octagon(x, y + 1, cx, 39, 55, 32, 0.56) then
        px(img, x, y, C.DARK_OUT)
        px(img, x, y - 1, C.ST_D)
      end
    end
  end
  -- Garis segmen blok batu + variasi tekstur batu halus di bibir atas
  local rim_joints = {
    {38, 7, 40, 17}, {50, 7, 50, 16}, {62, 7, 62, 16}, {74, 7, 74, 16}, {86, 7, 84, 17},
    {15, 22, 24, 27}, {109, 22, 100, 27},
    {6, 39, 17, 39}, {118, 39, 107, 39},
    {15, 56, 24, 51}, {109, 56, 100, 51},
    {38, 70, 40, 61}, {50, 70, 50, 62}, {62, 70, 62, 62}, {74, 70, 74, 62}, {86, 70, 84, 61},
  }
  for _, j in ipairs(rim_joints) do
    draw_line(img, j[1], j[2], j[3], j[4], C.ST_D)
  end
  -- Tekstur blok batu kapur lembut (speckle 2px) agar tidak datar polos
  local stone_chips = {
    {43, 10}, {55, 11}, {68, 9}, {79, 12}, {22, 17}, {100, 18},
    {11, 32}, {11, 46}, {111, 33}, {112, 45},
    {44, 65}, {56, 66}, {69, 64}, {80, 66}, {25, 62}, {97, 61},
  }
  for i, sc in ipairs(stone_chips) do
    px(img, sc[1], sc[2], (i % 2 == 0) and C.ST_HI or C.ST_M)
    px(img, sc[1] + 1, sc[2], (i % 2 == 0) and C.ST_L or C.ST_M)
  end

  -- 3) Cekungan Air Kolam Berundak Dalam (y=16..63, x=16..108)
  fill_octagon(img, cx, 39, 46, 24, 0.56, C.DARK_OUT)
  -- Dinding batu bagian dalam sisi atas (terlihat karena sudut 50°!)
  for y = 16, 26 do
    for x = 18, 106 do
      if in_octagon(x, y, cx, 39, 45, 23, 0.56) then
        px(img, x, y, (y < 21) and C.ST_D or C.ST_SH)
      end
    end
  end
  -- Permukaan air jernih sungai
  fill_octagon(img, cx, 41, 44, 21, 0.56, C.WAT_DP)
  fill_octagon(img, cx, 42, 42, 19.5, 0.56, C.WAT_D)
  fill_octagon(img, cx, 43, 37, 16.5, 0.56, C.WAT_M)
  fill_ellipse(img, cx, 43, 27, 12, C.WAT_L)

  -- 4) Inlay Bintang Lumina 8-Sudut Halus & Harmonis di Dasar Kolam (emas pucat + biru terang)
  -- 4 sinar diagonal (pendek)
  for i = -11, 11 do
    local py = math.floor(i * 0.52 + 0.5)
    px(img, cx + i, 43 + py, C.WAT_HI)
    px(img, cx + i, 43 - py, C.WAT_HI)
  end
  -- 4 sinar utama (panjang tajam horizontal & vertikal 50°)
  for dx = -21, 21 do
    local w_arm = math.max(0, math.floor((1.0 - math.abs(dx) / 21.0) * 2.2))
    for dy = -w_arm, w_arm do
      local col = (math.abs(dx) < 8 and math.abs(dy) <= 1) and C.GOLD_HI or C.WAT_HI
      px(img, cx + dx, 43 + dy, col)
    end
  end
  for dy = -11, 11 do
    local w_arm = math.max(0, math.floor((1.0 - math.abs(dy) / 11.0) * 2.8))
    for dx = -w_arm, w_arm do
      local col = (math.abs(dy) < 4 and math.abs(dx) <= 1) and C.GOLD_HI or C.WAT_HI
      px(img, cx + dx, 43 + dy, col)
    end
  end
  -- Inti bintang berkilau lembut
  rect(img, cx - 2, 42, 5, 3, C.GOLD_HI)
  px(img, cx, 43, C.FOAM); px(img, cx - 1, 43, C.FOAM); px(img, cx + 1, 43, C.FOAM)

  -- 5) Daun Teratai & Bunga Teratai Tajam (tidak menutupi pusat bintang!)
  local function draw_lily_pad(lx, ly, rx, ry, notch_dir)
    for y = ly - ry - 1, ly + ry + 1 do
      for x = lx - rx - 1, lx + rx + 1 do
        local dx = (x - lx) / rx
        local dy = (y - ly) / ry
        if dx * dx + dy * dy <= 1.0 then
          local is_notch = (notch_dir > 0 and x > lx + 1 and math.abs(y - ly) <= 1)
                        or (notch_dir < 0 and x < lx - 1 and math.abs(y - ly) <= 1)
          if not is_notch then
            local col = C.LEAF_M
            if dy < -0.2 then col = C.LEAF_HI
            elseif dy > 0.45 then col = C.LEAF_D
            end
            px(img, x, y, col)
          end
        end
      end
    end
    -- Riak tipis bawah daun
    hline(img, lx - rx + 2, ly + ry + 1, rx * 2 - 3, C.WAT_HI)
  end

  local function draw_lotus(fx, fy)
    -- Kelopak mekar tajam 7x5 px
    hline(img, fx - 3, fy, 7, C.ROSE_D)
    hline(img, fx - 2, fy - 1, 5, C.ROSE_M)
    hline(img, fx - 1, fy - 2, 3, C.ROSE_HI)
    px(img, fx - 2, fy, C.ROSE_M); px(img, fx + 2, fy, C.ROSE_M)
    px(img, fx, fy - 1, C.FOAM); px(img, fx, fy, C.GOLD_HI)
  end

  draw_lily_pad(32, 36, 7, 4, 1)
  draw_lily_pad(93, 37, 7, 4, -1)
  draw_lily_pad(38, 53, 8, 4, 1)
  draw_lily_pad(86, 52, 6, 3, -1)
  draw_lotus(32, 35)
  draw_lotus(86, 51)

  -- 6) Lumut & rumput tepi batu alami di sudut luar kolam
  local moss_spots = {
    {12, 18}, {14, 17}, {16, 16}, {108, 17}, {110, 18},
    {13, 66}, {15, 67}, {17, 68}, {105, 67}, {107, 66},
    {31, 79}, {33, 80}, {91, 79},
  }
  for _, m in ipairs(moss_spots) do
    rect(img, m[1], m[2], 3, 2, C.LEAF_M)
    px(img, m[1], m[2], C.LEAF_HI)
    px(img, m[1] + 2, m[2] + 1, C.LEAF_D)
  end

  add_outline(img, C.DARK_OUT)
end)

-- ============================================================================
-- 4. YARD_PERGOLA (116x108, 2-layer: Body + Roof) — Pergola Mawar Walkable
--    Pemain bisa melangkah masuk ke bawah teralis sementara Roof (z=7) pudar!
-- ============================================================================
local comp_pergola, imgs_pergola = save_layered_sprite("yard_pergola", 116, 108, {
  { name = "Body", key = "bd", suffix = "body" },
  { name = "Roof", key = "rf", suffix = "roof" },
  build = function(imgs, w, h)
    local bd = imgs.bd
    local rf = imgs.rf

    -- ---- LAYER 1: BODY (Lantai batu taman + 4 pilar batu + bangku kayu + 2 guci bunga) ----
    -- Lantai batu tipis teras taman di bawah pergola (y=72..103, x=14..102)
    box(bd, 14, 72, 88, 31, C.ST_L, C.DARK_OUT)
    hline(bd, 15, 73, 86, C.ST_HI)
    hline(bd, 15, 101, 86, C.ST_M)
    -- Garis ubin batu taman rapi
    for _, uy in ipairs({ 82, 92 }) do
      hline(bd, 15, uy, 86, C.ST_M)
      hline(bd, 15, uy + 1, 86, C.ST_HI)
    end
    for _, ux in ipairs({ 34, 58, 82 }) do vline(bd, ux, 73, 10, C.ST_M) end
    for _, ux in ipairs({ 26, 46, 70, 90 }) do vline(bd, ux, 83, 9, C.ST_M) end
    for _, ux in ipairs({ 36, 58, 80 }) do vline(bd, ux, 93, 9, C.ST_M) end

    -- Helper pilar batu gamping klasik 50°
    local function draw_pillar(px0, top_y, bot_y)
      local pw = 10
      -- Kapital atas
      box(bd, px0 - 2, top_y, pw + 4, 5, C.ST_HI, C.OUT)
      hline(bd, px0 - 1, top_y + 3, pw + 2, C.ST_M)
      -- Batang pilar beralur
      box(bd, px0, top_y + 4, pw, bot_y - top_y - 10, C.ST_L, C.OUT)
      vline(bd, px0 + 1, top_y + 5, bot_y - top_y - 12, C.ST_HI)
      vline(bd, px0 + 4, top_y + 5, bot_y - top_y - 12, C.ST_M)
      vline(bd, px0 + 7, top_y + 5, bot_y - top_y - 12, C.ST_D)
      vline(bd, px0 + 8, top_y + 5, bot_y - top_y - 12, C.ST_SH)
      -- Plinth kaki pilar
      box(bd, px0 - 2, bot_y - 6, pw + 4, 6, C.ST_M, C.OUT)
      hline(bd, px0 - 1, bot_y - 5, pw + 2, C.ST_HI)
      hline(bd, px0 - 1, bot_y - 2, pw + 2, C.ST_D)
    end

    -- 2 Pilar Depan-Utama bersih (tanpa double-capital bertumpuk!) + bayangan pilar belakang halus di tepi teras
    -- Pilar belakang pendek mengintip sedikit di dalam sudut teras belakang (x=24 & x=82, y=46..75)
    for _, bpx in ipairs({ 25, 85 }) do
      box(bd, bpx, 46, 6, 30, C.ST_M, C.OUT)
      vline(bd, bpx + 1, 47, 28, C.ST_L)
      vline(bd, bpx + 4, 47, 28, C.ST_D)
    end

    -- Bangku Taman Kayu Village di sisi belakang-tengah (x=31..85, y=62..83)
    -- Sandaran bilah kayu
    box(bd, 33, 62, 50, 10, C.WOOD_M2, C.OUT)
    hline(bd, 34, 63, 48, C.WOOD_HI)
    hline(bd, 34, 66, 48, C.WOOD_D1)
    hline(bd, 34, 67, 48, C.WOOD_L1)
    hline(bd, 34, 70, 48, C.WOOD_D2)
    -- Tiang sandaran vertikal
    for _, bx in ipairs({ 36, 57, 78 }) do
      rect(bd, bx, 61, 3, 12, C.WOOD_D1)
      vline(bd, bx, 62, 10, C.WOOD_L1)
    end
    -- Dudukan bangku & pegangan tangan
    box(bd, 31, 71, 54, 7, C.WOOD_L1, C.OUT)
    hline(bd, 32, 72, 52, C.WOOD_HI)
    hline(bd, 32, 75, 52, C.WOOD_M1)
    -- Pegangan samping kiri & kanan
    box(bd, 30, 67, 5, 11, C.WOOD_M1, C.OUT); vline(bd, 31, 68, 9, C.WOOD_HI)
    box(bd, 81, 67, 5, 11, C.WOOD_M1, C.OUT); vline(bd, 82, 68, 9, C.WOOD_HI)
    -- Kaki bangku
    box(bd, 33, 77, 4, 7, C.WOOD_D1, C.OUT)
    box(bd, 79, 77, 4, 7, C.WOOD_D1, C.OUT)

    -- 2 Pilar Depan Kokoh (kiri & kanan, y=42..103 — jalur tengah x=28..88 100% terbuka!)
    draw_pillar(16, 42, 103)
    draw_pillar(90, 42, 103)

    -- 2 Guci Bunga Terakota-Batu dengan Mawar di samping luar pilar depan
    local function draw_urn(ux, uy)
      -- Guci batu
      box(bd, ux + 1, uy + 8, 10, 10, C.ST_M, C.OUT)
      box(bd, ux, uy + 6, 12, 3, C.ST_HI, C.OUT)
      vline(bd, ux + 2, uy + 9, 8, C.ST_L)
      vline(bd, ux + 9, uy + 9, 8, C.ST_D)
      box(bd, ux + 2, uy + 17, 8, 3, C.ST_D, C.OUT)
      -- Rumpun daun & mawar di atas guci
      fill_ellipse(bd, ux + 6, uy + 4, 5, 4, C.LEAF_D)
      fill_ellipse(bd, ux + 6, uy + 3, 4.5, 3, C.LEAF_M)
      px(bd, ux + 4, uy + 1, C.LEAF_HI); px(bd, ux + 8, uy + 2, C.LEAF_HI)
      px(bd, ux + 5, uy + 2, C.ROSE_M); px(bd, ux + 5, uy + 1, C.ROSE_HI)
      px(bd, ux + 8, uy + 3, C.ROSE_M); px(bd, ux + 7, uy + 4, C.ROSE_HI)
    end
    draw_urn(4, 84)
    draw_urn(100, 84)

    -- ---- LAYER 2: ROOF (Kisi-kisi balok kayu 50° + Kanopi sulur daun & mawar rambat) ----
    -- Balok samping penopang (kiri & kanan, menghubungkan pilar belakang & depan)
    box(rf, 14, 22, 12, 28, C.WOOD_M1, C.OUT)
    vline(rf, 16, 23, 26, C.WOOD_L1)
    box(rf, 90, 22, 12, 28, C.WOOD_M1, C.OUT)
    vline(rf, 92, 23, 26, C.WOOD_L1)

    -- 4 Balok Lintang Horizontal (teralis atap 50°) dengan ujung menjorok rapi
    for _, by in ipairs({ 16, 24, 32, 41 }) do
      box(rf, 6, by, 104, 6, C.WOOD_M2, C.OUT)
      hline(rf, 7, by + 1, 102, C.WOOD_HI)
      hline(rf, 7, by + 4, 102, C.WOOD_D1)
      -- Ujung pahatan kayu dekoratif di kiri & kanan
      px(rf, 7, by + 4, C.OUT); px(rf, 108, by + 4, C.OUT)
    end

    -- 7 Kasau / Rafters Melintang (vertikal di proyeksi 50° di atas balok lintang)
    for _, rx in ipairs({ 14, 29, 44, 58, 72, 87, 102 }) do
      box(rf, rx - 3, 12, 6, 38, C.WOOD_M2, C.OUT)
      vline(rf, rx - 2, 13, 36, C.WOOD_HI)
      vline(rf, rx + 1, 13, 36, C.WOOD_D1)
      hline(rf, rx - 2, 48, 4, C.WOOD_D2)
    end

    -- Kanopi Sulur Daun Mawar Organik Menyatu (BUKAN bola-bola terpisah!)
    -- Bangun massa daun kontinyu dengan pencahayaan terpadu dari atas-kiri ke bayangan bawah
    local vine_mask = Image(w, h, ColorMode.RGB)
    vine_mask:clear(C.CLEAR)
    local blobs = {
      -- Mahkota utama menyatu di sisi atas & kiri-kanan pergola (membiarkan kisi kayu tengah tetap terbaca!)
      {13, 18, 9, 6}, {22, 15, 11, 6}, {34, 13, 13, 6}, {48, 12, 14, 6}, {64, 12, 14, 6},
      {79, 13, 13, 6}, {93, 15, 11, 6}, {103, 19, 8, 6},
      -- Sulur samping kiri & kanan yang merambat turun memeluk lintel
      {12, 26, 8, 7}, {17, 34, 8, 6}, {15, 42, 7, 6}, {22, 46, 7, 5}, {30, 44, 6, 4},
      {104, 26, 8, 7}, {99, 34, 8, 6}, {101, 42, 7, 6}, {94, 46, 7, 5}, {86, 44, 6, 4},
      -- Sulur melintang organik menyentuh 2-3 balok atas
      {30, 20, 8, 5}, {44, 18, 7, 4}, {72, 19, 8, 5}, {86, 21, 7, 4},
    }
    for _, b in ipairs(blobs) do
      fill_ellipse(vine_mask, b[1], b[2], b[3], b[4], C.LEAF_M)
    end
    -- Sulur menjuntai kecil di ujung depan (3-5 px panjang)
    for _, hang in ipairs({ {15, 48, 5}, {23, 50, 4}, {93, 50, 4}, {101, 48, 5}, {31, 47, 3}, {85, 47, 3} }) do
      for dy = 0, hang[3] do
        px(vine_mask, hang[1], hang[2] + dy, C.LEAF_M)
        if dy < hang[3] - 1 then px(vine_mask, hang[1] + 1, hang[2] + dy, C.LEAF_M) end
      end
    end

    -- Pahat tekstur daun menyatu (top sunlit LEAF_HI, mid LEAF_M, under-shadow LEAF_D/DP)
    for y = 4, 56 do
      for x = 3, w - 4 do
        if is_opaque(vine_mask, x, y) then
          local open_up   = not is_opaque(vine_mask, x, y - 1) or not is_opaque(vine_mask, x, y - 2)
          local open_dn   = not is_opaque(vine_mask, x, y + 1)
          local open_dn2  = not is_opaque(vine_mask, x, y + 2) or not is_opaque(vine_mask, x, y + 3)
          local leaf_tex  = ((x * 3 + y * 5) % 7)
          local col = C.LEAF_M
          if open_dn then
            col = C.LEAF_DP
          elseif open_dn2 then
            col = (leaf_tex < 2) and C.LEAF_DP or C.LEAF_D
          elseif open_up and y < 38 then
            col = (leaf_tex < 5) and C.LEAF_HI or C.LEAF_M
          else
            -- Cluster daun alami dengan dither ringan
            if y < 17 and leaf_tex < 3 then col = C.LEAF_HI
            elseif y > 38 and leaf_tex < 3 then col = C.LEAF_D
            elseif leaf_tex == 0 then col = C.LEAF_HI
            elseif leaf_tex == 6 then col = C.LEAF_D
            end
          end
          px(rf, x, y, col)
        end
      end
    end

    -- Kuntum Mawar Merah-Muda & Krem Mekar Penuh (4x3 px berkelopak) tersebar harmonis
    local roses = {
      {15, 16, 1}, {27, 13, 1}, {41, 12, 2}, {55, 11, 1}, {70, 12, 1}, {84, 14, 2}, {98, 17, 1},
      {13, 28, 1}, {20, 36, 2}, {18, 45, 1}, {29, 44, 1},
      {103, 28, 1}, {96, 36, 2}, {98, 45, 1}, {87, 44, 1},
      {34, 19, 1}, {74, 19, 1},
    }
    for _, rs in ipairs(roses) do
      local rx, ry, kind = rs[1], rs[2], rs[3]
      if kind == 2 then
        -- Mawar krem-emas lembut
        hline(rf, rx - 1, ry + 1, 3, C.GOLD_M)
        hline(rf, rx - 1, ry, 3, C.CAN_HI)
        px(rf, rx, ry - 1, C.FOAM); px(rf, rx, ry, C.GOLD_HI)
      else
        -- Mawar merah-muda Village berkelopak
        hline(rf, rx - 1, ry + 1, 3, C.ROSE_D)
        hline(rf, rx - 1, ry, 3, C.ROSE_M)
        px(rf, rx - 1, ry - 1, C.ROSE_M); px(rf, rx, ry - 1, C.ROSE_HI); px(rf, rx + 1, ry - 1, C.ROSE_M)
        px(rf, rx, ry, C.ROSE_HI)
      end
    end
    add_outline(rf, C.OUT)
  end
}, LAYER_DIR .. "/yard_pergola", nil)

-- ============================================================================
-- 5. CAMP_TENT (96x88, 4-layer: PorchFloor, Body, FrontRailing, Roof)
--    Tenda Paviliun / Pelana Garnisun & Pekerja Kota 50° (kgate 2x, kbawah 1x)
--    Gaya Village + Caravan Station, kanvas linen bersih + lis slate-biru kota
-- ============================================================================
local comp_tent, imgs_tent = save_layered_sprite("camp_tent", 96, 88, {
  { name = "PorchFloor",   key = "pf", suffix = "porch_floor" },
  { name = "Body",         key = "bd", suffix = "body" },
  { name = "FrontRailing", key = "fr", suffix = "front_railing" },
  { name = "Roof",         key = "rf", suffix = "roof" },
  build = function(imgs, w, h)
    local pf, bd, fr, rf = imgs.pf, imgs.bd, imgs.fr, imgs.rf

    -- ---- LAYER 1: PORCH FLOOR (Alas tanah organik alami + tikar tenun pintu tenda) ----
    for y = 66, 85 do
      for x = 8, 88 do
        local dx = (x - 48) / 38.0
        local dy = (y - 76) / 9.2
        local jitter = (((x * 7 + y * 13) % 5) - 2) * 0.045
        local d2 = dx * dx + dy * dy + jitter
        if d2 <= 1.0 then
          px(pf, x, y, (d2 > 0.72) and C.GROUND_D or C.GROUND_M)
        end
      end
    end
    -- Tikar tenun di pintu tenda (x=33..63, y=73..83)
    box(pf, 33, 73, 30, 10, C.CAN_M, C.OUT)
    for my = 75, 81, 2 do hline(pf, 34, my, 28, C.CAN_L) end
    for mx = 37, 59, 6 do vline(pf, mx, 74, 8, C.CAN_D) end

    -- ---- LAYER 2: BODY (Dinding samping kanvas, tiang kayu, pintu terbuka, isi peti) ----
    -- Bayangan interior tenda (hangat gelap)
    box(bd, 15, 42, 66, 36, C.INTERIOR, C.OUT)

    -- Peti kayu & gulungan selimut terlihat rapi di dalam bukaan tenda
    box(bd, 36, 61, 14, 13, C.WOOD_M1, C.OUT)
    hline(bd, 37, 62, 12, C.WOOD_L1); hline(bd, 37, 67, 12, C.WOOD_D2)
    vline(bd, 42, 62, 11, C.WOOD_D2)
    -- Gulungan kasur kain biru-krem di sisi kanan interior
    box(bd, 51, 66, 11, 7, C.TRIM_M, C.OUT)
    hline(bd, 52, 67, 9, C.TRIM_HI)
    hline(bd, 52, 71, 9, C.TRIM_D)

    -- Dinding kanvas samping kiri (x=15..35, y=42..78)
    box(bd, 15, 42, 20, 36, C.CAN_L, C.OUT)
    rect(bd, 16, 43, 5, 34, C.CAN_M)
    rect(bd, 21, 43, 8, 34, C.CAN_L)
    rect(bd, 29, 43, 5, 34, C.CAN_HI)
    -- Lipatan tirai pintu kiri tersibak ke tiang kiri
    for dy = 0, 26 do
      local edge_x = 46 - math.floor(dy * 0.48)
      if edge_x > 33 then
        hline(bd, 33, 44 + dy, edge_x - 32, C.CAN_L)
        px(bd, edge_x, 44 + dy, C.OUT)
        px(bd, edge_x - 1, 44 + dy, C.CAN_D)
      end
    end
    -- Tali pengikat emas tirai kiri (rapi memeluk tiang & lipatan tirai, tidak keluar ke dinding)
    hline(bd, 33, 61, 6, C.GOLD_M); hline(bd, 34, 60, 4, C.GOLD_HI)

    -- Dinding kanvas samping kanan (x=61..81, y=42..78)
    box(bd, 61, 42, 20, 36, C.CAN_L, C.OUT)
    rect(bd, 62, 43, 5, 34, C.CAN_HI)
    rect(bd, 67, 43, 8, 34, C.CAN_L)
    rect(bd, 75, 43, 5, 34, C.CAN_D)
    -- Lipatan tirai pintu kanan tersibak ke tiang kanan
    for dy = 0, 26 do
      local edge_x = 50 + math.floor(dy * 0.48)
      if edge_x < 63 then
        hline(bd, edge_x, 44 + dy, 63 - edge_x, C.CAN_M)
        px(bd, edge_x, 44 + dy, C.OUT)
        px(bd, edge_x + 1, 44 + dy, C.CAN_L)
      end
    end
    -- Tali pengikat emas tirai kanan (rapi memeluk tiang & lipatan tirai)
    hline(bd, 58, 61, 6, C.GOLD_M); hline(bd, 59, 60, 4, C.GOLD_HI)

    -- Lis bawah kanvas warna biru-slate Kota Lumina
    rect(bd, 16, 72, 18, 5, C.TRIM_M); hline(bd, 16, 72, 18, C.TRIM_HI); hline(bd, 16, 76, 18, C.TRIM_D)
    rect(bd, 62, 72, 18, 5, C.TRIM_M); hline(bd, 62, 72, 18, C.TRIM_HI); hline(bd, 62, 76, 18, C.TRIM_D)

    -- 2 Tiang kayu vertikal kiri & kanan + 2 tiang kusen pintu
    for _, tx in ipairs({ 14, 33, 60, 79 }) do
      box(bd, tx, 44, 4, 35, C.WOOD_M2, C.OUT)
      vline(bd, tx + 1, 45, 33, C.WOOD_HI)
      vline(bd, tx + 2, 45, 33, C.WOOD_D1)
    end

    -- ---- LAYER 3: FRONT RAILING (Pasak kayu, tali pengikat & lentera kamp samping) ----
    -- Tali pengikat & pasak kiri (x=5..16)
    draw_line(fr, 14, 49, 7, 74, C.CAN_D)
    draw_line(fr, 15, 49, 8, 74, C.CAN_HI)
    box(fr, 5, 72, 4, 8, C.WOOD_M1, C.OUT); vline(fr, 6, 73, 6, C.WOOD_HI)

    -- Tali pengikat & pasak kanan (x=80..91)
    draw_line(fr, 82, 49, 89, 74, C.CAN_D)
    draw_line(fr, 81, 49, 88, 74, C.CAN_HI)
    box(fr, 87, 72, 4, 8, C.WOOD_M1, C.OUT); vline(fr, 88, 73, 6, C.WOOD_HI)

    -- Lentera kuningan hangat di samping kanan pintu tenda (x=66..73, y=67..79)
    box(fr, 67, 70, 6, 8, C.GOLD_M, C.OUT)
    rect(fr, 68, 71, 4, 5, C.GOLD_HI)
    px(fr, 69, 72, C.FOAM); px(fr, 70, 72, C.FOAM)
    box(fr, 66, 68, 8, 3, C.WOOD_D1, C.OUT)
    box(fr, 66, 77, 8, 2, C.WOOD_D1, C.OUT)

    -- ---- LAYER 4: ROOF (Atap Pelana Kanvas 50° + Lis Scalloped Biru-Emas + Umbul-umbul) ----
    -- Bidang atap pelana 50° datar (trapesium lebar y=16..48, puncak lebar x=24..72 -> tritisan x=10..86)
    for y = 16, 46 do
      local t = (y - 16) / 30.0
      local lx = math.floor(24 - t * 14 + 0.5)
      local rx = math.floor(72 + t * 14 + 0.5)
      for x = lx, rx do
        local col = C.CAN_L
        if y < 22 then
          col = C.CAN_HI
        elseif y > 40 then
          col = C.CAN_M
        end
        -- Lipatan kain vertikal lembut (panel tenda)
        local rel = (x - lx) / math.max(1, (rx - lx))
        if math.abs(rel - 0.25) < 0.025 or math.abs(rel - 0.50) < 0.025 or math.abs(rel - 0.75) < 0.025 then
          col = C.CAN_D
        elseif math.abs(rel - 0.28) < 0.025 or math.abs(rel - 0.53) < 0.025 or math.abs(rel - 0.78) < 0.025 then
          col = C.CAN_HI
        end
        if x > rx - 6 then col = C.CAN_D end
        px(rf, x, y, col)
      end
    end

    -- Lis tepi kain bawah bergelombang (scalloped valance) warna biru-slate + emas (y=44..51)
    for x = 10, 86 do
      local wave = (math.floor((x - 10) / 6) % 2 == 0) and 1 or 0
      local bot = 49 + wave
      for y = 44, bot do
        local col = C.TRIM_M
        if y == 44 then col = C.GOLD_HI
        elseif y == 45 then col = C.GOLD_M
        elseif y == 46 then col = C.TRIM_HI
        elseif y == bot then col = C.TRIM_D
        end
        px(rf, x, y, col)
      end
    end

    -- Balok bubungan atas kayu + 2 finial kayu bulat di ujung kiri & kanan puncak
    box(rf, 23, 14, 50, 4, C.WOOD_M2, C.OUT)
    hline(rf, 24, 15, 48, C.WOOD_HI)
    box(rf, 21, 12, 5, 5, C.GOLD_M, C.OUT); px(rf, 22, 13, C.GOLD_HI)
    box(rf, 70, 12, 5, 5, C.GOLD_M, C.OUT); px(rf, 71, 13, C.GOLD_HI)

    -- Tiang & Umbul-umbul Lumina Biru-Emas di Tengah Puncak (y=2..14)
    vline(rf, 47, 3, 12, C.WOOD_D1)
    vline(rf, 48, 3, 12, C.WOOD_HI)
    for dx = 1, 13 do
      local hh = math.max(1, math.floor((14 - dx) * 0.36))
      for dy = 0, hh do
        local col = (dy == 0) and C.GOLD_HI or ((dy == hh) and C.TRIM_D or C.TRIM_M)
        px(rf, 48 + dx, 4 + dy, col)
      end
    end
    px(rf, 47, 2, C.GOLD_HI); px(rf, 48, 2, C.GOLD_HI)

    add_outline(rf, C.OUT)
  end
}, LAYER_DIR .. "/camp_tent", BLD_DIR .. "/sp_b_camp_tent.png")

-- ============================================================================
-- BUKTI WAJIB #1 & #2: Perbandingan 1:1 vs Patokan Village + Layer Breakdown
-- ============================================================================
local function composite_village(prefix)
  local pf = load_img(LAYER_DIR .. "/" .. prefix .. "_porch_floor.png")
  local bd = load_img(LAYER_DIR .. "/" .. prefix .. "_body.png")
  local fr = load_img(LAYER_DIR .. "/" .. prefix .. "_front_railing.png")
  local rf = load_img(LAYER_DIR .. "/" .. prefix .. "_roof.png")
  local out = Image(pf.width, pf.height, ColorMode.RGB)
  out:clear(C.CLEAR)
  out:drawImage(pf, Point(0, 0)); out:drawImage(bd, Point(0, 0))
  out:drawImage(fr, Point(0, 0)); out:drawImage(rf, Point(0, 0))
  return out
end

local ref_cot  = composite_village("house_cottage")
local ref_arka = composite_village("house_arka")

-- 1) Lembar Perbandingan 1:1 Sejajar Lantai vs Village
local pad = 16
local row1 = { ref_cot, comp_tent, comp_pergola }
local row2 = { img_fountain, img_acad_fnt, img_star_pond }

local function row_metrics(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do
    tw = tw + im.width + pad
    if im.height > mh then mh = im.height end
  end
  return tw, mh
end

local w1, h1 = row_metrics(row1)
local w2, h2 = row_metrics(row2)
local cw = math.max(w1, w2)
local ch = pad + h1 + pad + h2 + pad
local cmp = Image(cw, ch, ColorMode.RGB)
cmp:clear(c(122, 152, 88)) -- latar rumput Desa Lumina

local function place_row(items, ry, rh)
  local cx = pad
  for _, im in ipairs(items) do
    cmp:drawImage(im, Point(cx, ry + rh - im.height))
    cx = cx + im.width + pad
  end
end
place_row(row1, pad, h1)
place_row(row2, pad + h1 + pad, h2)
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_vs_village.png")

-- 2) Lembar 2x Zoom Showcase Ornamen + Pergola + Tenda (untuk Self-Review Tajam)
local function save_zoom2x(items, out_path, bg)
  local tw, mh = 12, 0
  for _, im in ipairs(items) do
    tw = tw + im.width * 2 + 12
    if im.height * 2 > mh then mh = im.height * 2 end
  end
  local sheet = Image(tw, mh + 24, ColorMode.RGB)
  sheet:clear(bg)
  local cx = 12
  for _, im in ipairs(items) do
    local dy0 = 12 + (mh - im.height * 2)
    for y = 0, im.height - 1 do
      for x = 0, im.width - 1 do
        local p = im:getPixel(x, y)
        if app.pixelColor.rgbaA(p) > 0 then
          sheet:drawPixel(cx + x * 2,     dy0 + y * 2,     p)
          sheet:drawPixel(cx + x * 2 + 1, dy0 + y * 2,     p)
          sheet:drawPixel(cx + x * 2,     dy0 + y * 2 + 1, p)
          sheet:drawPixel(cx + x * 2 + 1, dy0 + y * 2 + 1, p)
        end
      end
    end
    cx = cx + im.width * 2 + 12
  end
  sheet:saveAs(out_path)
end

save_zoom2x({ img_fountain, img_acad_fnt, img_star_pond, comp_pergola, comp_tent },
  PROOF_DIR .. "/ornaments_and_tent_2x.png", c(116, 146, 86))

-- 3) Lembar Pemisahan Layer (yard_pergola 2-layer & camp_tent 4-layer)
save_zoom2x({ imgs_pergola.bd, imgs_pergola.rf, comp_pergola },
  PROOF_DIR .. "/yard_pergola_layers.png", c(64, 72, 82))
save_zoom2x({ imgs_tent.pf, imgs_tent.bd, imgs_tent.fr, imgs_tent.rf, comp_tent },
  PROOF_DIR .. "/camp_tent_4layers.png", c(64, 72, 82))

-- 4) Tulis Color Audit
local f = io.open(PROOF_DIR .. "/color_audit_batch4b2.txt", "w")
if f then
  for _, l in ipairs(audit_lines) do f:write(l .. "\n") end
  f:close()
end

print("BATCH4B2_ORNAMENTS_AND_TENT_OK")
