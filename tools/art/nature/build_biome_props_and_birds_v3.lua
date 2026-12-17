-- build_biome_props_and_birds_v3.lua
-- Membangun 5 prop flora/batu bioma bergaya 100% organik (berbasis aset asli game)
-- + memperluas wild_birds.png dari 96x108 (6 baris) ke 96x144 (8 baris: Row 6 Camar, Row 7 Burung Rimba)
-- tanpa menggeser Row 0..5. Master .aseprite di tools/art/nature/, ekspor PNG di godot/assets/art/nature/.

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local NAT_DIR = ROOT .. "/godot/assets/art/nature"
local ASE_DIR = ROOT .. "/tools/art/nature"

local function hexToPx(hex, a)
  hex = hex:gsub("#", "")
  return app.pixelColor.rgba(
    tonumber(hex:sub(1, 2), 16),
    tonumber(hex:sub(3, 4), 16),
    tonumber(hex:sub(5, 6), 16),
    a or 255
  )
end

local function rgbToHsl(r, g, b)
  r, g, b = r / 255.0, g / 255.0, b / 255.0
  local maxc = math.max(r, g, b)
  local minc = math.min(r, g, b)
  local l = (maxc + minc) * 0.5
  local h, s = 0.0, 0.0
  if maxc ~= minc then
    local d = maxc - minc
    s = l > 0.5 and d / (2.0 - maxc - minc) or d / (maxc + minc)
    if maxc == r then h = (g - b) / d + (g < b and 6.0 or 0.0)
    elseif maxc == g then h = (b - r) / d + 2.0
    else h = (r - g) / d + 4.0 end
    h = h * 60.0
  end
  return h, s, l
end

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function saveAseAndPng(spr, baseName)
  spr:saveAs(ASE_DIR .. "/" .. baseName .. ".aseprite")
  spr:saveCopyAs(NAT_DIR .. "/" .. baseName .. ".png")
end

local function countUniqueColors(img)
  local m, n = {}, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 and not m[p] then m[p] = true; n = n + 1 end
    end
  end
  return n
end

-- ============================================================
-- 1. RUMPUT BUNGA PADANG (BLUE & PINK) — Berbasis grass_flower_spring.png (28x16)
-- ============================================================
local function buildMeadowFlower(outBase, petalDark, petalMid, petalHi, centerCol, extraBudPos, leafHueShift)
  local spr = app.open(NAT_DIR .. "/grass_flower_spring.png")
  if spr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat{ format = "rgb" } end
  local img = spr.cels[1].image

  -- Ubah warna kelopak bunga eksisting di grass_flower_spring (putih/merah muda/kuning -> palet baru)
  -- sambil menjaga 100% helai rumput kipas organik dan bayangan dasarnya!
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      local a = app.pixelColor.rgbaA(p)
      if a > 180 then
        local r = app.pixelColor.rgbaR(p)
        local g = app.pixelColor.rgbaG(p)
        local b = app.pixelColor.rgbaB(p)
        local h, s, l = rgbToHsl(r, g, b)
        local isCenter = (h >= 34.0 and h <= 50.0 and s > 0.68 and l > 0.45 and l < 0.72)
        local isFlower = (not isCenter) and ((l > 0.72 and s < 0.45) or (h > 300.0 or h < 34.0) or (r > g + 22 and b > 120))
        if isCenter then
          img:drawPixel(x, y, centerCol)
        elseif isFlower then
          if l > 0.84 then
            img:drawPixel(x, y, petalHi)
          elseif l > 0.66 then
            img:drawPixel(x, y, petalMid)
          else
            img:drawPixel(x, y, petalDark)
          end
        elseif leafHueShift and h >= 55.0 and h <= 130.0 and l > 0.22 then
          -- Sedikit segarkan hijau rumput padang bunga
          local nr = clamp(math.floor(r * 0.94), 0, 255)
          local ng = clamp(math.floor(g * 1.03), 0, 255)
          local nb = clamp(math.floor(b * 1.06), 0, 255)
          img:drawPixel(x, y, app.pixelColor.rgba(nr, ng, nb, a))
        end
      end
    end
  end

  -- Tambah 1 kuntum bunga mungil asimetris agar rumpun padang bunga terlihat lebih kaya
  if extraBudPos then
    local bx, by = extraBudPos[1], extraBudPos[2]
    img:drawPixel(bx, by - 1, petalHi)
    img:drawPixel(bx - 1, by, petalMid)
    img:drawPixel(bx + 1, by, petalMid)
    img:drawPixel(bx, by + 1, petalDark)
    img:drawPixel(bx, by, centerCol)
  end

  print(string.format("OK %s (%dx%d, colors=%d)", outBase, img.width, img.height, countUniqueColors(img)))
  saveAseAndPng(spr, outBase)
  spr:close()
end

buildMeadowFlower("grass_flower_meadow_blue",
  hexToPx("#3a6fc4"), hexToPx("#68a7f0"), hexToPx("#b2dcff"), hexToPx("#ffe46b"),
  { 14, 7 }, true)

buildMeadowFlower("grass_flower_meadow_pink",
  hexToPx("#b84776"), hexToPx("#e874a3"), hexToPx("#ffc0da"), hexToPx("#ffea7a"),
  { 13, 6 }, false)

-- ============================================================
-- 2. ILALANG SABANA EMAS — Berbasis grass_mid_spring.png (36x24)
-- ============================================================
local function buildSteppeGrass()
  local spr = app.open(NAT_DIR .. "/grass_mid_spring.png")
  if spr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat{ format = "rgb" } end
  local img = spr.cels[1].image
  local ramp = {
    hexToPx("#2b2415"), hexToPx("#46391c"), hexToPx("#665222"),
    hexToPx("#886e2a"), hexToPx("#ab8c34"), hexToPx("#cca940"),
    hexToPx("#e6c758"), hexToPx("#f5df78"),
  }
  local nR = #ramp
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      local a = app.pixelColor.rgbaA(p)
      if a > 180 then
        local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
        local lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
        local t = clamp((lum - 0.14) / 0.56, 0.0, 0.999)
        local idx = clamp(math.floor(t * nR) + 1, 1, nR)
        img:drawPixel(x, y, ramp[idx])
      elseif a > 0 then
        -- Jaga bayangan lembut dasar tetap transparan halus
        img:drawPixel(x, y, app.pixelColor.rgba(40, 34, 18, a))
      end
    end
  end
  print(string.format("OK grass_tall_steppe_gold (%dx%d, colors=%d)", img.width, img.height, countUniqueColors(img)))
  saveAseAndPng(spr, "grass_tall_steppe_gold")
  spr:close()
end
buildSteppeGrass()

-- ============================================================
-- 3. BATU GRANIT DATARAN TINGGI — Berbasis rock_grassy_crag.png (34x29)
-- ============================================================
local function buildHighlandGranite()
  local spr = app.open(NAT_DIR .. "/rock_grassy_crag.png")
  if spr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat{ format = "rgb" } end
  local img = spr.cels[1].image
  local rockRamp = {
    hexToPx("#21272e"), hexToPx("#38424d"), hexToPx("#52606e"),
    hexToPx("#6f7e8d"), hexToPx("#8d9ca9"), hexToPx("#aebbc6"),
    hexToPx("#ced8e0"),
  }
  local mossRamp = {
    hexToPx("#1b2e21"), hexToPx("#2c4c35"), hexToPx("#446e4c"),
    hexToPx("#628f64"), hexToPx("#84af7c"),
  }
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      local a = app.pixelColor.rgbaA(p)
      if a > 180 then
        local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
        local h, s, l = rgbToHsl(r, g, b)
        local lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
        if s > 0.22 and h >= 55.0 and h <= 155.0 then
          local tm = clamp((lum - 0.16) / 0.45, 0.0, 0.999)
          local mi = clamp(math.floor(tm * #mossRamp) + 1, 1, #mossRamp)
          img:drawPixel(x, y, mossRamp[mi])
        else
          local tr = clamp((lum - 0.12) / 0.68, 0.0, 0.999)
          local ri = clamp(math.floor(tr * #rockRamp) + 1, 1, #rockRamp)
          img:drawPixel(x, y, rockRamp[ri])
        end
      end
    end
  end
  print(string.format("OK rock_highland_granite (%dx%d, colors=%d)", img.width, img.height, countUniqueColors(img)))
  saveAseAndPng(spr, "rock_highland_granite")
  spr:close()
end
buildHighlandGranite()

-- ============================================================
-- 4. HAMPARAN DAUN GUGUR ORGANIK — clutter_autumn_leaves.png (64x28)
--    4 bentuk daun berbeda (maple, oval, melengkung, terlipat) + bayangan tipis 0% stempel kembar
-- ============================================================
local function buildAutumnLeavesClutter()
  local spr = Sprite(64, 28, ColorMode.RGB)
  local img = spr.cels[1].image
  img:clear()

  local palettes = {
    -- Amber
    { out = hexToPx("#472013"), dark = hexToPx("#8f3f19"), mid = hexToPx("#cc6b22"), hi = hexToPx("#f0a63a") },
    -- Crimson
    { out = hexToPx("#3e1518"), dark = hexToPx("#822923"), mid = hexToPx("#bf442c"), hi = hexToPx("#e87c44") },
    -- Gold
    { out = hexToPx("#4a3012"), dark = hexToPx("#966c1d"), mid = hexToPx("#d6a42b"), hi = hexToPx("#f5da5c") },
  }
  local shadPx = app.pixelColor.rgba(48, 28, 16, 85)

  -- 4 pola daun mikro hand-pixelled (0=kosong, 1=out/stem, 2=dark, 3=mid, 4=hi)
  local shapes = {
    -- Bentuk 1: Daun maple mini 3 cuping
    {
      "00400",
      "43430",
      "03220",
      "00100",
    },
    -- Bentuk 2: Daun oval miring kanan
    {
      "00430",
      "04320",
      "12200",
    },
    -- Bentuk 3: Daun oval miring kiri
    {
      "03400",
      "02340",
      "00221",
    },
    -- Bentuk 4: Daun melengkung kecil
    {
      "0430",
      "3221",
    },
  }

  local placements = {
    {  6, 15, 1, 1 }, { 14,  8, 2, 3 }, { 21, 19, 3, 2 },
    { 29,  6, 1, 2 }, { 34, 21, 4, 1 }, { 42, 13, 2, 1 },
    { 49,  7, 3, 3 }, { 54, 18, 1, 2 }, { 11, 22, 4, 3 },
    { 26, 13, 4, 1 }, { 45, 22, 2, 3 },
  }

  for _, pl in ipairs(placements) do
    local ox, oy, shIdx, palIdx = pl[1], pl[2], pl[3], pl[4]
    local sh = shapes[shIdx]
    local pal = palettes[palIdx]
    -- Bayangan jatuh tipis 1px di bawah daun
    for r = 1, #sh do
      local row = sh[r]
      for c = 1, #row do
        if row:sub(c, c) ~= "0" then
          local sx, sy = ox + c - 1, oy + r
          if sx >= 0 and sx < 64 and sy >= 0 and sy < 28 then
            if app.pixelColor.rgbaA(img:getPixel(sx, sy)) == 0 then
              img:drawPixel(sx, sy, shadPx)
            end
          end
        end
      end
    end
    for r = 1, #sh do
      local row = sh[r]
      for c = 1, #row do
        local ch = row:sub(c, c)
        if ch ~= "0" then
          local px = (ch == "1") and pal.out or ((ch == "2") and pal.dark or ((ch == "3") and pal.mid or pal.hi))
          local dx, dy = ox + c - 1, oy + r - 1
          if dx >= 0 and dx < 64 and dy >= 0 and dy < 28 then
            img:drawPixel(dx, dy, px)
          end
        end
      end
    end
  end

  print(string.format("OK clutter_autumn_leaves (%dx%d, colors=%d)", img.width, img.height, countUniqueColors(img)))
  saveAseAndPng(spr, "clutter_autumn_leaves")
  spr:close()
end
buildAutumnLeavesClutter()

-- ============================================================
-- 5. PERLUASAN wild_birds.png: 96x108 (6 baris) -> 96x144 (8 baris)
--    Row 0..5 DISALIN 100% UTUH PIXEL-FOR-PIXEL (Pipit, Kepodang, Cekakak, Kuntul, Merpati, Shadow)
--    Row 6 = CAMAR PESISIR (putih bersih + sayap abu-biru + paruh kuning emas)
--    Row 7 = BURUNG RIMBA (cokelat kastanye + dada krem tutul + sayap gelap)
-- ============================================================
local function expandWildBirdsSheet()
  local srcSpr = app.open(NAT_DIR .. "/wild_birds.png")
  if srcSpr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat{ format = "rgb" } end
  local src = srcSpr.cels[1].image
  local W = 96
  local cellH = 18
  local newH = cellH * 8 -- 144

  local dstSpr = Sprite(W, newH, ColorMode.RGB)
  local dst = dstSpr.cels[1].image
  dst:clear()

  -- Salin 100% utuh Row 0..5 (y = 0..107)
  local copyH = math.min(src.height, cellH * 6)
  for y = 0, copyH - 1 do
    for x = 0, W - 1 do
      dst:drawPixel(x, y, src:getPixel(x, y))
    end
  end

  -- Helper bangun baris spesies baru dari anatomi Row 4 (Merpati, y=72..89) & Row 0 (Pipit, y=0..17)
  -- sehingga proporsi, 6 pose (idle/hop/peck/flap1/flap2/flap3), & 1px outline 100% serasi!
  local function remapRowFrom(srcRowIdx, dstRowIdx, mapperFn)
    local sy0 = srcRowIdx * cellH
    local dy0 = dstRowIdx * cellH
    for ly = 0, cellH - 1 do
      for x = 0, W - 1 do
        local p = src:getPixel(x, sy0 + ly)
        local a = app.pixelColor.rgbaA(p)
        if a > 0 then
          local r = app.pixelColor.rgbaR(p)
          local g = app.pixelColor.rgbaG(p)
          local b = app.pixelColor.rgbaB(p)
          local lx = x % 16
          local col = math.floor(x / 16)
          dst:drawPixel(x, dy0 + ly, mapperFn(r, g, b, a, lx, ly, col))
        end
      end
    end
  end

  -- ROW 6: CAMAR PESISIR (berbasis siluet Merpati Row 4 yang berbadan ramping & sayap lebar!)
  local gOut   = hexToPx("#232b34")
  local gWhite = hexToPx("#f4f7fa")
  local gCream = hexToPx("#dbe4ec")
  local gWingL = hexToPx("#99adbf")
  local gWingM = hexToPx("#6a7f92")
  local gWingD = hexToPx("#445464")
  local gBeak  = hexToPx("#f0ae32")
  local gFoot  = hexToPx("#d97e38")

  remapRowFrom(4, 6, function(r, g, b, a, lx, ly, col)
    local h, s, l = rgbToHsl(r, g, b)
    if l < 0.22 then return gOut end
    -- Paruh/kaki oranye-merah pada merpati -> paruh kuning emas / kaki jingga camar
    if (h < 45.0 or h > 340.0) and s > 0.35 then
      return (ly >= 13) and gFoot or gBeak
    end
    -- Aksen leher hijau merpati -> putih cerah camar
    if h >= 100.0 and h <= 185.0 and s > 0.18 then
      return gWhite
    end
    -- Dada/kepala terang vs sayap abu-abu camar
    if l > 0.62 then
      return gWhite
    elseif l > 0.48 then
      -- Saat terbang (col >= 3) punggung sayap abu-biru, kepala/perut tetap putih
      return (ly >= 8 and lx <= 10) and gWingL or gCream
    elseif l > 0.35 then
      return gWingM
    else
      return gWingD
    end
  end)

  -- ROW 7: BURUNG RIMBA / ANIS HUTAN (berbasis siluet Pipit Row 0 yang lincah!)
  local tOut   = hexToPx("#261a14")
  local tRustH = hexToPx("#c86832")
  local tRustM = hexToPx("#9c4924")
  local tRustD = hexToPx("#6b301c")
  local tBelly = hexToPx("#ebd8b5")
  local tSpeck = hexToPx("#bfa070")
  local tBeak  = hexToPx("#e6b23e")

  remapRowFrom(0, 7, function(r, g, b, a, lx, ly, col)
    local h, s, l = rgbToHsl(r, g, b)
    if l < 0.20 then return tOut end
    -- Paruh kuning keemasan
    if lx >= 11 and ly >= 7 and ly <= 12 and s > 0.45 and l > 0.45 then
      return tBeak
    end
    -- Perut terang krem berbintik halus
    if l > 0.68 then
      return ((lx + ly) % 3 == 0 and ly >= 11) and tSpeck or tBelly
    elseif l > 0.48 then
      return tRustH
    elseif l > 0.34 then
      return tRustM
    else
      return tRustD
    end
  end)

  print(string.format("OK wild_birds (%dx%d, 8 rows, colors=%d)", dst.width, dst.height, countUniqueColors(dst)))
  saveAseAndPng(dstSpr, "wild_birds")
  dstSpr:close()
  srcSpr:close()
end
expandWildBirdsSheet()

print("BUILD_BIOME_PROPS_AND_BIRDS_V3_DONE")
