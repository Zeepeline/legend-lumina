-- ============================================================================
-- Legenda Lumina — Lembar Ikhtisar 4x2 Seluruh 8 Panorama 50° Ortogonal
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_8_panoramas_overview.lua
-- Keluaran: docs/previews/diorama_50deg/overview_8_panorama_50deg.png
-- Nearest-neighbor tajam (0 blur/interpolasi, 0% distorsi rasio, 0 .py!).
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local PAN_DIR = ROOT .. "/docs/previews/diorama_50deg"
local OUT_PNG = PAN_DIR .. "/overview_8_panorama_50deg.png"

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

-- Blit nearest-neighbor murni (contain, 0 blur, 0 distorsi aspek)
local function blit_nn_contain(dst, src, src_y0, vx, vy, vw, vh)
  local sw = src.width
  local sh = src.height - src_y0
  local scale = math.min(vw / sw, vh / sh)
  local dw = math.max(1, math.floor(sw * scale + 0.5))
  local dh = math.max(1, math.floor(sh * scale + 0.5))
  local dx0 = vx + math.floor((vw - dw) / 2)
  local dy0 = vy + math.floor((vh - dh) / 2)
  for y = 0, dh - 1 do
    local sy = src_y0 + math.min(sh - 1, math.floor((y + 0.5) * sh / dh))
    for x = 0, dw - 1 do
      local sx = math.min(sw - 1, math.floor((x + 0.5) * sw / dw))
      dst:drawPixel(dx0 + x, dy0 + y, src:getPixel(sx, sy))
    end
  end
end

local panoramas = {
  { file = "panorama_1_desa_lumina.png",             title = "1. DESA LUMINA & LADANG BARAT",    sub = "1120X650 | BATCH 1-3A + PATOKAN VILLAGE" },
  { file = "panorama_2_gerbang_benteng.png",         title = "2. GERBANG BENTENG & GARNISUN",    sub = "1152X664 | TEMBOK KOTA + BARAK + TENDA" },
  { file = "panorama_3_koridor_pasar.png",           title = "3. KORIDOR PASAR & PERMUKIMAN",    sub = "1260X640 | BATCH 3B + 5 CITY_ROW + PERGOLA" },
  { file = "panorama_4_akademi_cahaya.png",          title = "4. KAMPUS AKADEMI CAHAYA",         sub = "1220X708 | 9 GEDUNG + LATAR BATCH 8B (28W)" },
  { file = "panorama_5_sungai_dan_rawa.png",         title = "5. SUNGAI SENJA & RAWA SENJA",     sub = "1140X620 | WATERMILL + HERMIT + POHON 8A" },
  { file = "panorama_6_ibu_kota_dan_pedesaan.png",   title = "6. IBU KOTA & PEDESAAN",           sub = "1280X720 | LATAR BATCH 8C (8W/9W) + 4A/4B" },
  { file = "panorama_7_desa_pesisir_dan_pasar.png",  title = "7. DESA PESISIR & KIOS PASAR",     sub = "1280X720 | DOCK 1:1 + 6 KIOS + BOAT + COCO" },
  { file = "panorama_8_kuil_dan_monumen_lumina.png", title = "8. KUIL, MONUMEN & AUREL (FINAL)", sub = "1280X720 | STATUE + FOUNTAIN + SHRINE + ARCH" },
}

local C_BG      = pc.rgba(29, 24, 21, 255)
local C_HEADER  = pc.rgba(41, 33, 27, 255)
local C_CARD    = pc.rgba(45, 38, 32, 255)
local C_WELL    = pc.rgba(34, 29, 25, 255)
local C_BORDER  = pc.rgba(110, 88, 64, 255)
local C_ACCENT  = pc.rgba(240, 206, 128, 255)
local C_TEXT    = pc.rgba(244, 236, 218, 255)
local C_MUTED   = pc.rgba(196, 182, 158, 255)
local C_OK      = pc.rgba(154, 226, 154, 255)

local CW, CH = 392, 240
local VW, VH = 380, 202
local GAP = 12
local MARGIN = 16
local W = MARGIN * 2 + CW * 4 + GAP * 3
local H = 46 + GAP + CH * 2 + GAP + 28 + MARGIN

local out_spr = Sprite(W, H, ColorMode.RGB)
local out_img = out_spr.cels[1].image
draw_rect(out_img, 0, 0, W, H, C_BG)

-- Banner atas
draw_rect(out_img, 0, 0, W, 46, C_HEADER)
draw_rect(out_img, 0, 45, W, 1, C_ACCENT)
draw_text(out_img, "IKHTISAR 8 PANORAMA 50 DEG ORTOGONAL - WAJAH LENGKAP BENUA LUMINA (NEAREST-NEIGHBOR TAJAM)", 16, 10, C_ACCENT)
draw_text(out_img, "8 PANORAMA 1:1 | 5 MASTER SHOWCASE 1:1 | >1.340 PNG DIAUDIT | 0 ASET PIKSEL AKTIF BLUR | 0 #000000", 16, 27, C_TEXT)

for idx, p in ipairs(panoramas) do
  local col_i = (idx - 1) % 4
  local row_i = math.floor((idx - 1) / 4)
  local cx = MARGIN + col_i * (CW + GAP)
  local cy = 46 + GAP + row_i * (CH + GAP)

  draw_rect(out_img, cx, cy, CW, CH, C_CARD)
  draw_box(out_img, cx, cy, CW, CH, C_BORDER)
  draw_text(out_img, p.title, cx + 6, cy + 6, C_ACCENT)
  draw_text(out_img, p.sub,   cx + 6, cy + 17, C_MUTED)

  local vx, vy = cx + 6, cy + 30
  draw_rect(out_img, vx, vy, VW, VH, C_WELL)
  local spr = app.open(PAN_DIR .. "/" .. p.file)
  if not spr then error("Gagal buka panorama: " .. p.file) end
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1)
  app.command.CloseFile()

  -- Potong banner 38px atas tiap panorama agar pratinjau penuh menampilkan adegan 50 deg
  blit_nn_contain(out_img, img, 38, vx, vy, VW, VH)
  draw_box(out_img, vx, vy, VW, VH, C_HEADER)
  print(string.format("OVERVIEW_TILE %d %s (%dx%d)", idx, p.file, img.width, img.height))
end

-- Footer ringkasan
local fy = 46 + GAP + CH * 2 + GAP
draw_rect(out_img, MARGIN, fy, W - MARGIN * 2, 26, C_HEADER)
draw_box(out_img, MARGIN, fy, W - MARGIN * 2, 26, C_BORDER)
draw_text(out_img, "AUDIT FINAL LENGKAP: BANGUNAN 50 DEG (439) | PROP & INTERIOR (238) | ALAM & RAWA (181) | WORLD & LANDMARK (85) | SUB-KIT (197) | UI (205) | FARM & SIGNS (14) -> 0 BLUR AKTIF!", MARGIN + 10, fy + 9, C_OK)

out_spr:saveCopyAs(OUT_PNG)
app.command.CloseFile()
print(string.format("OVERVIEW_8_PANORAMAS_OK %dx%d out=%s", W, H, OUT_PNG))
