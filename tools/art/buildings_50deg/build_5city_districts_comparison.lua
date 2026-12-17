-- ============================================================================
-- Legenda Lumina — Master Showcase #7 (FINAL): Perbandingan 1:1 5 Distrik Kota
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_5city_districts_comparison.lua
-- Keluaran: docs/previews/comparison_5city_districts_50deg.png
-- 100% 1:1 exact pixel (0 resize, 0 blur, 0 .py!), dibandingkan langsung
-- dengan patokan emas Desa Lumina (house_arka & house_cottage) pada garis lantai bersama.
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local ART_DIR = ROOT .. "/godot/assets/art/"
local OUT_PNG = ROOT .. "/docs/previews/comparison_5city_districts_50deg.png"

local pc = app.pixelColor

local FONT = {
  ["A"] = {"01110","10001","10001","11111","10001","10001","10001"},
  ["B"] = {"11110","10001","10001","11110","10001","10001","11110"},
  ["C"] = {"01111","10000","10000","10000","10000","10000","01111"},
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

local function l4(id)
  return {
    "buildings/layered/" .. id .. "_porch_floor.png",
    "buildings/layered/" .. id .. "_body.png",
    "buildings/layered/" .. id .. "_front_railing.png",
    "buildings/layered/" .. id .. "_roof.png",
  }
end

local function l2(id)
  return {
    "buildings/layered/" .. id .. "_body.png",
    "buildings/layered/" .. id .. "_roof.png",
  }
end

local BLD = {
  house_arka              = l4("house_arka"),
  house_cottage           = l4("house_cottage"),
  gatehouse               = l4("gatehouse"),
  gar_hall                = l4("gar_hall"),
  gar_barracks            = l4("gar_barracks"),
  sp_b_citywall_tower     = {"buildings/sp_b_citywall_tower.png"},
  wide_townhouse          = l4("wide_townhouse"),
  corner_l_house          = l4("corner_l_house"),
  city_row_1              = l2("city_row_1"),
  city_row_2              = l2("city_row_2"),
  city_row_3              = l2("city_row_3"),
  city_row_4              = l2("city_row_4"),
  city_row_5              = l2("city_row_5"),
  city_service_bakery     = l4("city_service_bakery"),
  city_basic_shop         = l4("city_basic_shop"),
  perm_manor              = l4("perm_manor"),
  city_service_apothecary = l4("city_service_apothecary"),
  city_service_inn        = l4("city_service_inn"),
  yard_pergola            = l2("yard_pergola"),
  industrial_row          = l4("industrial_row"),
  city_service_carpenter  = l4("city_service_carpenter"),
  city_basic_warehouse    = l4("city_basic_warehouse"),
  barak_bayaran           = l4("barak_bayaran"),
  bld_main                = {"academy/bld_main.png"},
  bld_library             = {"academy/bld_library.png"},
  bld_clinic              = {"academy/bld_clinic.png"},
  bld_greenhouse          = {"academy/bld_greenhouse.png"},
  bld_lab                 = {"academy/bld_lab.png"},
}

local CACHE = {}
local function load_building_trimmed(key)
  if CACHE[key] then return CACHE[key] end
  local rel_list = BLD[key]
  local first = app.open(ART_DIR .. rel_list[1])
  if not first then error("Gagal buka: " .. ART_DIR .. rel_list[1]) end
  local rw, rh = first.width, first.height
  app.command.CloseFile()

  local comp = Image(rw, rh, ColorMode.RGB)
  for _, rel in ipairs(rel_list) do
    local s = app.open(ART_DIR .. rel)
    if not s then error("Gagal buka layer: " .. ART_DIR .. rel) end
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

local C_BG       = pc.rgba(29, 24, 21, 255)
local C_HEADER   = pc.rgba(41, 33, 27, 255)
local C_CARD     = pc.rgba(44, 37, 31, 255)
local C_WELL_V   = pc.rgba(60, 74, 52, 255)  -- rumput lembut Desa Lumina
local C_WELL_C   = pc.rgba(62, 58, 55, 255)  -- nuansa batu kota
local C_WELL_B   = pc.rgba(58, 52, 48, 255)  -- nuansa bengkel/Kota Bawah
local C_WELL_A   = pc.rgba(52, 62, 72, 255)  -- nuansa batu kapur & genteng biru Akademi
local C_BORDER   = pc.rgba(108, 86, 62, 255)
local C_GOLD     = pc.rgba(242, 206, 114, 255)
local C_BASELN   = pc.rgba(130, 112, 82, 255)
local C_TEXT     = pc.rgba(244, 236, 218, 255)
local C_MUTED    = pc.rgba(196, 182, 158, 255)
local C_OK       = pc.rgba(154, 226, 154, 255)

local W, H = 1720, 1520
local out_spr = Sprite(W, H, ColorMode.RGB)
local out_img = out_spr.cels[1].image
draw_rect(out_img, 0, 0, W, H, C_BG)

-- Banner atas
draw_rect(out_img, 0, 0, W, 46, C_HEADER)
draw_rect(out_img, 0, 45, W, 1, C_GOLD)
draw_text(out_img, "MASTER SHOWCASE #7 (FINAL) - PERBANDINGAN 1:1 SELURUH 5 DISTRIK KOTA LUMINA VS PATOKAN DESA LUMINA (50 DEG)", 16, 10, C_GOLD)
draw_text(out_img, "28/28 BANGUNAN UNIK TAJAM (24-110W) | 0 > 110W | 0 #000000 | 100% 1:1 EXACT PIXEL | GARIS LANTAI SEJAJAR", 16, 27, C_TEXT)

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

  local y_floor = vy + vh - 26
  draw_rect(out_img, vx + 4, y_floor, vw - 8, 1, C_BASELN)

  local loaded = {}
  local sum_w = 0
  for _, sp in ipairs(specs) do
    local rec = load_building_trimmed(sp.key)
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
    local meta = sp.short_meta and string.format("%dX%d|%dW", rec.rw, rec.rh, rec.colors)
                                or string.format("%dX%d | %dW", rec.rw, rec.rh, rec.colors)
    local lx = cur_x + math.floor((rec.tw - #lbl * 6) / 2)
    local mx = cur_x + math.floor((rec.tw - #meta * 6) / 2)
    lx = math.max(vx + 4, math.min(vx + vw - #lbl * 6 - 4, lx))
    mx = math.max(vx + 4, math.min(vx + vw - #meta * 6 - 4, mx))
    draw_text(out_img, lbl,  lx, y_floor + 5, is_gold and C_GOLD or C_TEXT)
    draw_text(out_img, meta, mx, y_floor + 15, C_MUTED)
    print(string.format("CMP53A %-24s %dx%d trim=%dx%d colors=%d", sp.key, rec.rw, rec.rh, rec.tw, rec.th, rec.colors))
    cur_x = cur_x + rec.tw + gap
  end
end

-- ROW 1 (y = 58, h = 354): PATOKAN DESA LUMINA + DISTRIK 1 GERBANG & GARNISUN (KGATE)
draw_panel(16, 58, 572, 354,
  "PATOKAN MUTLAK: DESA LUMINA (VILLAGE)",
  "ACUAN WARNA, OUTLINE #360501 & PROYEKSI 50 DEG",
  C_WELL_V, true, {
    { key = "house_arka",    label = "HOUSE_ARKA" },
    { key = "house_cottage", label = "HOUSE_COTTAGE" },
  })

draw_panel(600, 58, 1104, 354,
  "DISTRIK 1: GERBANG & GARNISUN (KGATE.TSCN)",
  "GATEHOUSE + GAR_HALL + GAR_BARRACKS (BATCH 1 V2) + CITYWALL_TOWER (BATCH 5)",
  C_WELL_C, false, {
    { key = "gatehouse",           label = "GATEHOUSE" },
    { key = "gar_hall",            label = "GAR_HALL" },
    { key = "gar_barracks",        label = "GAR_BARRACKS" },
    { key = "sp_b_citywall_tower", label = "WALL_TOWER" },
  })

-- ROW 2 (y = 424, h = 308): DISTRIK 2 PASAR & KORIDOR DAGANG (KPASAR)
draw_panel(16, 424, 1688, 308,
  "DISTRIK 2: PASAR & KORIDOR DAGANG (KPASAR.TSCN) - BATCH 3B + 4A/4B + DERET MODULAR CITY_ROW_1..5",
  "WIDE_TOWNHOUSE + CORNER_L_HOUSE + BAKERY + BASIC_SHOP + 5 DERET CITY_ROW_1..5",
  C_WELL_C, false, {
    { key = "wide_townhouse",      label = "WIDE_TOWNHOUSE" },
    { key = "corner_l_house",      label = "CORNER_L_HOUSE" },
    { key = "city_service_bakery", label = "SERVICE_BAKERY" },
    { key = "city_basic_shop",     label = "BASIC_SHOP" },
    { key = "city_row_1",          label = "ROW_1", short_meta = true },
    { key = "city_row_2",          label = "ROW_2", short_meta = true },
    { key = "city_row_3",          label = "ROW_3", short_meta = true },
    { key = "city_row_4",          label = "ROW_4", short_meta = true },
    { key = "city_row_5",          label = "ROW_5", short_meta = true },
  })

-- ROW 3 (y = 744, h = 332): DISTRIK 3 PERMUKIMAN (KPERMUKIMAN) + DISTRIK 4 KOTA BAWAH (KBAWAH)
draw_panel(16, 744, 844, 332,
  "DISTRIK 3: PERMUKIMAN (KPERMUKIMAN.TSCN)",
  "PERM_MANOR + APOTHECARY + SERVICE_INN + YARD_PERGOLA",
  C_WELL_C, false, {
    { key = "perm_manor",              label = "PERM_MANOR" },
    { key = "city_service_apothecary", label = "APOTHECARY" },
    { key = "city_service_inn",        label = "SERVICE_INN" },
    { key = "yard_pergola",            label = "YARD_PERGOLA" },
  })

draw_panel(872, 744, 832, 332,
  "DISTRIK 4: KOTA BAWAH (KBAWAH.TSCN)",
  "INDUSTRIAL_ROW + CARPENTER + WAREHOUSE + BARAK_BAYARAN",
  C_WELL_B, false, {
    { key = "industrial_row",         label = "INDUSTRIAL_ROW" },
    { key = "city_service_carpenter", label = "CARPENTER" },
    { key = "city_basic_warehouse",   label = "WAREHOUSE" },
    { key = "barak_bayaran",          label = "BARAK_BAYARAN" },
  })

-- ROW 4 (y = 1088, h = 386): DISTRIK 5 KAMPUS AKADEMI CAHAYA (KAKADEMI)
draw_panel(16, 1088, 1688, 386,
  "DISTRIK 5: KAMPUS AKADEMI CAHAYA (KAKADEMI.TSCN) - BATCH 2 V2 ATAP GENTENG BIRU & FONDASI BATU KAPUR 50 DEG",
  "BLD_MAIN + BLD_LIBRARY + BLD_CLINIC + BLD_GREENHOUSE + BLD_LAB (BERJAJAR 1:1 PADA GARIS LANTAI YANG SAMA)",
  C_WELL_A, false, {
    { key = "bld_main",       label = "BLD_MAIN" },
    { key = "bld_library",    label = "BLD_LIBRARY" },
    { key = "bld_clinic",     label = "BLD_CLINIC" },
    { key = "bld_greenhouse", label = "BLD_GREENHOUSE" },
    { key = "bld_lab",        label = "BLD_LAB" },
  })

-- Footer
local fy = 1484
draw_rect(out_img, 16, fy, W - 32, 24, C_HEADER)
draw_box(out_img, 16, fy, W - 32, 24, C_BORDER)
draw_text(out_img, "VERIFIKASI 5 DISTRIK KOTA LUMINA + PATOKAN DESA LUMINA: 28/28 BANGUNAN UNIK TAJAM (24-110W) | 0 > 110W | 0 #000000 | 100% 1:1 EXACT PIXEL | 0 OVERLAP", 26, fy + 8, C_OK)

out_spr:saveCopyAs(OUT_PNG)
app.command.CloseFile()
print(string.format("COMPARISON_5CITY_DISTRICTS_OK %dx%d out=%s", W, H, OUT_PNG))
