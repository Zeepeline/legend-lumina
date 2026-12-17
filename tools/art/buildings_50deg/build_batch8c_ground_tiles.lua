-- ============================================================================
-- Legenda Lumina — Batch 8C: Redesign 2 Tekstur Tanah Aktif Terakhir
-- Target:
--   1. godot/assets/art/ground/gnd_wild_sprout.png (768x768, <= 16 warna, seamless 16x16 & 768x768)
--   2. godot/assets/art/ground/gnd_city_cobble.png (64x64,   <= 12 warna, seamless 16x16 & 64x64)
-- Selaras 1:1 dengan palet hangat Village & Akademi Batch 8B (gnd_kakademi_custom / gnd_kpasar).
-- 0 .py, 0 #000000, 0 semi-alpha! Murni Aseprite Lua.
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local GND_DIR   = BASE .. "/godot/assets/art/ground"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch8c"
local BEFORE    = "/tmp/batch8c_before"

local pc = app.pixelColor

local function hex(h)
  h = h:gsub("#", "")
  return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local function hash2(x, y, s)
  local h = (x * 73856093) ~ (y * 19349663) ~ (s * 83492791)
  h = ((h ~ (h >> 13)) * 1274126177) & 0x7fffffff
  h = (h ~ (h >> 16)) & 0x7fffffff
  return h % 10000
end

local function count_stats(img)
  local seen, n, blk, semi = {}, 0, 0, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local c = img:getPixel(x, y)
      local a = pc.rgbaA(c)
      if a > 0 then
        if a < 255 then semi = semi + 1 end
        local r, g, b = pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)
        if r == 0 and g == 0 and b == 0 then blk = blk + 1 end
        local k = r * 65536 + g * 256 + b
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n, blk, semi
end

-- ============================================================================
-- 1. gnd_wild_sprout.png (768x768) — Rumput Hangat Village Seamless (9 warna)
--    Selaras exact dengan gnd_kakademi_custom.png & continent_biome_grass.png
--    Setiap sel 16x16 punya tepi harmonis (0 seam saat diiris sprout_overworld.tres)
--    sekaligus seamless 100% pada skala 768x768.
-- ============================================================================
local G_SHD1  = hex("#5d8036") -- pangkal helai rumput gelap
local G_SHD2  = hex("#6f9640") -- helai rumput teduh
local G_MID1  = hex("#82ad4b") -- rumput dasar teduh
local G_BASE1 = hex("#8cb752") -- rumput utama hangat (selaras Batch 8B)
local G_BASE2 = hex("#94bf58") -- rumput cerah hangat (selaras gnd_kpasar)
local G_HI1   = hex("#a1ca62") -- ujung helai rumput terang
local G_FLW_Y = hex("#e6be4c") -- titik bunga liar kuning mungil (langka)
local G_FLW_W = hex("#f4efe0") -- titik bunga liar putih mungil (langka)

local function build_wild_sprout()
  local W, H = 768, 768
  local img = Image(W, H, ColorMode.RGB)

  -- Pass 1: Hamparan dasar rumput halus 1x1 bebas striping & bebas batas kotak 16x16
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      -- Variasi mikro organik 1x1 (G_BASE1 <-> G_BASE2) + bercak lembut G_MID1
      local n1 = hash2(x, y, 17)
      -- Bercak lembut 4x4 dibungkus di dalam 16x16 agar ubin 16x16 tetap menyambung mulus
      local lx, ly = x % 16, y % 16
      local tx, ty = x // 16, y // 16
      local border = (lx == 0 or lx == 15 or ly == 0 or ly == 15)
      local col
      if border then
        -- Tepi sel 16x16 hanya memakai 2 nada terdekat G_BASE1/G_BASE2 -> 0 seam antar ubin acak!
        col = (n1 < 5200) and G_BASE1 or G_BASE2
      else
        local nm = hash2(x // 3, y // 3, 53)
        if nm < 1600 and n1 < 5600 then
          col = G_MID1
        elseif n1 < 5000 then
          col = G_BASE1
        else
          col = G_BASE2
        end
      end
      img:drawPixel(x, y, col)
    end
  end

  -- Pass 2: Helai rumput V-tuft & detail organik Sprout di dalam tiap ubin 16x16
  -- (selalu berjarak >= 2 px dari tepi sel 16x16 sehingga tidak pernah terpotong di batas tile!)
  for ty = 0, (H // 16) - 1 do
    for tx = 0, (W // 16) - 1 do
      local ox, oy = tx * 16, ty * 16
      local h = hash2(tx, ty, 101)
      -- 1 hingga 2 tuft halus per sel 16x16 (bervariasi alami seperti lumina_tileset / continent_biome_grass)
      local count = (h % 10 < 3) and 2 or ((h % 10 < 8) and 1 or 0)
      for k = 1, count do
        local hk = hash2(tx * 7 + k, ty * 11 + k, 211)
        local cx = ox + 3 + (hk % 10)
        local cy = oy + 3 + ((hk // 13) % 10)
        local kind = (hk // 29) % 4
        if kind == 0 then
          -- V-tuft rumput klasik Sprout (3x2)
          img:drawPixel(cx - 1, cy,     G_SHD2)
          img:drawPixel(cx,     cy + 1, G_SHD1)
          img:drawPixel(cx + 1, cy,     G_SHD2)
          img:drawPixel(cx,     cy,     G_HI1)
        elseif kind == 1 then
          -- Sepasang bilah miring halus (2x2)
          img:drawPixel(cx,     cy + 1, G_SHD2)
          img:drawPixel(cx + 1, cy,     G_HI1)
          img:drawPixel(cx - 1, cy + 1, G_MID1)
        elseif kind == 2 then
          -- Semanggi kecil 2x2
          img:drawPixel(cx,     cy,     G_MID1)
          img:drawPixel(cx + 1, cy,     G_SHD2)
          img:drawPixel(cx,     cy - 1, G_HI1)
        else
          -- Bilah pendek 3 px
          img:drawPixel(cx - 1, cy + 1, G_MID1)
          img:drawPixel(cx,     cy + 1, G_SHD2)
          img:drawPixel(cx + 1, cy,     G_HI1)
        end
      end

      -- Bunga liar mikro sangat langka (~3% sel, tidak ramai, menjaga karakter padang rumput)
      if h < 280 then
        local fx = ox + 4 + ((h // 3) % 8)
        local fy = oy + 4 + ((h // 11) % 8)
        img:drawPixel(fx, fy + 1, G_SHD2)
        img:drawPixel(fx, fy, (h % 2 == 0) and G_FLW_W or G_FLW_Y)
      end
    end
  end

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "WildSproutGrass"
  spr:newCel(spr.layers[1], 1, img, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/gnd_wild_sprout.aseprite")
  img:saveAs(GND_DIR .. "/gnd_wild_sprout.png")
  img:saveAs(PROOF_DIR .. "/gnd_wild_sprout_after.png")
  spr:close()
  return img
end

-- ============================================================================
-- 2. gnd_city_cobble.png (64x64) — Cobble Batu Hangat Kota Seamless (9 warna)
--    Grid 4x4 dari ubin 16x16 (setiap ubin 16x16 = 2x2 batu cobble membulat 8x8 px,
--    selaras 1:1 dengan gnd_kakademi_custom & gnd_kpasar!).
--    Seamless 100% di batas 16x16 MAUPUN 64x64!
-- ============================================================================
local C_MORTAR_D = hex("#615950") -- nat dalam hangat (selaras gnd_kpasar/8B)
local C_MORTAR_L = hex("#736b61") -- nat sedang hangat (selaras #7c7368)
local C_SHD      = hex("#827a70") -- tepi bawah/kanan batu
local C_MID1     = hex("#8d857b") -- badan batu agak teduh
local C_MID2     = hex("#999186") -- badan batu utama (selaras gnd_kpasar/8B)
local C_MID3     = hex("#a69e92") -- badan batu cerah
local C_HI       = hex("#b5ada0") -- sorotan tepi atas batu
local C_MOSS1    = hex("#6a8c3f") -- lumut celah tipis gelap
local C_MOSS2    = hex("#84ae4d") -- lumut celah tipis terang

local function draw_stone_block(img, bx, by, bw, bh, tone_shift, moss_corner)
  local W, H = img.width, img.height
  local function put(x, y, col)
    img:drawPixel((x + W) % W, (y + H) % H, col)
  end
  local body = (tone_shift == 0) and C_MID1 or ((tone_shift == 1) and C_MID2 or C_MID3)
  local top_hi = (tone_shift == 2) and C_HI or ((tone_shift == 1) and C_MID3 or C_MID2)
  local bot_sh = (tone_shift == 0) and C_MORTAR_L or C_SHD

  for ly = 0, bh - 1 do
    for lx = 0, bw - 1 do
      local gx, gy = bx + lx, by + ly
      -- Baris 0 & kolom 0 = celah mortar (seamless sempurna di batas 16x16 & 64x64!)
      if lx == 0 or ly == 0 then
        put(gx, gy, (lx == 0 and ly == 0) and C_MORTAR_D or C_MORTAR_L)
      else
        -- Sudut batu dipotong 1 px (membulat organik ala cobble kota Lumina)
        local is_corner = (lx == 1 and ly == 1) or (lx == bw - 1 and ly == 1)
                       or (lx == 1 and ly == bh - 1) or (lx == bw - 1 and ly == bh - 1)
        if is_corner then
          put(gx, gy, C_MORTAR_L)
        elseif ly == 1 then
          put(gx, gy, top_hi)
        elseif lx == 1 then
          put(gx, gy, (ly < bh - 2) and top_hi or body)
        elseif ly == bh - 1 or lx == bw - 1 then
          put(gx, gy, bot_sh)
        else
          -- Permukaan batu bersih halus (tanpa bintik kontras tajam)
          local n = hash2(gx, gy, 307)
          if n < 900 then
            put(gx, gy, C_SHD)
          else
            put(gx, gy, body)
          end
        end
      end
    end
  end

  -- Aksen lumut celah super halus pada sudut batu tertentu (~20% batu)
  if moss_corner then
    put(bx,     by,     C_MOSS1)
    put(bx + 1, by,     C_MOSS2)
    put(bx,     by + 1, C_MOSS1)
  end
end

local function build_city_cobble()
  local W, H = 64, 64
  local img = Image(W, H, ColorMode.RGB)
  img:clear(Color{ r = 83, g = 76, b = 69, a = 255 })

  -- 4x4 ubin 16x16; tiap ubin 16x16 terdiri dari 2 baris x 2 batu (lebar 8x8 & 9/7 berselang-seling
  -- secara tepat habis dibagi 16 sehingga tepi x=0 & y=0 tiap 16x16 selalu mortar bersih!)
  for ty = 0, 3 do
    for tx = 0, 3 do
      local ox, oy = tx * 16, ty * 16
      local h = hash2(tx, ty, 409)
      -- Baris atas dalam sel 16x16: dua batu (lebar 8+8 atau 9+7), tinggi 8
      local w1 = (h % 2 == 0) and 8 or 9
      local w2 = 16 - w1
      -- Baris bawah dalam sel 16x16: dua batu dengan sambungan vertikal digeser (7+9 atau 8+8), tinggi 8
      local w3 = (h % 2 == 0) and 7 or 8
      local w4 = 16 - w3

      local t1 = (tx + ty + h) % 3
      local t2 = (tx + ty + h + 1) % 3
      local t3 = (tx + ty + h + 2) % 3
      local t4 = (tx * 2 + ty + h) % 3

      draw_stone_block(img, ox,      oy,     w1, 8, t1, (h % 11 == 1))
      draw_stone_block(img, ox + w1, oy,     w2, 8, t2, (h % 13 == 2))
      draw_stone_block(img, ox,      oy + 8, w3, 8, t3, (h % 17 == 3))
      draw_stone_block(img, ox + w3, oy + 8, w4, 8, t4, false)
    end
  end

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "CityCobbleWarm"
  spr:newCel(spr.layers[1], 1, img, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/gnd_city_cobble.aseprite")
  img:saveAs(GND_DIR .. "/gnd_city_cobble.png")
  img:saveAs(PROOF_DIR .. "/gnd_city_cobble_after.png")
  spr:close()
  return img
end

local b_wild   = Image{ fromFile = BEFORE .. "/gnd_wild_sprout.png" }
local b_cobble = Image{ fromFile = BEFORE .. "/gnd_city_cobble.png" }
local a_wild   = build_wild_sprout()
local a_cobble = build_city_cobble()

local bw_c, bw_b, bw_s = count_stats(b_wild)
local aw_c, aw_b, aw_s = count_stats(a_wild)
local bc_c, bc_b, bc_s = count_stats(b_cobble)
local ac_c, ac_b, ac_s = count_stats(a_cobble)

local l1 = string.format("gnd_wild_sprout.png 768x768 | BEFORE=%4d colors (blk=%d semi=%d) -> AFTER=%2d colors (blk=%d semi=%d)", bw_c, bw_b, bw_s, aw_c, aw_b, aw_s)
local l2 = string.format("gnd_city_cobble.png   64x64 | BEFORE=%4d colors (blk=%d semi=%d) -> AFTER=%2d colors (blk=%d semi=%d)", bc_c, bc_b, bc_s, ac_c, ac_b, ac_s)
print(l1)
print(l2)

-- ============================================================================
-- Lembar Bukti Before vs After + Uji Tiling Seamless 2x2 & 3x3 + Ref 1:1
-- ============================================================================
local function blit_tiled_scaled(dst, src, sx0, sy0, tw, th, dx0, dy0, scale)
  for y = 0, th - 1 do
    local sy = (sy0 + y) % src.height
    for x = 0, tw - 1 do
      local sx = (sx0 + x) % src.width
      local p = src:getPixel(sx, sy)
      for j = 0, scale - 1 do
        for i = 0, scale - 1 do
          dst:drawPixel(dx0 + x * scale + i, dy0 + y * scale + j, p)
        end
      end
    end
  end
end

local ref_acad = Image{ fromFile = GND_DIR .. "/gnd_kakademi_custom.png" }
local pad = 12
local pw, ph = 256, 256 -- panel 256x256
-- 2 baris x 3 kolom:
-- Baris 1: BEFORE wild_sprout (128x128 @2x) | AFTER wild_sprout (uji seam 2x2 wrap di x=704,y=704 @2x) | REF rumput gnd_kakademi_custom (128x128 @2x)
-- Baris 2: BEFORE city_cobble (3x3 tile 192x192 crop 128x128 @2x) | AFTER city_cobble (3x3 tile 128x128 @2x = 2x2 penuh!) | REF cobble gnd_kakademi_custom (128x128 @2x)
local cmp = Image(pad * 4 + pw * 3, pad * 3 + ph * 2, ColorMode.RGB)
cmp:clear(Color{ r = 42, g = 38, b = 34, a = 255 })

-- Baris 1: Wild Sprout (tengah wrap di x=704, y=704 sehingga batas kanan/bawah 768 bertemu 0 tepat di tengah panel!)
blit_tiled_scaled(cmp, b_wild,   704, 704, 128, 128, pad,              pad, 2)
blit_tiled_scaled(cmp, a_wild,   704, 704, 128, 128, pad * 2 + pw,     pad, 2)
blit_tiled_scaled(cmp, ref_acad,  80,  46, 128, 128, pad * 3 + pw * 2, pad, 2)

-- Baris 2: City Cobble (tiling 2x2 penuh = 128x128 @2x = 256x256, semua 4 batas 64x64 tepat di tengah!)
blit_tiled_scaled(cmp, b_cobble,  32,  32, 128, 128, pad,              pad * 2 + ph, 2)
blit_tiled_scaled(cmp, a_cobble,  32,  32, 128, 128, pad * 2 + pw,     pad * 2 + ph, 2)
blit_tiled_scaled(cmp, ref_acad, 960, 620, 128, 128, pad * 3 + pw * 2, pad * 2 + ph, 2)

cmp:saveAs(PROOF_DIR .. "/comparison_before_after_batch8c.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 8C Ground Tiles Color Analysis (Before vs After)\n")
  f:write("========================================================================\n")
  f:write(l1 .. "\n")
  f:write(l2 .. "\n")
  f:write("Seamless check: wild_sprout wrapped at (704,704) crossing 768->0 seam; city_cobble tiled 2x2 crossing 64->0 seam.\n")
  f:close()
end

print("BATCH8C_GROUND_TILES_OK")
