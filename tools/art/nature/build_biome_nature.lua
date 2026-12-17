-- build_biome_nature.lua (Putaran 2 - Self-Review Polish)
-- Membangun aset pohon & flora bioma alami Benua Lumina (0% gurun, 0% salju, 0% fantasi)
-- Simpan sumber .aseprite di tools/art/nature/ dan ekspor PNG ke godot/assets/art/nature/

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local SRC_DIR = ROOT .. "/godot/assets/art/nature"
local ASE_DIR = ROOT .. "/tools/art/nature"

local function hexToPx(hex)
  hex = hex:gsub("#", "")
  local r = tonumber(hex:sub(1, 2), 16)
  local g = tonumber(hex:sub(3, 4), 16)
  local b = tonumber(hex:sub(5, 6), 16)
  return app.pixelColor.rgba(r, g, b, 255)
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
    if maxc == r then
      h = (g - b) / d + (g < b and 6.0 or 0.0)
    elseif maxc == g then
      h = (b - r) / d + 2.0
    else
      h = (r - g) / d + 4.0
    end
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
  spr:saveCopyAs(SRC_DIR .. "/" .. baseName .. ".png")
  spr:close()
end

-- ============================================================
-- 1. RECOLOR POHON & SEMAK DARI MASTER PROYEK VIA HSL RAMP
--    (Cocok untuk semua varian v1/v2/v3/young tanpa tergantung exact hex!)
-- ============================================================
local function buildRampFromHex(list)
  local out = {}
  for i, h in ipairs(list) do out[i] = hexToPx(h) end
  return out
end

local RAMP_AUTUMN_AMBER = buildRampFromHex({
  "#341914", "#452116", "#562918", "#6a331a", "#803e1c", "#964b1e",
  "#ad5a21", "#bf6924", "#d27a28", "#e09031", "#eba33c", "#f2b94e", "#f8d46c",
})

local RAMP_AUTUMN_CRIMSON = buildRampFromHex({
  "#2e1217", "#3f171d", "#541e21", "#6b2624", "#842f26", "#9d3b28",
  "#b4482b", "#c85830", "#da6b36", "#e67f40", "#ee944d", "#f4ad60", "#f8c87c",
})

local RAMP_AUTUMN_GOLD = buildRampFromHex({
  "#362211", "#482e15", "#5c3d18", "#734e1c", "#8c6320", "#a57925",
  "#bc902b", "#cfa531", "#e0b93b", "#eccb49", "#f3da5c", "#f8e777", "#fcf29c",
})

local RAMP_BIRCH_BARK = buildRampFromHex({
  "#32302c", "#686259", "#9b9589", "#cdc7ba", "#e8e4d8",
})

local function buildHslRecoloredSprite(srcFile, outBase, leafRamp, birchBark)
  local spr = app.open(SRC_DIR .. "/" .. srcFile)
  if not spr then
    print("ERROR: gagal membuka " .. srcFile)
    return
  end
  if spr.colorMode ~= ColorMode.RGB then
    app.command.ChangePixelFormat{ format = "rgb" }
  end
  local nLeaf = #leafRamp
  local nBark = #RAMP_BIRCH_BARK
  local hTotal = spr.height
  for _, cel in ipairs(spr.cels) do
    local img = cel.image
    local ox = cel.position.x
    local oy = cel.position.y
    for it in img:pixels() do
      local p = it()
      if app.pixelColor.rgbaA(p) > 0 then
        local r = app.pixelColor.rgbaR(p)
        local g = app.pixelColor.rgbaG(p)
        local b = app.pixelColor.rgbaB(p)
        local h, s, l = rgbToHsl(r, g, b)
        local gy = oy + it.y
        -- Daun hijau/kuning-hijau: hue 50..165 dan cukup hijau (g >= r*0.86)
        local isLeaf = (h >= 50.0 and h <= 165.0 and g >= r * 0.85) or (l < 0.17 and gy < hTotal * 0.72 and g >= r)
        if isLeaf then
          -- Petakan luminance daun asli (sekitar 0.14..0.56) ke 13-nada ramp tajam
          local t = clamp((l - 0.13) / 0.44, 0.0, 0.999)
          local idx = clamp(math.floor(t * nLeaf) + 1, 1, nLeaf)
          it(leafRamp[idx])
        elseif birchBark then
          -- Batang birch perak-putih bercorak guratan gelap
          local tb = clamp((l - 0.12) / 0.34, 0.0, 0.999)
          local bIdx = clamp(math.floor(tb * nBark) + 1, 1, nBark)
          it(RAMP_BIRCH_BARK[bIdx])
        end
      end
    end
  end
  saveAseAndPng(spr, outBase)
  print("OK hsl recolor: " .. outBase)
end

buildHslRecoloredSprite("tree_tall_sheet.png", "tree_autumn_amber_sheet", RAMP_AUTUMN_AMBER, false)
buildHslRecoloredSprite("tree_tall_v2_sheet.png", "tree_autumn_crimson_sheet", RAMP_AUTUMN_CRIMSON, false)
buildHslRecoloredSprite("tree_tall_v3_sheet.png", "tree_autumn_gold_sheet", RAMP_AUTUMN_GOLD, true)
buildHslRecoloredSprite("tree_tall_young_sheet.png", "tree_autumn_young_sheet", RAMP_AUTUMN_AMBER, false)
buildHslRecoloredSprite("bush_green.png", "bush_autumn", RAMP_AUTUMN_AMBER, false)

-- ============================================================
-- HELPER GAMBAR PIXEL ART PROCEDURAL DETERMINISTIK
-- ============================================================
local function hash2(x, y, seed)
  local n = (x * 374761393 + y * 668265263 + seed * 1442695041) % 2147483647
  n = ((n * 1103515245 + 12345) % 2147483647)
  return (n % 10000) / 10000.0
end

local function createSheet(fw, fh, frames)
  local spr = Sprite(fw * frames, fh, ColorMode.RGB)
  local img = spr.cels[1].image
  return spr, img
end

local function applyOutline(img, ox, fw, fh, outPx, trunkYCutoff, trunkOutPx)
  local toPaint = {}
  for y = 0, fh - 1 do
    for x = 0, fw - 1 do
      local gx = ox + x
      if app.pixelColor.rgbaA(img:getPixel(gx, y)) == 0 then
        local touch = false
        if x > 0 and app.pixelColor.rgbaA(img:getPixel(gx - 1, y)) > 0 then touch = true
        elseif x < fw - 1 and app.pixelColor.rgbaA(img:getPixel(gx + 1, y)) > 0 then touch = true
        elseif y > 0 and app.pixelColor.rgbaA(img:getPixel(gx, y - 1)) > 0 then touch = true
        elseif y < fh - 1 and app.pixelColor.rgbaA(img:getPixel(gx, y + 1)) > 0 then touch = true
        end
        if touch then
          local c = (trunkYCutoff and y >= trunkYCutoff and trunkOutPx) and trunkOutPx or outPx
          toPaint[#toPaint + 1] = { gx, y, c }
        end
      end
    end
  end
  for _, pt in ipairs(toPaint) do
    img:drawPixel(pt[1], pt[2], pt[3])
  end
end

local BARK_OUT = hexToPx("#252a1c")
local BARK_DARK = hexToPx("#463123")
local BARK_MID = hexToPx("#5e4229")
local BARK_LIGHT = hexToPx("#835738")

-- Helper menggambar lingkaran kecil bersih (tanpa noise) dengan batas frame
local function fillDisk(img, ox, fw, fh, cx, cy, rx, ry, col)
  local x0 = math.max(2, math.floor(cx - rx))
  local x1 = math.min(fw - 3, math.ceil(cx + rx))
  local y0 = math.max(2, math.floor(cy - ry))
  local y1 = math.min(fh - 3, math.ceil(cy + ry))
  local invRx = 1.0 / math.max(0.5, rx)
  local invRy = 1.0 / math.max(0.5, ry)
  for y = y0, y1 do
    local dy = (y - cy) * invRy
    local dy2 = dy * dy
    for x = x0, x1 do
      local dx = (x - cx) * invRx
      if dx * dx + dy2 <= 1.0 then
        img:drawPixel(ox + x, y, col)
      end
    end
  end
end

-- Helper menggambar segmen garis tebal organik (untuk batang & cabang terlihat di sela daun)
local function drawBranchCurve(img, ox, fw, fh, x0, y0, cx, cy, x1, y1, rStart, rEnd)
  local steps = math.max(12, math.ceil(math.abs(x1 - x0) + math.abs(y1 - y0)) * 2)
  for s = 0, steps do
    local t = s / steps
    local omt = 1.0 - t
    local px = omt * omt * x0 + 2.0 * omt * t * cx + t * t * x1
    local py = omt * omt * y0 + 2.0 * omt * t * cy + t * t * y1
    local rad = rStart + (rEnd - rStart) * t
    local ri = math.max(0, math.floor(rad + 0.5))
    for dy = -ri, ri do
      for dx = -ri, ri do
        if dx * dx + dy * dy <= (rad + 0.35) * (rad + 0.35) then
          local gx = math.floor(px + dx + 0.5)
          local gy = math.floor(py + dy + 0.5)
          if gx >= 2 and gx <= fw - 3 and gy >= 2 and gy <= fh - 3 then
            local col = (dx < 0 or (ri == 0 and dy <= 0)) and BARK_LIGHT or (dx == 0 and BARK_MID or BARK_DARK)
            img:drawPixel(ox + gx, gy, col)
          end
        end
      end
    end
  end
end

-- Batang ramping elegan & 4 akar cakar tajam — DNA identik tree_tall_sheet & tree_coconut_sheet
local function drawAuthenticTrunk(img, ox, fw, fh, cx, topY, rootY, halfW, curveFn, branches)
  -- Batang utama ramping (lebar isi ~4-5px seperti tall tree & kelapa)
  for y = topY, rootY - 3 do
    local t = (y - topY) / math.max(1, (rootY - 3) - topY)
    local flare = t > 0.78 and ((t - 0.78) / 0.22) * 1.45 or 0.0
    local w = halfW * (0.76 + 0.24 * t) + flare
    local bend = curveFn and curveFn(t) or 0.0
    local centerX = cx + bend
    local xStart = math.floor(centerX - w + 0.5)
    local xEnd = math.floor(centerX + w + 0.5)
    for x = xStart, xEnd do
      if x >= 2 and x <= fw - 3 then
        local rel = (x - centerX) / math.max(1.0, w)
        local px = BARK_MID
        if rel <= -0.22 then
          px = BARK_LIGHT
        elseif rel >= 0.25 then
          px = BARK_DARK
        end
        -- Guratan kulit kayu halus teratur (tanpa noise acak)
        if ((y % 7 == 0 or y % 7 == 1) and rel > -0.15 and rel < 0.25) then
          px = BARK_DARK
        elseif (y % 9 == 4 and rel < -0.10) then
          px = BARK_LIGHT
        end
        img:drawPixel(ox + x, y, px)
      end
    end
  end

  -- 4 akar cakar runcing menjalar di tanah (persis pangkal akar tree_tall & tree_coconut)
  local roots = {
    { dx = -1.0, spread = halfW * 3.1 + 2.5, len = 8, yOff = 0 },
    { dx = -0.35, spread = halfW * 1.7 + 1.0, len = 6, yOff = 1 },
    { dx =  0.35, spread = halfW * 1.7 + 1.0, len = 6, yOff = 1 },
    { dx =  1.0, spread = halfW * 3.1 + 2.5, len = 8, yOff = 0 },
  }
  for _, rt in ipairs(roots) do
    local baseBend = curveFn and curveFn(1.0) or 0.0
    for s = 0, rt.len do
      local st = s / rt.len
      local rx = math.floor(cx + baseBend + rt.dx * st * rt.spread + 0.5)
      local ry = math.floor(rootY - 5 + st * (5 + rt.yOff) + 0.5)
      local rw = st < 0.45 and 1 or 0
      for d = -rw, rw do
        if rx + d >= 2 and rx + d <= fw - 3 and ry >= 2 and ry <= fh - 2 then
          local px = (d < 0 or (rt.dx < 0 and st < 0.6)) and BARK_LIGHT or (rt.dx > 0 and BARK_DARK or BARK_MID)
          img:drawPixel(ox + rx + d, ry, px)
        end
      end
    end
  end

  -- Cabang-cabang dahan organik (terlihat di celah kanopi!)
  if branches then
    for _, br in ipairs(branches) do
      drawBranchCurve(img, ox, fw, fh, br[1], br[2], br[3], br[4], br[5], br[6], br[7], br[8])
    end
  end
end

-- ============================================================
-- EKSTRAKTOR KLASTER DAUN HAND-PIXELLED ASLI DARI tree_tall_sheet.png
-- (100% DNA piksel daun asli game: bertekstur kelopak, tepi bergerigi organik,
--  pencahayaan kiri-atas autentik, 0% balon licin, 0% noise acak!)
-- ============================================================
local REF_TALL_SPR = app.open(SRC_DIR .. "/tree_tall_sheet.png")
if REF_TALL_SPR.colorMode ~= ColorMode.RGB then
  app.command.ChangePixelFormat{ format = "rgb" }
end
local REF_TALL_IMG = REF_TALL_SPR.cels[1].image
local REF_FW = 64

-- Ekstrak klaster daun murni dengan masker elips lembut (0% tepi kotak datar terpotong!)
local function extractLeafStamp(frameIdx, x0, y0, x1, y1, keepDarkEdge)
  local w = x1 - x0 + 1
  local h = y1 - y0 + 1
  local rx = w * 0.50
  local ry = h * 0.50
  local pts = {}
  local ox = (frameIdx % 8) * REF_FW
  for ly = 0, h - 1 do
    local dy = (ly - ry + 0.5) / math.max(1.0, ry)
    for lx = 0, w - 1 do
      local dx = (lx - rx + 0.5) / math.max(1.0, rx)
      -- Masker elips bergerigi tipis di tepi potong agar 0% garis datar terpotong pisau
      local ang = math.atan(dy, dx)
      local edgeAllowance = 1.0 + math.sin(ang * 7.0) * 0.06
      if dx * dx + dy * dy <= edgeAllowance * edgeAllowance then
        local p = REF_TALL_IMG:getPixel(ox + x0 + lx, y0 + ly)
        if app.pixelColor.rgbaA(p) > 0 then
          local r = app.pixelColor.rgbaR(p)
          local g = app.pixelColor.rgbaG(p)
          local b = app.pixelColor.rgbaB(p)
          local hh, ss, ll = rgbToHsl(r, g, b)
          local isBark = (r > g + 8) or (hh < 46.0 and ss > 0.14)
          local isVeryDarkOutline = (ll < 0.155)
          if (not isBark) and (keepDarkEdge or not isVeryDarkOutline) then
            local lum = clamp((ll - 0.15) / 0.42, 0.0, 0.999)
            pts[#pts + 1] = { lx - w * 0.5, ly - h * 0.5, lum }
          end
        end
      end
    end
  end
  return { w = w, h = h, pts = pts }
end

-- Tutup lubang piksel mikro (1x1 maupun 2x1 px terjepit di dalam massa daun) agar 0 titik hitam aneh!
local function fillPinholes(buf, fw, fh, fillCol)
  for pass = 1, 3 do
    local fixes = {}
    for y = 2, fh - 3 do
      for x = 2, fw - 3 do
        if app.pixelColor.rgbaA(buf:getPixel(x, y)) == 0 then
          local l = app.pixelColor.rgbaA(buf:getPixel(x - 1, y)) > 0
          local r = app.pixelColor.rgbaA(buf:getPixel(x + 1, y)) > 0
          local u = app.pixelColor.rgbaA(buf:getPixel(x, y - 1)) > 0
          local d = app.pixelColor.rgbaA(buf:getPixel(x, y + 1)) > 0
          local nb = (l and 1 or 0) + (r and 1 or 0) + (u and 1 or 0) + (d and 1 or 0)
          -- Cek juga apakah terjepit penuh pada radius 2 px (celah 2x1 internal daun)
          local l2 = x > 2 and app.pixelColor.rgbaA(buf:getPixel(x - 2, y)) > 0
          local r2 = x < fw - 3 and app.pixelColor.rgbaA(buf:getPixel(x + 2, y)) > 0
          local u2 = y > 2 and app.pixelColor.rgbaA(buf:getPixel(x, y - 2)) > 0
          local d2 = y < fh - 3 and app.pixelColor.rgbaA(buf:getPixel(x, y + 2)) > 0
          if nb >= 3 or ((l or l2) and (r or r2) and (u or u2) and (d or d2) and nb >= 2) then
            fixes[#fixes + 1] = { x, y }
          end
        end
      end
    end
    for _, fx in ipairs(fixes) do
      buf:drawPixel(fx[1], fx[2], fillCol)
    end
  end
end

-- Tempelkan stempel klaster daun asli dengan posisi, flipX, skala, & bias cahaya
local function stampLeafCluster(buf, fw, fh, stamp, cx, cy, sx, sy, flipX, ramp, shadeShift)
  local nR = #ramp
  local sh = shadeShift or 0.0
  local ax = math.abs(sx or 1.0)
  local ay = math.abs(sy or 1.0)
  local fx = flipX and -1.0 or 1.0
  local fillW = ax > 1.08 and 1 or 0
  local fillH = ay > 1.08 and 1 or 0
  for _, pt in ipairs(stamp.pts) do
    local px = math.floor(cx + pt[1] * ax * fx + 0.5)
    local py = math.floor(cy + pt[2] * ay + 0.5)
    local lum = clamp(pt[3] + sh, 0.0, 0.999)
    -- Bila di-flip horizontal, sedikit jaga arah cahaya kiri-atas
    if flipX then
      lum = clamp(lum - (pt[1] / math.max(1.0, stamp.w)) * 0.22, 0.0, 0.999)
    end
    local idx = clamp(math.floor(lum * nR) + 1, 1, nR)
    local col = ramp[idx]
    for dy = 0, fillH do
      for dx = 0, fillW do
        local gx = px + dx
        local gy = py + dy
        if gx >= 2 and gx <= fw - 3 and gy >= 2 and gy <= fh - 3 then
          buf:drawPixel(gx, gy, col)
        end
      end
    end
  end
end

-- Jaga 100% hanya massa kanopi utama yang saling tersambung (8-connected BFS) -> mustahil ada pulau daun terlepas!
local function keepMainCanopy(buf, fw, fh)
  local vis = {}
  local comps = {}
  local bestIdx, bestSz = 0, 0
  for y = 0, fh - 1 do
    for x = 0, fw - 1 do
      local k = y * fw + x
      if (not vis[k]) and app.pixelColor.rgbaA(buf:getPixel(x, y)) > 0 then
        local q = { { x, y } }
        vis[k] = true
        local head = 1
        while head <= #q do
          local cx, cy = q[head][1], q[head][2]
          head = head + 1
          for dy = -1, 1 do
            for dx = -1, 1 do
              if not (dx == 0 and dy == 0) then
                local nx, ny = cx + dx, cy + dy
                if nx >= 0 and nx < fw and ny >= 0 and ny < fh then
                  local nk = ny * fw + nx
                  if (not vis[nk]) and app.pixelColor.rgbaA(buf:getPixel(nx, ny)) > 0 then
                    vis[nk] = true
                    q[#q + 1] = { nx, ny }
                  end
                end
              end
            end
          end
        end
        comps[#comps + 1] = q
        if #q > bestSz then
          bestSz = #q
          bestIdx = #comps
        end
      end
    end
  end
  local clearPx = app.pixelColor.rgba(0, 0, 0, 0)
  for i, comp in ipairs(comps) do
    if i ~= bestIdx then
      for _, pt in ipairs(comp) do
        buf:drawPixel(pt[1], pt[2], clearPx)
      end
    end
  end
end

-- Helper menyalin buffer kanopi ke sheet utama + tutup lubang mikro + 1 outline luar tunggal
local function commitCanopyBuffer(img, ox, fw, fh, buf, outCol, pinholeCol)
  if pinholeCol then
    fillPinholes(buf, fw, fh, pinholeCol)
  end
  if outCol then
    applyOutline(buf, 0, fw, fh, outCol, nil, nil)
  end
  for y = 0, fh - 1 do
    for x = 0, fw - 1 do
      local p = buf:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 then
        img:drawPixel(ox + x, y, p)
      end
    end
  end
end

-- ============================================================
-- 2. POHON PINUS / CEMARA DATARAN TINGGI (Gaya Tall Tree Hand-Pixelled!)
--    Siluet kerucut cemara bertingkat organik memakai klaster daun asli tree_tall
--    + ujung ranting cemara bergerigi halus, 1 outline luar tunggal, 0% balon/sosis!
-- ============================================================
local PINE_RAMP = buildRampFromHex({
  "#1e3528", "#274534", "#325842", "#416e52", "#548764", "#6da177", "#8bbb8d",
})
local PINE_RAMP_V2 = buildRampFromHex({
  "#1b2f26", "#233f33", "#2d5242", "#3b6652", "#4d7e65", "#649678", "#82b28f",
})
local PINE_OUT = hexToPx("#17241c")

-- Tambah rumbai jarum/ranting cemara bergerigi kecil di tepi bawah & samping tingkat pinus
local function addPineBoughTips(buf, fw, fh, cx, baseY, halfW, ramp, seed, litShift)
  local nR = #ramp
  local tips = math.max(5, math.floor(halfW * 0.42))
  for i = 0, tips do
    local frac = (i / tips) * 2.0 - 1.0 -- -1..+1
    local tx = math.floor(cx + frac * halfW + 0.5)
    local droop = math.floor(math.abs(frac) * 3.5 + ((i % 2 == 0) and 2 or 0))
    local ty = math.floor(baseY + droop)
    local len = 3 + ((i + seed) % 3)
    local shade = clamp(0.42 - frac * 0.24 + litShift, 0.05, 0.92)
    for s = 0, len do
      local gx = tx + (frac < -0.25 and -math.floor(s * 0.4) or (frac > 0.25 and math.floor(s * 0.4) or 0))
      local gy = ty + s
      if gx >= 2 and gx <= fw - 3 and gy >= 2 and gy <= fh - 3 then
        local t = s / math.max(1, len)
        local cIdx = clamp(math.floor(clamp(shade - t * 0.34, 0.0, 0.99) * nR) + 1, 1, nR)
        buf:drawPixel(gx, gy, ramp[cIdx])
        if s < len - 1 and gx + 1 <= fw - 3 then
          local cIdx2 = clamp(cIdx - 1, 1, nR)
          buf:drawPixel(gx + 1, gy, ramp[cIdx2])
        end
      end
    end
  end
end

local function drawPineTree(outBase, fw, fh, ramp, seed, isYoung)
  local frames = 8
  local spr, img = createSheet(fw, fh, frames)
  local cxBase = math.floor(fw / 2)
  local rootY = fh - 2
  local lean = (seed % 2 == 0) and 1.0 or -1.0

  for f = 0, frames - 1 do
    local ox = f * fw
    local phase = (f / frames) * math.pi * 2.0
    local wind = math.sin(phase) * (isYoung and 1.0 or 1.5)

    -- Ambil stempel daun asli dari frame yang sama agar tekstur ikut bernapas organik!
    local stTop   = extractLeafStamp(f, 18, 2, 46, 30, false)
    local stMidL  = extractLeafStamp(f, 7, 24, 36, 52, false)
    local stMidR  = extractLeafStamp(f, 26, 30, 56, 58, false)
    local stLowL  = extractLeafStamp(f, 5, 48, 36, 76, false)

    -- 1. Batang ramping berakar 4 cakar (persis gaya tall tree!)
    local trunkTop = isYoung and (fh - 58) or (fh - 82)
    drawAuthenticTrunk(img, ox, fw, fh, cxBase, trunkTop, rootY, isYoung and 1.9 or 2.4,
      function(t) return (1.0 - t) * (wind * 0.20 + lean * 0.5) end, nil)
    applyOutline(img, ox, fw, fh, BARK_OUT, nil, nil)

    -- 2. Kanopi cemara bertingkat dalam 1 buffer terpadu (tanpa outline internal balon!)
    local cbuf = Image(fw, fh, ColorMode.RGB)
    cbuf:clear()

    if isYoung then
      -- Tingkat 1 (terbawah lebar)
      local tx1 = cxBase + wind * 0.25
      stampLeafCluster(cbuf, fw, fh, stLowL, tx1 - 8, fh - 26, 0.72, 0.62, false, ramp, -0.14)
      stampLeafCluster(cbuf, fw, fh, stMidR, tx1 + 8, fh - 25, 0.72, 0.62, false, ramp, -0.22)
      stampLeafCluster(cbuf, fw, fh, stMidL, tx1,     fh - 28, 0.76, 0.64, false, ramp, -0.06)
      addPineBoughTips(cbuf, fw, fh, tx1, fh - 22, 16, ramp, seed + 1, -0.10)
      -- Tingkat 2
      local tx2 = cxBase + wind * 0.48
      stampLeafCluster(cbuf, fw, fh, stMidL, tx2 - 6, fh - 41, 0.66, 0.60, false, ramp, -0.04)
      stampLeafCluster(cbuf, fw, fh, stMidR, tx2 + 6, fh - 40, 0.64, 0.58, false, ramp, -0.14)
      stampLeafCluster(cbuf, fw, fh, stTop,  tx2,     fh - 43, 0.70, 0.60, false, ramp,  0.02)
      addPineBoughTips(cbuf, fw, fh, tx2, fh - 37, 13, ramp, seed + 2, -0.02)
      -- Tingkat 3
      local tx3 = cxBase + wind * 0.72
      stampLeafCluster(cbuf, fw, fh, stMidL, tx3 - 3, fh - 55, 0.54, 0.56, false, ramp,  0.04)
      stampLeafCluster(cbuf, fw, fh, stMidR, tx3 + 4, fh - 54, 0.52, 0.54, false, ramp, -0.06)
      stampLeafCluster(cbuf, fw, fh, stTop,  tx3,     fh - 57, 0.58, 0.58, false, ramp,  0.08)
      addPineBoughTips(cbuf, fw, fh, tx3, fh - 51, 9, ramp, seed + 3, 0.04)
      -- Pucuk runcing cemara organik
      local tx4 = cxBase + wind * 0.96
      stampLeafCluster(cbuf, fw, fh, stTop, tx4, fh - 70, 0.48, 0.70, (seed % 2 == 1), ramp, 0.14)
      -- 3 piksel pucuk daun paling atas
      local px = math.floor(tx4 + 0.5)
      local py = fh - 82
      if py >= 3 then
        cbuf:drawPixel(px, py, ramp[#ramp])
        cbuf:drawPixel(px, py + 1, ramp[#ramp])
        cbuf:drawPixel(px - 1, py + 2, ramp[#ramp])
        cbuf:drawPixel(px, py + 2, ramp[#ramp - 1])
        cbuf:drawPixel(px + 1, py + 2, ramp[#ramp - 2])
      end
    else
      local isAltPine = (seed % 2 == 0)
      if isAltPine then
        -- Varian v2 (seed genap): condong berlawanan arah v1, sayap kiri-kanan ditukar & di-flip
        -- agar tepi luar asli tetap menghadap keluar (0 remah melayang, 0 lubang dalam!)
        local tx1 = cxBase + wind * 0.18 + 0.6
        stampLeafCluster(cbuf, fw, fh, stMidR, tx1 - 12, fh - 31, 0.86, 0.72, true,  ramp, -0.14)
        stampLeafCluster(cbuf, fw, fh, stLowL, tx1 + 12, fh - 30, 0.88, 0.74, true,  ramp, -0.24)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx1,      fh - 34, 0.92, 0.74, true,  ramp, -0.08)
        addPineBoughTips(cbuf, fw, fh, tx1, fh - 27, 21, ramp, seed + 1, -0.12)
        -- Tingkat 2
        local tx2 = cxBase + wind * 0.34 + 0.8
        stampLeafCluster(cbuf, fw, fh, stMidR, tx2 - 10, fh - 49, 0.78, 0.68, true,  ramp, -0.06)
        stampLeafCluster(cbuf, fw, fh, stLowL, tx2 + 10, fh - 48, 0.82, 0.72, true,  ramp, -0.16)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx2 + 1,  fh - 52, 0.84, 0.72, true,  ramp, -0.02)
        addPineBoughTips(cbuf, fw, fh, tx2, fh - 45, 18, ramp, seed + 2, -0.05)
        -- Tingkat 3
        local tx3 = cxBase + wind * 0.54 + 1.0
        stampLeafCluster(cbuf, fw, fh, stMidR, tx3 - 8,  fh - 67, 0.70, 0.64, true,  ramp,  0.02)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx3 + 7,  fh - 67, 0.74, 0.68, true,  ramp, -0.10)
        stampLeafCluster(cbuf, fw, fh, stTop,  tx3,      fh - 70, 0.78, 0.68, true,  ramp,  0.05)
        addPineBoughTips(cbuf, fw, fh, tx3, fh - 63, 14, ramp, seed + 3, 0.02)
        -- Tingkat 4
        local tx4 = cxBase + wind * 0.74 + 1.2
        stampLeafCluster(cbuf, fw, fh, stMidR, tx4 - 5,  fh - 84, 0.56, 0.60, true,  ramp,  0.08)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx4 + 4,  fh - 84, 0.60, 0.62, true,  ramp, -0.04)
        stampLeafCluster(cbuf, fw, fh, stTop,  tx4,      fh - 87, 0.66, 0.66, true,  ramp,  0.10)
        addPineBoughTips(cbuf, fw, fh, tx4, fh - 80, 10, ramp, seed + 4, 0.08)
        -- Tingkat 5 (Pucuk runcing cemara berlawanan arah v1)
        local tx5 = cxBase + wind * 0.96 + 1.4
        stampLeafCluster(cbuf, fw, fh, stMidR, tx5 - 3,  fh - 95, 0.42, 0.48, true,  ramp,  0.10)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx5 + 2,  fh - 95, 0.46, 0.50, true,  ramp,  0.02)
        stampLeafCluster(cbuf, fw, fh, stTop,  tx5,      fh - 102, 0.50, 0.72, false, ramp, 0.16)
        local px = math.floor(tx5 + 0.5)
        local py = fh - 115
        if py >= 3 then
          cbuf:drawPixel(px, py, ramp[#ramp])
          cbuf:drawPixel(px, py + 1, ramp[#ramp])
          cbuf:drawPixel(px - 1, py + 2, ramp[#ramp])
          cbuf:drawPixel(px, py + 2, ramp[#ramp - 1])
          cbuf:drawPixel(px + 1, py + 2, ramp[#ramp - 2])
          cbuf:drawPixel(px - 1, py + 3, ramp[#ramp - 1])
          cbuf:drawPixel(px + 1, py + 3, ramp[#ramp - 3])
        end
        keepMainCanopy(cbuf, fw, fh)
      else
        -- Tingkat 1 (bawah lebar — gerigi cemara organik)
        local tx1 = cxBase + wind * 0.18
        stampLeafCluster(cbuf, fw, fh, stLowL, tx1 - 12, fh - 32, 0.86, 0.72, false, ramp, -0.16)
        stampLeafCluster(cbuf, fw, fh, stMidR, tx1 + 12, fh - 31, 0.86, 0.72, false, ramp, -0.24)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx1,      fh - 34, 0.90, 0.74, false, ramp, -0.08)
        addPineBoughTips(cbuf, fw, fh, tx1, fh - 27, 22, ramp, seed + 1, -0.12)
        -- Tingkat 2
        local tx2 = cxBase + wind * 0.34
        stampLeafCluster(cbuf, fw, fh, stLowL, tx2 - 10, fh - 50, 0.80, 0.70, false, ramp, -0.08)
        stampLeafCluster(cbuf, fw, fh, stMidR, tx2 + 10, fh - 49, 0.78, 0.68, false, ramp, -0.16)
        stampLeafCluster(cbuf, fw, fh, stMidL, tx2 - 1,  fh - 52, 0.82, 0.70, false, ramp, -0.02)
        addPineBoughTips(cbuf, fw, fh, tx2, fh - 45, 19, ramp, seed + 2, -0.05)
        -- Tingkat 3
        local tx3 = cxBase + wind * 0.54
        stampLeafCluster(cbuf, fw, fh, stMidL, tx3 - 7, fh - 68, 0.72, 0.66, false, ramp,  0.00)
        stampLeafCluster(cbuf, fw, fh, stMidR, tx3 + 8, fh - 67, 0.70, 0.64, false, ramp, -0.10)
        stampLeafCluster(cbuf, fw, fh, stTop,  tx3,     fh - 70, 0.74, 0.66, false, ramp,  0.05)
        addPineBoughTips(cbuf, fw, fh, tx3, fh - 63, 15, ramp, seed + 3, 0.02)
        -- Tingkat 4
        local tx4 = cxBase + wind * 0.74
        stampLeafCluster(cbuf, fw, fh, stMidL, tx4 - 4, fh - 85, 0.58, 0.62, false, ramp,  0.06)
        stampLeafCluster(cbuf, fw, fh, stMidR, tx4 + 5, fh - 84, 0.56, 0.60, false, ramp, -0.04)
        stampLeafCluster(cbuf, fw, fh, stTop,  tx4,     fh - 87, 0.62, 0.64, false, ramp,  0.10)
        addPineBoughTips(cbuf, fw, fh, tx4, fh - 80, 11, ramp, seed + 4, 0.08)
        -- Tingkat 5 (Pucuk runcing cemara bergerigi alami + bahu transisi halus)
        local tx5 = cxBase + wind * 0.96
        stampLeafCluster(cbuf, fw, fh, stMidL, tx5 - 2, fh - 96, 0.44, 0.50, false, ramp,  0.10)
        stampLeafCluster(cbuf, fw, fh, stMidR, tx5 + 3, fh - 95, 0.42, 0.48, false, ramp,  0.02)
        stampLeafCluster(cbuf, fw, fh, stTop,  tx5,     fh - 103, 0.50, 0.72, (seed % 2 == 1), ramp, 0.16)
        local px = math.floor(tx5 + 0.5)
        local py = fh - 117
        if py >= 3 then
          cbuf:drawPixel(px, py, ramp[#ramp])
          cbuf:drawPixel(px, py + 1, ramp[#ramp])
          cbuf:drawPixel(px - 1, py + 2, ramp[#ramp])
          cbuf:drawPixel(px, py + 2, ramp[#ramp - 1])
          cbuf:drawPixel(px + 1, py + 2, ramp[#ramp - 2])
          cbuf:drawPixel(px - 1, py + 3, ramp[#ramp - 1])
          cbuf:drawPixel(px + 1, py + 3, ramp[#ramp - 3])
        end
      end
    end

    commitCanopyBuffer(img, ox, fw, fh, cbuf, PINE_OUT, ramp[1])
  end

  saveAseAndPng(spr, outBase)
  print("OK pine authentic: " .. outBase)
end

drawPineTree("tree_pine_sheet", 64, 124, PINE_RAMP, 101, false)
drawPineTree("tree_pine_v2_sheet", 64, 124, PINE_RAMP_V2, 208, false)
drawPineTree("tree_pine_young_sheet", 48, 92, PINE_RAMP, 309, true)

-- ============================================================
-- 3. POHON EK / AKASIA SABANA (100% Tekstur Daun Tall Tree + Batang & 3 Cabang Terbuka!)
--    Gugus kanopi lebar ala akasia disusun dari klaster daun asli tree_tall_sheet.png
-- ============================================================
local SAVANNA_RAMP = buildRampFromHex({
  "#2f381b", "#434d22", "#5c6628", "#79802e", "#9a9c36", "#bdb843", "#dcd35a",
})
local SAVANNA_RAMP_V2 = buildRampFromHex({
  "#383319", "#50471f", "#6d5f26", "#8d7b2e", "#af9838", "#cfb446", "#e8cf62",
})
local SAVANNA_OUT = hexToPx("#252a1c")

local function drawSavannaOak(outBase, fw, fh, ramp, seed, isYoung)
  local frames = 8
  local spr, img = createSheet(fw, fh, frames)
  local cx = math.floor(fw / 2)
  local rootY = fh - 2
  local dirSign = (seed % 2 == 0) and 1.0 or -1.0

  for f = 0, frames - 1 do
    local ox = f * fw
    local phase = (f / frames) * math.pi * 2.0
    local wind = math.sin(phase) * (isYoung and 1.0 or 1.5)

    local stTop   = extractLeafStamp(f, 18, 2, 46, 30, false)
    local stMidL  = extractLeafStamp(f, 7, 24, 36, 52, false)
    local stMidR  = extractLeafStamp(f, 26, 30, 56, 58, false)
    local stLowL  = extractLeafStamp(f, 5, 48, 36, 76, false)
    local stLowR  = extractLeafStamp(f, 24, 54, 56, 82, false)

    local isAlt = (not isYoung) and (dirSign > 0)
    local splitY = isYoung and (fh - 28) or (isAlt and (fh - 40) or (fh - 38))
    local trunkCurve = function(t)
      return math.sin(t * math.pi * 0.85) * (isYoung and 2.4 or 3.6) * dirSign
    end
    local splitX = cx + trunkCurve(0.0)
    -- 3-4 cabang organik terbuka di bawah tajuk payung (mirip celah dahan tall tree!)
    local branches = isYoung and {
      { splitX, splitY + 3, splitX - 8, splitY - 6,  splitX - 15 + wind * 0.3, splitY - 15, 1.8, 0.9 },
      { splitX, splitY + 2, splitX + 1, splitY - 8,  splitX + 2  + wind * 0.3, splitY - 19, 1.6, 0.8 },
      { splitX, splitY + 3, splitX + 9, splitY - 5,  splitX + 16 + wind * 0.3, splitY - 14, 1.8, 0.9 },
    } or (isAlt and {
      { splitX, splitY + 4, splitX - 15, splitY - 6,  splitX - 25 + wind * 0.3, splitY - 18, 2.3, 1.0 },
      { splitX, splitY + 3, splitX + 3,  splitY - 13, splitX + 5  + wind * 0.3, splitY - 29, 2.0, 0.9 },
      { splitX, splitY + 4, splitX + 13, splitY - 9,  splitX + 23 + wind * 0.3, splitY - 25, 2.3, 1.0 },
      { splitX - 8 * dirSign, splitY - 6, splitX - 13 * dirSign, splitY - 14, splitX - 11 * dirSign + wind * 0.3, splitY - 23, 1.4, 0.7 },
    } or {
      { splitX, splitY + 4, splitX - 13, splitY - 8,  splitX - 24 + wind * 0.3, splitY - 22, 2.3, 1.0 },
      { splitX, splitY + 3, splitX - 2,  splitY - 12, splitX - 3  + wind * 0.3, splitY - 27, 2.0, 0.9 },
      { splitX, splitY + 4, splitX + 14, splitY - 7,  splitX + 25 + wind * 0.3, splitY - 21, 2.3, 1.0 },
      { splitX - 8 * dirSign, splitY - 6, splitX - 13 * dirSign, splitY - 14, splitX - 11 * dirSign + wind * 0.3, splitY - 24, 1.4, 0.7 },
    })

    -- 1. Kanopi belakang teduh (memberi kedalaman di balik cabang!)
    local backBuf = Image(fw, fh, ColorMode.RGB)
    backBuf:clear()
    if isYoung then
      stampLeafCluster(backBuf, fw, fh, stLowR, cx - 2 + wind * 0.55, fh - 49, 0.82, 0.66, false, ramp, -0.22)
    elseif isAlt then
      stampLeafCluster(backBuf, fw, fh, stMidR, cx - 10 + wind * 0.55, fh - 63, 0.94, 0.70, true,  ramp, -0.24)
      stampLeafCluster(backBuf, fw, fh, stLowL, cx + 10 + wind * 0.55, fh - 69, 0.96, 0.72, true,  ramp, -0.28)
      keepMainCanopy(backBuf, fw, fh)
    else
      stampLeafCluster(backBuf, fw, fh, stLowR, cx - 8 + wind * 0.55, fh - 67, 0.98, 0.74, false, ramp, -0.24)
      stampLeafCluster(backBuf, fw, fh, stMidR, cx + 10 + wind * 0.55, fh - 66, 0.96, 0.74, false, ramp, -0.28)
    end
    commitCanopyBuffer(img, ox, fw, fh, backBuf, SAVANNA_OUT, ramp[1])

    -- 2. Batang ramping + 4 akar cakar + 3 cabang terlihat jelas di bawah & celah daun!
    drawAuthenticTrunk(img, ox, fw, fh, cx, splitY, rootY, isYoung and 2.0 or 2.6, trunkCurve, branches)
    applyOutline(img, ox, fw, fh, BARK_OUT, nil, nil)

    -- 3. Gugus kanopi payung lebar di atas cabang (1 buffer terpadu -> 1 outline luar bersih, 0% balon!)
    local cbuf = Image(fw, fh, ColorMode.RGB)
    cbuf:clear()
    if isYoung then
      stampLeafCluster(cbuf, fw, fh, stLowL, cx - 13 + wind * 0.75, fh - 46, 0.74, 0.62, false, ramp,  0.02)
      stampLeafCluster(cbuf, fw, fh, stLowR, cx + 13 + wind * 0.75, fh - 45, 0.74, 0.60, false, ramp, -0.08)
      stampLeafCluster(cbuf, fw, fh, stMidL, cx - 4  + wind * 0.88, fh - 53, 0.78, 0.64, false, ramp,  0.08)
      stampLeafCluster(cbuf, fw, fh, stMidR, cx + 6  + wind * 0.88, fh - 52, 0.74, 0.62, false, ramp,  0.00)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 1  + wind * 1.00, fh - 60, 0.76, 0.60, false, ramp,  0.14)
    elseif isAlt then
      -- Varian v2: tajuk payung akasia pipih-lebar bertingkat asimetris (sayap ditukar & di-flip agar tepi luar asli menghadap keluar, 0 remah melayang!)
      stampLeafCluster(cbuf, fw, fh, stLowR, cx - 20 + wind * 0.70, fh - 59, 0.96, 0.68, true,  ramp,  0.02)
      stampLeafCluster(cbuf, fw, fh, stLowL, cx + 21 + wind * 0.70, fh - 65, 0.94, 0.70, true,  ramp, -0.08)
      stampLeafCluster(cbuf, fw, fh, stMidR, cx - 15 + wind * 0.84, fh - 69, 0.92, 0.68, true,  ramp,  0.10)
      stampLeafCluster(cbuf, fw, fh, stMidL, cx + 13 + wind * 0.84, fh - 73, 0.96, 0.70, true,  ramp, -0.02)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 10 + wind * 0.96, fh - 76, 0.88, 0.58, true,  ramp,  0.15)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx + 10 + wind * 0.96, fh - 80, 0.92, 0.60, false, ramp,  0.09)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx + 1  + wind * 1.04, fh - 81, 0.92, 0.54, true,  ramp,  0.18)
      keepMainCanopy(cbuf, fw, fh)
    else
      -- Sayap kiri melebar
      stampLeafCluster(cbuf, fw, fh, stLowL, cx - 23 + wind * 0.70, fh - 63, 0.94, 0.72, false, ramp,  0.00)
      -- Sayap kanan melebar
      stampLeafCluster(cbuf, fw, fh, stLowR, cx + 23 + wind * 0.70, fh - 61, 0.94, 0.72, false, ramp, -0.10)
      -- Lapisan tengah-kiri & tengah-kanan
      stampLeafCluster(cbuf, fw, fh, stMidL, cx - 11 + wind * 0.84, fh - 71, 0.96, 0.74, false, ramp,  0.08)
      stampLeafCluster(cbuf, fw, fh, stMidR, cx + 12 + wind * 0.84, fh - 70, 0.94, 0.72, false, ramp, -0.02)
      -- Puncak payung lebar kena matahari
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 8  + wind * 0.96, fh - 79, 0.88, 0.68, false, ramp,  0.14)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx + 7  + wind * 0.96, fh - 78, 0.84, 0.66, true,  ramp,  0.08)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 1  + wind * 1.04, fh - 83, 0.78, 0.60, false, ramp,  0.18)
    end
    commitCanopyBuffer(img, ox, fw, fh, cbuf, SAVANNA_OUT, ramp[1])
  end

  saveAseAndPng(spr, outBase)
  print("OK savanna oak authentic: " .. outBase)
end

drawSavannaOak("tree_savanna_oak_sheet", 80, 112, SAVANNA_RAMP, 401, false)
drawSavannaOak("tree_savanna_oak_v2_sheet", 80, 112, SAVANNA_RAMP_V2, 508, false)
drawSavannaOak("tree_savanna_young_sheet", 56, 84, SAVANNA_RAMP, 613, true)

-- ============================================================
-- 4. POHON WILLOW TEPI SUNGAI (100% Tekstur Daun Tall Tree + Tirai Daun Halus Berangin!)
--    Kubah atas memakai klaster daun asli tree_tall + tirai daun willow halus menyatu (0% sosis!)
-- ============================================================
local WILLOW_RAMP = buildRampFromHex({
  "#1e3824", "#2a4f30", "#3a693c", "#4f8448", "#69a156", "#87bd67", "#acd67e",
})
local WILLOW_OUT = hexToPx("#1a291c")

-- Lukis 1 untai daun willow tipis berdaun kecil (tanpa outline internal kaku!)
local function drawWillowStrand(buf, fw, fh, x0, y0, len, swayAmp, phase, archX, ramp, shadeBias)
  local nR = #ramp
  for step = 0, len do
    local st = step / math.max(1, len)
    local arch = archX * math.sin(st * math.pi * 0.65)
    local sway = math.sin(phase + st * 1.8) * (0.6 + st * swayAmp)
    local vx = math.floor(x0 + arch + sway + 0.5)
    local vy = math.floor(y0 + step)
    if vx >= 3 and vx <= fw - 4 and vy >= 3 and vy <= fh - 5 then
      local lum = clamp(0.62 - st * 0.34 + shadeBias, 0.08, 0.96)
      local cMid = ramp[clamp(math.floor(lum * nR) + 1, 1, nR)]
      local cHi  = ramp[clamp(math.floor(clamp(lum + 0.16, 0.0, 0.99) * nR) + 1, 1, nR)]
      local cDk  = ramp[clamp(math.floor(clamp(lum - 0.18, 0.0, 0.99) * nR) + 1, 1, nR)]
      -- Batang ranting daun 2px + daun-daun mungil selang-seling setiap 3px (bukan pipa polos!)
      buf:drawPixel(vx, vy, cHi)
      if st < 0.80 then
        buf:drawPixel(vx + 1, vy, cMid)
      end
      if step % 3 == 1 and st < 0.88 then
        local side = ((step / 3) % 2 == 0) and -1 or 2
        local lx = vx + side
        if lx >= 2 and lx <= fw - 3 then
          buf:drawPixel(lx, vy, side < 0 and cHi or cDk)
          if vy + 1 <= fh - 5 then
            buf:drawPixel(lx, vy + 1, cMid)
          end
        end
      end
      if st < 0.45 and vx + 2 <= fw - 3 then
        buf:drawPixel(vx + 2, vy, cDk)
      end
    end
  end
end

local function drawWillowTree(outBase, fw, fh, ramp, seed, isYoung)
  local frames = 8
  local spr, img = createSheet(fw, fh, frames)
  local cx = math.floor(fw / 2)
  local rootY = fh - 2

  for f = 0, frames - 1 do
    local ox = f * fw
    local phase = (f / frames) * math.pi * 2.0
    local wind = math.sin(phase) * (isYoung and 1.1 or 1.6)

    local stTop   = extractLeafStamp(f, 18, 2, 46, 30, false)
    local stMidL  = extractLeafStamp(f, 7, 24, 36, 52, false)
    local stMidR  = extractLeafStamp(f, 26, 30, 56, 58, false)
    local stLowL  = extractLeafStamp(f, 5, 48, 36, 76, false)
    local stLowR  = extractLeafStamp(f, 24, 54, 56, 82, false)

    local canopyBaseY = isYoung and (fh - 46) or (fh - 64)
    local trunkCurve = function(t)
      return (1.0 - t) * (isYoung and -1.8 or -2.6) + math.sin(t * math.pi) * 1.2
    end

    -- 1. Tirai belakang (di balik batang, warna teduh dalam, 1 outline halus di luar saja)
    local backBuf = Image(fw, fh, ColorMode.RGB)
    backBuf:clear()
    local backCfg = isYoung and {
      { -15, 24, -2.5 }, { -10, 28, -1.5 }, { -5, 22, -0.5 },
      {   5, 22,  0.5 }, {  10, 28,  1.5 }, { 15, 24,  2.5 },
    } or {
      { -22, 34, -3.5 }, { -16, 40, -2.5 }, { -10, 34, -1.2 }, { -5, 26, -0.5 },
      {   5, 27,  0.5 }, {  11, 35,  1.2 }, {  17, 40,  2.5 }, { 22, 33,  3.5 },
    }
    for i, bc in ipairs(backCfg) do
      drawWillowStrand(backBuf, fw, fh, cx + bc[1] + wind * 0.45, canopyBaseY - 4,
        bc[2], 2.2, phase + i * 0.45, bc[3], ramp, -0.26)
    end
    commitCanopyBuffer(img, ox, fw, fh, backBuf, WILLOW_OUT, ramp[1])

    -- 2. Batang ramping melengkung + 4 akar cakar + 2 dahan mengintip
    local topX = cx + trunkCurve(0.0)
    local branches = isYoung and {
      { topX, canopyBaseY + 6, topX - 7, canopyBaseY - 2, topX - 12, canopyBaseY - 9, 1.5, 0.8 },
      { topX, canopyBaseY + 6, topX + 7, canopyBaseY - 2, topX + 12, canopyBaseY - 9, 1.5, 0.8 },
    } or {
      { topX, canopyBaseY + 8, topX - 10, canopyBaseY - 2, topX - 18, canopyBaseY - 11, 2.0, 0.9 },
      { topX, canopyBaseY + 8, topX + 10, canopyBaseY - 2, topX + 18, canopyBaseY - 11, 2.0, 0.9 },
    }
    drawAuthenticTrunk(img, ox, fw, fh, cx, canopyBaseY - 4, rootY, isYoung and 2.0 or 2.5, trunkCurve, branches)
    applyOutline(img, ox, fw, fh, BARK_OUT, nil, nil)

    -- 3. Mahkota kubah atas (stempel daun asli tree_tall) + tirai daun depan dalam 1 buffer terpadu!
    local cbuf = Image(fw, fh, ColorMode.RGB)
    cbuf:clear()
    local frontCfg = isYoung and {
      { -17, 22, -3.5,  0.04 }, { -12, 27, -2.0,  0.06 }, { -7, 23, -1.0,  0.02 },
      {   7, 24,  1.0, -0.06 }, {  12, 27,  2.0, -0.08 }, { 17, 22,  3.5, -0.10 },
    } or {
      { -24, 30, -4.5,  0.06 }, { -19, 38, -3.0,  0.08 }, { -13, 35, -2.0,  0.04 }, { -7, 26, -1.0,  0.00 },
      {   8, 27,  1.0, -0.04 }, {  14, 36,  2.0, -0.08 }, {  19, 37,  3.0, -0.10 }, { 24, 29,  4.5, -0.12 },
    }
    for i, fc in ipairs(frontCfg) do
      drawWillowStrand(cbuf, fw, fh, cx + fc[1] + wind * 0.60, canopyBaseY - 6,
        fc[2], 2.8, phase + i * 0.55 + 0.6, fc[3], ramp, fc[4])
    end

    if isYoung then
      stampLeafCluster(cbuf, fw, fh, stLowL, cx - 10 + wind * 0.70, fh - 51, 0.72, 0.66, false, ramp,  0.02)
      stampLeafCluster(cbuf, fw, fh, stLowR, cx + 10 + wind * 0.70, fh - 50, 0.72, 0.66, false, ramp, -0.08)
      stampLeafCluster(cbuf, fw, fh, stMidL, cx - 4  + wind * 0.85, fh - 59, 0.74, 0.68, false, ramp,  0.10)
      stampLeafCluster(cbuf, fw, fh, stMidR, cx + 5  + wind * 0.85, fh - 58, 0.72, 0.66, false, ramp,  0.00)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 1  + wind * 1.00, fh - 67, 0.76, 0.68, false, ramp,  0.16)
    else
      stampLeafCluster(cbuf, fw, fh, stLowL, cx - 16 + wind * 0.64, fh - 70, 0.90, 0.80, false, ramp,  0.00)
      stampLeafCluster(cbuf, fw, fh, stLowR, cx + 16 + wind * 0.64, fh - 69, 0.90, 0.80, false, ramp, -0.10)
      stampLeafCluster(cbuf, fw, fh, stMidL, cx - 6  + wind * 0.80, fh - 77, 0.92, 0.80, false, ramp,  0.08)
      stampLeafCluster(cbuf, fw, fh, stMidR, cx + 8  + wind * 0.80, fh - 76, 0.90, 0.78, false, ramp, -0.02)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 7  + wind * 0.94, fh - 89, 0.86, 0.78, false, ramp,  0.14)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx + 6  + wind * 0.94, fh - 88, 0.82, 0.74, true,  ramp,  0.06)
      stampLeafCluster(cbuf, fw, fh, stTop,  cx - 1  + wind * 1.04, fh - 96, 0.76, 0.68, false, ramp,  0.18)
    end

    commitCanopyBuffer(img, ox, fw, fh, cbuf, WILLOW_OUT, ramp[1])
  end

  saveAseAndPng(spr, outBase)
  print("OK willow authentic: " .. outBase)
end

drawWillowTree("tree_willow_sheet", 72, 116, WILLOW_RAMP, 701, false)
drawWillowTree("tree_willow_young_sheet", 52, 86, WILLOW_RAMP, 757, true)

REF_TALL_SPR:close()

-- ============================================================
-- 5. FLORA BAWAH & BATU BIOMA ALAMI (POLISHED)
-- ============================================================

-- 5a. clutter_autumn_leaves (64x28)
do
  local spr, img = createSheet(64, 28, 1)
  local leafPals = {
    { hexToPx("#8c371d"), hexToPx("#c85d26"), hexToPx("#ee983a") },
    { hexToPx("#742423"), hexToPx("#b23f2c"), hexToPx("#df7440") },
    { hexToPx("#8a641e"), hexToPx("#cfa22f"), hexToPx("#f2d55e") },
  }
  local spots = {
    { 7, 15, 1 }, { 14, 9, 3 }, { 22, 18, 2 }, { 30, 8, 1 },
    { 36, 20, 3 }, { 43, 14, 2 }, { 52, 10, 1 }, { 57, 19, 3 },
    { 18, 23, 1 }, { 47, 22, 2 },
  }
  for _, s in ipairs(spots) do
    local x, y, pi = s[1], s[2], s[3]
    local pal = leafPals[pi]
    img:drawPixel(x, y, pal[3])
    img:drawPixel(x + 1, y, pal[2])
    img:drawPixel(x - 1, y + 1, pal[1])
    img:drawPixel(x, y + 1, pal[2])
    img:drawPixel(x + 1, y + 1, pal[1])
    img:drawPixel(x, y + 2, pal[1])
  end
  saveAseAndPng(spr, "clutter_autumn_leaves")
end

-- 5b. bush_pine_shrub (recolor hand-pixelled langsung dari bush_green.png ke palet pinus)
buildHslRecoloredSprite("bush_green.png", "bush_pine_shrub", PINE_RAMP, false)

-- 5c. rock_highland_granite (40x32)
do
  local spr, img = createSheet(40, 32, 1)
  local ROCK_OUT = hexToPx("#1d2329")
  local ROCK_RAMP = buildRampFromHex({
    "#3a444d", "#53606b", "#6f7e89", "#8e9da7", "#aebbc2", "#cbd5da",
  })
  local function rockBlob(cx, cy, rx, ry, seed, bias)
    for y = math.max(1, math.floor(cy - ry - 1)), math.min(30, math.ceil(cy + ry + 1)) do
      for x = math.max(1, math.floor(cx - rx - 1)), math.min(38, math.ceil(cx + rx + 1)) do
        local dx = (x - cx) / rx
        local dy = (y - cy) / ry
        local d = math.abs(dx) ^ 2.3 + math.abs(dy) ^ 2.1
        local n = (hash2(math.floor(x / 2), math.floor(y / 2), seed) - 0.5) * 0.18
        if d + n <= 1.0 and y <= cy + ry * 0.72 then
          local shade = 0.52 - dx * 0.34 - dy * 0.42 + bias
          if math.abs((x - cx) - (y - cy) * 0.7) < 0.7 and y > cy - ry * 0.3 then
            shade = shade - 0.28
          end
          local idx = clamp(math.floor(clamp(shade, 0.0, 0.999) * #ROCK_RAMP) + 1, 1, #ROCK_RAMP)
          img:drawPixel(x, y, ROCK_RAMP[idx])
        end
      end
    end
  end
  rockBlob(20, 17, 13, 12, 901, 0.04)
  rockBlob(10, 23, 7, 5, 902, -0.02)
  rockBlob(30, 23, 7, 5, 903, -0.10)
  local mossPts = {
    { 7, 22 }, { 8, 21 }, { 9, 22 }, { 8, 23 },
    { 26, 22 }, { 27, 21 }, { 28, 20 }, { 28, 22 }, { 29, 22 }, { 27, 23 },
  }
  for i, mp in ipairs(mossPts) do
    img:drawPixel(mp[1], mp[2], PINE_RAMP[clamp(3 + (i % 3), 1, #PINE_RAMP)])
  end
  applyOutline(img, 0, 40, 32, ROCK_OUT, nil, nil)
  saveAseAndPng(spr, "rock_highland_granite")
end

-- 5d & 5e. Rumpun bunga padang (kuntum kontras di atas rumpun daun seperti grass_flower_spring)
local function drawFlowerTuft(outBase, petalA, petalB, centerPx)
  local spr, img = createSheet(28, 16, 1)
  local G_OUT = hexToPx("#24301e")
  local G_DARK = hexToPx("#425229")
  local G_MID = hexToPx("#6f7d33")
  local G_HI = hexToPx("#aeae40")
  -- 3 gundukan daun segar menyatu (bergaya grass_flower_spring)
  local blades = {
    { 6, 12, -2, 6 }, { 8, 12, -1, 7 }, { 10, 12, 1, 6 },
    { 13, 13, -1, 8 }, { 15, 13, 0, 8 }, { 17, 13, 1, 7 },
    { 20, 12, 0, 6 }, { 22, 12, 2, 6 },
  }
  for _, b in ipairs(blades) do
    for s = 0, b[4] do
      local t = s / b[4]
      local bx = math.floor(b[1] + b[3] * t)
      local by = b[2] - s
      local col = t > 0.65 and G_HI or (t > 0.28 and G_MID or G_DARK)
      img:drawPixel(bx, by, col)
      if s < b[4] - 1 then img:drawPixel(bx + 1, by, G_DARK) end
    end
  end
  applyOutline(img, 0, 28, 16, G_OUT, nil, nil)
  -- Kuntum bunga duduk pas di atas daun (outline daun membingkai kelopak)
  local blooms = {
    { 8, 8, petalA },
    { 15, 7, petalB },
    { 21, 9, petalA },
  }
  for _, fl in ipairs(blooms) do
    local fx, fy, pc = fl[1], fl[2], fl[3]
    img:drawPixel(fx, fy - 1, pc)
    img:drawPixel(fx - 1, fy, pc)
    img:drawPixel(fx + 1, fy, pc)
    img:drawPixel(fx, fy + 1, pc)
    img:drawPixel(fx, fy, centerPx)
  end
  saveAseAndPng(spr, outBase)
end

drawFlowerTuft("grass_flower_meadow_blue", hexToPx("#6cb2e6"), hexToPx("#eef4fc"), hexToPx("#f5c84c"))
drawFlowerTuft("grass_flower_meadow_pink", hexToPx("#f090b2"), hexToPx("#fff2d4"), hexToPx("#f2b43b"))

-- 5f. grass_tall_steppe_gold (32x26): pangkal organik bertingkat, melengkung alami ditiup angin
do
  local spr, img = createSheet(32, 26, 1)
  local S_OUT = hexToPx("#2d2a16")
  local S_DARK = hexToPx("#6b5c26")
  local S_MID = hexToPx("#a68f38")
  local S_HI = hexToPx("#d8bf54")
  local S_TIP = hexToPx("#efe084")
  local stalks = {
    { 6, 22, 3, 13 }, { 9, 23, 5, 17 }, { 12, 24, 7, 20 },
    { 15, 24, 6, 18 }, { 18, 23, 7, 16 }, { 21, 22, 5, 13 },
  }
  for _, st in ipairs(stalks) do
    for s = 0, st[4] do
      local t = s / st[4]
      local bend = (t * t) * st[3]
      local bx = math.floor(st[1] + bend)
      local by = st[2] - s
      if bx >= 1 and bx <= 30 and by >= 1 and by <= 24 then
        local col = t > 0.80 and S_TIP or (t > 0.52 and S_HI or (t > 0.24 and S_MID or S_DARK))
        img:drawPixel(bx, by, col)
        if t > 0.62 and bx + 1 <= 30 then
          img:drawPixel(bx + 1, by, S_HI)
        end
      end
    end
  end
  applyOutline(img, 0, 32, 26, S_OUT, nil, nil)
  saveAseAndPng(spr, "grass_tall_steppe_gold")
end

print("ALL_BIOME_NATURE_V2_OK")
