-- build_biome_trees_v3.lua
-- Pembangun produksi kanopi pohon bioma Legenda Lumina V3 (0% berkas .py):
--   * 100% menyamai gaya hand-pixelled painterly cel-shaded tree_tall_sheet.png & tree_coconut_sheet.png
--   * Voting sub-piksel 3x3 anti-blur + kunci palet tajam 15–18 warna (13 daun + 5 batang asli game)
--   * Animasi 8-frame goyangan angin mulus (akar 100% terkunci, transisi tirai willow kontinu)
--   * Perbaikan kebocoran piksel oranye pada batang 4 varian tree_autumn_* (eksklusi 5 hex batang tepat)
--   * Simpan master .aseprite di tools/art/nature/ dan ekspor PNG ke godot/assets/art/nature/

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local NAT_DIR = ROOT .. "/godot/assets/art/nature"
local ASE_DIR = ROOT .. "/tools/art/nature"
local REF_DIR = ASE_DIR .. "/refs"

local function hexToRgb(hex)
  hex = hex:gsub("#", "")
  return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

local function hexToPx(hex)
  local r, g, b = hexToRgb(hex)
  return app.pixelColor.rgba(r, g, b, 255)
end

local function buildPalette(hexList)
  local out = {}
  for i, h in ipairs(hexList) do
    local r, g, b = hexToRgb(h)
    out[i] = { r = r, g = g, b = b, px = app.pixelColor.rgba(r, g, b, 255) }
  end
  return out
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

-- ============================================================
-- PALET MASTER 18 WARNA (IDENTIK DNA tree_tall & tree_coconut)
-- ============================================================
local PAL_BARK = buildPalette({
  "#252a1c", "#463123", "#54452a", "#835738", "#8c7d3b",
})

local EXACT_BARK_SET = {}
for _, c in ipairs(PAL_BARK) do EXACT_BARK_SET[c.px] = true end

local PAL_PINE = buildPalette({
  "#1a271c", "#213222", "#283e29", "#304b30", "#395937",
  "#44673f", "#507546", "#5e844e", "#6d9256", "#7ea05f",
  "#91ae69", "#a5bc75", "#b8c883",
})

local PAL_PINE_V2 = buildPalette({
  "#17241e", "#1e2f26", "#253b2f", "#2d4839", "#365643",
  "#40644d", "#4c7257", "#598161", "#68906b", "#789e74",
  "#8bad7e", "#9fbb8a", "#b3c897",
})

local PAL_SAVANNA = buildPalette({
  "#242f1c", "#2a371e", "#334221", "#3d4d25", "#4a5a29",
  "#59682d", "#687631", "#788435", "#899239", "#9ba03e",
  "#afa943", "#c3b74a", "#d5c755",
})

local PAL_SAVANNA_V2 = buildPalette({
  "#262c1a", "#2f361d", "#3a4221", "#464e25", "#555c29",
  "#656a2d", "#757731", "#868536", "#98933b", "#aaa141",
  "#bcaf47", "#cebd4f", "#e0cd5b",
})

local PAL_WILLOW = buildPalette({
  "#1e2c1b", "#25361f", "#2d4224", "#364f29", "#415d2f",
  "#4d6c35", "#5a7b3b", "#688941", "#779748", "#88a550",
  "#9ab359", "#aec164", "#c2cf72",
})

-- Palet gugur 13 nada + kulit birch perak
local RAMP_AUTUMN_AMBER = buildPalette({
  "#341914", "#452116", "#562918", "#6a331a", "#803e1c", "#964b1e",
  "#ad5a21", "#bf6924", "#d27a28", "#e09031", "#eba33c", "#f2b94e", "#f8d46c",
})

local RAMP_AUTUMN_CRIMSON = buildPalette({
  "#2e1217", "#3f171d", "#541e21", "#6b2624", "#842f26", "#9d3b28",
  "#b4482b", "#c85830", "#da6b36", "#e67f40", "#ee944d", "#f4ad60", "#f8c87c",
})

local RAMP_AUTUMN_GOLD = buildPalette({
  "#362211", "#482e15", "#5c3d18", "#734e1c", "#8c6320", "#a57925",
  "#bc902b", "#cfa531", "#e0b93b", "#eccb49", "#f3da5c", "#f8e777", "#fcf29c",
})

local RAMP_BIRCH_BARK = buildPalette({
  "#2a2824", "#5c574f", "#8f897e", "#c4beb1", "#e6e1d4",
})

local function nearestBark(r, g, b)
  local bestI, bestD = 2, 1e9
  for i = 2, #PAL_BARK do
    local c = PAL_BARK[i]
    local dr, dg, db = r - c.r, g - c.g, b - c.b
    local d = dr * dr * 1.1 + dg * dg * 1.2 + db * db
    if d < bestD then bestD = d; bestI = i end
  end
  return PAL_BARK[bestI].px
end

local function mapLeafByLum(r, g, b, pal, lumLo, lumHi)
  local lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
  local t = clamp((lum - lumLo) / math.max(0.05, lumHi - lumLo), 0.0, 0.999)
  local idx = clamp(math.floor(t * (#pal - 1)) + 2, 2, #pal)
  return pal[idx].px
end

local function keepMainComponent(img, fw, fh)
  local vis = {}
  local comps = {}
  local bestI, bestN = 0, 0
  for y = 0, fh - 1 do
    for x = 0, fw - 1 do
      local k = y * fw + x
      if (not vis[k]) and app.pixelColor.rgbaA(img:getPixel(x, y)) > 0 then
        local q = { { x, y } }
        vis[k] = true
        local h = 1
        while h <= #q do
          local cx, cy = q[h][1], q[h][2]; h = h + 1
          for dy = -1, 1 do
            for dx = -1, 1 do
              if not (dx == 0 and dy == 0) then
                local nx, ny = cx + dx, cy + dy
                if nx >= 0 and nx < fw and ny >= 0 and ny < fh then
                  local nk = ny * fw + nx
                  if (not vis[nk]) and app.pixelColor.rgbaA(img:getPixel(nx, ny)) > 0 then
                    vis[nk] = true
                    q[#q + 1] = { nx, ny }
                  end
                end
              end
            end
          end
        end
        comps[#comps + 1] = q
        if #q > bestN then bestN = #q; bestI = #comps end
      end
    end
  end
  local clearPx = app.pixelColor.rgba(0, 0, 0, 0)
  for i, comp in ipairs(comps) do
    if i ~= bestI then
      for _, pt in ipairs(comp) do img:drawPixel(pt[1], pt[2], clearPx) end
    end
  end
end

local function enforceOuterOutline(img, fw, fh, leafOutPx, barkOutPx, barkSplitFrac)
  local dirs4 = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }
  local fixes = {}
  for y = 1, fh - 2 do
    for x = 1, fw - 2 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 then
        local touchesBg = false
        for _, d in ipairs(dirs4) do
          if app.pixelColor.rgbaA(img:getPixel(x + d[1], y + d[2])) == 0 then
            touchesBg = true; break
          end
        end
        if touchesBg then
          local lum = (0.299 * app.pixelColor.rgbaR(p) + 0.587 * app.pixelColor.rgbaG(p) + 0.114 * app.pixelColor.rgbaB(p)) / 255.0
          if lum > 0.22 then
            local isBottom = (y > fh * (barkSplitFrac or 0.74))
            fixes[#fixes + 1] = { x, y, isBottom and barkOutPx or leafOutPx }
          end
        end
      end
    end
  end
  for _, ef in ipairs(fixes) do img:drawPixel(ef[1], ef[2], ef[3]) end
end

local function extractBaseFrame(srcPath, fw, fh, targetW, targetH, leafPal, opts)
  opts = opts or {}
  local lumLo = opts.lumLo or 0.17
  local lumHi = opts.lumHi or 0.64
  local rootPadBottom = opts.rootPadBottom or 2
  local extraTrunkPx = opts.extraTrunkPx or 0
  local trunkExtendYFrac = opts.trunkExtendYFrac or 0.80
  local barkSplitFrac = opts.barkSplitFrac or 0.74

  local spr = app.open(srcPath)
  if spr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat{ format = "rgb" } end
  local src = spr.cels[1].image
  local sw, sh = spr.width, spr.height

  local function isBgSample(r, g, b)
    if r > 224 and g > 224 and b > 224 then return true end
    local _, s, l = rgbToHsl(r, g, b)
    if l > 0.84 and s < 0.18 then return true end
    return false
  end

  local minx, maxx, miny, maxy = sw, 0, sh, 0
  for y = 0, sh - 1 do
    for x = 0, sw - 1 do
      local p = src:getPixel(x, y)
      if not isBgSample(app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)) then
        if x < minx then minx = x end
        if x > maxx then maxx = x end
        if y < miny then miny = y end
        if y > maxy then maxy = y end
      end
    end
  end
  local bw = maxx - minx + 1
  local bh = maxy - miny + 1
  local sc = math.min(targetW / bw, targetH / bh)
  local drawW = math.max(1, math.floor(bw * sc + 0.5))
  local drawH = math.max(1, math.floor(bh * sc + 0.5))

  local rawImg = Image(drawW, drawH, ColorMode.RGB)
  rawImg:clear()

  local offsets = { 0.25, 0.50, 0.75 }
  for ty = 0, drawH - 1 do
    local yFrac = ty / math.max(1, drawH - 1)
    for tx = 0, drawW - 1 do
      local bgCnt, outCnt, barkCnt, leafCnt = 0, 0, 0, 0
      local barkR, barkG, barkB = {}, {}, {}
      local leafR, leafG, leafB = {}, {}, {}

      for _, oy in ipairs(offsets) do
        local sy = clamp(math.floor(miny + ((ty + oy) / drawH) * bh), 0, sh - 1)
        for _, ox in ipairs(offsets) do
          local sx = clamp(math.floor(minx + ((tx + ox) / drawW) * bw), 0, sw - 1)
          local p = src:getPixel(sx, sy)
          local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
          if isBgSample(r, g, b) then
            bgCnt = bgCnt + 1
          else
            local h, s, l = rgbToHsl(r, g, b)
            if l < 0.21 or (r < 54 and g < 62 and b < 48) then
              outCnt = outCnt + 1
            else
              local isBark = (r > g + 7 and h < 48.0) or (yFrac > 0.78 and r > g + 2 and h < 54.0)
              if isBark then
                barkCnt = barkCnt + 1
                barkR[#barkR + 1] = r; barkG[#barkG + 1] = g; barkB[#barkB + 1] = b
              else
                leafCnt = leafCnt + 1
                leafR[#leafR + 1] = r; leafG[#leafG + 1] = g; leafB[#leafB + 1] = b
              end
            end
          end
        end
      end

      if bgCnt >= 5 then
        -- transparan
      elseif outCnt >= 4 or (outCnt >= 3 and (barkCnt + leafCnt) <= 2) then
        if barkCnt > leafCnt or yFrac > barkSplitFrac then
          rawImg:drawPixel(tx, ty, PAL_BARK[1].px)
        else
          rawImg:drawPixel(tx, ty, leafPal[1].px)
        end
      elseif barkCnt > leafCnt and barkCnt > 0 then
        table.sort(barkR); table.sort(barkG); table.sort(barkB)
        local m = math.floor(#barkR / 2) + 1
        rawImg:drawPixel(tx, ty, nearestBark(barkR[m], barkG[m], barkB[m]))
      elseif leafCnt > 0 then
        table.sort(leafR); table.sort(leafG); table.sort(leafB)
        local m = math.floor(#leafR / 2) + 1
        rawImg:drawPixel(tx, ty, mapLeafByLum(leafR[m], leafG[m], leafB[m], leafPal, lumLo, lumHi))
      end
    end
  end
  spr:close()

  -- Opsional: panjangkan batang secara mulus TANPA takik geser 1px agar batang kokoh alami
  local finalH = drawH + extraTrunkPx
  local workImg = Image(drawW, finalH, ColorMode.RGB)
  workImg:clear()
  if extraTrunkPx > 0 then
    local splitRow = clamp(math.floor(drawH * trunkExtendYFrac), 2, drawH - 4)
    for y = 0, splitRow do
      for x = 0, drawW - 1 do workImg:drawPixel(x, y, rawImg:getPixel(x, y)) end
    end
    -- Cari batas kiri-kanan batang mulus tepat di splitRow agar tepi batang bersih tanpa benjolan berulang
    local tL, tR = drawW, -1
    for x = 0, drawW - 1 do
      if app.pixelColor.rgbaA(rawImg:getPixel(x, splitRow)) > 0 then
        if x < tL then tL = x end
        if x > tR then tR = x end
      end
    end
    for e = 1, extraTrunkPx do
      local yDst = splitRow + e
      for x = tL, tR do
        if x == tL or x == tR then
          workImg:drawPixel(x, yDst, PAL_BARK[1].px)
        elseif x == tL + 1 then
          workImg:drawPixel(x, yDst, (e % 5 == 0) and PAL_BARK[5].px or PAL_BARK[4].px)
        elseif x == tR - 1 then
          workImg:drawPixel(x, yDst, (e % 3 == 0) and PAL_BARK[2].px or PAL_BARK[3].px)
        else
          workImg:drawPixel(x, yDst, ((e + x) % 4 == 0) and PAL_BARK[3].px or PAL_BARK[4].px)
        end
      end
    end
    for y = splitRow + 1, drawH - 1 do
      for x = 0, drawW - 1 do workImg:drawPixel(x, y + extraTrunkPx, rawImg:getPixel(x, y)) end
    end
  else
    workImg:drawImage(rawImg, Point(0, 0))
  end

  local rootSumX, rootCnt = 0, 0
  for y = math.max(0, finalH - math.max(6, math.floor(finalH * 0.14))), finalH - 1 do
    for x = 0, drawW - 1 do
      if app.pixelColor.rgbaA(workImg:getPixel(x, y)) > 0 then
        rootSumX = rootSumX + x; rootCnt = rootCnt + 1
      end
    end
  end
  local rootCx = (rootCnt > 0) and math.floor(rootSumX / rootCnt + 0.5) or math.floor(drawW * 0.5)
  local offX = clamp(math.floor(fw * 0.5) - rootCx, 2, math.max(2, fw - 2 - drawW))
  local offY = clamp(fh - rootPadBottom - finalH, 1, fh - 1)

  local out = Image(fw, fh, ColorMode.RGB)
  out:clear()
  for y = 0, finalH - 1 do
    local dy = offY + y
    if dy >= 0 and dy < fh then
      for x = 0, drawW - 1 do
        local dx = offX + x
        if dx >= 0 and dx < fw then
          local p = workImg:getPixel(x, y)
          if app.pixelColor.rgbaA(p) > 0 then out:drawPixel(dx, dy, p) end
        end
      end
    end
  end

  keepMainComponent(out, fw, fh)
  enforceOuterOutline(out, fw, fh, leafPal[1].px, PAL_BARK[1].px, barkSplitFrac)
  return out
end

local function buildAnimatedSheet(baseImg, fw, fh, leafPal, opts)
  opts = opts or {}
  local frames = 8
  local swayAmp = opts.swayAmp or 1.35
  local rootLockY = math.floor(fh * (opts.rootLockFrac or 0.78))
  local isWillow = opts.isWillow or false
  local barkSplitFrac = opts.barkSplitFrac or 0.74

  local spr = Sprite(fw * frames, fh, ColorMode.RGB)
  local sheetImg = spr.cels[1].image
  sheetImg:clear()

  for f = 0, frames - 1 do
    local frameImg = Image(fw, fh, ColorMode.RGB)
    frameImg:clear()
    local phase = (f / frames) * math.pi * 2.0

    for y = 0, fh - 1 do
      if y >= rootLockY then
        for x = 0, fw - 1 do
          local p = baseImg:getPixel(x, y)
          if app.pixelColor.rgbaA(p) > 0 then frameImg:drawPixel(x, y, p) end
        end
      else
        local hFrac = clamp(1.0 - (y / math.max(1, rootLockY)), 0.0, 1.0)
        local curve = hFrac ^ 1.35
        local crownSway = math.sin(phase - hFrac * 0.45) * swayAmp * curve
        -- Untuk willow: transisi fase tirai kontinu mulus terhadap y (0 patah/geser mendadak!)
        local tipBlend = isWillow and clamp((y - fh * 0.34) / (fh * 0.38), 0.0, 1.0) or 0.0
        local curtainSway = math.sin(phase - 0.55 + tipBlend * 0.40) * (swayAmp * 0.85) * (0.45 + 0.55 * tipBlend)

        for x = 0, fw - 1 do
          local p = baseImg:getPixel(x, y)
          if app.pixelColor.rgbaA(p) > 0 then
            local shiftF = crownSway
            if isWillow and (not EXACT_BARK_SET[p]) and tipBlend > 0.0 then
              -- Smooth blend dari pinggir batang ke sisi luar tirai
              local sideBlend = clamp((math.abs(x - fw * 0.5) - 4.0) / 8.0, 0.0, 1.0)
              local w = tipBlend * sideBlend
              shiftF = crownSway * (1.0 - w) + curtainSway * w
            end
            local dx = math.floor(shiftF + 0.5)
            local nx = clamp(x + dx, 1, fw - 2)
            frameImg:drawPixel(nx, y, p)
          end
        end
      end
    end

    if f > 0 then
      keepMainComponent(frameImg, fw, fh)
      enforceOuterOutline(frameImg, fw, fh, leafPal[1].px, PAL_BARK[1].px, barkSplitFrac)
    end
    sheetImg:drawImage(frameImg, Point(f * fw, 0))
  end

  local ucols, ucnt = {}, 0
  for y = 0, fh - 1 do
    for x = 0, fw * frames - 1 do
      local p = sheetImg:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 and not ucols[p] then ucols[p] = true; ucnt = ucnt + 1 end
    end
  end
  return spr, ucnt
end

-- ============================================================
-- 1. BANGUN 8 SPRITESHEET POHON BIOMA (PINE, SAVANNA, WILLOW)
-- ============================================================
local SPECS = {
  { name = "tree_pine_sheet",           src = REF_DIR .. "/gen_pine.jpg",       fw = 64, fh = 124, tw = 56, th = 118, pal = PAL_PINE,       opts = { lumLo = 0.17, lumHi = 0.65, swayAmp = 1.35, rootLockFrac = 0.78, barkSplitFrac = 0.74 } },
  { name = "tree_pine_v2_sheet",        src = REF_DIR .. "/gen_pine_v2.jpg",    fw = 64, fh = 124, tw = 56, th = 118, pal = PAL_PINE_V2,    opts = { lumLo = 0.17, lumHi = 0.65, swayAmp = 1.45, rootLockFrac = 0.74, barkSplitFrac = 0.70 } },
  { name = "tree_pine_young_sheet",     src = REF_DIR .. "/gen_pine.jpg",       fw = 48, fh = 92,  tw = 42, th = 86,  pal = PAL_PINE,       opts = { lumLo = 0.17, lumHi = 0.65, swayAmp = 1.05, rootLockFrac = 0.78, barkSplitFrac = 0.74 } },
  { name = "tree_savanna_oak_sheet",    src = REF_DIR .. "/gen_savanna.jpg",    fw = 80, fh = 112, tw = 76, th = 86,  pal = PAL_SAVANNA,    opts = { lumLo = 0.17, lumHi = 0.63, extraTrunkPx = 18, trunkExtendYFrac = 0.80, swayAmp = 1.25, rootLockFrac = 0.70, barkSplitFrac = 0.56 } },
  { name = "tree_savanna_oak_v2_sheet", src = REF_DIR .. "/gen_savanna_v2.jpg", fw = 80, fh = 112, tw = 76, th = 104, pal = PAL_SAVANNA_V2, opts = { lumLo = 0.17, lumHi = 0.63, swayAmp = 1.35, rootLockFrac = 0.70, barkSplitFrac = 0.60 } },
  { name = "tree_savanna_young_sheet",  src = REF_DIR .. "/gen_savanna_v2.jpg", fw = 56, fh = 84,  tw = 52, th = 78,  pal = PAL_SAVANNA,    opts = { lumLo = 0.17, lumHi = 0.63, swayAmp = 0.95, rootLockFrac = 0.72, barkSplitFrac = 0.58 } },
  { name = "tree_willow_sheet",         src = REF_DIR .. "/gen_willow.jpg",     fw = 72, fh = 116, tw = 68, th = 106, pal = PAL_WILLOW,     opts = { lumLo = 0.17, lumHi = 0.66, swayAmp = 1.30, rootLockFrac = 0.78, barkSplitFrac = 0.76, isWillow = true } },
  { name = "tree_willow_young_sheet",   src = REF_DIR .. "/gen_willow.jpg",     fw = 52, fh = 86,  tw = 48, th = 78,  pal = PAL_WILLOW,     opts = { lumLo = 0.17, lumHi = 0.66, swayAmp = 0.95, rootLockFrac = 0.78, barkSplitFrac = 0.76, isWillow = true } },
}

for _, sp in ipairs(SPECS) do
  local base = extractBaseFrame(sp.src, sp.fw, sp.fh, sp.tw, sp.th, sp.pal, sp.opts)
  local spr, ucnt = buildAnimatedSheet(base, sp.fw, sp.fh, sp.pal, sp.opts)
  saveAseAndPng(spr, sp.name)
  spr:close()
  print(string.format("SAVED %s (%dx%d, colors=%d)", sp.name, sp.fw * 8, sp.fh, ucnt))
end

-- ============================================================
-- 2. PERBAIKI 4 POHON GUGUR (0% PIKSEL ORANYE BOCOR KE BATANG!)
--    Mengecualikan 100% tepat 5 warna batang asli tree_tall (#252a1c, #463123, #54452a, #835738, #8c7d3b)
-- ============================================================
local function buildCleanAutumnTree(srcFile, outBase, leafRamp, birchBark)
  local spr = app.open(NAT_DIR .. "/" .. srcFile)
  if not spr then print("ERR open " .. srcFile); return end
  if spr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat{ format = "rgb" } end
  local nLeaf = #leafRamp
  local nBark = #RAMP_BIRCH_BARK
  local hTotal = spr.height
  for _, cel in ipairs(spr.cels) do
    local img = cel.image
    local oy = cel.position.y
    for it in img:pixels() do
      local p = it()
      if app.pixelColor.rgbaA(p) > 0 then
        local r = app.pixelColor.rgbaR(p)
        local g = app.pixelColor.rgbaG(p)
        local b = app.pixelColor.rgbaB(p)
        local h, s, l = rgbToHsl(r, g, b)
        local gy = oy + it.y
        -- Eksklusi ketat 5 warna batang asli tree_tall (termasuk #8c7d3b lumut batang!)
        local isBarkExact = EXACT_BARK_SET[p] or (gy > hTotal * 0.70) or (r > g + 6 and h < 48.0)
        if not isBarkExact then
          local t = clamp((l - 0.13) / 0.44, 0.0, 0.999)
          local idx = clamp(math.floor(t * nLeaf) + 1, 1, nLeaf)
          it(leafRamp[idx].px)
        elseif birchBark then
          local tb = clamp((l - 0.12) / 0.34, 0.0, 0.999)
          local bIdx = clamp(math.floor(tb * nBark) + 1, 1, nBark)
          it(RAMP_BIRCH_BARK[bIdx].px)
        end
      end
    end
  end
  saveAseAndPng(spr, outBase)
  spr:close()
  print("SAVED clean autumn: " .. outBase)
end

buildCleanAutumnTree("tree_tall_sheet.png",       "tree_autumn_amber_sheet",   RAMP_AUTUMN_AMBER,   false)
buildCleanAutumnTree("tree_tall_v2_sheet.png",    "tree_autumn_crimson_sheet", RAMP_AUTUMN_CRIMSON, false)
buildCleanAutumnTree("tree_tall_v3_sheet.png",    "tree_autumn_gold_sheet",    RAMP_AUTUMN_GOLD,    true)
buildCleanAutumnTree("tree_tall_young_sheet.png", "tree_autumn_young_sheet",   RAMP_AUTUMN_AMBER,   false)

print("BUILD_BIOME_TREES_V3_ALL_DONE")
