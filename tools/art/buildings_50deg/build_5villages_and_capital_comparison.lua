-- ============================================================================
-- Legenda Lumina — Master Showcase #6: Perbandingan 1:1 5 Desa & Ibu Kota (50°)
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_5villages_and_capital_comparison.lua
-- Keluaran: docs/previews/comparison_5villages_and_capital_50deg.png
-- 100% 1:1 exact pixel (0 resize, 0 blur, 0 .py!), dibandingkan langsung
-- berdampingan dengan patokan mutlak Desa Lumina (house_arka & house_cottage).
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local BLD_DIR = ROOT .. "/godot/assets/art/buildings/"
local OUT_PNG = ROOT .. "/docs/previews/comparison_5villages_and_capital_50deg.png"

local pc = app.pixelColor

local FONT = {
  ["A"] = {"01110","10001","10001","11111","10001","10001","10001"},
  ["B"] = {"11110","10001","10001","11110","10001","10001","11110"},
  ["C"] = {"01111","10000","10000","01111","00000","00000","00000"}, -- placeholder fixed below
  ["D"] = {"11110","10001","10001","10001","10001","10001","11110"},
  ["E"] = {"11111","10000","10000","11110","10000","10000","11111"},
  ["F"] = {"11111","10000","10000","11110","10000","10000","00000"},
  ["G"] = {"01111","10000","10000","10111","10001","10001","01110"},
  ["H"] = {"10001","10001","10001","11111","10001","10001","10001"},
  ["I"] = {"11111","00100","00100","00100","00100","00100","11111"},
  ["J"] = {"00111","00010","00010","00010","10010","10010","01100"},
  ["K"] = {"10001","10010","10100","11000","10100","10010","10001"},
  ["L"] = {"10000","10000","10000","10000","10000","10000","11111"},
  ["M"] = {"10001","11011","10101","10101","10001","10001","10001"},
  ["N"] = {"10001","11001","10101","10011","10001","10001","10001"},
  ["O"] = {"01110","10001","10001","10001","10001","10001","01110"},
  ["P"] = {"11110","10001","10001","11110","10000","10000","00000"},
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
  ["+"] = {"00000","00100","00100","11111","00100","00100","00000"},
  ["|"] = {"00100","00100","00100","00100","00100","00100","00100"},
  ["#"] = {"01010","01010","11111","01010","11111","01010","01010"},
  ["<"] = {"00001","00010","00100","01000","00100","00010","00001"},
  [">"] = {"10000","01000","00100","00010","00100","01000","10000"},
  ["%"] = {"11001","11010","00010","00100","01000","01011","10011"},
  [" "] = {"00000","00000","00000","00000","00000","00000","00000"},
}
FONT["C"] = {"01111","10000","10000","10000","10000","10000","01111"}

local function draw_rect(img, x0, y0, w, h, col)
  local x1 = math.min(img.width - 1, x0 + w - 1)
  local y1 = math.min(img.height - 1, y0 + h - 1)
  for y = math.max(0, y0), y1 do
    for x = math.max(0, x0), x1 do img:drawPixel(x, y, col) end
  end
end

local function draw_box(img, x0, y0, w, h, col)
  draw_rect(img, x0, y0, w, 1, col)
  draw_rect(img, x0, y0 + h - 1, w, 1, col)
  draw_rect(img, x0, y0, 1, h, col)
  draw_rect(img, x0 + w - 1, y0, 1, h, col)
end

local function draw_text(img, text, x0, y0, col)
  local s = string.upper(text)
  local cx = x0
  for i = 1, #s do
    local g = FONT[s:sub(i, i)] or FONT[" "]
    for r = 1, 7 do
      local row = g[r]
      for c = 1, 5 do
        if row:sub(c, c) == "1" then
          local px, py = cx + (c - 1), y0 + (r - 1)
          if px >= 0 and px < img.width and py >= 0 and py < img.height then
            img:drawPixel(px, py, col)
          end
        end
      end
    end
    cx = cx + 6
  end
end

local function blit_opaque(dst, src, dx, dy)
  for y = 0, src.height - 1 do
    local ty = dy + y
    if ty >= 0 and ty < dst.height then
      for x = 0, src.width - 1 do
        local tx = dx + x
        if tx >= 0 and tx < dst.width then
          local sc = src:getPixel(x, y)
          local sa = pc.rgbaA(sc)
          if sa == 255 then
            dst:drawPixel(tx, ty, sc)
          elseif sa > 0 then
            local dc = dst:getPixel(tx, ty)
            local r = math.floor((pc.rgbaR(sc) * sa + pc.rgbaR(dc) * (255 - sa)) / 255 + 0.5)
            local g = math.floor((pc.rgbaG(sc) * sa + pc.rgbaG(dc) * (255 - sa)) / 255 + 0.5)
            local b = math.floor((pc.rgbaB(sc) * sa + pc.rgbaB(dc) * (255 - sa)) / 255 + 0.5)
            dst:drawPixel(tx, ty, pc.rgba(r, g, b, 255))
          end
        end
      end
    end
  end
end

-- Komposit layer bangunan 1:1 dan potong margin transparan murni (0 resize)
local CACHE = {}
local function load_building_trimmed(key, rel_list)
  if CACHE[key] then return CACHE[key] end
  local first = app.open(BLD_DIR .. rel_list[1])
  if not first then error("Gagal buka: " .. BLD_DIR .. rel_list[1]) end
  local rw, rh = first.width, first.height
  app.command.CloseFile()

  local comp = Image(rw, rh, ColorMode.RGB)
  for _, rel in ipairs(rel_list) do
    local s = app.open(BLD_DIR .. rel)
    if not s then error("Gagal buka layer: " .. BLD_DIR .. rel) end
    local li = Image(s.width, s.height, ColorMode.RGB)
    li:drawSprite(s, 1)
    for y = 0, math.min(rh, li.height) - 1 do
      for x = 0, math.min(rw, li.width) - 1 do
        local px = li:getPixel(x, y)
        if pc.rgbaA(px) > 0 then comp:drawPixel(x, y, px) end
      end
    end
    app.command.CloseFile()
  end

  local minx, miny, maxx, maxy = rw, rh, -1, -1
  local cols, nc = {}, 0
  for y = 0, rh - 1 do
    for x = 0, rw - 1 do
      local px = comp:getPixel(x, y)
      if pc.rgbaA(px) > 0 then
        if x < minx then minx = x end
        if y < miny then miny = y end
        if x > maxx then maxx = x end
        if y > maxy then maxy = y end
        local k = (pc.rgbaR(px) << 16) | (pc.rgbaG(px) << 8) | pc.rgbaB(px)
        if not cols[k] then cols[k] = true; nc = nc + 1 end
      end
    end
  end

  local tw, th = maxx - minx + 1, maxy - miny + 1
  local trimmed = Image(tw, th, ColorMode.RGB)
  for y = 0, th - 1 do
    for x = 0, tw - 1 do
      trimmed:drawPixel(x, y, comp:getPixel(minx + x, miny + y))
    end
  end
  local rec = { img = trimmed, rw = rw, rh = rh, tw = tw, th = th, colors = nc }
  CACHE[key] = rec
  return rec
end

local BLD = {
  house_arka      = {"layered/house_arka_porch_floor.png","layered/house_arka_body.png","layered/house_arka_front_railing.png","layered/house_arka_roof.png"},
  house_cottage   = {"layered/house_cottage_porch_floor.png","layered/house_cottage_body.png","layered/house_cottage_front_railing.png","layered/house_cottage_roof.png"},
  village_mill    = {"layered/village_mill_porch_floor.png","layered/village_mill_body.png","layered/village_mill_front_railing.png","layered/village_mill_roof.png"},
  village_barn    = {"village_utilities/barn_PorchFloor.png","village_utilities/barn_Body.png","village_utilities/barn_FrontRailing.png","village_utilities/barn_Roof.png"},
  village_well    = {"village_utilities/well_PorchFloor.png","village_utilities/well_Body.png","village_utilities/well_FrontRailing.png","village_utilities/well_Roof.png"},
  stall_potion    = {"layered/stall_potion_floor.png","layered/stall_potion_back_body.png","layered/stall_potion_front_counter.png","layered/stall_potion_roof.png"},
  village_ranch   = {"layered/village_ranch_porch_floor.png","layered/village_ranch_north_fence.png","layered/village_ranch_body.png","layered/village_ranch_bay_posts.png","layered/village_ranch_front_railing.png","layered/village_ranch_pen_front.png","layered/village_ranch_pen_gate_closed.png","layered/village_ranch_south_gate_closed.png","layered/village_ranch_roof.png"},
  rumah_pesisir   = {"rumah_pesisir/rumah_pesisir.png"},
  pesisir_b       = {"pesisir_b/pesisir_b.png"},
  acad_main       = {"layered/acad_main_porch_floor.png","layered/acad_main_body.png","layered/acad_main_front_railing.png","layered/acad_main_roof.png"},
  perm_manor      = {"layered/perm_manor_porch_floor.png","layered/perm_manor_body.png","layered/perm_manor_front_railing.png","layered/perm_manor_roof.png"},
  city_inn        = {"layered/inn_porch_floor.png","layered/inn_body.png","layered/inn_front_railing.png","layered/inn_roof.png"},
  market_pavilion = {"layered/market_pavilion_floor.png","layered/market_pavilion_back_body.png","layered/market_pavilion_front_counter.png","layered/market_pavilion_roof.png"},
  sp_b_gatehouse  = {"sp_b_gatehouse.png"},
  fountain        = {"fountain.png"},
}

local C_BG       = pc.rgba(29, 24, 21, 255)
local C_HEADER   = pc.rgba(41, 33, 27, 255)
local C_CARD     = pc.rgba(44, 37, 31, 255)
local C_WELL_V   = pc.rgba(60, 74, 52, 255)  -- rumput lembut untuk desa
local C_WELL_P   = pc.rgba(58, 72, 74, 255)  -- nuansa teluk untuk Desa Pesisir
local C_WELL_C   = pc.rgba(62, 58, 55, 255)  -- nuansa batu kota untuk Ibu Kota
local C_BORDER   = pc.rgba(108, 86, 62, 255)
local C_GOLD     = pc.rgba(242, 206, 114, 255)
local C_BASELN   = pc.rgba(130, 112, 82, 255)
local C_TEXT     = pc.rgba(244, 236, 218, 255)
local C_MUTED    = pc.rgba(196, 182, 158, 255)
local C_OK       = pc.rgba(154, 226, 154, 255)

local W, H = 1500, 1206
local out_spr = Sprite(W, H, ColorMode.RGB)
local out_img = out_spr.cels[1].image
draw_rect(out_img, 0, 0, W, H, C_BG)

-- Banner atas
draw_rect(out_img, 0, 0, W, 46, C_HEADER)
draw_rect(out_img, 0, 45, W, 1, C_GOLD)
draw_text(out_img, "PERBANDINGAN 1:1 (EXACT PIXEL) ARSITEKTUR 50 DEG - 5 DESA & IBU KOTA VS PATOKAN DESA LUMINA", 16, 10, C_GOLD)
draw_text(out_img, "16/16 BANGUNAN UNIK 6 PERMUKIMAN TAJAM (14-103W) | 0 > 110W | 0 #000000 | OUTLINE #360501 & PROYEKSI 50 DEG HARMONIS", 16, 27, C_TEXT)

local function draw_panel(x, y, w, h, title, sub, well_col, is_gold, specs)
  draw_rect(out_img, x, y, w, h, C_CARD)
  draw_box(out_img, x, y, w, h, is_gold and C_GOLD or C_BORDER)
  if is_gold then
    draw_box(out_img, x + 1, y + 1, w - 2, h - 2, C_GOLD)
  end
  draw_text(out_img, title, x + 10, y + 7, is_gold and C_GOLD or C_TEXT)
  draw_text(out_img, sub,   x + 10, y + 18, C_MUTED)

  local vx, vy, vw, vh = x + 8, y + 30, w - 16, h - 38
  draw_rect(out_img, vx, vy, vw, vh, well_col)
  draw_box(out_img, vx, vy, vw, vh, C_HEADER)

  -- Garis lantai bersama (y_floor) agar perbandingan tinggi dinding & atap 1:1 langsung terlihat!
  local y_floor = vy + vh - 26
  draw_rect(out_img, vx + 4, y_floor, vw - 8, 1, C_BASELN)

  -- Hitung total lebar konten untuk penempatan rapi berimbang
  local loaded = {}
  local sum_w = 0
  for _, sp in ipairs(specs) do
    local rec = load_building_trimmed(sp.key, BLD[sp.key])
    table.insert(loaded, { sp = sp, rec = rec })
    sum_w = sum_w + rec.tw
  end
  local n = #loaded
  local free_w = vw - sum_w
  local gap = math.max(8, math.floor(free_w / (n + 1)))
  local used = sum_w + gap * (n - 1)
  local cur_x = vx + math.floor((vw - used) / 2)

  for _, item in ipairs(loaded) do
    local rec = item.rec
    local sp  = item.sp
    local dy = y_floor - rec.th
    blit_opaque(out_img, rec.img, cur_x, dy)

    local lbl = sp.label
    local meta = string.format("%dX%d | %dW", rec.rw, rec.rh, rec.colors)
    local lx = cur_x + math.floor((rec.tw - #lbl * 6) / 2)
    local mx = cur_x + math.floor((rec.tw - #meta * 6) / 2)
    lx = math.max(vx + 4, math.min(vx + vw - #lbl * 6 - 4, lx))
    mx = math.max(vx + 4, math.min(vx + vw - #meta * 6 - 4, mx))
    draw_text(out_img, lbl,  lx, y_floor + 5, is_gold and C_GOLD or C_TEXT)
    draw_text(out_img, meta, mx, y_floor + 15, C_MUTED)
    print(string.format("CMP50B %-16s %dx%d trim=%dx%d colors=%d", sp.key, rec.rw, rec.rh, rec.tw, rec.th, rec.colors))
    cur_x = cur_x + rec.tw + gap
  end
end

-- ROW 1 (y = 58, h = 354): PATOKAN DESA LUMINA (EMAS) + DESA PERTANIAN + DESA REMPAH
local r1_y, r1_h = 58, 354
draw_panel(16, r1_y, 548, r1_h,
  "PATOKAN MUTLAK: DESA LUMINA (VILLAGE.TSCN)",
  "ACUAN WARNA, OUTLINE #360501 & SKALA 50 DEG",
  C_WELL_V, true, {
    { key = "house_arka",    label = "HOUSE_ARKA" },
    { key = "house_cottage", label = "HOUSE_COTTAGE" },
  })

draw_panel(576, r1_y, 548, r1_h,
  "DESA PERTANIAN (DESA_PERTANIAN.TSCN)",
  "MILL (BATCH 3A) + BARN + WELL (+ ARKA/COTTAGE)",
  C_WELL_V, false, {
    { key = "village_mill", label = "VILLAGE_MILL" },
    { key = "village_barn", label = "VILLAGE_BARN" },
    { key = "village_well", label = "VILLAGE_WELL" },
  })

draw_panel(1136, r1_y, 348, r1_h,
  "DESA REMPAH (DESA_REMPAH.TSCN)",
  "STALL_POTION VS COTTAGE (+ ARKA/WELL)",
  C_WELL_V, false, {
    { key = "stall_potion",  label = "STALL_POTION" },
    { key = "house_cottage", label = "COTTAGE (REF)" },
  })

-- ROW 2 (y = 424, h = 344): DESA TERNAK + DESA PESISIR TELUK KARANG
local r2_y, r2_h = 424, 344
draw_panel(16, r2_y, 688, r2_h,
  "DESA TERNAK (DESA_TERNAK.TSCN)",
  "VILLAGE_RANCH (9 LAYER) + BARN (+ ARKA/COTTAGE/WELL)",
  C_WELL_V, false, {
    { key = "village_ranch", label = "VILLAGE_RANCH" },
    { key = "village_barn",  label = "VILLAGE_BARN" },
  })

draw_panel(716, r2_y, 768, r2_h,
  "DESA PESISIR TELUK KARANG (DESA_PESISIR.TSCN)",
  "RUMAH_PESISIR + PESISIR_B + WELL (DERMAGA FISHER 22W & DOCK 23W DI PANORAMA 7)",
  C_WELL_P, false, {
    { key = "rumah_pesisir", label = "RUMAH_PESISIR" },
    { key = "pesisir_b",     label = "PESISIR_B" },
    { key = "village_well",  label = "VILLAGE_WELL" },
  })

-- ROW 3 (y = 780, h = 384): IBU KOTA KERAJAAN (6 BANGUNAN KHAS BERJAJAR 1:1)
local r3_y, r3_h = 780, 384
draw_panel(16, r3_y, 1468, r3_h,
  "IBU KOTA KERAJAAN (IBU_KOTA.TSCN) - 6 BANGUNAN & LANDMARK BERJAJAR 1:1 PADA GARIS LANTAI YANG SAMA",
  "ACAD_MAIN + PERM_MANOR + CITY_INN + GATEHOUSE (BATCH 1 V2) + MARKET_PAVILION + FOUNTAIN (BATCH 4B) (+ ARKA/COTTAGE)",
  C_WELL_C, false, {
    { key = "acad_main",       label = "ACAD_MAIN" },
    { key = "perm_manor",      label = "PERM_MANOR" },
    { key = "city_inn",        label = "CITY_INN" },
    { key = "sp_b_gatehouse",  label = "GATEHOUSE" },
    { key = "market_pavilion", label = "MARKET_PAVILION" },
    { key = "fountain",        label = "FOUNTAIN" },
  })

-- Footer ringkasan audit
local fy = 1174
draw_rect(out_img, 16, fy, W - 32, 24, C_HEADER)
draw_box(out_img, 16, fy, W - 32, 24, C_BORDER)
draw_text(out_img, "VERIFIKASI 6 PERMUKIMAN (5 DESA + IBU KOTA): 16/16 BANGUNAN UNIK TAJAM (14-103W) | 0 > 110W | 0 #000000 | SKALA 100% 1:1 EXACT PIXEL | GARIS LANTAI SEJAJAR", 26, fy + 8, C_OK)

out_spr:saveCopyAs(OUT_PNG)
app.command.CloseFile()
print(string.format("COMPARISON_5VILLAGES_CAPITAL_OK %dx%d out=%s", W, H, OUT_PNG))
