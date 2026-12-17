-- build_biome_grass_tiles.lua
-- Membangun atlas tekstur ubin rumput & bintik dekorasi khusus 8 bioma alami Benua Lumina.
-- Output:
--   Master : tools/art/ground/continent_biome_grass.aseprite (256x128 = 16x8 tiles of 16x16)
--   Ekspor : godot/assets/art/ground/continent_biome_grass.png
--   Uji    : tools/art/ground/preview_tiling_sheet.png (uji seamless tiling 6x4 per bioma untuk self-review)
-- Layout tiap baris y = 0..7 (sesuai ContinentGeography.LAND_BIOME_ORDER):
--   0: grassland      1: flower_meadow  2: woodland       3: autumn_woods
--   4: pine_highlands 5: golden_steppe  6: river_valley   7: wetland
-- Kolom 0..3 : 4 variasi ubin dasar rumput 16x16 (opaque, seamless, tenang ala Sprout/Lumina)
-- Kolom 4..11: 8 variasi dekorasi/bintik lantai 16x16 (transparan, overlay GroundDeco)

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local LUMINA_TS = ROOT .. "/godot/assets/art/ground/lumina_tileset.png"
local ASE_OUT = ROOT .. "/tools/art/ground/continent_biome_grass.aseprite"
local PNG_OUT = ROOT .. "/godot/assets/art/ground/continent_biome_grass.png"
local PREVIEW_OUT = ROOT .. "/tools/art/ground/preview_tiling_sheet.png"

local function px(hex, alpha)
  hex = hex:gsub("#", "")
  local r = tonumber(hex:sub(1, 2), 16)
  local g = tonumber(hex:sub(3, 4), 16)
  local b = tonumber(hex:sub(5, 6), 16)
  return app.pixelColor.rgba(r, g, b, alpha or 255)
end

-- Hash 2D deterministik bebas artefak baris/kolom (pakai fract(sin(...)))
local function hash2d(x, y, s)
  local v = math.sin(x * 12.9898 + y * 78.233 + s * 37.719) * 43758.5453
  return v - math.floor(v)
end

local function put(img, ox, oy, x, y, c)
  if x >= 0 and x < 16 and y >= 0 and y < 16 then
    img:drawPixel(ox + x, oy + y, c)
  end
end

local function putWrap(img, ox, oy, x, y, c)
  local wx = ((x % 16) + 16) % 16
  local wy = ((y % 16) + 16) % 16
  img:drawPixel(ox + wx, oy + wy, c)
end

-- Isi bidang dasar polos murni (meniru ketenangan lumina_tileset.png baris 0)
local function fillSolid(img, ox, oy, baseC)
  for y = 0, 15 do
    for x = 0, 15 do
      img:drawPixel(ox + x, oy + y, baseC)
    end
  end
end

-- Goresan rumput mikro super lembut (seperti goresan halus 2-3px di lumina_tileset.png)
local function drawSoftStroke(img, ox, oy, x, y, c, dx, dy)
  putWrap(img, ox, oy, x, y, c)
  putWrap(img, ox, oy, x + (dx or 1), y + (dy or 0), c)
end

-- Bantalan lembut organik 3x2 / 4x2 (untuk lumut hutan, semanggi, atau hamparan rawa)
local function drawSoftPatch(img, ox, oy, x, y, shC, hiC)
  putWrap(img, ox, oy, x, y, shC)
  putWrap(img, ox, oy, x + 1, y, shC)
  putWrap(img, ox, oy, x + 2, y, shC)
  putWrap(img, ox, oy, x + 1, y + 1, shC)
  if hiC then
    putWrap(img, ox, oy, x, y - 1, hiC)
    putWrap(img, ox, oy, x + 1, y - 1, hiC)
  end
end

-- Jambul rumput V halus menyatu dengan warna dasar (untuk base tile, rendah kontras!)
local function drawSubtleTuft(img, ox, oy, x, y, midC, hiC)
  putWrap(img, ox, oy, x - 1, y - 1, hiC)
  putWrap(img, ox, oy, x + 1, y - 1, hiC)
  putWrap(img, ox, oy, x, y, midC)
  putWrap(img, ox, oy, x - 1, y, midC)
end

-- Sapuan angin diagonal lembut (untuk sabana)
local function drawSoftWind(img, ox, oy, x, y, shC, hiC, len)
  len = len or 3
  for i = 0, len - 1 do
    putWrap(img, ox, oy, x + i, y - math.floor(i * 0.6), (i == len - 1) and hiC or shC)
  end
end

-- Motif jambul rumput V klasik (gaya lumina_tileset.png — untuk GroundDeco & aksen ringan)
local function drawTuftV(img, ox, oy, x, y, darkC, midC, hiC)
  put(img, ox, oy, x - 1, y - 1, midC)
  put(img, ox, oy, x + 1, y - 1, hiC)
  put(img, ox, oy, x, y, darkC)
  put(img, ox, oy, x - 1, y, darkC)
  put(img, ox, oy, x + 1, y, midC)
end

-- Motif semanggi 3 daun mungil
local function drawClover(img, ox, oy, x, y, darkC, midC, hiC)
  put(img, ox, oy, x, y - 1, hiC)
  put(img, ox, oy, x - 1, y, midC)
  put(img, ox, oy, x + 1, y, midC)
  put(img, ox, oy, x, y, darkC)
end

-- Motif bunga mini 3x3 rapi
local function drawMiniFlower(img, ox, oy, x, y, petalC, centerC, leafC)
  if leafC then
    put(img, ox, oy, x - 1, y + 1, leafC)
    put(img, ox, oy, x + 1, y + 1, leafC)
    put(img, ox, oy, x, y + 2, leafC)
  end
  put(img, ox, oy, x, y - 1, petalC)
  put(img, ox, oy, x - 1, y, petalC)
  put(img, ox, oy, x + 1, y, petalC)
  put(img, ox, oy, x, y + 1, petalC)
  put(img, ox, oy, x, y, centerC)
end

-- Motif helai rumput miring tertiup angin (sabana overlay)
local function drawWindBlade(img, ox, oy, x, y, darkC, midC, hiC)
  put(img, ox, oy, x, y + 1, darkC)
  put(img, ox, oy, x + 1, y, midC)
  put(img, ox, oy, x + 2, y - 1, hiC)
end

-- Motif daun gugur kecil 3x3 miring
local function drawAutumnLeaf(img, ox, oy, x, y, darkC, midC, hiC)
  put(img, ox, oy, x, y, hiC)
  put(img, ox, oy, x + 1, y, midC)
  put(img, ox, oy, x - 1, y + 1, darkC)
  put(img, ox, oy, x, y + 1, midC)
  put(img, ox, oy, x, y + 2, darkC)
end

-- Motif batu kerikil bulat kecil
local function drawPebble(img, ox, oy, x, y, darkC, midC, hiC)
  put(img, ox, oy, x, y, hiC)
  put(img, ox, oy, x + 1, y, midC)
  put(img, ox, oy, x, y + 1, midC)
  put(img, ox, oy, x + 1, y + 1, darkC)
end

-- Motif jarum pinus kecil menyilang
local function drawPineNeedles(img, ox, oy, x, y, darkC, midC)
  put(img, ox, oy, x - 1, y, midC)
  put(img, ox, oy, x, y + 1, darkC)
  put(img, ox, oy, x + 1, y + 1, midC)
  put(img, ox, oy, x + 1, y - 1, darkC)
end

local spr = Sprite(256, 128, ColorMode.RGB)
local img = spr.cels[1].image

-- ============================================================
-- BARIS 0: GRASSLAND (Salin 4 ubin dasar asli lumina_tileset.png — 100% identik Desa Lumina!)
-- ============================================================
do
  local src = app.open(LUMINA_TS)
  if src then
    local simg = src.cels[1].image
    for y = 0, 15 do
      for x = 0, 63 do
        img:drawPixel(x, y, simg:getPixel(x, y))
      end
    end
    src:close()
  end
  local gD, gM, gH = px("#4b712f"), px("#608a36"), px("#96c052")
  local fW, fY, fC = px("#f8f2dc"), px("#f2c94c"), px("#e09828")
  drawTuftV(img, 64, 0, 4, 6, gD, gM, gH); drawTuftV(img, 64, 0, 11, 12, gD, gM, gH)
  drawClover(img, 80, 0, 4, 5, gD, gM, gH); drawClover(img, 80, 0, 11, 10, gD, gM, gH); drawClover(img, 80, 0, 6, 13, gD, gM, gH)
  drawMiniFlower(img, 96, 0, 5, 6, fW, fY, gD); drawMiniFlower(img, 96, 0, 11, 11, fW, fY, gD)
  drawMiniFlower(img, 112, 0, 10, 5, fY, fC, gD); drawTuftV(img, 112, 0, 4, 11, gD, gM, gH)
  drawTuftV(img, 128, 0, 8, 8, gD, gM, gH); drawClover(img, 128, 0, 3, 12, gD, gM, gH)
  drawClover(img, 144, 0, 5, 9, gD, gM, gH); drawClover(img, 144, 0, 12, 4, gD, gM, gH)
  drawTuftV(img, 160, 0, 6, 10, gD, gM, gH); put(img, 160, 0, 11, 5, fW); put(img, 160, 0, 11, 6, gD)
  drawWindBlade(img, 176, 0, 3, 7, gD, gM, gH); drawWindBlade(img, 176, 0, 10, 12, gD, gM, gH)
end

-- ============================================================
-- BARIS 1: FLOWER_MEADOW (Padang Bunga & Herba — rumput cerah segar, semanggi lembut)
-- ============================================================
do
  local y0 = 16
  local base, sh, hi = px("#84b24e"), px("#78a544"), px("#91be58")
  local accD, accM, accH = px("#527e30"), px("#68983b"), px("#a3cc63")
  local fBlue, fPink, fGold, fWhite, fCore = px("#74b8ec"), px("#f296b6"), px("#f5ce4e"), px("#f9f6ea"), px("#e8a02a")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      -- Variasi tenang dengan semanggi lembut & sedikit sorot mentari
      drawSoftStroke(img, ox, y0, 3, 4, hi, 1, 0)
      drawSoftStroke(img, ox, y0, 10, 12, hi, 1, 0)
      drawSoftPatch(img, ox, y0, 8, 6, sh, nil)
      drawClover(img, ox, y0, 4, 11, sh, accM, hi)
    elseif v == 1 then
      drawSoftStroke(img, ox, y0, 11, 3, hi, 1, 0)
      drawSoftPatch(img, ox, y0, 3, 9, sh, hi)
      drawSubtleTuft(img, ox, y0, 11, 10, accM, hi)
      -- Variasi 1: rumpun semanggi + jambul halus
      drawClover(img, ox, y0, 5, 5, sh, accM, hi)
    elseif v == 2 then
      drawSoftStroke(img, ox, y0, 2, 13, hi, 1, 0)
      drawSoftStroke(img, ox, y0, 9, 4, sh, 1, 0)
      drawClover(img, ox, y0, 11, 8, sh, accM, hi)
      drawSoftPatch(img, ox, y0, 4, 4, sh, nil)
    else
      drawSoftStroke(img, ox, y0, 6, 2, hi, 1, 0)
      drawSoftStroke(img, ox, y0, 12, 13, sh, 1, 0)
      drawClover(img, ox, y0, 4, 6, sh, accM, hi)
      drawSubtleTuft(img, ox, y0, 10, 11, accM, hi)
    end
  end
  -- 8 dekorasi penuh bunga liar berwarna-warni & semanggi
  drawMiniFlower(img, 64, y0, 4, 5, fBlue, fCore, accD); drawMiniFlower(img, 64, y0, 11, 11, fWhite, fGold, accD)
  drawMiniFlower(img, 80, y0, 5, 10, fPink, fCore, accD); drawMiniFlower(img, 80, y0, 11, 5, fGold, fCore, accD)
  drawMiniFlower(img, 96, y0, 8, 6, fBlue, fWhite, accD); drawClover(img, 96, y0, 3, 12, accD, accM, accH); drawClover(img, 96, y0, 12, 12, accD, accM, accH)
  drawMiniFlower(img, 112, y0, 4, 4, fWhite, fGold, accD); drawMiniFlower(img, 112, y0, 10, 9, fPink, fCore, accD); drawMiniFlower(img, 112, y0, 5, 13, fGold, fCore, accD)
  drawClover(img, 128, y0, 4, 6, accD, accM, accH); drawClover(img, 128, y0, 10, 4, accD, accM, accH); drawClover(img, 128, y0, 8, 11, accD, accM, accH)
  drawMiniFlower(img, 144, y0, 11, 6, fPink, fWhite, accD); drawTuftV(img, 144, y0, 4, 11, accD, accM, accH)
  drawMiniFlower(img, 160, y0, 5, 7, fGold, fCore, accD); drawMiniFlower(img, 160, y0, 12, 12, fBlue, fCore, accD)
  drawTuftV(img, 176, y0, 5, 6, accD, accM, accH); drawMiniFlower(img, 176, y0, 11, 10, fWhite, fCore, accD)
end

-- ============================================================
-- BARIS 2: WOODLAND (Rimba Hutan Lebat — bantalan lumut teduh organik tanpa garis)
-- ============================================================
do
  local y0 = 32
  local base, sh, hi = px("#517c3c"), px("#477034"), px("#5c8844")
  local accD, accM, accH = px("#315324"), px("#40662e"), px("#6c984d")
  local twigD, twigM = px("#4d3826"), px("#6b4f35")
  local mushCap, mushStem = px("#9e7248"), px("#dfd1b4")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      -- Bantalan lumut lembut menyebar
      drawSoftPatch(img, ox, y0, 3, 5, sh, hi)
      drawSoftPatch(img, ox, y0, 10, 11, sh, hi)
      drawSoftStroke(img, ox, y0, 11, 4, sh, 1, 0)
    elseif v == 1 then
      drawSoftPatch(img, ox, y0, 9, 4, sh, hi)
      drawSoftPatch(img, ox, y0, 2, 12, sh, nil)
      drawSubtleTuft(img, ox, y0, 6, 9, accM, hi)
    elseif v == 2 then
      drawSoftPatch(img, ox, y0, 5, 7, sh, hi)
      drawSoftStroke(img, ox, y0, 12, 3, hi, 1, 0)
      drawSoftStroke(img, ox, y0, 11, 13, sh, 1, 0)
      drawClover(img, ox, y0, 11, 11, accM, sh, hi)
    else
      drawSoftPatch(img, ox, y0, 12, 6, sh, hi)
      drawSoftPatch(img, ox, y0, 4, 11, sh, nil)
      drawSubtleTuft(img, ox, y0, 5, 4, accM, hi)
    end
  end
  -- 8 dekorasi lantai rimba (pakis mini, lumut tebal, ranting, jamur kayu cokelat alami)
  put(img, 64, y0, 5, 8, accD); put(img, 64, y0, 6, 7, accM); put(img, 64, y0, 7, 6, accH); put(img, 64, y0, 8, 7, accM); put(img, 64, y0, 9, 8, accD); put(img, 64, y0, 7, 8, accD); put(img, 64, y0, 7, 9, accD)
  drawClover(img, 80, y0, 4, 6, accD, accM, accH); drawClover(img, 80, y0, 10, 10, accD, accM, accH); drawClover(img, 80, y0, 12, 11, accD, accM, accH)
  for s = 0, 5 do put(img, 96, y0, 4 + s, 5 + s, (s % 2 == 0) and twigM or twigD) end
  put(img, 96, y0, 8, 7, twigM); put(img, 96, y0, 9, 6, twigD)
  put(img, 112, y0, 5, 7, mushCap); put(img, 112, y0, 6, 7, mushCap); put(img, 112, y0, 7, 7, twigD); put(img, 112, y0, 6, 6, mushCap); put(img, 112, y0, 6, 8, mushStem); put(img, 112, y0, 6, 9, twigD)
  put(img, 112, y0, 11, 11, mushCap); put(img, 112, y0, 12, 11, twigD); put(img, 112, y0, 11, 12, mushStem)
  drawTuftV(img, 128, y0, 5, 10, accD, accM, accH); drawTuftV(img, 128, y0, 11, 6, accD, accM, accH)
  drawClover(img, 144, y0, 6, 5, accD, accM, accH); drawClover(img, 144, y0, 11, 12, accD, accM, accH)
  put(img, 160, y0, 4, 8, twigM); put(img, 160, y0, 5, 9, twigD); put(img, 160, y0, 11, 6, accH); put(img, 160, y0, 12, 6, accM); put(img, 160, y0, 11, 7, accD)
  drawTuftV(img, 176, y0, 8, 9, accD, accM, accH); put(img, 176, y0, 4, 5, accH); put(img, 176, y0, 5, 5, accM)
end

-- ============================================================
-- BARIS 3: AUTUMN_WOODS (Hutan Gugur Keemasan — alas rumput zaitun-amber tenang; daun gugur cerah di GroundDeco)
-- ============================================================
do
  local y0 = 48
  local base, sh, hi = px("#96883e"), px("#887a35"), px("#a49648")
  local accD, accM, accH = px("#685c24"), px("#7d6f2d"), px("#b8a954")
  local mutedLeaf1, mutedLeaf2 = px("#b07834"), px("#9e622b")
  local oD, oM, oH = px("#8f3c1c"), px("#cc6426"), px("#ee9a3a")
  local rD, rM, rH = px("#782722"), px("#b4412c"), px("#e07440")
  local yD, yM, yH = px("#8c661c"), px("#cfa22d"), px("#f4d65a")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      drawSoftPatch(img, ox, y0, 4, 5, sh, hi)
      drawSubtleTuft(img, ox, y0, 11, 11, accM, hi)
      drawSoftStroke(img, ox, y0, 10, 3, hi, 1, 0)
    elseif v == 1 then
      drawSoftPatch(img, ox, y0, 10, 6, sh, nil)
      drawSoftStroke(img, ox, y0, 3, 12, hi, 1, 0)
      -- 1 serpih daun gugur lembut (muted) agar tidak jadi pola titik grid
      put(img, ox, y0, 5, 5, mutedLeaf1); put(img, ox, y0, 6, 5, mutedLeaf2)
    elseif v == 2 then
      drawSubtleTuft(img, ox, y0, 5, 10, accM, hi)
      drawSoftPatch(img, ox, y0, 11, 11, sh, hi)
      drawSoftStroke(img, ox, y0, 4, 3, sh, 1, 0)
    else
      drawSoftPatch(img, ox, y0, 3, 4, sh, nil)
      drawSoftPatch(img, ox, y0, 9, 12, sh, hi)
      put(img, ox, y0, 11, 5, mutedLeaf1); put(img, ox, y0, 12, 6, mutedLeaf2)
    end
  end
  -- 8 dekorasi daun gugur maple, crimson, birch emas
  drawAutumnLeaf(img, 64, y0, 4, 5, oD, oM, oH); drawAutumnLeaf(img, 64, y0, 11, 10, yD, yM, yH)
  drawAutumnLeaf(img, 80, y0, 5, 9, rD, rM, rH); drawAutumnLeaf(img, 80, y0, 11, 4, oD, oM, oH)
  drawAutumnLeaf(img, 96, y0, 4, 4, yD, yM, yH); drawAutumnLeaf(img, 96, y0, 10, 7, oD, oM, oH); drawAutumnLeaf(img, 96, y0, 6, 12, rD, rM, rH)
  drawAutumnLeaf(img, 112, y0, 8, 6, oD, oM, oH); drawTuftV(img, 112, y0, 4, 12, accD, accM, accH)
  drawAutumnLeaf(img, 128, y0, 5, 6, yD, yM, yH); drawAutumnLeaf(img, 128, y0, 11, 11, rD, rM, rH)
  drawTuftV(img, 144, y0, 6, 7, accD, accM, accH); drawAutumnLeaf(img, 144, y0, 11, 11, oD, oM, oH)
  drawAutumnLeaf(img, 160, y0, 4, 10, oD, oM, oH); drawAutumnLeaf(img, 160, y0, 9, 4, yD, yM, yH); drawAutumnLeaf(img, 160, y0, 13, 11, oD, oM, oH)
  drawAutumnLeaf(img, 176, y0, 7, 8, rD, rM, rH); put(img, 176, y0, 3, 5, oD); put(img, 176, y0, 4, 6, oD); put(img, 176, y0, 5, 7, accD)
end

-- ============================================================
-- BARIS 4: PINE_HIGHLANDS (Dataran Tinggi Pinus — 0% salju, rumput sejuk rapat; kerikil & jarum di GroundDeco)
-- ============================================================
do
  local y0 = 64
  local base, sh, hi = px("#5b8456"), px("#50774c"), px("#669060")
  local accD, accM, accH = px("#385738"), px("#476b45"), px("#7ca473")
  local ndD, ndM = px("#5b4632"), px("#785e43")
  local stD, stM, stH = px("#5e6b74"), px("#7e8d96"), px("#a3b0b8")
  local flBlue = px("#76b6e8")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      -- Helai rumput gunung pendek miring halus
      drawSoftStroke(img, ox, y0, 4, 5, sh, 1, 1)
      drawSoftStroke(img, ox, y0, 11, 11, hi, 1, -1)
      drawSubtleTuft(img, ox, y0, 10, 5, accM, hi)
    elseif v == 1 then
      drawSoftPatch(img, ox, y0, 3, 10, sh, nil)
      drawSoftStroke(img, ox, y0, 11, 4, sh, 1, 1)
      drawSoftStroke(img, ox, y0, 6, 4, hi, 1, 0)
    elseif v == 2 then
      drawSubtleTuft(img, ox, y0, 5, 6, accM, hi)
      drawSoftStroke(img, ox, y0, 12, 12, sh, -1, 1)
      drawSoftPatch(img, ox, y0, 9, 8, sh, hi)
    else
      drawSoftStroke(img, ox, y0, 3, 4, hi, 1, -1)
      drawSoftStroke(img, ox, y0, 10, 12, sh, 1, 1)
      drawSoftPatch(img, ox, y0, 6, 11, sh, nil)
      drawSubtleTuft(img, ox, y0, 12, 6, accM, hi)
    end
  end
  -- 8 dekorasi dataran tinggi (kerikil granit, jarum pinus, lumut sejuk, bunga gunung biru)
  drawPebble(img, 64, y0, 4, 6, stD, stM, stH); drawPebble(img, 64, y0, 11, 11, stD, stM, stH); put(img, 64, y0, 7, 10, stM)
  drawPineNeedles(img, 80, y0, 5, 5, ndD, ndM); drawPineNeedles(img, 80, y0, 10, 11, ndD, ndM); drawPineNeedles(img, 80, y0, 4, 12, accD, ndM)
  drawTuftV(img, 96, y0, 5, 8, accD, accM, accH); drawPebble(img, 96, y0, 11, 6, stD, stM, stH)
  drawMiniFlower(img, 112, y0, 7, 7, flBlue, px("#f6e492"), accD); drawPebble(img, 112, y0, 12, 12, stD, stM, stH)
  drawClover(img, 128, y0, 5, 6, accD, accM, accH); drawClover(img, 128, y0, 11, 11, accD, accM, accH)
  drawPebble(img, 144, y0, 6, 5, stD, stM, stH); put(img, 144, y0, 8, 6, stD); drawPineNeedles(img, 144, y0, 10, 11, ndD, ndM)
  drawTuftV(img, 160, y0, 4, 5, accD, accM, accH); drawTuftV(img, 160, y0, 10, 11, accD, accM, accH)
  drawPineNeedles(img, 176, y0, 7, 8, ndD, ndM); drawPebble(img, 176, y0, 3, 12, stD, stM, stH)
end

-- ============================================================
-- BARIS 5: GOLDEN_STEPPE (Sabana Keemasan — 0% gurun, ombak rumput diagonal lembut tertiup angin)
-- ============================================================
do
  local y0 = 80
  local base, sh, hi = px("#b0a246"), px("#a1933d"), px("#beb052")
  local accD, accM, accH = px("#796d29"), px("#948634"), px("#d4c660")
  local dryD, dryM = px("#967a47"), px("#ae9058")
  local flGold = px("#f2d04c")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      drawSoftWind(img, ox, y0, 2, 6, accM, hi, 4)
      drawSoftWind(img, ox, y0, 9, 13, sh, hi, 4)
      drawSoftStroke(img, ox, y0, 11, 4, hi, 1, -1)
    elseif v == 1 then
      drawSoftWind(img, ox, y0, 8, 5, accM, hi, 4)
      drawSoftWind(img, ox, y0, 3, 12, sh, hi, 4)
      drawSoftWind(img, ox, y0, 11, 10, sh, accM, 3)
    elseif v == 2 then
      drawSoftWind(img, ox, y0, 4, 9, accM, hi, 4)
      drawSoftWind(img, ox, y0, 10, 5, sh, hi, 3)
      drawSoftPatch(img, ox, y0, 8, 12, sh, nil)
    else
      drawSoftWind(img, ox, y0, 2, 11, sh, hi, 4)
      drawSoftWind(img, ox, y0, 6, 4, accM, hi, 4)
      drawSoftWind(img, ox, y0, 10, 10, sh, hi, 3)
    end
  end
  -- 8 dekorasi sabana (helai rumput emas tertiup angin, kerikil hangat, bunga emas sabana)
  drawWindBlade(img, 64, y0, 3, 7, accD, accM, accH); drawWindBlade(img, 64, y0, 6, 9, accD, accM, accH); drawWindBlade(img, 64, y0, 10, 12, accD, accM, accH)
  drawWindBlade(img, 80, y0, 4, 11, accD, accM, accH); drawWindBlade(img, 80, y0, 9, 6, accD, accM, accH); drawPebble(img, 80, y0, 12, 12, dryD, dryM, accH)
  drawMiniFlower(img, 96, y0, 6, 7, flGold, px("#c47c24"), accD); drawWindBlade(img, 96, y0, 11, 11, accD, accM, accH)
  drawWindBlade(img, 112, y0, 3, 5, accD, accM, accH); drawWindBlade(img, 112, y0, 6, 6, accD, accM, accH); drawWindBlade(img, 112, y0, 9, 11, accD, accM, accH); drawWindBlade(img, 112, y0, 12, 12, accD, accM, accH)
  drawPebble(img, 128, y0, 5, 6, dryD, dryM, accH); drawPebble(img, 128, y0, 10, 11, dryD, dryM, accH)
  drawTuftV(img, 144, y0, 5, 8, accD, accM, accH); drawWindBlade(img, 144, y0, 10, 11, accD, accM, accH)
  drawWindBlade(img, 160, y0, 4, 9, accD, accM, accH); drawMiniFlower(img, 160, y0, 11, 6, flGold, px("#c47c24"), accD)
  drawWindBlade(img, 176, y0, 6, 7, accD, accM, accH); drawWindBlade(img, 176, y0, 10, 10, accD, accM, accH)
end

-- ============================================================
-- BARIS 6: RIVER_VALLEY (Lembah Sungai Subur — hijau zamrud lembap segar & semanggi lembut)
-- ============================================================
do
  local y0 = 96
  local base, sh, hi = px("#639d48"), px("#57903e"), px("#71ac54")
  local accD, accM, accH = px("#3c702d"), px("#4f873a"), px("#88c264")
  local rvD, rvM, rvH = px("#5f7476"), px("#82999a"), px("#a9bdbd")
  local flBlue, fW = px("#76c2e8"), px("#f4f9f6")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      drawClover(img, ox, y0, 4, 6, sh, accM, hi)
      drawSoftPatch(img, ox, y0, 10, 11, sh, hi)
      drawSoftStroke(img, ox, y0, 11, 4, hi, 1, 0)
    elseif v == 1 then
      drawSoftPatch(img, ox, y0, 4, 11, sh, hi)
      drawSubtleTuft(img, ox, y0, 11, 6, accM, hi)
      drawSoftStroke(img, ox, y0, 3, 4, hi, 1, 0)
    elseif v == 2 then
      drawSubtleTuft(img, ox, y0, 5, 5, accM, hi)
      drawClover(img, ox, y0, 11, 11, sh, accM, hi)
      drawSoftStroke(img, ox, y0, 10, 3, sh, 1, 0)
    else
      drawSoftPatch(img, ox, y0, 3, 9, sh, nil)
      drawClover(img, ox, y0, 9, 5, sh, accM, hi)
      drawSoftStroke(img, ox, y0, 11, 13, hi, 1, 0)
    end
  end
  -- 8 dekorasi lembah sungai (semanggi subur, kerikil sungai licin, jambul zamrud, bunga biru tepi air)
  drawClover(img, 64, y0, 4, 5, accD, accM, accH); drawClover(img, 64, y0, 11, 9, accD, accM, accH); drawClover(img, 64, y0, 6, 13, accD, accM, accH)
  drawPebble(img, 80, y0, 5, 6, rvD, rvM, rvH); drawPebble(img, 80, y0, 10, 11, rvD, rvM, rvH)
  drawMiniFlower(img, 96, y0, 6, 7, flBlue, fW, accD); drawClover(img, 96, y0, 11, 12, accD, accM, accH)
  drawTuftV(img, 112, y0, 4, 7, accD, accM, accH); drawTuftV(img, 112, y0, 10, 11, accD, accM, accH)
  drawClover(img, 128, y0, 5, 10, accD, accM, accH); drawPebble(img, 128, y0, 11, 5, rvD, rvM, rvH)
  drawMiniFlower(img, 144, y0, 10, 6, fW, px("#f2cc52"), accD); drawTuftV(img, 144, y0, 4, 11, accD, accM, accH)
  drawTuftV(img, 160, y0, 7, 8, accD, accM, accH); drawClover(img, 160, y0, 12, 4, accD, accM, accH)
  drawPebble(img, 176, y0, 4, 11, rvD, rvM, rvH); drawTuftV(img, 176, y0, 10, 6, accD, accM, accH)
end

-- ============================================================
-- BARIS 7: WETLAND (Rawa & Lahan Basah — lumut basah tenang & bercak gambut halus)
-- ============================================================
do
  local y0 = 112
  local base, sh, hi = px("#667e4e"), px("#5b7245"), px("#728a58")
  local accD, accM, accH = px("#3e512f"), px("#4e643b"), px("#829965")
  local mudD, mudM = px("#524735"), px("#635742")
  local pudD, pudM, pudH = px("#3e5d54"), px("#51766b"), px("#789d90")
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, base)
    if v == 0 then
      drawSoftPatch(img, ox, y0, 3, 6, sh, hi)
      drawSoftPatch(img, ox, y0, 10, 12, sh, nil)
      drawSubtleTuft(img, ox, y0, 11, 5, accM, hi)
    elseif v == 1 then
      drawSoftPatch(img, ox, y0, 9, 4, sh, hi)
      drawSoftPatch(img, ox, y0, 3, 11, mudM, nil)
      drawSoftStroke(img, ox, y0, 12, 11, sh, 1, 0)
    elseif v == 2 then
      drawSoftPatch(img, ox, y0, 5, 8, sh, hi)
      drawSubtleTuft(img, ox, y0, 11, 5, accM, hi)
      drawSoftStroke(img, ox, y0, 3, 3, sh, 1, 0)
    else
      drawSoftPatch(img, ox, y0, 10, 7, sh, nil)
      drawSubtleTuft(img, ox, y0, 4, 11, accM, hi)
      drawSoftStroke(img, ox, y0, 5, 4, hi, 1, 0)
    end
  end
  -- 8 dekorasi rawa (genangan mikro organik, gumpalan lumut basah, ranting lapuk, alang-alang pendek)
  -- 4: genangan air mikro organik 6x4 (tepi menyatu dengan lumut)
  put(img, 64, y0, 6, 7, pudM); put(img, 64, y0, 7, 7, pudH); put(img, 64, y0, 8, 7, pudM)
  put(img, 64, y0, 5, 8, pudM); put(img, 64, y0, 6, 8, pudH); put(img, 64, y0, 7, 8, pudM); put(img, 64, y0, 8, 8, pudM); put(img, 64, y0, 9, 8, pudD)
  put(img, 64, y0, 6, 9, pudD); put(img, 64, y0, 7, 9, pudD); put(img, 64, y0, 8, 9, pudD)
  -- 5: lumut basah
  drawClover(img, 80, y0, 5, 6, accD, accM, accH); drawClover(img, 80, y0, 11, 11, accD, accM, accH)
  -- 6: ranting lapuk rawa
  put(img, 96, y0, 4, 9, mudM); put(img, 96, y0, 5, 8, mudD); put(img, 96, y0, 6, 8, mudM); put(img, 96, y0, 7, 7, mudD); put(img, 96, y0, 8, 7, mudD)
  -- 7: rumput rawa
  drawTuftV(img, 112, y0, 5, 6, accD, accM, accH); drawTuftV(img, 112, y0, 10, 11, accD, accM, accH)
  -- 8: genangan kecil kedua
  put(img, 128, y0, 6, 7, pudM); put(img, 128, y0, 7, 7, pudH); put(img, 128, y0, 8, 7, pudM)
  put(img, 128, y0, 6, 8, pudD); put(img, 128, y0, 7, 8, pudD); put(img, 128, y0, 8, 8, pudD); put(img, 128, y0, 9, 8, pudD)
  -- 9: bercak lumpur + rumput
  put(img, 144, y0, 4, 10, mudM); put(img, 144, y0, 5, 10, mudD); put(img, 144, y0, 5, 11, mudD); drawTuftV(img, 144, y0, 11, 6, accD, accM, accH)
  -- 10: lumut + ranting
  drawClover(img, 160, y0, 10, 6, accD, accM, accH); put(img, 160, y0, 4, 11, mudM); put(img, 160, y0, 5, 12, mudD)
  -- 11: alang-alang pendek rawa
  put(img, 176, y0, 6, 11, accD); put(img, 176, y0, 6, 10, accM); put(img, 176, y0, 6, 9, accH); put(img, 176, y0, 8, 11, accD); put(img, 176, y0, 8, 10, accM); put(img, 176, y0, 9, 9, accH)
end

-- Simpan master .aseprite & ekspor .png
spr:saveAs(ASE_OUT)
spr:saveCopyAs(PNG_OUT)

-- Buat lembar uji tiling 5x5 (80x80) per bioma (8 bioma dalam grid 4x2 = 320x160) untuk self-review offline!
local prev = Sprite(320, 160, ColorMode.RGB)
local pimg = prev.cels[1].image
local dens = { 0.24, 0.46, 0.28, 0.44, 0.30, 0.34, 0.30, 0.28 }
for bi = 0, 7 do
  local bx = (bi % 4) * 80
  local by = math.floor(bi / 4) * 80
  for ty = 0, 4 do
    for tx = 0, 4 do
      local v = math.floor(hash2d(tx + bi * 13, ty + bi * 7, 17) * 4) % 4
      local sx0 = v * 16
      local sy0 = bi * 16
      for py = 0, 15 do
        for px_i = 0, 15 do
          pimg:drawPixel(bx + tx * 16 + px_i, by + ty * 16 + py, img:getPixel(sx0 + px_i, sy0 + py))
        end
      end
      -- Overlay fleck organik dengan kepadatan khas per bioma
      local fk = hash2d(tx, ty, 300 + bi * 29)
      if fk < dens[bi + 1] then
        local fc = 4 + (math.floor(hash2d(tx, ty, 700 + bi * 41) * 8) % 8)
        for py = 0, 15 do
          for px_i = 0, 15 do
            local fp = img:getPixel(fc * 16 + px_i, sy0 + py)
            if app.pixelColor.rgbaA(fp) > 0 then
              pimg:drawPixel(bx + tx * 16 + px_i, by + ty * 16 + py, fp)
            end
          end
        end
      end
    end
  end
end
prev:saveCopyAs(PREVIEW_OUT)
prev:close()
spr:close()

print("BIOME_GRASS_TILES_BUILT_OK")
