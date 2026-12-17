-- SW-V3 Generator Master .aseprite & Ekspor .png (0 .py) — Polished Pass 2
-- P3: 4 pasang jembatan 50° berlapis (river_2, meadow_0, swamp_0, snow_0 + *_rail)
-- P4: 8 aset encounter & panen benua 50° (tent_traveler, tent_bandit, ruin_altar, ruin_pillar, gather_*)
-- P6: VFX Ledakan Api 6 frame (vfx_fire_burst.png 216x36)
-- Jalankan: /opt/homebrew/bin/aseprite -b --script tools/art/world/build_bridges_encounters_vfx.lua

local root = app.params["root"]
if not root or root == "" then
  root = "/Users/herlambang/Documents/legend-lumina"
end

local pc = app.pixelColor

local function hex(s)
  local h = s:gsub("#", "")
  local r = tonumber(h:sub(1, 2), 16)
  local g = tonumber(h:sub(3, 4), 16)
  local b = tonumber(h:sub(5, 6), 16)
  return pc.rgba(r, g, b, 255)
end

local CLEAR = pc.rgba(0, 0, 0, 0)

local function pset(img, x, y, c)
  if x >= 0 and x < img.width and y >= 0 and y < img.height then
    img:drawPixel(x, y, c)
  end
end

local function pget(img, x, y)
  if x >= 0 and x < img.width and y >= 0 and y < img.height then
    return img:getPixel(x, y)
  end
  return CLEAR
end

local function fillRect(img, x0, y0, w, h, c)
  for y = y0, y0 + h - 1 do
    for x = x0, x0 + w - 1 do
      pset(img, x, y, c)
    end
  end
end

local function hline(img, x0, x1, y, c)
  local a, b = math.min(x0, x1), math.max(x0, x1)
  for x = a, b do pset(img, x, y, c) end
end

local function vline(img, x, y0, y1, c)
  local a, b = math.min(y0, y1), math.max(y0, y1)
  for y = a, b do pset(img, x, y, c) end
end

local function addOutline4(img, outCol)
  local copy = Image(img)
  local dirs = {{-1, 0}, {1, 0}, {0, -1}, {0, 1}}
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      if pc.rgbaA(copy:getPixel(x, y)) == 0 then
        for _, d in ipairs(dirs) do
          local nx, ny = x + d[1], y + d[2]
          if nx >= 0 and nx < img.width and ny >= 0 and ny < img.height then
            if pc.rgbaA(copy:getPixel(nx, ny)) == 255 then
              img:drawPixel(x, y, outCol)
              break
            end
          end
        end
      end
    end
  end
end

local function auditImage(label, img)
  local colors = {}
  local colCount = 0
  local semiAlpha = 0
  local pureBlack = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      local a = pc.rgbaA(p)
      if a > 0 and a < 255 then
        semiAlpha = semiAlpha + 1
      elseif a == 255 then
        local r, g, b = pc.rgbaR(p), pc.rgbaG(p), pc.rgbaB(p)
        if r == 0 and g == 0 and b == 0 then
          pureBlack = pureBlack + 1
        end
        local key = string.format("%02x%02x%02x", r, g, b)
        if not colors[key] then
          colors[key] = true
          colCount = colCount + 1
        end
      end
    end
  end
  print(string.format("[AUDIT] %-24s %3dx%-3d  colors=%2d  semi_alpha=%d  pure_black=%d",
    label, img.width, img.height, colCount, semiAlpha, pureBlack))
  return colCount, semiAlpha, pureBlack
end

local function saveImagePng(img, outPath)
  local s = Sprite(img.width, img.height, ColorMode.RGB)
  s.cels[1].image:drawImage(img, Point(0, 0))
  s:saveCopyAs(outPath)
  s:close()
end

--------------------------------------------------------------------------------
-- P3: 4 PASANG JEMBATAN 50° BERLAPIS (BASE + FRONT RAIL)
--------------------------------------------------------------------------------

local BRIDGE_SPECS = {
  {
    id = "river_2",
    w = 160,
    style = "river",
    posts = {10, 44, 78, 114, 149},
    pilings = {22, 58, 100, 136},
    pal = {
      out   = hex("#2c170f"),
      w_dk  = hex("#522e19"),
      w_sh  = hex("#734322"),
      w_md  = hex("#9e6230"),
      w_lt  = hex("#bf7e42"),
      w_hi  = hex("#dda05d"),
      st_dk = hex("#544d46"),
      st_md = hex("#7a7267"),
      st_lt = hex("#9e9688"),
      st_hi = hex("#bfb7a6"),
      nail  = hex("#3d2a22"),
      fm_lt = hex("#dff2ee"),
      fm_md = hex("#8bc0be"),
      w_dep = hex("#3b2113"),
    },
  },
  {
    id = "meadow_0",
    w = 192,
    style = "meadow",
    posts = {10, 50, 95, 140, 181},
    pilings = {26, 72, 119, 165},
    pal = {
      out   = hex("#2c170f"),
      w_dk  = hex("#6e4624"),
      w_sh  = hex("#946233"),
      w_md  = hex("#bc884b"),
      w_lt  = hex("#d8a764"),
      w_hi  = hex("#ecc686"),
      st_dk = hex("#5e564c"),
      st_md = hex("#8a8071"),
      st_lt = hex("#b5ab98"),
      st_hi = hex("#d8d0be"),
      gr_dk = hex("#3a6b31"),
      gr_lt = hex("#65a147"),
      fl_g  = hex("#f5df78"),
      fl_w  = hex("#f7f2e4"),
      fm_lt = hex("#e3f4f2"),
      fm_md = hex("#8ac2c4"),
    },
  },
  {
    id = "swamp_0",
    w = 160,
    style = "swamp",
    posts = {10, 44, 78, 114, 149},
    pilings = {22, 58, 100, 136},
    pal = {
      out   = hex("#241c13"),
      w_dk  = hex("#3f3626"),
      w_sh  = hex("#5b4f38"),
      w_md  = hex("#7a6c4c"),
      w_lt  = hex("#988862"),
      w_hi  = hex("#b5a47a"),
      st_dk = hex("#45483d"),
      st_md = hex("#636757"),
      st_lt = hex("#838774"),
      ms_dk = hex("#2e4d27"),
      ms_md = hex("#4c7535"),
      ms_lt = hex("#7aa34b"),
      rp_dk = hex("#8c7143"),
      rp_lt = hex("#c7ab70"),
      fm_md = hex("#7ba188"),
      fm_lt = hex("#b4d1ba"),
    },
  },
  {
    id = "snow_0",
    w = 192,
    style = "snow",
    posts = {10, 50, 95, 140, 181},
    pilings = {26, 72, 119, 165},
    pal = {
      out   = hex("#262229"),
      w_dk  = hex("#453830"),
      w_sh  = hex("#635245"),
      w_md  = hex("#826e5c"),
      w_lt  = hex("#a38d78"),
      w_hi  = hex("#bfa994"),
      st_dk = hex("#475161"),
      st_md = hex("#687487"),
      st_lt = hex("#8e9bad"),
      sn_sh = hex("#99b7d4"),
      sn_md = hex("#cde0f0"),
      sn_hi = hex("#f2f7fc"),
      ic_md = hex("#78bede"),
      ic_hi = hex("#d8f4ff"),
      fm_md = hex("#8cb5cc"),
    },
  },
}

local function hash2(a, b)
  local n = (a * 374761393 + b * 668265263) % 2147483647
  n = ((n * 1274126177) % 2147483647)
  return math.floor(n / 65536)
end

local function drawStoneBlock(img, x, y, w, h, p)
  fillRect(img, x, y, w, h, p.st_md)
  hline(img, x, x + w - 1, y, p.st_lt)
  vline(img, x, y, y + h - 1, p.st_lt)
  if p.st_hi and w >= 4 then
    hline(img, x + 1, x + w - 2, y, p.st_hi)
  end
  hline(img, x, x + w - 1, y + h - 1, p.st_dk)
  vline(img, x + w - 1, y, y + h - 1, p.st_dk)
end

local function drawAbutmentBase(img, side, p, style)
  local W = img.width
  local ax0 = (side == -1) and 0 or (W - 15)
  local ax1 = ax0 + 14

  -- Top wing stone coping (behind deck, y=8..13)
  fillRect(img, ax0, 8, 15, 6, p.out)
  drawStoneBlock(img, ax0 + 1, 9, 6, 4, p)
  drawStoneBlock(img, ax0 + 8, 9, 6, 4, p)

  -- Threshold stones merging into walkway (outer 8 px, y=13..34)
  local tx0 = (side == -1) and 0 or (W - 8)
  fillRect(img, tx0, 12, 8, 23, p.out)
  drawStoneBlock(img, tx0 + 1, 13, 6, 5, p)
  drawStoneBlock(img, tx0 + 1, 19, 6, 5, p)
  drawStoneBlock(img, tx0 + 1, 25, 6, 5, p)
  drawStoneBlock(img, tx0 + 1, 31, 6, 3, p)
  local cx = (side == -1) and 7 or (W - 14)
  fillRect(img, cx, 11, 7, 4, p.out)
  drawStoneBlock(img, cx + 1, 12, 5, 2, p)

  -- Lower stone abutment wall (y=34..45)
  fillRect(img, ax0, 34, 15, 11, p.out)
  drawStoneBlock(img, ax0 + 1, 35, 7, 4, p)
  drawStoneBlock(img, ax0 + 9, 35, 5, 4, p)
  drawStoneBlock(img, ax0 + 1, 40, 5, 4, p)
  drawStoneBlock(img, ax0 + 7, 40, 7, 4, p)

  -- Water foam at abutment edge
  local fx0 = (side == -1) and (ax0 + 9) or (ax0 + 1)
  hline(img, fx0, fx0 + 4, 45, p.fm_md)
  if p.fm_lt then
    pset(img, fx0 + 1, 45, p.fm_lt)
    pset(img, fx0 + 3, 45, p.fm_lt)
  end

  if style == "meadow" then
    local gx = (side == -1) and 1 or (W - 7)
    pset(img, gx, 8, p.gr_dk); pset(img, gx + 1, 7, p.gr_lt); pset(img, gx + 2, 8, p.gr_lt)
    pset(img, gx + 3, 8, p.gr_dk); pset(img, gx + 1, 8, p.gr_dk); pset(img, gx + 4, 7, p.gr_lt)
    pset(img, gx + 2, 7, p.fl_g); pset(img, gx + 5, 8, p.fl_w)
    local gx2 = (side == -1) and 10 or (W - 14)
    pset(img, gx2, 35, p.gr_dk); pset(img, gx2 + 1, 34, p.gr_lt); pset(img, gx2 + 2, 35, p.gr_lt)
    pset(img, gx2 + 3, 36, p.gr_dk); pset(img, gx2 + 1, 35, p.fl_w); pset(img, gx2 + 2, 37, p.gr_lt)
    pset(img, gx2 + 2, 36, p.fl_g)
  elseif style == "swamp" then
    local mx = (side == -1) and 2 or (W - 12)
    fillRect(img, mx, 8, 6, 2, p.ms_md)
    pset(img, mx + 1, 8, p.ms_lt); pset(img, mx + 4, 9, p.ms_dk)
    local hx = (side == -1) and 10 or (W - 14)
    vline(img, hx, 35, 41, p.ms_dk)
    vline(img, hx + 1, 35, 42, p.ms_md)
    pset(img, hx + 1, 36, p.ms_lt)
    vline(img, hx + 2, 35, 39, p.ms_dk)
    pset(img, hx + 2, 36, p.ms_md)
  elseif style == "snow" then
    hline(img, ax0 + 1, ax1 - 1, 8, p.sn_hi)
    hline(img, ax0 + 1, ax1 - 2, 9, p.sn_md)
    pset(img, ax0 + 2, 10, p.sn_sh); pset(img, ax0 + 6, 10, p.sn_sh)
    hline(img, tx0 + 1, tx0 + 5, 13, p.sn_hi)
    hline(img, tx0 + 1, tx0 + 4, 14, p.sn_md)
    hline(img, ax0 + 1, ax1 - 2, 35, p.sn_hi)
    hline(img, ax0 + 2, ax1 - 3, 36, p.sn_md)
  end
end

local function buildBridge(spec)
  local W, H = spec.w, 48
  local p = spec.pal
  local style = spec.style
  local base = Image(W, H, ColorMode.RGB)
  local rail = Image(W, H, ColorMode.RGB)

  -- 1. REAR RAILING (terminated cleanly inside first & last posts — zero 1px poke-out!)
  local rx0, rx1 = spec.posts[1], spec.posts[#spec.posts]
  hline(base, rx0, rx1, 2, p.out)
  hline(base, rx0, rx1, 3, p.w_hi)
  hline(base, rx0, rx1, 4, p.w_md)
  hline(base, rx0, rx1, 5, p.w_dk)
  hline(base, rx0, rx1, 6, p.out)
  hline(base, rx0, rx1, 8, p.w_sh)
  hline(base, rx0, rx1, 9, p.out)

  if style == "snow" then
    for x = rx0 + 2, rx1 - 2 do
      local wave = math.sin(x * 0.22) + ((hash2(x, 7) % 3) - 1) * 0.4
      if wave > -0.35 then
        pset(base, x, 2, p.sn_hi)
        if wave > 0.25 then pset(base, x, 3, p.sn_md) end
        if wave > 0.85 then pset(base, x, 4, p.sn_sh) end
      end
    end
  end

  for _, px in ipairs(spec.posts) do
    fillRect(base, px - 2, 0, 5, 12, p.out)
    fillRect(base, px - 1, 1, 3, 10, p.w_md)
    vline(base, px - 1, 1, 10, p.w_lt)
    vline(base, px + 1, 1, 10, p.w_dk)
    hline(base, px - 1, px + 1, 1, p.w_hi)
    if style == "snow" then
      hline(base, px - 1, px + 1, 0, p.sn_hi)
      hline(base, px - 1, px + 1, 1, p.sn_md)
    elseif style == "swamp" then
      hline(base, px - 1, px + 1, 5, p.rp_lt)
      hline(base, px - 1, px + 1, 6, p.rp_dk)
    end
  end

  -- 2. WALKABLE DECK PLANKS (y = 11..35)
  local plankBounds = {}
  local curX = 8
  local widths = {6, 7, 5, 8, 6, 7, 5, 7, 6, 8, 5, 6, 7, 6}
  local wi = 1
  if style == "river" then
    -- Guaranteed clean vertical planks across x=64..79 (5+6+5 = 16 px)
    local seq = {7,6,8,5,7,6,5,6,6,  5,6,5,  7,6,8,5,7,6,7,5,8,6,7}
    for _, pw in ipairs(seq) do
      table.insert(plankBounds, {curX, curX + pw - 1})
      curX = curX + pw
    end
  else
    while curX < W - 8 do
      local pw = widths[((wi - 1) % #widths) + 1]
      if curX + pw > W - 8 then pw = (W - 8) - curX end
      if pw < 4 and #plankBounds > 0 then
        plankBounds[#plankBounds][2] = W - 9
        break
      end
      table.insert(plankBounds, {curX, curX + pw - 1})
      curX = curX + pw
      wi = wi + 1
    end
  end

  hline(base, 7, W - 8, 11, p.out)
  hline(base, 7, W - 8, 35, p.out)

  for idx, pb in ipairs(plankBounds) do
    local x0, x1 = pb[1], pb[2]
    local tone = (hash2(idx, 19) % 3)
    local mainC = (tone == 1) and p.w_lt or ((tone == 2) and p.w_sh or p.w_md)
    local litC  = (tone == 2) and p.w_md or p.w_lt
    local hiC   = (tone == 1) and p.w_hi or p.w_lt
    local shC   = (tone == 2) and p.w_dk or p.w_sh

    fillRect(base, x0, 12, x1 - x0 + 1, 23, mainC)
    vline(base, x0, 12, 34, litC)
    vline(base, x1, 12, 34, p.out)
    if x1 - x0 >= 4 then
      vline(base, x1 - 1, 13, 33, shC)
    end
    hline(base, x0, x1 - 1, 12, hiC)
    hline(base, x0, x1 - 1, 34, p.w_dk)

    -- Organic wood grain
    local gx = x0 + 1 + (hash2(idx, 31) % math.max(1, (x1 - x0 - 2)))
    local gy = 17 + (hash2(idx, 43) % 8)
    local glen = 3 + (hash2(idx, 53) % 4)
    vline(base, gx, gy, math.min(31, gy + glen), shC)
    if x1 - x0 >= 5 then
      local gx2 = x0 + 1 + ((gx - x0 + 2) % math.max(1, (x1 - x0 - 2)))
      local gy2 = 14 + (hash2(idx, 71) % 6)
      vline(base, gx2, gy2, gy2 + 2, hiC)
    end

    local nailC = p.nail or p.w_dk
    local nx = x0 + math.floor((x1 - x0) / 2)
    pset(base, nx, 14, nailC)
    pset(base, nx, 32, nailC)

    if style == "swamp" then
      if (idx % 4) == 0 then
        pset(base, x0 + 1, 12, p.ms_md)
        pset(base, x0 + 2, 13, p.ms_dk)
      end
      if (idx % 5) == 2 then
        pset(base, x0 + 1, 33, p.ms_dk)
        pset(base, x0 + 2, 34, p.ms_md)
      end
      if (idx % 7) == 3 then
        pset(base, x1 - 1, 22, p.out)
        pset(base, x1 - 1, 23, p.w_dk)
      end
    elseif style == "snow" then
      -- Organic undulating snowdrifts: deeper near posts/ends, thinner in mid-spans
      for sx = x0, x1 - 1 do
        local distPost = 99
        for _, px in ipairs(spec.posts) do
          distPost = math.min(distPost, math.abs(sx - px))
        end
        local driftTop = (distPost < 10) and (3 - math.floor(distPost / 4)) or math.floor((math.sin(sx * 0.16) + 1.0) * 1.1)
        if driftTop >= 1 then pset(base, sx, 12, p.sn_hi) end
        if driftTop >= 2 then pset(base, sx, 13, p.sn_md) end
        if driftTop >= 3 then pset(base, sx, 14, p.sn_sh) end
        local driftBot = (distPost < 8) and 2 or ((math.cos(sx * 0.19) > 0.2) and 1 or 0)
        if driftBot >= 1 then pset(base, sx, 34, p.sn_md) end
        if driftBot >= 2 then pset(base, sx, 33, p.sn_hi) end
      end
    end
  end

  -- 3. FRONT DECK FASCIA & PILINGS / ARCHES
  if style == "meadow" then
    fillRect(base, 14, 35, W - 28, 5, p.out)
    local sx = 15
    local bi = 0
    while sx < W - 15 do
      local bw = (bi % 2 == 0) and 8 or 7
      if sx + bw > W - 15 then bw = (W - 15) - sx end
      drawStoneBlock(base, sx, 36, bw, 3, p)
      sx = sx + bw + 1
      bi = bi + 1
    end
    -- Graceful curved stone arch haunches spanning from piers
    for _, px in ipairs(spec.pilings) do
      -- Arched haunch steps (outer shallow curve -> inner deep curve)
      fillRect(base, px - 13, 39, 5, 2, p.out)
      hline(base, px - 12, px - 9, 39, p.st_md)
      fillRect(base, px - 9, 39, 5, 4, p.out)
      fillRect(base, px - 8, 39, 3, 3, p.st_md)
      pset(base, px - 8, 39, p.st_lt); pset(base, px - 6, 41, p.st_dk)

      fillRect(base, px + 9, 39, 5, 2, p.out)
      hline(base, px + 9, px + 12, 39, p.st_md)
      fillRect(base, px + 5, 39, 5, 4, p.out)
      fillRect(base, px + 6, 39, 3, 3, p.st_md)
      pset(base, px + 6, 39, p.st_lt); pset(base, px + 8, 41, p.st_dk)

      -- Main dressed stone pier
      fillRect(base, px - 5, 38, 11, 8, p.out)
      drawStoneBlock(base, px - 4, 39, 9, 3, p)
      drawStoneBlock(base, px - 4, 42, 4, 3, p)
      drawStoneBlock(base, px + 1, 42, 4, 3, p)
      -- Water foam around pier
      hline(base, px - 6, px + 6, 46, p.fm_md)
      hline(base, px - 3, px + 3, 46, p.fm_lt)
      -- Moss/vine accent on pier
      pset(base, px - 4, 39, p.gr_lt); pset(base, px - 4, 40, p.gr_dk); pset(base, px - 3, 40, p.gr_lt)
    end
  else
    fillRect(base, 14, 35, W - 28, 5, p.out)
    hline(base, 14, W - 15, 36, p.w_md)
    hline(base, 14, W - 15, 37, p.w_sh)
    hline(base, 14, W - 15, 38, p.w_dk)
    for _, pb in ipairs(plankBounds) do
      local bx = pb[2]
      if bx > 14 and bx < W - 15 then
        pset(base, bx, 36, p.w_dk)
        pset(base, bx, 37, p.out)
      end
    end

    for _, px in ipairs(spec.pilings) do
      fillRect(base, px - 5, 39, 11, 2, p.out)
      hline(base, px - 4, px + 4, 39, p.w_sh)
      fillRect(base, px - 3, 39, 7, 7, p.out)
      fillRect(base, px - 2, 39, 5, 6, p.w_sh)
      vline(base, px - 2, 39, 44, p.w_md)
      vline(base, px - 1, 39, 43, p.w_lt)
      vline(base, px + 2, 39, 44, p.w_dk)
      hline(base, px - 2, px + 2, 39, p.w_dk)
      hline(base, px - 2, px + 2, 44, p.w_dep or p.w_dk)
      hline(base, px - 5, px + 5, 46, p.fm_md)
      if p.fm_lt then
        hline(base, px - 3, px - 1, 46, p.fm_lt)
        hline(base, px + 1, px + 2, 46, p.fm_lt)
      end
      if style == "swamp" then
        vline(base, px - 2, 37, 42, p.ms_md)
        pset(base, px - 2, 38, p.ms_lt)
        vline(base, px - 1, 38, 41, p.ms_dk)
        vline(base, px + 2, 37, 40, p.ms_dk)
        hline(base, px - 2, px + 2, 40, p.rp_dk)
        pset(base, px - 1, 40, p.rp_lt)
      elseif style == "snow" then
        vline(base, px - 4, 40, 42, p.ic_md)
        pset(base, px - 4, 40, p.ic_hi)
        vline(base, px + 4, 40, 43, p.ic_md)
        pset(base, px + 4, 41, p.ic_hi)
      end
    end

    if style == "swamp" then
      for x = 30, W - 30, 17 do
        local len = 2 + (hash2(x, 13) % 4)
        vline(base, x, 38, 38 + len, p.ms_dk)
        vline(base, x + 1, 38, 38 + math.max(1, len - 1), p.ms_md)
        pset(base, x + 1, 38, p.ms_lt)
      end
    elseif style == "snow" then
      for x = 34, W - 34, 15 do
        local len = 2 + (hash2(x, 29) % 3)
        vline(base, x, 39, 39 + len, p.ic_md)
        pset(base, x, 39, p.ic_hi)
        if len >= 3 then pset(base, x, 40, p.ic_hi) end
      end
    end
  end

  -- 4. STONE ABUTMENTS
  drawAbutmentBase(base, -1, p, style)
  drawAbutmentBase(base, 1, p, style)

  -- 5. FRONT RAIL OVERLAY (*_rail.png, exact Wx48, feet at y=37..38)
  local frx0, frx1 = spec.posts[1], spec.posts[#spec.posts]
  hline(rail, frx0, frx1, 26, p.out)
  hline(rail, frx0, frx1, 27, p.w_hi)
  hline(rail, frx0, frx1, 28, p.w_lt)
  hline(rail, frx0, frx1, 29, p.w_md)
  hline(rail, frx0, frx1, 30, p.w_dk)
  hline(rail, frx0, frx1, 31, p.out)
  hline(rail, frx0 + 2, frx1 - 2, 34, p.w_sh)
  hline(rail, frx0 + 2, frx1 - 2, 35, p.out)

  if style == "snow" then
    for x = frx0 + 3, frx1 - 3 do
      local wv = math.sin(x * 0.24) + ((hash2(x, 61) % 3) - 1) * 0.35
      if wv > -0.3 then
        pset(rail, x, 26, p.sn_hi)
        if wv > 0.25 then pset(rail, x, 27, p.sn_md) end
        if wv > 0.85 then pset(rail, x, 28, p.sn_sh) end
      end
      if (x % 21) == 5 then
        pset(rail, x, 31, p.ic_hi)
        pset(rail, x, 32, p.ic_md)
      end
    end
  elseif style == "meadow" then
    for _, vx in ipairs({30, 74, 118, 160}) do
      pset(rail, vx, 27, p.gr_lt); pset(rail, vx + 1, 28, p.gr_dk)
      pset(rail, vx + 2, 28, p.gr_lt); pset(rail, vx + 1, 29, p.gr_lt)
      pset(rail, vx + 2, 29, p.gr_dk); pset(rail, vx + 1, 27, (vx % 4 == 2) and p.fl_g or p.fl_w)
    end
  elseif style == "swamp" then
    for _, mx in ipairs({28, 62, 98, 130}) do
      pset(rail, mx, 27, p.ms_lt); pset(rail, mx, 28, p.ms_md)
      pset(rail, mx + 1, 28, p.ms_dk); pset(rail, mx, 29, p.ms_dk)
      pset(rail, mx, 31, p.ms_md); pset(rail, mx, 32, p.ms_dk)
    end
  end

  for idx, px in ipairs(spec.posts) do
    local isEnd = (idx == 1 or idx == #spec.posts)
    if isEnd then
      if style == "swamp" then
        fillRect(rail, px - 3, 23, 7, 16, p.out)
        fillRect(rail, px - 2, 24, 5, 14, p.w_md)
        vline(rail, px - 2, 24, 37, p.w_lt)
        vline(rail, px + 2, 24, 37, p.w_dk)
        hline(rail, px - 2, px + 2, 24, p.w_hi)
        hline(rail, px - 2, px + 2, 28, p.rp_lt)
        hline(rail, px - 2, px + 2, 29, p.rp_dk)
        hline(rail, px - 2, px + 2, 30, p.rp_lt)
        hline(rail, px - 2, px, 24, p.ms_lt)
        pset(rail, px - 2, 25, p.ms_md)
      else
        fillRect(rail, px - 3, 23, 7, 16, p.out)
        drawStoneBlock(rail, px - 2, 24, 5, 4, p)
        drawStoneBlock(rail, px - 2, 29, 5, 4, p)
        drawStoneBlock(rail, px - 2, 34, 5, 4, p)
        if style == "snow" then
          hline(rail, px - 2, px + 2, 23, p.sn_hi)
          hline(rail, px - 2, px + 2, 24, p.sn_md)
        elseif style == "meadow" then
          pset(rail, px - 2, 36, p.gr_lt)
          pset(rail, px - 1, 37, p.gr_dk)
          pset(rail, px - 2, 37, p.fl_g)
        end
      end
    else
      fillRect(rail, px - 2, 25, 5, 14, p.out)
      fillRect(rail, px - 1, 26, 3, 12, p.w_md)
      vline(rail, px - 1, 26, 37, p.w_lt)
      vline(rail, px + 1, 26, 37, p.w_dk)
      hline(rail, px - 1, px + 1, 26, p.w_hi)
      hline(rail, px - 1, px + 1, 37, p.w_dk)
      if style == "snow" then
        hline(rail, px - 1, px + 1, 25, p.sn_hi)
        hline(rail, px - 1, px + 1, 26, p.sn_md)
      elseif style == "swamp" then
        hline(rail, px - 1, px + 1, 29, p.rp_lt)
        hline(rail, px - 1, px + 1, 30, p.rp_dk)
      end
    end
  end

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "Base"
  spr.cels[1].image:drawImage(base, Point(0, 0))
  local railLayer = spr:newLayer()
  railLayer.name = "FrontRail"
  spr:newCel(railLayer, 1, rail, Point(0, 0))
  spr:saveAs(root .. "/tools/art/world/bridge_" .. spec.id .. ".aseprite")
  spr:close()

  saveImagePng(base, root .. "/godot/assets/art/bridges/" .. spec.id .. ".png")
  saveImagePng(rail, root .. "/godot/assets/art/bridges/" .. spec.id .. "_rail.png")

  auditImage("bridge:" .. spec.id, base)
  auditImage("bridge:" .. spec.id .. "_rail", rail)

  if spec.id == "river_2" then
    local missing = 0
    for y = 16, 31 do
      for x = 64, 79 do
        if pc.rgbaA(base:getPixel(x, y)) ~= 255 then
          missing = missing + 1
        end
      end
    end
    print(string.format("[CONTRACT] river_2 (64..79,16..31) opaque_missing=%d (MUST BE 0)", missing))
  end
end

--------------------------------------------------------------------------------
-- P4: 8 ASET ENCOUNTER & PANEN BENUA 50°
--------------------------------------------------------------------------------

local function buildFromGrid(masterName, outRelPath, w, h, legend, rows, outlineHex)
  local img = Image(w, h, ColorMode.RGB)
  local cmap = {}
  for k, v in pairs(legend) do
    cmap[k] = hex(v)
  end
  for y = 1, math.min(h, #rows) do
    local row = rows[y]
    for x = 1, math.min(w, #row) do
      local ch = row:sub(x, x)
      local c = cmap[ch]
      if c then
        img:drawPixel(x - 1, y - 1, c)
      end
    end
  end
  if outlineHex then
    addOutline4(img, hex(outlineHex))
  end

  local spr = Sprite(w, h, ColorMode.RGB)
  spr.layers[1].name = "Main"
  spr.cels[1].image:drawImage(img, Point(0, 0))
  spr:saveAs(root .. "/tools/art/world/" .. masterName .. ".aseprite")
  spr:close()

  saveImagePng(img, root .. "/godot/assets/art/" .. outRelPath)
  auditImage(masterName, img)
end

-- 1. tent_traveler.png (32x32) — True 50° Orthogonal Pitched Ridge Tent (cream-sage canvas,
--    wide visible roof slope tilting toward viewer, front gable arch, hanging brass lantern, bedroll & stakes)
local function buildTentTraveler()
  local W, H = 32, 32
  local img = Image(W, H, ColorMode.RGB)
  local C = {
    out  = hex("#2c170f"),
    c_hi = hex("#f5ebd2"), -- cream sunlit
    c_lt = hex("#e3d2b0"), -- cream main
    c_md = hex("#c4ad86"), -- cream shade
    c_dk = hex("#99805b"), -- cream deep
    s_lt = hex("#7ba372"), -- sage lit
    s_dk = hex("#4c7049"), -- sage dark
    w_lt = hex("#a36838"), -- wood pole lit
    w_dk = hex("#61391c"), -- wood pole dark
    in_d = hex("#362219"), -- dark interior
    in_m = hex("#4d3225"), -- interior floor
    l_hi = hex("#fff199"), -- lantern core
    l_md = hex("#f2a638"), -- lantern amber
    rp   = hex("#d6bc8b"), -- rope / trim
  }

  -- Top 50° roof ridge runs horizontally (x=6..25, y=5..7) -> slopes downward-forward to eaves (x=3..28, y=16)!
  -- This creates an unmistakable 50° orthogonal 3D roof volume like Village houses!
  for y = 5, 16 do
    local t = (y - 5) / 11.0
    local lx = math.floor(6 - t * 3.0 + 0.5)
    local rx = math.floor(25 + t * 3.0 + 0.5)
    for x = lx, rx do
      local col = C.c_lt
      if y <= 7 then
        col = (x <= 18) and C.c_hi or C.c_lt
      elseif y == 13 or y == 14 then
        -- Sage-green woven canvas stripe along lower roof slope
        col = (x <= 19) and C.s_lt or C.s_dk
      elseif x <= 9 then
        col = C.c_hi
      elseif x >= rx - 5 then
        col = C.c_md
      end
      -- Subtle vertical canvas seam lines
      if (x == 11 or x == 20) and y >= 7 and y <= 12 then
        col = C.c_md
      end
      pset(img, x, y, col)
    end
  end
  -- Wooden ridge pole protruding slightly left & right at apex (y=4..5)
  hline(img, 5, 26, 4, C.w_lt)
  hline(img, 5, 26, 5, C.w_dk)
  pset(img, 4, 5, C.w_lt); pset(img, 27, 5, C.w_dk)

  -- Lower eave hem & shadow casting onto front vertical tent wall (y=16..17)
  hline(img, 3, 28, 16, C.s_dk)
  hline(img, 4, 27, 17, C.c_dk)

  -- Front vertical tent wall (50° facade, x=4..27, y=18..27)
  for y = 18, 27 do
    for x = 4, 27 do
      local col = (x <= 18) and C.c_md or C.c_dk
      if x == 4 or x == 5 then col = C.c_lt end
      if y == 26 or y == 27 then col = (x <= 18) and C.s_lt or C.s_dk end
      pset(img, x, y, col)
    end
  end

  -- Front peaked gable doorway opening (x=10..21, y=16..27)
  for y = 16, 27 do
    local dy = y - 16
    local hw = math.min(5, math.floor(1 + dy * 0.55))
    for x = 15 - hw, 16 + hw do
      pset(img, x, y, (y >= 25) and C.in_m or C.in_d)
    end
    -- Rolled cream-and-sage doorway flaps tied back on left & right
    if y >= 18 then
      pset(img, 15 - hw - 1, y, C.c_hi)
      pset(img, 15 - hw - 2, y, C.s_lt)
      pset(img, 16 + hw + 1, y, C.c_lt)
      pset(img, 16 + hw + 2, y, C.s_dk)
    end
  end
  -- Front center support pole & hanging glowing brass lantern under eave!
  pset(img, 15, 14, C.w_lt); pset(img, 16, 14, C.w_dk)
  pset(img, 15, 15, C.w_dk); pset(img, 16, 15, C.w_dk)
  pset(img, 15, 16, C.w_lt); pset(img, 16, 16, C.w_dk)
  pset(img, 15, 17, C.l_hi); pset(img, 16, 17, C.l_md)
  pset(img, 15, 18, C.l_md); pset(img, 16, 18, C.l_hi)
  pset(img, 15, 19, C.w_dk); pset(img, 16, 19, C.w_dk)

  -- Rolled woven travel bedroll leaning against front-right wall (x=23..28, y=23..27)
  fillRect(img, 23, 24, 5, 4, C.s_lt)
  hline(img, 23, 27, 24, C.c_hi)
  hline(img, 23, 27, 27, C.s_dk)
  vline(img, 24, 24, 27, C.rp)
  vline(img, 27, 24, 27, C.w_dk)

  -- Side guy-ropes (smooth diagonal taut line from eave to wooden corner stake — no dotted teeth!)
  pset(img, 3, 18, C.rp); pset(img, 3, 19, C.rp); pset(img, 2, 20, C.rp)
  pset(img, 2, 21, C.rp); pset(img, 2, 22, C.rp); pset(img, 2, 23, C.rp)
  pset(img, 2, 24, C.rp); pset(img, 2, 25, C.w_lt); pset(img, 2, 26, C.w_lt); pset(img, 2, 27, C.w_dk)
  pset(img, 28, 18, C.rp); pset(img, 28, 19, C.rp); pset(img, 29, 20, C.rp)
  pset(img, 29, 21, C.rp); pset(img, 29, 22, C.rp); pset(img, 29, 23, C.rp)
  pset(img, 29, 24, C.rp); pset(img, 29, 25, C.w_lt); pset(img, 29, 26, C.w_lt); pset(img, 29, 27, C.w_dk)

  hline(img, 4, 27, 28, C.out)
  addOutline4(img, C.out)

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "Main"
  spr.cels[1].image:drawImage(img, Point(0, 0))
  spr:saveAs(root .. "/tools/art/world/enc_tent_traveler.aseprite")
  spr:close()
  saveImagePng(img, root .. "/godot/assets/art/world/encounters/tent_traveler.png")
  auditImage("enc_tent_traveler", img)
end

-- 2. tent_bandit.png (32x32) — True 50° Orthogonal Rugged Crimson Bandit Tent
--    wide pitched patched red roof, crossed timber ridge posts, ochre cloth patches, bone emblem, stakes
local function buildTentBandit()
  local W, H = 32, 32
  local img = Image(W, H, ColorMode.RGB)
  local C = {
    out  = hex("#2c170f"),
    r_hi = hex("#d15545"), -- crimson lit
    r_lt = hex("#b03a32"), -- crimson main
    r_md = hex("#872925"), -- crimson shade
    r_dk = hex("#5e1c1c"), -- crimson deep
    p_lt = hex("#d1a160"), -- stitched tan patch lit
    p_dk = hex("#996c3a"), -- patch dark
    w_lt = hex("#8f5930"), -- rough timber lit
    w_dk = hex("#573219"), -- timber dark
    in_d = hex("#2e1a16"), -- dark interior
    in_m = hex("#452921"), -- interior floor
    bone = hex("#efe3ca"), -- pale bandit mark
    rp   = hex("#bfa270"), -- rope lashing
  }

  -- Crossed rough timber ridge poles at left & right ends of ridge (y=3..6)
  pset(img, 5, 3, C.w_lt); pset(img, 6, 4, C.w_lt); pset(img, 7, 3, C.w_dk)
  pset(img, 24, 3, C.w_lt); pset(img, 25, 4, C.w_dk); pset(img, 26, 3, C.w_dk)
  hline(img, 6, 25, 4, C.w_lt)
  hline(img, 6, 25, 5, C.w_dk)
  pset(img, 6, 5, C.rp); pset(img, 25, 5, C.rp)

  -- 50° pitched crimson roof slope (y=6..16)
  for y = 6, 16 do
    local t = (y - 6) / 10.0
    local lx = math.floor(6 - t * 3.0 + 0.5)
    local rx = math.floor(25 + t * 3.0 + 0.5)
    for x = lx, rx do
      local col = C.r_lt
      if y <= 8 then
        col = (x <= 18) and C.r_hi or C.r_lt
      elseif x <= 9 then
        col = C.r_hi
      elseif x >= rx - 5 then
        col = C.r_md
      end
      if y == 16 then col = C.r_dk end
      pset(img, x, y, col)
    end
  end

  -- Stitched tan/ochre repair patch on upper-right roof slope (x=19..24, y=8..12)
  fillRect(img, 19, 8, 6, 5, C.p_lt)
  hline(img, 19, 24, 12, C.p_dk); vline(img, 24, 8, 12, C.p_dk)
  pset(img, 19, 8, C.out); pset(img, 24, 8, C.out); pset(img, 19, 12, C.out); pset(img, 24, 12, C.out)

  -- Crisp pale-bone bandit skull / crossed-blade mark on upper-left roof slope (x=9..14, y=8..13)
  hline(img, 10, 13, 8, C.bone)
  pset(img, 9, 9, C.bone); pset(img, 10, 9, C.r_dk); pset(img, 11, 9, C.bone)
  pset(img, 12, 9, C.bone); pset(img, 13, 9, C.r_dk); pset(img, 14, 9, C.bone)
  hline(img, 10, 13, 10, C.bone)
  pset(img, 11, 11, C.bone); pset(img, 12, 11, C.bone)
  pset(img, 9, 12, C.bone); pset(img, 14, 12, C.bone)

  -- Rugged timber front eave beam (y=16..17)
  hline(img, 4, 27, 16, C.w_lt)
  hline(img, 4, 27, 17, C.w_dk)

  -- Front vertical tent wall (x=4..27, y=18..27) with subtle ragged skirt
  for y = 18, 27 do
    for x = 4, 27 do
      local col = (x <= 18) and C.r_md or C.r_dk
      if x == 4 or x == 5 then col = C.r_lt end
      pset(img, x, y, col)
    end
  end
  -- Second stitched patch on front-left lower wall
  fillRect(img, 6, 21, 4, 4, C.p_lt)
  hline(img, 6, 9, 24, C.p_dk); vline(img, 9, 21, 24, C.p_dk)
  pset(img, 6, 21, C.out); pset(img, 9, 24, C.out)

  -- Dark open doorway (x=11..20, y=18..27) with jagged rolled red flaps
  for y = 18, 27 do
    local hw = math.min(5, math.floor(2 + (y - 18) * 0.40))
    for x = 15 - hw, 16 + hw do
      pset(img, x, y, (y >= 25) and C.in_m or C.in_d)
    end
    pset(img, 15 - hw - 1, y, C.r_hi)
    pset(img, 16 + hw + 1, y, C.r_dk)
  end

  -- Side guy-ropes (smooth continuous taut rope to wooden corner stakes)
  pset(img, 3, 18, C.rp); pset(img, 3, 19, C.rp); pset(img, 2, 20, C.rp)
  pset(img, 2, 21, C.rp); pset(img, 2, 22, C.rp); pset(img, 2, 23, C.rp)
  pset(img, 2, 24, C.rp); pset(img, 2, 25, C.w_lt); pset(img, 2, 26, C.w_lt); pset(img, 2, 27, C.w_dk)
  pset(img, 28, 18, C.rp); pset(img, 28, 19, C.rp); pset(img, 29, 20, C.rp)
  pset(img, 29, 21, C.rp); pset(img, 29, 22, C.rp); pset(img, 29, 23, C.rp)
  pset(img, 29, 24, C.rp); pset(img, 29, 25, C.w_lt); pset(img, 29, 26, C.w_lt); pset(img, 29, 27, C.w_dk)

  hline(img, 4, 27, 28, C.out)
  addOutline4(img, C.out)

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "Main"
  spr.cels[1].image:drawImage(img, Point(0, 0))
  spr:saveAs(root .. "/tools/art/world/enc_tent_bandit.aseprite")
  spr:close()
  saveImagePng(img, root .. "/godot/assets/art/world/encounters/tent_bandit.png")
  auditImage("enc_tent_bandit", img)
end

-- 3. ruin_altar.png (24x28) — 50° Stepped ancient stone altar + glowing cyan Lumina runes + moss
local function buildRuinAltar()
  local W, H = 24, 28
  local img = Image(W, H, ColorMode.RGB)
  local C = {
    out  = hex("#2c170f"),
    s_hi = hex("#d1c9b8"),
    s_lt = hex("#aba394"),
    s_md = hex("#847d72"),
    s_dk = hex("#5e5850"),
    s_dp = hex("#423e39"),
    r_hi = hex("#c7fbff"),
    r_md = hex("#4cd6f0"),
    r_dk = hex("#2483a8"),
    m_lt = hex("#72a84c"),
    m_md = hex("#4c7d36"),
    m_dk = hex("#2f5228"),
  }

  -- Top stepped cap (50° top plane y=2..6, lip y=7..8)
  fillRect(img, 6, 2, 12, 5, C.s_lt)
  hline(img, 7, 16, 2, C.s_hi)
  hline(img, 6, 17, 3, C.s_hi)
  hline(img, 6, 17, 6, C.s_md)
  vline(img, 17, 3, 6, C.s_dk)
  hline(img, 10, 13, 4, C.r_md)
  pset(img, 11, 4, C.r_hi); pset(img, 12, 4, C.r_hi)
  fillRect(img, 5, 7, 14, 2, C.s_md)
  hline(img, 5, 18, 7, C.s_lt)
  hline(img, 5, 18, 8, C.s_dk)

  -- Main upright monument body (x=5..18, y=9..20)
  fillRect(img, 5, 9, 14, 12, C.s_md)
  vline(img, 5, 9, 20, C.s_lt)
  vline(img, 6, 9, 20, C.s_lt)
  vline(img, 17, 9, 20, C.s_dk)
  vline(img, 18, 9, 20, C.s_dk)
  hline(img, 6, 17, 9, C.s_dp)

  -- Recessed carved tablet (x=8..15, y=10..18) + glowing Lumina rune diamond/pillar sigil
  fillRect(img, 8, 10, 8, 9, C.s_dp)
  pset(img, 11, 11, C.r_hi); pset(img, 12, 11, C.r_hi)
  pset(img, 10, 12, C.r_md); pset(img, 13, 12, C.r_md)
  pset(img, 9, 13, C.r_dk); pset(img, 11, 13, C.r_hi); pset(img, 12, 13, C.r_hi); pset(img, 14, 13, C.r_dk)
  hline(img, 9, 14, 14, C.r_md)
  pset(img, 11, 14, C.r_hi); pset(img, 12, 14, C.r_hi)
  vline(img, 11, 15, 17, C.r_md); vline(img, 12, 15, 17, C.r_hi)
  hline(img, 10, 13, 17, C.r_dk)
  pset(img, 11, 17, C.r_md); pset(img, 12, 17, C.r_md)

  -- Cracks
  pset(img, 6, 15, C.s_dp); pset(img, 7, 16, C.s_dp)
  pset(img, 17, 12, C.s_dp); pset(img, 16, 13, C.s_dp)

  -- Stepped 50° wider plinth base (y=20..26)
  fillRect(img, 3, 20, 18, 4, C.s_md)
  hline(img, 3, 20, 20, C.s_hi)
  hline(img, 3, 19, 21, C.s_lt)
  vline(img, 19, 21, 23, C.s_dk); vline(img, 20, 21, 23, C.s_dk)
  hline(img, 3, 20, 23, C.s_dk)

  fillRect(img, 2, 24, 20, 3, C.s_dk)
  hline(img, 2, 21, 24, C.s_lt)
  hline(img, 2, 20, 25, C.s_md)
  vline(img, 20, 24, 26, C.s_dp); vline(img, 21, 24, 26, C.s_dp)

  -- Moss tufts
  pset(img, 6, 6, C.m_lt); pset(img, 7, 7, C.m_md); pset(img, 6, 7, C.m_dk)
  fillRect(img, 3, 20, 3, 3, C.m_md)
  pset(img, 3, 20, C.m_lt); pset(img, 4, 20, C.m_lt); pset(img, 5, 22, C.m_dk)
  pset(img, 18, 22, C.m_lt); pset(img, 19, 22, C.m_md); pset(img, 19, 23, C.m_dk)
  pset(img, 20, 24, C.m_md); pset(img, 20, 25, C.m_dk)

  addOutline4(img, C.out)

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "Main"
  spr.cels[1].image:drawImage(img, Point(0, 0))
  spr:saveAs(root .. "/tools/art/world/enc_ruin_altar.aseprite")
  spr:close()
  saveImagePng(img, root .. "/godot/assets/art/world/encounters/ruin_altar.png")
  auditImage("enc_ruin_altar", img)
end

-- 4. ruin_pillar.png (20x32)
local function buildRuinPillar()
  local W, H = 20, 32
  local img = Image(W, H, ColorMode.RGB)
  local C = {
    out  = hex("#2c170f"),
    s_hi = hex("#d4ccc0"),
    s_lt = hex("#b0a89a"),
    s_md = hex("#888076"),
    s_dk = hex("#615b54"),
    s_dp = hex("#45403c"),
    m_lt = hex("#75ad4e"),
    m_md = hex("#4c7d36"),
    m_dk = hex("#2e5226"),
  }

  local topY = {
    [5]=4, [6]=3, [7]=3, [8]=4, [9]=4, [10]=5, [11]=6, [12]=6, [13]=8, [14]=9
  }
  for x = 5, 14 do
    local ty = topY[x]
    pset(img, x, ty, C.s_hi)
    pset(img, x, ty + 1, (x <= 10) and C.s_hi or C.s_lt)
    pset(img, x, ty + 2, C.s_md)
    for y = ty + 3, 24 do
      local col = C.s_md
      if x == 5 then col = C.s_lt
      elseif x == 6 then col = C.s_hi
      elseif x == 7 then col = C.s_lt
      elseif x == 8 then col = C.s_dp
      elseif x == 9 then col = C.s_lt
      elseif x == 10 then col = C.s_md
      elseif x == 11 then col = C.s_dp
      elseif x == 12 then col = C.s_md
      elseif x == 13 then col = C.s_dk
      elseif x == 14 then col = C.s_dp
      end
      pset(img, x, y, col)
    end
  end

  hline(img, 5, 14, 14, C.s_dp)
  hline(img, 5, 13, 15, C.s_lt)
  pset(img, 7, 19, C.s_dp); pset(img, 8, 20, C.s_dp); pset(img, 9, 20, C.s_dp)

  fillRect(img, 4, 24, 12, 3, C.s_md)
  hline(img, 4, 15, 24, C.s_hi)
  hline(img, 4, 14, 25, C.s_lt)
  vline(img, 14, 24, 26, C.s_dk); vline(img, 15, 24, 26, C.s_dp)
  fillRect(img, 3, 27, 14, 4, C.s_dk)
  hline(img, 3, 16, 27, C.s_lt)
  hline(img, 3, 15, 28, C.s_md)
  vline(img, 3, 27, 30, C.s_lt)
  vline(img, 15, 27, 30, C.s_dk); vline(img, 16, 27, 30, C.s_dp)

  pset(img, 11, 7, C.m_lt); pset(img, 12, 7, C.m_md); pset(img, 12, 8, C.m_dk)
  pset(img, 13, 9, C.m_lt); pset(img, 13, 10, C.m_md); pset(img, 12, 11, C.m_dk)
  pset(img, 11, 12, C.m_md); pset(img, 10, 13, C.m_lt); pset(img, 9, 14, C.m_dk)
  pset(img, 8, 15, C.m_md); pset(img, 7, 16, C.m_lt); pset(img, 6, 17, C.m_dk)
  fillRect(img, 3, 26, 3, 3, C.m_md)
  pset(img, 3, 26, C.m_lt); pset(img, 4, 26, C.m_lt); pset(img, 5, 28, C.m_dk)
  pset(img, 14, 27, C.m_lt); pset(img, 15, 28, C.m_md); pset(img, 15, 29, C.m_dk)

  addOutline4(img, C.out)

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "Main"
  spr.cels[1].image:drawImage(img, Point(0, 0))
  spr:saveAs(root .. "/tools/art/world/enc_ruin_pillar.aseprite")
  spr:close()
  saveImagePng(img, root .. "/godot/assets/art/world/encounters/ruin_pillar.png")
  auditImage("enc_ruin_pillar", img)
end

-- 5. gather_herb.png (16x16) — Kept 1px clear of all edges so #2c170f outline wraps 100% cleanly!
local function buildGatherHerb()
  local legend = {
    L = "#9be063",
    G = "#5ea844",
    D = "#366e31",
    K = "#224725",
    W = "#fff6b3",
    Y = "#f2be38",
    A = "#c97d1c",
  }
  local rows = {
    "................",
    ".....WY.........",
    "....WYA...WY....",
    "...LLGA..WYA....",
    "..LLGGD..GA.L...",
    "..LGGLGDDGLLGL..",
    "..GGLWYGLGLLGG..",
    "..DDWYAGDDGGLD..",
    "..DDGGAGGGGDDD..",
    "..LLGGDDGGGDKD..",
    "..LGGGDKGGDKDD..",
    "...GGDKKDDKKD...",
    "....DDKKKKDD....",
    ".....KKKKKK.....",
    "................",
    "................",
  }
  buildFromGrid("enc_gather_herb", "world/encounters/gather_herb.png", 16, 16, legend, rows, "#2c170f")
end

-- 6. gather_mushroom.png (16x16) — 3 warm forest mushrooms cleanly framed inside 1..14
local function buildGatherMushroom()
  local legend = {
    H = "#f2b263",
    C = "#d47d3b",
    R = "#994c24",
    P = "#fff2d4",
    S = "#ebe0c6",
    T = "#bfa989",
    G = "#63a349",
    D = "#396931",
    K = "#254524",
  }
  local rows = {
    "................",
    "....HHHC........",
    "...HPHCCC.......",
    "..HHCCCCPC......",
    "..CCCPCCCR......",
    "..RRRPPCRR..HH..",
    "....SSTT...HPCR.",
    "....SSTT..CCCRR.",
    "..HC.STT..RRRCR.",
    "..PCRSTT...SST..",
    "..CRRSTTG..STT..",
    "..RRSSTGGD.STG..",
    "..GGSTGDKDGSTD..",
    "...DKDKKKDKDD...",
    ".....KKKKKK.....",
    "................",
  }
  buildFromGrid("enc_gather_mushroom", "world/encounters/gather_mushroom.png", 16, 16, legend, rows, "#2c170f")
end

-- 7. gather_ore.png (16x16) — Clean 1px margin for outline
local function buildGatherOre()
  local legend = {
    H = "#a8a196",
    L = "#857e76",
    M = "#615b56",
    D = "#433f3d",
    W = "#ebfdff",
    C = "#7be0f5",
    B = "#3d9bc4",
    N = "#265c82",
  }
  local rows = {
    "................",
    "................",
    "......WC........",
    ".....WCB.HH.....",
    "....HCBHHHL.....",
    "...HHMNBLLLM....",
    "..HLLMMLLWCMM...",
    "..LLWCMLWCBMDD..",
    "..LWCBMLCBNNDD..",
    "..MBCNMMBNNMDD..",
    "..MMNMMMMMMDDD..",
    "..MMWCMMMMMDDD..",
    "...MBCNMMDDDD...",
    "....DDDDDDDD....",
    "................",
    "................",
  }
  buildFromGrid("enc_gather_ore", "world/encounters/gather_ore.png", 16, 16, legend, rows, "#2c170f")
end

-- 8. gather_wood.png (16x16) — Classic unmistakable 50° pyramid of 3 timber logs + pale ringed cut ends + rope!
local function buildGatherWood()
  local legend = {
    H = "#c98b50", -- bark top highlight
    L = "#a66c38", -- bark mid lit
    M = "#7d4b24", -- bark mid shade
    D = "#542e16", -- bark dark underside
    E = "#f2dbb0", -- cut log end-grain outer
    N = "#c79a5e", -- cut log end-grain heartwood ring
    R = "#e8d2a0", -- braided hemp rope lit
    P = "#a88652", -- rope dark
  }
  local rows = {
    "................",
    "................",
    "................",
    ".....HHHRH......",
    "....HLLLRLE.....",
    "....LMMRPENE....",
    "....MDDDPLE.....",
    "..HHHHRHHHMHH...",
    ".HLLLLRLLMMLEE..",
    ".LMMMMRPMMDENE..",
    ".MDDDDPMMDDNEE..",
    "..HHHHRHHMMDEE..",
    "..LLLLRLLMDDNE..",
    "...MMMRPMMDDE...",
    "....DDDDDDD.....",
    "................",
  }
  buildFromGrid("enc_gather_wood", "world/encounters/gather_wood.png", 16, 16, legend, rows, "#2c170f")
end

--------------------------------------------------------------------------------
-- P6: VFX LEDAKAN API DINAMIS 6 FRAME (vfx_fire_burst.png 216x36, 6x 36x36)
-- Hand-sculpted organic flame arcs & curling wisps — ZERO repetitive gray spheres/stamps!
--------------------------------------------------------------------------------

local function buildFireBurstVfx()
  local FW, FH, NF = 36, 36, 6
  local C = {
    wh  = hex("#fffdf0"), -- 1 blinding core
    yl  = hex("#fff070"), -- 2 hot lemon gold
    gd  = hex("#ffb530"), -- 3 golden orange
    or1 = hex("#f06418"), -- 4 vivid flame orange
    rd  = hex("#c7291c"), -- 5 crimson flame
    dk  = hex("#7a181c"), -- 6 deep ember outline
    sm3 = hex("#9c5f4e"), -- 7 warm ember-lit smoke
    sm2 = hex("#6e3d3a"), -- 8 warm umber smoke mid
    sm1 = hex("#472427"), -- 9 warm volcanic plum smoke dark
    ink = hex("#2e161a"), -- 10 deepest volcanic ink (not #000000)
  }

  local spr = Sprite(FW, FH, ColorMode.RGB)
  spr.layers[1].name = "FireBurst"
  for i = 2, NF do spr:newEmptyFrame() end

  local function fillBlob(img, cx, cy, rx, ry, col)
    for y = math.floor(cy - ry - 1), math.ceil(cy + ry + 1) do
      for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
        local dx = (x - cx) / rx
        local dy = (y - cy) / ry
        if dx * dx + dy * dy <= 1.0 then
          pset(img, x, y, col)
        end
      end
    end
  end

  local function drawCurve(img, pts, r0, r1, col)
    for i = 1, #pts - 1 do
      local x0, y0 = pts[i][1], pts[i][2]
      local x1, y1 = pts[i + 1][1], pts[i + 1][2]
      local segs = math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 2
      if segs < 1 then segs = 1 end
      for s = 0, segs do
        local tSeg = s / segs
        local tAll = ((i - 1) + tSeg) / (#pts - 1)
        local x = x0 + (x1 - x0) * tSeg
        local y = y0 + (y1 - y0) * tSeg
        local r = r0 + (r1 - r0) * tAll
        fillBlob(img, x, y, math.max(0.55, r), math.max(0.55, r), col)
      end
    end
  end

  local function drawStar(img, cx, cy, rMain, rDiag, col)
    for d = -rMain, rMain do
      local w = math.max(0, math.floor((1.0 - math.abs(d) / (rMain + 0.5)) * 2.2))
      for k = -w, w do
        pset(img, cx + d, cy + k, col)
        pset(img, cx + k, cy + d, col)
      end
    end
    for d = -rDiag, rDiag do
      pset(img, cx + d, cy + d, col)
      pset(img, cx + d, cy - d, col)
      if math.abs(d) < rDiag - 2 then
        pset(img, cx + d + 1, cy + d, col)
        pset(img, cx + d, cy - d + 1, col)
      end
    end
  end

  -- FRAME 0: Kilatan inti putih-emas menyala bintang
  do
    local img = Image(FW, FH, ColorMode.RGB)
    local cx, cy = 18, 18
    drawStar(img, cx, cy, 12, 8, C.rd)
    fillBlob(img, cx, cy, 7.5, 7.2, C.or1)
    drawStar(img, cx, cy, 10, 6, C.gd)
    fillBlob(img, cx, cy, 5.5, 5.5, C.yl)
    drawStar(img, cx, cy, 8, 4, C.wh)
    fillBlob(img, cx, cy, 3.8, 3.8, C.wh)
    addOutline4(img, C.dk)
    pset(img, cx, cy - 11, C.yl); pset(img, cx, cy + 11, C.yl)
    pset(img, cx - 11, cy, C.yl); pset(img, cx + 11, cy, C.yl)
    spr.cels[1].image:drawImage(img, Point(0, 0))
  end

  -- FRAME 1: Ledakan puncak tajam bergerigi merah-oranye-kuning + lidah api memancar
  do
    local img = Image(FW, FH, ColorMode.RGB)
    local cx, cy = 18, 18
    local tongues = {
      {{18,18}, {17,9}, {16,2}},
      {{18,18}, {25,11}, {31,5}},
      {{18,18}, {27,18}, {33,19}},
      {{18,18}, {24,25}, {28,32}},
      {{18,18}, {16,27}, {14,33}},
      {{18,18}, {9,23}, {3,27}},
      {{18,18}, {9,14}, {2,11}},
      {{18,18}, {12,9}, {9,3}},
    }
    for _, t in ipairs(tongues) do drawCurve(img, t, 4.2, 0.8, C.rd) end
    fillBlob(img, cx, cy, 10.6, 10.2, C.rd)
    for _, t in ipairs(tongues) do
      local mid = {t[1], t[2], {t[2][1] + (t[3][1]-t[2][1])*0.55, t[2][2] + (t[3][2]-t[2][2])*0.55}}
      drawCurve(img, mid, 3.4, 0.7, C.or1)
    end
    fillBlob(img, cx, cy, 8.8, 8.5, C.or1)
    for _, t in ipairs(tongues) do
      drawCurve(img, {t[1], t[2]}, 2.6, 0.7, C.gd)
    end
    fillBlob(img, cx, cy, 6.8, 6.4, C.yl)
    drawStar(img, cx, cy, 7, 4, C.wh)
    fillBlob(img, cx, cy, 4.2, 4.0, C.wh)
    addOutline4(img, C.dk)
    pset(img, 5, 5, C.yl); pset(img, 32, 11, C.wh); pset(img, 30, 27, C.gd); pset(img, 6, 31, C.or1)
    spr:newCel(spr.layers[1], 2, img, Point(0, 0))
  end

  -- FRAME 2: Cincin gelombang api bergerigi menyambung mulus + lidah api melingkar cepat (bukan manik bulat!)
  do
    local img = Image(FW, FH, ColorMode.RGB)
    local cx, cy = 18, 18
    -- Continuous swirling jagged flame ring built from overlapping curved flame ribbons
    local ribbons = {
      {{8,9},  {15,5},  {24,6},  {30,12}},
      {{28,10},{32,18}, {29,26}, {22,31}},
      {{24,30},{15,31}, {8,27},  {4,19}},
      {{5,21}, {5,13},  {10,7},  {17,4}},
    }
    -- Outward jagged flame licks
    local licks = {
      {{14,6},  {11,2}},
      {{25,7},  {30,3}},
      {{31,17}, {34,15}},
      {{27,27}, {32,30}},
      {{15,31}, {13,34}},
      {{6,24},  {2,27}},
      {{5,13},  {2,9}},
    }
    for _, rb in ipairs(ribbons) do drawCurve(img, rb, 3.8, 2.5, C.rd) end
    for _, lk in ipairs(licks) do drawCurve(img, lk, 2.4, 0.7, C.rd) end
    for _, rb in ipairs(ribbons) do drawCurve(img, rb, 2.5, 1.5, C.or1) end
    for _, lk in ipairs(licks) do drawCurve(img, lk, 1.2, 0.5, C.or1) end
    -- Inner blazing gold/yellow shockwave rim
    local innerArcs = {
      {{11,9},  {17,7},  {24,8}},
      {{27,13}, {29,19}, {26,25}},
      {{21,28}, {14,28}, {9,24}},
      {{7,18},  {8,12}},
    }
    for _, ia in ipairs(innerArcs) do
      drawCurve(img, ia, 1.9, 1.1, C.gd)
      drawCurve(img, ia, 1.0, 0.6, C.yl)
    end
    pset(img, 17, 7, C.wh); pset(img, 29, 18, C.wh); pset(img, 14, 28, C.wh); pset(img, 7, 16, C.wh)
    -- Hollow irregular fiery center
    fillBlob(img, cx, cy, 7.0, 6.5, CLEAR)
    fillBlob(img, cx + 2, cy - 2, 3.5, 3.0, CLEAR)
    fillBlob(img, cx - 2, cy + 1, 3.2, 3.0, CLEAR)
    addOutline4(img, C.dk)
    -- Sharp glowing spark streaks
    pset(img, 3, 4, C.yl); pset(img, 32, 6, C.wh); pset(img, 33, 24, C.gd)
    pset(img, 27, 33, C.or1); pset(img, 4, 32, C.yl); pset(img, 2, 18, C.gd)
    spr:newCel(spr.layers[1], 3, img, Point(0, 0))
  end

  -- FRAME 3: Lidah api terpecah + sulur asap cokelat-ungu hangat organik asimetris (bukan 5 bola!)
  do
    local img = Image(FW, FH, ColorMode.RGB)
    -- Organic tapering asymmetric volcanic smoke ribbons (different sizes & curls!)
    local smokeCurls = {
      -- Large upper-left rising curl
      {pts={{6,12}, {10,6}, {18,4}, {23,6}}, r0=2.8, r1=1.0},
      -- Slender upper-right curling tail
      {pts={{27,9}, {31,15}, {30,21}}, r0=2.2, r1=0.9},
      -- Lower-right drifting ash arc
      {pts={{26,27}, {21,31}, {15,31}}, r0=2.4, r1=1.0},
      -- Left mid-lower wisp
      {pts={{5,22}, {7,27}, {11,29}}, r0=2.1, r1=0.9},
    }
    for _, sc in ipairs(smokeCurls) do
      drawCurve(img, sc.pts, sc.r0, sc.r1, C.sm1)
      drawCurve(img, sc.pts, sc.r0 * 0.68, sc.r1 * 0.6, C.sm2)
      -- Warm ember-lit inner edge on first segment
      drawCurve(img, {sc.pts[1], sc.pts[2]}, sc.r0 * 0.42, sc.r1 * 0.4, C.sm3)
    end
    -- Broken blazing flame tongues still whipping along the inner edge
    local flameBits = {
      {{9,11},  {14,7},  {19,6}},
      {{27,13}, {29,18}, {27,23}},
      {{19,29}, {13,28}, {9,24}},
      {{6,18},  {7,14}},
    }
    for _, fb in ipairs(flameBits) do
      drawCurve(img, fb, 1.9, 0.7, C.rd)
      drawCurve(img, fb, 1.2, 0.5, C.or1)
      pset(img, fb[1][1], fb[1][2], C.gd)
      if fb[2] then pset(img, fb[2][1], fb[2][2], C.yl) end
    end
    addOutline4(img, C.ink)
    -- Sharp bright flying embers
    local embers = {{4,7,C.yl},{26,4,C.gd},{33,12,C.wh},{31,26,C.or1},{24,33,C.gd},{7,31,C.yl},{3,16,C.or1}}
    for _, e in ipairs(embers) do pset(img, e[1], e[2], e[3]) end
    spr:newCel(spr.layers[1], 4, img, Point(0, 0))
  end

  -- FRAME 4: Serpihan bara melayang keluar & sisa sulur asap hangat tipis menipis
  do
    local img = Image(FW, FH, ColorMode.RGB)
    local thinWisps = {
      {{8,7},  {14,4}, {19,5}},
      {{29,12},{31,17}},
      {{24,29},{19,31}},
      {{5,21}, {7,26}},
    }
    for _, tw in ipairs(thinWisps) do
      drawCurve(img, tw, 1.5, 0.6, C.sm2)
      pset(img, tw[1][1], tw[1][2], C.sm3)
    end
    addOutline4(img, C.sm1)
    -- Crisp glowing ember flecks drifting outward
    local flecks = {
      {11, 9,  C.or1, C.gd},
      {24, 6,  C.rd,  C.or1},
      {31, 10, C.gd,  C.yl},
      {28, 25, C.rd,  C.or1},
      {12, 28, C.or1, C.gd},
      {4,  15, C.dk,  C.rd},
      {18, 8,  C.or1, C.yl},
      {22, 26, C.rd,  C.gd},
    }
    for _, f in ipairs(flecks) do
      pset(img, f[1], f[2], f[3])
      pset(img, f[1] + 1, f[2], f[4])
    end
    spr:newCel(spr.layers[1], 5, img, Point(0, 0))
  end

  -- FRAME 5: Percikan bara kecil terakhir padam & titik abu mikro
  do
    local img = Image(FW, FH, ColorMode.RGB)
    local dots = {
      {10, 4,  C.sm2}, {11, 4,  C.sm1},
      {28, 7,  C.sm2},
      {4,  18, C.sm1},
      {31, 22, C.sm2},
      {17, 32, C.sm1},
      {14, 7,  C.or1}, {15, 7,  C.gd},
      {30, 12, C.rd},
      {26, 29, C.or1},
      {8,  29, C.dk},
      {21, 5,  C.gd},
    }
    for _, d in ipairs(dots) do
      pset(img, d[1], d[2], d[3])
    end
    spr:newCel(spr.layers[1], 6, img, Point(0, 0))
  end

  spr:saveAs(root .. "/tools/art/world/vfx_fire_burst.aseprite")

  local strip = Image(FW * NF, FH, ColorMode.RGB)
  for f = 1, NF do
    local cel = spr.layers[1]:cel(f)
    if cel then
      strip:drawImage(cel.image, Point((f - 1) * FW + cel.position.x, cel.position.y))
    end
  end
  spr:close()

  saveImagePng(strip, root .. "/godot/assets/art/vfx/vfx_fire_burst.png")
  auditImage("vfx_fire_burst", strip)
end

--------------------------------------------------------------------------------
-- RUN ALL GENERATORS
--------------------------------------------------------------------------------
print("=== SW-V3 Build Bridges (P3), Encounters (P4), Fire VFX (P6) [Pass 2] ===")
for _, spec in ipairs(BRIDGE_SPECS) do
  buildBridge(spec)
end

buildTentTraveler()
buildTentBandit()
buildRuinAltar()
buildRuinPillar()
buildGatherHerb()
buildGatherMushroom()
buildGatherOre()
buildGatherWood()

buildFireBurstVfx()
print("=== DONE SW-V3 ASSET GENERATION [Pass 2] ===")
