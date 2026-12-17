-- ============================================================================
-- Legenda Lumina — Siklus 35D: Audit Harmoni Palet & Ketajaman Seluruh Ground
-- Memindai seluruh 30 PNG di godot/assets/art/ground/ (dimensi, warna unik,
-- #000000, semi-alpha, neon-green %, top1 hex) + membangun lembar kontak 1:1
-- 21 sel crop 128x128 di docs/previews/ground_21_wilayah_harmony_sheet.png.
-- 0 .py! Murni Aseprite Lua.
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local GND_DIR = ROOT .. "/godot/assets/art/ground"
local OUT_PNG = ROOT .. "/docs/previews/ground_21_wilayah_harmony_sheet.png"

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
  ["+"] = {"00000","00100","00100","11111","00100","00100","00000"},
  ["="] = {"00000","00000","11111","00000","11111","00000","00000"},
  ["|"] = {"00100","00100","00100","00100","00100","00100","00100"},
  ["!"] = {"00100","00100","00100","00100","00100","00000","00100"},
  ["%"] = {"11001","11010","00100","01011","10011","00000","00000"},
  ["#"] = {"01010","11111","01010","11111","01010","00000","00000"},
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
    local glyph = FONT[s:sub(i, i)] or FONT[" "]
    for r = 1, 7 do
      local row = glyph[r]
      for c = 1, 5 do
        if row:sub(c, c) == "1" then
          local px = cx + (c - 1)
          local py = y0 + (r - 1)
          if px >= 0 and px < img.width and py >= 0 and py < img.height then
            img:drawPixel(px, py, col)
          end
        end
      end
    end
    cx = cx + 6
  end
end

local ALL_FILES = {
  "acad_grass_pad.png",
  "continent_biome_grass.png",
  "continent_biome_roads.png",
  "farm_soil_tiles.png",
  "gnd_city_cobble.png",
  "gnd_deepwood_custom.png",
  "gnd_dirt.png",
  "gnd_forest_custom.png",
  "gnd_grass_dark.png",
  "gnd_kakademi_custom.png",
  "gnd_kbawah_custom.png",
  "gnd_kgate_custom.png",
  "gnd_kpasar_custom.png",
  "gnd_kpermukiman_custom.png",
  "gnd_lake_custom.png",
  "gnd_meadow_custom.png",
  "gnd_river_custom.png",
  "gnd_road_custom.png",
  "gnd_sand_sprout.png",
  "gnd_snow_custom.png",
  "gnd_swamp_custom.png",
  "gnd_tree_understory.png",
  "gnd_village_custom.png",
  "gnd_water_sprout.png",
  "gnd_wild_sprout.png",
  "lumina_cliff_tileset.png",
  "lumina_tileset.png",
  "sprout_grass_pad.png",
  "swamp_tileset.png",
  "village_paving.png",
}

local IMG_MAP = {}
local STATS = {}

local function scan_file(fname)
  local path = GND_DIR .. "/" .. fname
  local spr = app.open(path)
  if not spr then error("Gagal membuka: " .. path) end
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1, Point(0, 0))
  spr:close()

  local counts = {}
  local uniq, blk, semi, opaque, neon = 0, 0, 0, 0, 0
  local top_k, top_n = 0, -1
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local c = img:getPixel(x, y)
      local a = pc.rgbaA(c)
      if a > 0 then
        opaque = opaque + 1
        if a < 255 then semi = semi + 1 end
        local r, g, b = pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)
        if r == 0 and g == 0 and b == 0 then blk = blk + 1 end
        -- Detektor hijau neon menyilaukan (seperti #72e521 / #70e820)
        if g >= 200 and (g - b) >= 135 and (g - r) >= 55 then
          neon = neon + 1
        end
        local k = r * 65536 + g * 256 + b
        local nv = (counts[k] or 0) + 1
        counts[k] = nv
        if nv == 1 then uniq = uniq + 1 end
        if nv > top_n then top_n = nv; top_k = k end
      end
    end
  end

  local tr = math.floor(top_k / 65536) % 256
  local tg = math.floor(top_k / 256) % 256
  local tb = top_k % 256
  local neon_pct = (opaque > 0) and (neon * 100.0 / opaque) or 0.0
  local st = {
    name = fname,
    w = img.width,
    h = img.height,
    colors = uniq,
    black = blk,
    semi = semi,
    neon_pct = neon_pct,
    top_hex = string.format("#%02x%02x%02x", tr, tg, tb),
  }
  IMG_MAP[fname] = img
  STATS[fname] = st
  print(string.format("AUDIT_GND %-28s %4dx%-4d colors=%4d black=%3d semi=%5d neon=%5.1f%% top=%s",
    fname, st.w, st.h, st.colors, st.black, st.semi, st.neon_pct, st.top_hex))
end

for _, fn in ipairs(ALL_FILES) do scan_file(fn) end

-- Helper copy crop 128x128 1:1 (tile berulang bila sumber < 128px, latar gelap jika transparan)
local function blit_crop_128(dst, src, sx0, sy0, dx0, dy0)
  local checker1 = pc.rgba(62, 58, 52, 255)
  local checker2 = pc.rgba(72, 68, 62, 255)
  for y = 0, 127 do
    for x = 0, 127 do
      local sy = (sy0 + y) % src.height
      local sx = (sx0 + x) % src.width
      local c = src:getPixel(sx, sy)
      local a = pc.rgbaA(c)
      if a == 255 then
        dst:drawPixel(dx0 + x, dy0 + y, c)
      elseif a > 0 then
        local bg = (((math.floor(x / 8) + math.floor(y / 8)) % 2) == 0) and checker1 or checker2
        local inv = 255 - a
        local nr = math.floor((pc.rgbaR(c) * a + pc.rgbaR(bg) * inv + 127) / 255)
        local ng = math.floor((pc.rgbaG(c) * a + pc.rgbaG(bg) * inv + 127) / 255)
        local nb = math.floor((pc.rgbaB(c) * a + pc.rgbaB(bg) * inv + 127) / 255)
        dst:drawPixel(dx0 + x, dy0 + y, pc.rgba(nr, ng, nb, 255))
      else
        local bg = (((math.floor(x / 8) + math.floor(y / 8)) % 2) == 0) and checker1 or checker2
        dst:drawPixel(dx0 + x, dy0 + y, bg)
      end
    end
  end
end

-- 21 Sel Crop 1:1 (3 baris x 7 kolom):
-- Baris 1 = 7 Tekstur Aktif Inti (dipakai 21 peta runtime)
-- Baris 2 = 7 Tekstur Kota/Desa/Pendukung
-- Baris 3 = 7 Tekstur Alam Liar (legacy gnd_*_custom)
local CELLS = {
  -- BARIS 1: AKTIF RUNTIME (21 PETA)
  { file = "gnd_kakademi_custom.png",   label = "KAKADEMI (8B)",   tag = "AKTIF",  sx = 460, sy = 520 },
  { file = "lumina_tileset.png",        label = "LUMINA_TILESET",  tag = "AKTIF",  sx = 0,   sy = 0   },
  { file = "continent_biome_grass.png", label = "BIOME_GRASS (8)", tag = "AKTIF",  sx = 0,   sy = 0   },
  { file = "continent_biome_roads.png", label = "BIOME_ROADS (8)", tag = "AKTIF",  sx = 0,   sy = 0   },
  { file = "gnd_wild_sprout.png",       label = "WILD_SPROUT",     tag = "AKTIF",  sx = 128, sy = 128 },
  { file = "gnd_dirt.png",              label = "GND_DIRT",        tag = "AKTIF",  sx = 0,   sy = 0   },
  { file = "gnd_city_cobble.png",       label = "CITY_COBBLE",     tag = "AKTIF",  sx = 0,   sy = 0   },

  -- BARIS 2: PENDUKUNG AKTIF + KOTA/DESA LEGACY
  { file = "swamp_tileset.png",         label = "SWAMP_TILESET",   tag = "TILESET", sx = 0,   sy = 0   },
  { file = "village_paving.png",        label = "VILLAGE_PAVING",  tag = "AKTIF",   sx = 0,   sy = 0   },
  { file = "gnd_village_custom.png",    label = "GND_VILLAGE",     tag = "LEGACY",  sx = 220, sy = 220 },
  { file = "gnd_kgate_custom.png",      label = "GND_KGATE",       tag = "LEGACY",  sx = 1120,sy = 420 },
  { file = "gnd_kpasar_custom.png",     label = "GND_KPASAR",      tag = "LEGACY",  sx = 540, sy = 340 },
  { file = "gnd_kpermukiman_custom.png",label = "GND_KPERMUKIMAN", tag = "LEGACY",  sx = 420, sy = 320 },
  { file = "gnd_kbawah_custom.png",     label = "GND_KBAWAH",      tag = "LEGACY",  sx = 420, sy = 320 },

  -- BARIS 3: ALAM LIAR LEGACY (7 WILAYAH)
  { file = "gnd_forest_custom.png",     label = "GND_FOREST",      tag = "LEGACY",  sx = 320, sy = 260 },
  { file = "gnd_deepwood_custom.png",   label = "GND_DEEPWOOD",    tag = "LEGACY",  sx = 320, sy = 260 },
  { file = "gnd_river_custom.png",      label = "GND_RIVER",       tag = "LEGACY",  sx = 320, sy = 260 },
  { file = "gnd_meadow_custom.png",     label = "GND_MEADOW",      tag = "LEGACY",  sx = 320, sy = 260 },
  { file = "gnd_swamp_custom.png",      label = "GND_SWAMP",       tag = "LEGACY",  sx = 320, sy = 260 },
  { file = "gnd_snow_custom.png",       label = "GND_SNOW",        tag = "LEGACY",  sx = 320, sy = 260 },
  { file = "gnd_lake_custom.png",       label = "GND_LAKE",        tag = "LEGACY",  sx = 320, sy = 260 },
}

local cols, rows = 7, 3
local cw, ch = 128, 128
local cell_w, cell_h = 136, 166
local pad, banner_h = 10, 42
local W = pad + cols * (cell_w + pad)
local H = banner_h + pad + rows * (cell_h + pad)

local spr = Sprite(W, H, ColorMode.RGB)
local out = spr.cels[1].image
local bg_col   = pc.rgba(34, 30, 26, 255)
local hdr_bg   = pc.rgba(46, 31, 21, 255)
local gold_ln  = pc.rgba(196, 140, 62, 255)
local gold_tx  = pc.rgba(248, 214, 128, 255)
local cream_tx = pc.rgba(238, 230, 214, 255)
local card_bg  = pc.rgba(48, 43, 38, 255)
local ok_bd    = pc.rgba(116, 178, 84, 255)
local leg_bd   = pc.rgba(154, 142, 118, 255)
local warn_bd  = pc.rgba(224, 96, 72, 255)

draw_rect(out, 0, 0, W, H, bg_col)
draw_rect(out, 0, 0, W, banner_h, hdr_bg)
draw_rect(out, 0, banner_h - 2, W, 2, gold_ln)
draw_text(out, "AUDIT HARMONI PALET & KETAJAMAN TANAH 21 WILAYAH (1:1 CROP 128X128) - LEGENDA LUMINA", 12, 8, gold_tx)
draw_text(out, "BARIS 1: 7 TEKSTUR AKTIF 21 PETA | BARIS 2: PENDUKUNG & KOTA LEGACY | BARIS 3: ALAM LIAR LEGACY | BINGKAI MERAH = NEON!", 12, 23, cream_tx)

for idx, cell in ipairs(CELLS) do
  local r = math.floor((idx - 1) / cols)
  local c = (idx - 1) % cols
  local x0 = pad + c * (cell_w + pad)
  local y0 = banner_h + pad + r * (cell_h + pad)
  local st = STATS[cell.file]

  local bd = leg_bd
  if st.neon_pct >= 10.0 then
    bd = warn_bd
  elseif cell.tag == "AKTIF" then
    bd = ok_bd
  end

  draw_rect(out, x0, y0, cell_w, cell_h, card_bg)
  draw_box(out, x0, y0, cell_w, cell_h, bd)
  draw_text(out, cell.label, x0 + 5, y0 + 5, gold_tx)
  blit_crop_128(out, IMG_MAP[cell.file], cell.sx, cell.sy, x0 + 4, y0 + 16)

  local line1 = string.format("%s | %dW", cell.tag, st.colors)
  local line2 = (st.neon_pct >= 5.0)
    and string.format("NEON %.0f%%! %s", st.neon_pct, st.top_hex)
    or string.format("SEMI:%d %s", st.semi, st.top_hex)
  draw_text(out, line1, x0 + 5, y0 + 148, cream_tx)
  draw_text(out, line2, x0 + 5, y0 + 157, (st.neon_pct >= 5.0) and warn_bd or gold_tx)
end

spr:saveCopyAs(OUT_PNG)
spr:close()
print("GROUND_HARMONY_SHEET_OK " .. tostring(W) .. "x" .. tostring(H) .. " scanned=" .. tostring(#ALL_FILES))
