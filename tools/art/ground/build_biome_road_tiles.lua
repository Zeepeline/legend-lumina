-- build_biome_road_tiles.lua
-- Membangun atlas tekstur jalan tanah & overlay serpih jalan khusus 8 bioma alami Benua Lumina.
-- Output:
--   Master : tools/art/ground/continent_biome_roads.aseprite (128x128 = 8x8 tiles of 16x16)
--   Ekspor : godot/assets/art/ground/continent_biome_roads.png
--   Uji    : tools/art/ground/preview_road_sheet.png (uji seamless tiling 5x5 per bioma untuk self-review)
-- Layout tiap baris y = 0..7 (sesuai ContinentGeography.LAND_BIOME_ORDER):
--   0: grassland      1: flower_meadow  2: woodland       3: autumn_woods
--   4: pine_highlands 5: golden_steppe  6: river_valley   7: wetland
-- Kolom 0..3 : 4 variasi ubin dasar jalan tanah 16x16 (opaque, seamless, tenang ala lumina_tileset.png)
-- Kolom 4..7 : 4 variasi overlay serpih/dekorasi tepi & permukaan jalan 16x16 (transparan, GroundDeco)

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local LUMINA_TS = ROOT .. "/godot/assets/art/ground/lumina_tileset.png"
local ASE_OUT = ROOT .. "/tools/art/ground/continent_biome_roads.aseprite"
local PNG_OUT = ROOT .. "/godot/assets/art/ground/continent_biome_roads.png"
local PREVIEW_OUT = ROOT .. "/tools/art/ground/preview_road_sheet.png"

local function px(hex, alpha)
  hex = hex:gsub("#", "")
  local r = tonumber(hex:sub(1, 2), 16)
  local g = tonumber(hex:sub(3, 4), 16)
  local b = tonumber(hex:sub(5, 6), 16)
  return app.pixelColor.rgba(r, g, b, alpha or 255)
end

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

local function fillSolid(img, ox, oy, c)
  for y = 0, 15 do
    for x = 0, 15 do
      img:drawPixel(ox + x, oy + y, c)
    end
  end
end

-- Bercak tanah L-shape halus ala lumina_tileset.png (cols 4..7, row 0)
local function drawDirtL(img, ox, oy, x, y, c, flipX, flipY)
  local dx = flipX and -1 or 1
  local dy = flipY and -1 or 1
  putWrap(img, ox, oy, x, y, c)
  putWrap(img, ox, oy, x + dx, y, c)
  putWrap(img, ox, oy, x, y + dy, c)
end

-- Bercak tanah 2x2 lembut
local function drawDirt2x2(img, ox, oy, x, y, c)
  putWrap(img, ox, oy, x, y, c)
  putWrap(img, ox, oy, x + 1, y, c)
  putWrap(img, ox, oy, x, y + 1, c)
  putWrap(img, ox, oy, x + 1, y + 1, c)
end

-- Kerikil kecil 2x2 ala lumina_tileset.png
local function drawRoadPebble(img, ox, oy, x, y, hiC, midC, darkC)
  put(img, ox, oy, x, y, hiC)
  put(img, ox, oy, x + 1, y, midC)
  put(img, ox, oy, x, y + 1, darkC)
  put(img, ox, oy, x + 1, y + 1, darkC)
end

-- Serpih daun gugur kecil di jalan
local function drawRoadLeaf(img, ox, oy, x, y, darkC, midC, hiC)
  put(img, ox, oy, x, y, hiC)
  put(img, ox, oy, x + 1, y, midC)
  put(img, ox, oy, x - 1, y + 1, darkC)
  put(img, ox, oy, x, y + 1, midC)
end

-- Batu pipih kerikil granit/sungai 3x2
local function drawFlatStone(img, ox, oy, x, y, hiC, midC, darkC)
  put(img, ox, oy, x, y, hiC)
  put(img, ox, oy, x + 1, y, hiC)
  put(img, ox, oy, x + 2, y, midC)
  put(img, ox, oy, x, y + 1, midC)
  put(img, ox, oy, x + 1, y + 1, darkC)
  put(img, ox, oy, x + 2, y + 1, darkC)
end

-- Helper membuat 4 base tile jalan yang tenang, bebas pengulangan grid & serasi dengan lumina_tileset.png
local function buildRoadBase4(img, y0, baseC, shC, hiC, pebH, pebM, pebD, accentFn)
  for v = 0, 3 do
    local ox = v * 16
    fillSolid(img, ox, y0, baseC)
    if v == 0 then
      drawDirtL(img, ox, y0, 2, 4, hiC, false, false)
      drawDirtL(img, ox, y0, 11, 10, shC, true, false)
      drawDirt2x2(img, ox, y0, 6, 12, shC)
      if pebM then put(img, ox, y0, 12, 4, pebM); put(img, ox, y0, 13, 4, shC) end
    elseif v == 1 then
      drawDirt2x2(img, ox, y0, 9, 3, shC)
      drawDirtL(img, ox, y0, 4, 9, hiC, false, true)
      drawDirtL(img, ox, y0, 13, 13, hiC, true, true)
    elseif v == 2 then
      drawDirtL(img, ox, y0, 6, 2, hiC, false, false)
      drawDirt2x2(img, ox, y0, 2, 11, shC)
      drawDirtL(img, ox, y0, 11, 7, shC, true, false)
      if pebM then put(img, ox, y0, 4, 6, pebM); put(img, ox, y0, 5, 6, hiC) end
    else
      drawDirtL(img, ox, y0, 12, 3, shC, true, false)
      drawDirt2x2(img, ox, y0, 5, 7, hiC)
      drawDirtL(img, ox, y0, 9, 13, shC, false, true)
    end
    if accentFn then accentFn(ox, y0, v) end
  end
end

local spr = Sprite(128, 128, ColorMode.RGB)
local img = spr.cels[1].image

-- ============================================================
-- BARIS 0: GRASSLAND (Salin 4 ubin jalan tanah asli lumina_tileset.png cols 4..7, row 0)
-- ============================================================
do
  local src = app.open(LUMINA_TS)
  if src then
    local simg = src.cels[1].image
    for y = 0, 15 do
      for x = 0, 63 do
        img:drawPixel(x, y, simg:getPixel(64 + x, y))
      end
    end
    src:close()
  end
  local pH, pM, pD = px("#d4b48a"), px("#a27c55"), px("#785838")
  local gM, gD = px("#68923a"), px("#4a6e2d")
  -- 4..7: kerikil & sedikit rumput tepi jalan desa
  drawRoadPebble(img, 64, 0, 4, 6, pH, pM, pD); drawRoadPebble(img, 64, 0, 11, 11, pH, pM, pD)
  drawFlatStone(img, 80, 0, 5, 10, pH, pM, pD); put(img, 80, 0, 11, 5, pD); put(img, 80, 0, 12, 5, pM)
  put(img, 96, 0, 4, 5, gM); put(img, 96, 0, 5, 6, gD); drawRoadPebble(img, 96, 0, 10, 11, pH, pM, pD)
  drawRoadPebble(img, 112, 0, 7, 7, pH, pM, pD); put(img, 112, 0, 12, 11, gM); put(img, 112, 0, 12, 12, gD)
end

-- ============================================================
-- BARIS 1: FLOWER_MEADOW (Jalan tanah cerah hangat + kelopak bunga jatuh)
-- ============================================================
do
  local y0 = 16
  local base, sh, hi = px("#c6a474"), px("#b59161"), px("#d4b687")
  local pH, pM, pD = px("#dfd0b0"), px("#a88b64"), px("#7d6446")
  local fP, fB, fW, fY = px("#f296b6"), px("#74b8ec"), px("#f9f6ea"), px("#f4d054")
  buildRoadBase4(img, y0, base, sh, hi, pH, pM, pD, nil)
  -- 4..7: kelopak bunga liar tertiup ke jalan & kerikil cerah
  put(img, 64, y0, 4, 5, fP); put(img, 64, y0, 5, 5, fW); put(img, 64, y0, 11, 10, fB); put(img, 64, y0, 12, 11, fW)
  drawRoadPebble(img, 80, y0, 5, 10, pH, pM, pD); put(img, 80, y0, 10, 5, fY); put(img, 80, y0, 11, 6, fW)
  put(img, 96, y0, 6, 7, fW); put(img, 96, y0, 7, 8, fP); put(img, 96, y0, 12, 4, fB); put(img, 96, y0, 4, 12, fY)
  drawFlatStone(img, 112, y0, 9, 10, pH, pM, pD); put(img, 112, y0, 4, 5, fP); put(img, 112, y0, 5, 6, fP)
end

-- ============================================================
-- BARIS 2: WOODLAND (Jalan tanah rimba cokelat gelap lembap + lumut & ranting)
-- ============================================================
do
  local y0 = 32
  local base, sh, hi = px("#8f6e49"), px("#7e5f3d"), px("#9f7e58")
  local pH, pM, pD = px("#a68d6c"), px("#745b3e"), px("#533f2b")
  local mH, mM, mD = px("#668f48"), px("#4a6e34"), px("#355225")
  local twM, twD = px("#63472d"), px("#44301e")
  buildRoadBase4(img, y0, base, sh, hi, pH, pM, pD, nil)
  -- 4..7: ranting jatuh, serpih lumut tepi jalan & kerikil gelap
  for s = 0, 4 do put(img, 64, y0, 4 + s, 6 + s, (s % 2 == 0) and twM or twD) end
  put(img, 64, y0, 8, 8, twM); put(img, 64, y0, 9, 7, twD)
  put(img, 80, y0, 4, 5, mH); put(img, 80, y0, 5, 5, mM); put(img, 80, y0, 4, 6, mD); drawRoadPebble(img, 80, y0, 11, 11, pH, pM, pD)
  drawFlatStone(img, 96, y0, 5, 8, pH, pM, pD); put(img, 96, y0, 11, 5, mM); put(img, 96, y0, 12, 6, mD)
  put(img, 112, y0, 10, 6, twM); put(img, 112, y0, 11, 7, twD); put(img, 112, y0, 12, 8, twD); put(img, 112, y0, 4, 11, mH); put(img, 112, y0, 5, 12, mD)
end

-- ============================================================
-- BARIS 3: AUTUMN_WOODS (Jalan tanah tembaga hangat + taburan daun gugur maple/birch)
-- ============================================================
do
  local y0 = 48
  local base, sh, hi = px("#aa7e4d"), px("#986e40"), px("#ba8f5e")
  local pH, pM, pD = px("#c49e72"), px("#8b653c"), px("#664829")
  local oD, oM, oH = px("#8f3c1c"), px("#cc6426"), px("#ee9a3a")
  local rD, rM, rH = px("#782722"), px("#b4412c"), px("#e07440")
  local yD, yM, yH = px("#8c661c"), px("#cfa22d"), px("#f4d65a")
  buildRoadBase4(img, y0, base, sh, hi, pH, pM, pD, nil)
  -- 4..7: daun maple oranye, merah tembaga, dan birch emas di permukaan jalan
  drawRoadLeaf(img, 64, y0, 4, 5, oD, oM, oH); drawRoadLeaf(img, 64, y0, 11, 10, yD, yM, yH)
  drawRoadLeaf(img, 80, y0, 6, 9, rD, rM, rH); drawRoadLeaf(img, 80, y0, 11, 4, oD, oM, oH)
  drawRoadLeaf(img, 96, y0, 4, 10, yD, yM, yH); drawRoadPebble(img, 96, y0, 10, 6, pH, pM, pD)
  drawRoadLeaf(img, 112, y0, 9, 8, oD, oM, oH); drawRoadLeaf(img, 112, y0, 4, 4, rD, rM, rH)
end

-- ============================================================
-- BARIS 4: PINE_HIGHLANDS (Jalur kerikil granit pegunungan sejuk — 0% salju)
-- ============================================================
do
  local y0 = 64
  local base, sh, hi = px("#988a76"), px("#877a67"), px("#a99b87")
  local stH, stM, stD = px("#adb7be"), px("#859199"), px("#5e6970")
  local ndM, ndD = px("#6f563e"), px("#503d2b")
  buildRoadBase4(img, y0, base, sh, hi, stH, stM, stD, nil)
  -- 4..7: batu kerikil granit pipih & jarum pinus di jalur berbatu
  drawFlatStone(img, 64, y0, 4, 6, stH, stM, stD); drawRoadPebble(img, 64, y0, 11, 11, stH, stM, stD)
  drawRoadPebble(img, 80, y0, 5, 5, stH, stM, stD); drawFlatStone(img, 80, y0, 9, 10, stH, stM, stD)
  put(img, 96, y0, 4, 8, ndM); put(img, 96, y0, 5, 9, ndD); put(img, 96, y0, 6, 9, ndM); drawRoadPebble(img, 96, y0, 11, 5, stH, stM, stD)
  drawFlatStone(img, 112, y0, 6, 7, stH, stM, stD); put(img, 112, y0, 12, 12, ndD); put(img, 112, y0, 11, 11, ndM)
end

-- ============================================================
-- BARIS 5: GOLDEN_STEPPE (Jalur tanah sabana hangat keemasan — 0% gurun pasir)
-- ============================================================
do
  local y0 = 80
  local base, sh, hi = px("#c5a365"), px("#b49154"), px("#d4b477")
  local pH, pM, pD = px("#dec48e"), px("#a38148"), px("#785c30")
  local grH, grM, grD = px("#d4c45c"), px("#a2943a"), px("#766a26")
  buildRoadBase4(img, y0, base, sh, hi, pH, pM, pD, nil)
  -- 4..7: helai rumput kering tertiup ke jalan & kerikil sabana
  put(img, 64, y0, 4, 7, grD); put(img, 64, y0, 5, 6, grM); put(img, 64, y0, 6, 5, grH); drawRoadPebble(img, 64, y0, 11, 11, pH, pM, pD)
  drawFlatStone(img, 80, y0, 5, 9, pH, pM, pD); put(img, 80, y0, 11, 5, grM); put(img, 80, y0, 12, 4, grH)
  put(img, 96, y0, 9, 10, grD); put(img, 96, y0, 10, 9, grM); put(img, 96, y0, 11, 8, grH); put(img, 96, y0, 4, 5, grM); put(img, 96, y0, 5, 4, grH)
  drawRoadPebble(img, 112, y0, 4, 6, pH, pM, pD); drawRoadPebble(img, 112, y0, 10, 10, pH, pM, pD)
end

-- ============================================================
-- BARIS 6: RIVER_VALLEY (Jalan tanah bantaran lembap + batu kerikil sungai licin)
-- ============================================================
do
  local y0 = 96
  local base, sh, hi = px("#a18056"), px("#8f7048"), px("#b29166")
  local rvH, rvM, rvD = px("#b0c2c2"), px("#82999a"), px("#5b7072")
  local clM, clD = px("#548c3e"), px("#3c6e2c")
  buildRoadBase4(img, y0, base, sh, hi, rvH, rvM, rvD, nil)
  -- 4..7: batu kerikil sungai bulat licin & helai semanggi pinggir jalan
  drawFlatStone(img, 64, y0, 5, 6, rvH, rvM, rvD); drawRoadPebble(img, 64, y0, 11, 11, rvH, rvM, rvD)
  drawRoadPebble(img, 80, y0, 4, 10, rvH, rvM, rvD); drawRoadPebble(img, 80, y0, 9, 5, rvH, rvM, rvD); drawRoadPebble(img, 80, y0, 11, 12, rvH, rvM, rvD)
  put(img, 96, y0, 4, 6, clM); put(img, 96, y0, 5, 6, clD); drawFlatStone(img, 96, y0, 9, 9, rvH, rvM, rvD)
  drawRoadPebble(img, 112, y0, 7, 8, rvH, rvM, rvD); put(img, 112, y0, 12, 4, clM); put(img, 112, y0, 12, 5, clD)
end

-- ============================================================
-- BARIS 7: WETLAND (Jalan setapak gambut lembap + lumut, ranting lapuk & genangan kecil)
-- ============================================================
do
  local y0 = 112
  local base, sh, hi = px("#7c6b53"), px("#6d5d47"), px("#8c7b62")
  local pH, pM, pD = px("#958872"), px("#675a47"), px("#4a4031")
  local pudH, pudM, pudD = px("#74998c"), px("#4f7469"), px("#3b5950")
  local mM, mD = px("#566e42"), px("#3e512f")
  buildRoadBase4(img, y0, base, sh, hi, pH, pM, pD, nil)
  -- 4..7: genangan kecil jalan becek, ranting lapuk, lumut tepi
  put(img, 64, y0, 6, 7, pudM); put(img, 64, y0, 7, 7, pudH); put(img, 64, y0, 8, 7, pudM)
  put(img, 64, y0, 5, 8, pudM); put(img, 64, y0, 6, 8, pudH); put(img, 64, y0, 7, 8, pudM); put(img, 64, y0, 8, 8, pudD)
  put(img, 64, y0, 6, 9, pudD); put(img, 64, y0, 7, 9, pudD)
  put(img, 80, y0, 4, 9, pM); put(img, 80, y0, 5, 8, pD); put(img, 80, y0, 6, 8, pM); put(img, 80, y0, 7, 7, pD)
  put(img, 96, y0, 4, 5, mM); put(img, 96, y0, 5, 6, mD); drawRoadPebble(img, 96, y0, 10, 11, pH, pM, pD)
  put(img, 112, y0, 5, 6, pudM); put(img, 112, y0, 6, 6, pudH); put(img, 112, y0, 7, 6, pudD); put(img, 112, y0, 6, 7, pudD)
  put(img, 112, y0, 11, 11, mM); put(img, 112, y0, 12, 11, mD)
end

-- Simpan master .aseprite & ekspor .png
spr:saveAs(ASE_OUT)
spr:saveCopyAs(PNG_OUT)

-- Buat lembar uji tiling jalan 5x5 (80x80) per bioma (grid 4x2 = 320x160) untuk self-review offline!
local prev = Sprite(320, 160, ColorMode.RGB)
local pimg = prev.cels[1].image
local dens = { 0.16, 0.22, 0.20, 0.28, 0.24, 0.20, 0.22, 0.24 }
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
      local fk = hash2d(tx, ty, 500 + bi * 31)
      if fk < dens[bi + 1] then
        local fc = 4 + (math.floor(hash2d(tx, ty, 800 + bi * 37) * 4) % 4)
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

print("BIOME_ROAD_TILES_BUILT_OK")
