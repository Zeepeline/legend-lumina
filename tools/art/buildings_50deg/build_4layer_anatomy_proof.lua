-- ============================================================================
-- Legenda Lumina — Master Proof #8A: Anatomi 4-Layer Terpisah 6 Bangunan 50°
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_4layer_anatomy_proof.lua
-- Keluaran: docs/previews/layered_4layer_anatomy_50deg_proof.png
-- 100% 1:1 exact pixel (0 resize, 0 blur, 0 .py!).
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local LAY_DIR = ROOT .. "/godot/assets/art/buildings/layered/"
local OUT_PNG = ROOT .. "/docs/previews/layered_4layer_anatomy_50deg_proof.png"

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
  ["="] = {"00000","00000","11111","00000","11111","00000","00000"},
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

local function draw_checker(img, x0, y0, w, h, c1, c2, step)
  for y = 0, h - 1 do
    local py = y0 + y
    if py >= 0 and py < img.height then
      for x = 0, w - 1 do
        local px = x0 + x
        if px >= 0 and px < img.width then
          local odd = (math.floor(x / step) + math.floor(y / step)) % 2
          img:drawPixel(px, py, (odd == 0) and c1 or c2)
        end
      end
    end
  end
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

local function blit_alpha(dst, src, dx, dy)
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

local function count_colors(img)
  local cols, nc = {}, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local px = img:getPixel(x, y)
      if pc.rgbaA(px) > 0 then
        local k = (pc.rgbaR(px) << 16) | (pc.rgbaG(px) << 8) | pc.rgbaB(px)
        if not cols[k] then cols[k] = true; nc = nc + 1 end
      end
    end
  end
  return nc
end

local function load_layer(path)
  local s = app.open(path)
  if not s then error("Gagal buka: " .. path) end
  local img = Image(s.width, s.height, ColorMode.RGB)
  img:drawSprite(s, 1)
  app.command.CloseFile()
  return img, count_colors(img)
end

local rows = {
  { id = "village_mill",     title = "1. VILLAGE_MILL (BATCH 3A - DESA PERTANIAN)" },
  { id = "wide_townhouse",   title = "2. WIDE_TOWNHOUSE (BATCH 3B - KOTA PASAR)" },
  { id = "corner_l_house",   title = "3. CORNER_L_HOUSE (BATCH 3B - SUDUT KOTA)" },
  { id = "industrial_row",   title = "4. INDUSTRIAL_ROW (BATCH 3B - KOTA BAWAH)" },
  { id = "swamp_hermit_hut", title = "5. SWAMP_HERMIT_HUT (BATCH 5B - RAWA SENJA)" },
  { id = "watermill",        title = "6. WATERMILL (BATCH 5B - SUNGAI SENJA)" },
}

-- Pra-muat semua 6 bangunan agar lebar kolom & tinggi tiap baris 100% akurat
local loaded = {}
local max_w = 0
local total_rows_h = 0
for _, r in ipairs(rows) do
  local pf, pfc = load_layer(LAY_DIR .. r.id .. "_porch_floor.png")
  local bd, bdc = load_layer(LAY_DIR .. r.id .. "_body.png")
  local fr, frc = load_layer(LAY_DIR .. r.id .. "_front_railing.png")
  local rf, rfc = load_layer(LAY_DIR .. r.id .. "_roof.png")
  local comp = Image(bd.width, bd.height, ColorMode.RGB)
  blit_alpha(comp, pf, 0, 0)
  blit_alpha(comp, bd, 0, 0)
  blit_alpha(comp, fr, 0, 0)
  blit_alpha(comp, rf, 0, 0)
  local cc = count_colors(comp)
  if bd.width > max_w then max_w = bd.width end
  local row_h = bd.height + 46
  total_rows_h = total_rows_h + row_h + 10
  table.insert(loaded, {
    id = r.id, title = r.title, w = bd.width, h = bd.height, row_h = row_h,
    cols = {
      { img = pf, n = pfc, lbl = "PORCHFLOOR" },
      { img = bd, n = bdc, lbl = "BODY" },
      { img = fr, n = frc, lbl = "FRONTRAILING" },
      { img = rf, n = rfc, lbl = "ROOF (Z=7)" },
      { img = comp, n = cc, lbl = "KOMPOSIT 1:1", is_comp = true },
    }
  })
  print(string.format("ANATOMY %-18s %dx%d pf=%dw bd=%dw fr=%dw rf=%dw comp=%dw", r.id, bd.width, bd.height, pfc, bdc, frc, rfc, cc))
end

local C_BG      = pc.rgba(29, 24, 21, 255)
local C_HEADER  = pc.rgba(41, 33, 27, 255)
local C_CARD    = pc.rgba(44, 37, 31, 255)
local C_CHK1    = pc.rgba(48, 44, 41, 255)
local C_CHK2    = pc.rgba(56, 51, 47, 255)
local C_COMP_BG = pc.rgba(58, 72, 52, 255)
local C_BORDER  = pc.rgba(108, 86, 62, 255)
local C_GOLD    = pc.rgba(242, 206, 114, 255)
local C_TEXT    = pc.rgba(244, 236, 218, 255)
local C_MUTED   = pc.rgba(196, 182, 158, 255)

local COL_W = max_w + 16
local COL_GAP = 8
local MARGIN = 16
local W = MARGIN * 2 + COL_W * 5 + COL_GAP * 4
local H = 46 + 24 + total_rows_h + 10

local out_spr = Sprite(W, H, ColorMode.RGB)
local out_img = out_spr.cels[1].image
draw_rect(out_img, 0, 0, W, H, C_BG)

-- Banner atas
draw_rect(out_img, 0, 0, W, 46, C_HEADER)
draw_rect(out_img, 0, 45, W, 1, C_GOLD)
draw_text(out_img, "MASTER PROOF #8A - ANATOMI 4-LAYER TERPISAH 6 BANGUNAN IKONIK 50 DEG (100% 1:1 EXACT PIXEL)", 16, 10, C_GOLD)
draw_text(out_img, "BUKTI ATURAN #10 AGENTS.MD: PORCHFLOOR (Z=-1) | BODY (Y-SORT) | FRONTRAILING | ROOF (Z=7 / FADE 0.32) | KOMPOSIT", 16, 27, C_TEXT)

-- Baris header kolom
local col_titles = {"KOLOM 1: PORCHFLOOR (Z=-1)", "KOLOM 2: BODY (Y-SORT)", "KOLOM 3: FRONTRAILING", "KOLOM 4: ROOF (Z=7 / FADE 0.32)", "KOLOM 5: KOMPOSIT 1:1 UTUH"}
local hy = 52
for ci = 1, 5 do
  local cx = MARGIN + (ci - 1) * (COL_W + COL_GAP)
  draw_rect(out_img, cx, hy, COL_W, 18, C_HEADER)
  draw_box(out_img, cx, hy, COL_W, 18, (ci == 5) and C_GOLD or C_BORDER)
  draw_text(out_img, col_titles[ci], cx + 8, hy + 6, (ci == 5) and C_GOLD or C_TEXT)
end

-- 6 baris bangunan
local cy = 76
for _, item in ipairs(loaded) do
  draw_rect(out_img, MARGIN, cy, W - MARGIN * 2, item.row_h, C_CARD)
  draw_box(out_img, MARGIN, cy, W - MARGIN * 2, item.row_h, C_BORDER)
  draw_text(out_img, string.format("%s  |  KANVAS %dX%d", item.title, item.w, item.h), MARGIN + 8, cy + 6, C_GOLD)

  local wy = cy + 18
  local wh = item.h + 22
  for ci = 1, 5 do
    local c = item.cols[ci]
    local cx = MARGIN + (ci - 1) * (COL_W + COL_GAP)
    if c.is_comp then
      draw_rect(out_img, cx + 4, wy, COL_W - 8, wh, C_COMP_BG)
      draw_box(out_img, cx + 4, wy, COL_W - 8, wh, C_GOLD)
    else
      draw_checker(out_img, cx + 4, wy, COL_W - 8, wh, C_CHK1, C_CHK2, 8)
      draw_box(out_img, cx + 4, wy, COL_W - 8, wh, C_HEADER)
    end
    local dx = cx + math.floor((COL_W - item.w) / 2)
    local dy = wy + 4
    blit_alpha(out_img, c.img, dx, dy)
    -- Pita label bawah terdedikasi (14 px) agar 0 piksel tangga/fondasi pernah tersentuh teks!
    draw_rect(out_img, cx + 5, wy + wh - 14, COL_W - 10, 13, C_HEADER)
    local tag = string.format("%s (%dW)", c.lbl, c.n)
    draw_text(out_img, tag, cx + 10, wy + wh - 11, c.is_comp and C_GOLD or C_MUTED)
  end
  cy = cy + item.row_h + 10
end

out_spr:saveCopyAs(OUT_PNG)
app.command.CloseFile()
print(string.format("ANATOMY_4LAYER_PROOF_OK %dx%d out=%s", W, H, OUT_PNG))
