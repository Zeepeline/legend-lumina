-- ============================================================================
-- Legenda Lumina — Batch 8B: Redesign Palet & Tekstur gnd_kakademi_custom.png
-- Target: 1408x992, <= 48 warna diskrit (29 warna), 0 #000000, 0 semi-alpha.
-- Geometri jalan, plaza, lingkaran kompas, tangga teras, kerb, & taman 100% UTUH.
-- Menyelaraskan rumput neon #72e521 -> rumput hangat Desa/Kota (gnd_kpasar/kgate)
-- & paving oranye-persik -> batu kapur hangat Akademi/Kota + cobble abu hangat.
-- 0 .py! Murni Aseprite Lua.
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local GND_DIR   = BASE .. "/godot/assets/art/ground"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch8b"
local BEFORE_IN = "/tmp/batch8b_before/gnd_kakademi_custom.png"

local function hex(h)
  h = h:gsub("#", "")
  return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) }
end

local function pack_col(c)
  return app.pixelColor.rgba(c[1], c[2], c[3], 255)
end

-- 8 nada rumput hangat Desa/Kota Lumina (selaras gnd_kpasar #97c358..#9fcb60 & continent_biome_grass)
local GRASS = {
  pack_col(hex("#4f6e2f")), -- 1: bayangan terdalam / tepi semak
  pack_col(hex("#618438")), -- 2: bayangan kerb / pangkal helai rumput
  pack_col(hex("#739b43")), -- 3: rumput teduh / helai rumput
  pack_col(hex("#84b04c")), -- 4: rumput dasar agak teduh
  pack_col(hex("#8eb953")), -- 5: rumput utama hangat (selaras gnd_kpasar)
  pack_col(hex("#96c159")), -- 6: rumput cerah hangat (selaras gnd_kpasar #98c459)
  pack_col(hex("#a2cc62")), -- 7: sorotan rumput / tepi terang
  pack_col(hex("#b3d56f")), -- 8: sorotan puncak border Sprout
}

-- 8 nada batu kapur plaza, jalan utama, & kerb (selaras gnd_kpasar/gnd_kgate, sedikit hangat Akademi)
local LIMESTONE = {
  pack_col(hex("#6d6356")), -- 1: bayangan terdalam kerb / celah tangga
  pack_col(hex("#84796a")), -- 2: tepi gelap kerb / garis lingkaran kompas
  pack_col(hex("#9d9281")), -- 3: nat batu kapur dalam
  pack_col(hex("#b3a896")), -- 4: nat batu kapur utama
  pack_col(hex("#c7bdaa")), -- 5: ubin batu kapur teduh
  pack_col(hex("#d7cebc")), -- 6: ubin batu kapur sedang
  pack_col(hex("#e4dccb")), -- 7: ubin batu kapur utama
  pack_col(hex("#efe9db")), -- 8: sorotan kerb & ubin cerah
}

-- 8 nada cobble abu-kecokelatan hangat (fondasi bangunan + halaman asrama kanan bawah)
local COBBLE = {
  pack_col(hex("#3e3934")), -- 1: bayangan tangga / celah terdalam (bukan #000000)
  pack_col(hex("#4f4943")), -- 2: nat fondasi gelap
  pack_col(hex("#605952")), -- 3: batu fondasi gelap
  pack_col(hex("#70685f")), -- 4: batu fondasi terang / nat asrama
  pack_col(hex("#7f776d")), -- 5: nat cobble kota
  pack_col(hex("#90887d")), -- 6: batu cobble asrama sedang
  pack_col(hex("#a29a8e")), -- 7: batu cobble asrama terang
  pack_col(hex("#b5ada0")), -- 8: sorotan cobble
}

-- 5 warna aksen bunga kecil & ornamen emas lingkaran kompas
local A_WHITE = pack_col(hex("#f6f2e6"))
local A_GOLD1 = pack_col(hex("#e6be4c"))
local A_GOLD2 = pack_col(hex("#c49635"))
local A_BLUE  = pack_col(hex("#74a8cf"))
local A_PINK  = pack_col(hex("#d9828f"))

local function hash2(x, y, s)
  -- Bit-mix 32-bit bebas pola garis/periodik
  local h = (x * 73856093) ~ (y * 19349663) ~ (s * 83492791)
  h = ((h ~ (h >> 13)) * 1274126177) & 0x7fffffff
  h = (h ~ (h >> 16)) & 0x7fffffff
  return h % 10000
end

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function count_stats(img)
  local seen, n, blk, semi = {}, 0, 0, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      local a = app.pixelColor.rgbaA(p)
      if a > 0 then
        if a < 255 then semi = semi + 1 end
        local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
        if r == 0 and g == 0 and b == 0 then blk = blk + 1 end
        local k = r * 65536 + g * 256 + b
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n, blk, semi
end

local src = Image{ fromFile = BEFORE_IN }
local W, H = src.width, src.height
local dst = Image(W, H, ColorMode.RGB)

-- Klasifikasi zona awal:
-- 0 = lain/aksen, 1 = rumput datar (neon/taman), 2 = rumput border organik, 3 = batu kapur, 4 = cobble
local kind = {}
for y = 0, H - 1 do
  kind[y] = {}
  for x = 0, W - 1 do
    local p = src:getPixel(x, y)
    local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
    local lum = 0.299 * r + 0.587 * g + 0.114 * b

    local is_border = (x < 34 or x >= W - 34 or y < 44)

    -- 1. Aksen bunga & emas kompas (hanya di dalam distrik, bukan rumput border Sprout)
    if (not is_border) and b > r + 22 and b > g + 4 then
      dst:drawPixel(x, y, A_BLUE)
      kind[y][x] = 0
    elseif (not is_border) and r >= 175 and g >= 120 and b <= 105 and (r - g) >= 16 and (r - g) <= 72 and (g - b) >= 35 then
      -- Emas medali kompas & bunga kuning hangat (cek SEBELUM pink!)
      dst:drawPixel(x, y, (lum >= 168) and A_GOLD1 or A_GOLD2)
      kind[y][x] = 0
    elseif (not is_border) and r > g + 34 and r > b + 16 and g < 185 and b >= g - 28 then
      dst:drawPixel(x, y, A_PINK)
      kind[y][x] = 0
    elseif (not is_border) and r >= 244 and g >= 242 and b >= 234 then
      dst:drawPixel(x, y, A_WHITE)
      kind[y][x] = 0

    -- 2. Rumput (hijau dominan, termasuk sorotan kuning-hijau Sprout di tepi luar)
    elseif (g > r + 4 and g > b + 14) or (is_border and g >= r - 14 and g > b + 28) then
      -- Cek apakah piksel termasuk rumput datar neon (#72e521) atau taman asrama (#83cb41)
      local is_neon = (r >= 95 and r <= 145 and g >= 210 and b <= 62)
      local is_lawn = (r >= 115 and r <= 155 and g >= 185 and g <= 215 and b >= 48 and b <= 85)
      if is_neon or is_lawn then
        -- Tekstur rumput halus 1x1 serasi gnd_kpasar/gnd_kgate (tanpa garis/striping)
        local n1 = hash2(x, y, 13)
        local n_macro = hash2(x // 6, y // 6, 29)
        local base_idx
        if n_macro < 2400 then
          base_idx = (n1 < 6500) and 5 or 6
        elseif n_macro > 7800 then
          base_idx = (n1 < 7000) and 6 or 5
        else
          base_idx = (n1 < 5000) and 5 or 6
        end
        dst:drawPixel(x, y, GRASS[base_idx])
        kind[y][x] = 1
      else
        -- Rumput border Sprout / semak tepi / tuft hijau eksisting
        -- Pemetaan luminans 85..215 -> GRASS[1..8]
        local t = clamp((lum - 88) / (212 - 88), 0.0, 1.0)
        local idx = clamp(math.floor(t * 7 + 0.5) + 1, 1, 8)
        dst:drawPixel(x, y, GRASS[idx])
        kind[y][x] = 2
      end

    -- 3. Paving Plaza, Jalan Utama, & Kerb hangat (r - b >= 22 dan cukup hangat/terang)
    elseif (r - b) >= 22 and r >= g - 4 and g >= b and lum >= 102 then
      -- Petakan luminans plaza & kerb (102..240) -> LIMESTONE[1..8]
      -- Perhatikan:
      --   #ffe5c1..#f9d9b6 punya lum 220..233 -> L7 (ubin utama #e4dccb) / L8 (#efe9db)
      --   #f0e6ce / #f2e8d2 kerb terang lum 228..233 -> L8
      --   #caad8c / #c2b298 nat plaza lum 176..182 -> L4 (#b3a896) / L5 (#c7bdaa)
      --   #988a72 / #84745e / #766654 kerb gelap lum 105..140 -> L1..L3
      local idx
      if lum >= 230 then idx = 8
      elseif lum >= 214 then idx = 7
      elseif lum >= 194 then idx = 6
      elseif lum >= 176 then idx = 5
      elseif lum >= 156 then idx = 4
      elseif lum >= 134 then idx = 3
      elseif lum >= 114 then idx = 2
      else idx = 1 end
      dst:drawPixel(x, y, LIMESTONE[idx])
      kind[y][x] = 3

    -- 4. Paving Cobble (fondasi bangunan + halaman asrama + bayangan tangga)
    else
      -- Petakan luminans 50..185 -> COBBLE[1..8]
      --   bayangan tangga / sudut gelap (lum < 68) -> S1 (#3e3934)
      --   nat fondasi gelap (#4e4642, lum 71) -> S2 (#4f4943)
      --   batu fondasi (#605a56..#635e5b, lum 91..95) -> S3 (#605952)
      --   tepi fondasi (#766654..#7a7572, lum 105..119) -> S4 (#70685f)
      --   batu cobble halaman (#7e7976..#898480, lum 121..133) -> S5/S6 (#7f776d / #90887d)
      --   sorotan cobble (#8d8884..#b5, lum 136..170) -> S7/S8 (#a29a8e / #b5ada0)
      local idx
      if lum >= 158 then idx = 8
      elseif lum >= 138 then idx = 7
      elseif lum >= 125 then idx = 6
      elseif lum >= 112 then idx = 5
      elseif lum >= 98 then idx = 4
      elseif lum >= 82 then idx = 3
      elseif lum >= 66 then idx = 2
      else idx = 1 end
      dst:drawPixel(x, y, COBBLE[idx])
      kind[y][x] = 4
    end
  end
end

-- Pass 2: Sentuhan hand-crafted pada zona rumput datar (kind == 1)
-- (a) Bayangan halus 1-2 px di bawah kerb batu atas (agar rumput terasa duduk alami)
-- (b) Helai rumput piksel V/tuft jarang (seperti gnd_kpasar & continent_biome_grass)
local function is_grass(x, y)
  if x < 0 or x >= W or y < 0 or y >= H then return false end
  local k = kind[y][x]
  return k == 1 or k == 2
end

local function is_flat_grass_interior(x, y, pad)
  for dy = -pad, pad do
    for dx = -pad, pad do
      if x + dx < 0 or x + dx >= W or y + dy < 0 or y + dy >= H then return false end
      if kind[y + dy][x + dx] ~= 1 then return false end
    end
  end
  return true
end

for y = 1, H - 2 do
  for x = 1, W - 2 do
    if kind[y][x] == 1 then
      -- Tepi tepat di bawah batu/kerb (atas bukan rumput)
      if not is_grass(x, y - 1) then
        dst:drawPixel(x, y, GRASS[3])
      elseif not is_grass(x, y - 2) and (hash2(x, y, 5) % 10 < 7) then
        dst:drawPixel(x, y, GRASS[4])
      -- Tepi kiri/kanan bersentuhan batu
      elseif (not is_grass(x - 1, y)) or (not is_grass(x + 1, y)) then
        dst:drawPixel(x, y, GRASS[4])
      end
    end
  end
end

-- Tambahkan helai rumput mikro (V-tuft 3x2 px) jarang & lembut di area dalam rumput datar
for cy = 5, H - 6, 10 do
  for cx = 5, W - 6, 10 do
    local h = hash2(cx, cy, 41)
    if h < 1100 then
      local tx = cx + (h % 5) - 2
      local ty = cy + ((h // 7) % 5) - 2
      if is_flat_grass_interior(tx, ty, 3) then
        local style = (h // 31) % 3
        if style == 0 then
          -- Tuft V lembut (3x2)
          dst:drawPixel(tx - 1, ty,     GRASS[4])
          dst:drawPixel(tx,     ty + 1, GRASS[3])
          dst:drawPixel(tx + 1, ty,     GRASS[4])
          dst:drawPixel(tx,     ty,     GRASS[7])
        elseif style == 1 then
          -- Helai miring 2 px halus
          dst:drawPixel(tx,     ty + 1, GRASS[4])
          dst:drawPixel(tx + 1, ty,     GRASS[7])
        else
          -- Bercak daun kecil 2x1 lembut
          dst:drawPixel(tx,     ty,     GRASS[4])
          dst:drawPixel(tx + 1, ty,     GRASS[4])
          dst:drawPixel(tx,     ty - 1, GRASS[7])
        end
      end
    end
  end
end

-- Simpan master .aseprite & ekspor in-place ke godot/assets/art/ground/gnd_kakademi_custom.png
local spr = Sprite(W, H, ColorMode.RGB)
spr.layers[1].name = "KakademiGround"
spr:newCel(spr.layers[1], 1, dst, Point(0, 0))
spr:saveAs(SRC_DIR .. "/gnd_kakademi_custom.aseprite")
dst:saveAs(GND_DIR .. "/gnd_kakademi_custom.png")
dst:saveAs(PROOF_DIR .. "/gnd_kakademi_custom_after.png")
spr:close()

local b_col, b_blk, b_semi = count_stats(src)
local a_col, a_blk, a_semi = count_stats(dst)
local summary = string.format(
  "gnd_kakademi_custom.png %dx%d | BEFORE=%d colors (black=%d semi=%d) -> AFTER=%d colors (black=%d semi=%d)",
  W, H, b_col, b_blk, b_semi, a_col, a_blk, a_semi
)
print(summary)

-- ============================================================================
-- Bukti 1: Tampilan Penuh Before vs After (diperkecil nearest 1:2 berdampingan)
-- ============================================================================
local function blit_half(out, im, dx, dy)
  local hw, hh = im.width // 2, im.height // 2
  for y = 0, hh - 1 do
    for x = 0, hw - 1 do
      out:drawPixel(dx + x, dy + y, im:getPixel(x * 2, y * 2))
    end
  end
end

local hw, hh, pad = W // 2, H // 2, 12
local full_cmp = Image(hw * 2 + pad * 3, hh + pad * 2, ColorMode.RGB)
full_cmp:clear(Color{ r = 46, g = 42, b = 38, a = 255 })
blit_half(full_cmp, src, pad, pad)
blit_half(full_cmp, dst, hw + pad * 2, pad)
full_cmp:saveAs(PROOF_DIR .. "/comparison_full_before_after_batch8b.png")

-- ============================================================================
-- Bukti 2: Crop 1:1 Plaza + Rumput + Kompas + Tangga + Taman Asrama
--          berdampingan dengan gnd_kpasar_custom & gnd_kgate_custom (skala 2x nearest)
-- ============================================================================
local function blit_crop_scaled(out, im, sx, sy, sw, sh, dx, dy, k)
  for y = 0, sh - 1 do
    for x = 0, sw - 1 do
      local p = im:getPixel(sx + x, sy + y)
      for j = 0, k - 1 do
        for i = 0, k - 1 do
          out:drawPixel(dx + x * k + i, dy + y * k + j, p)
        end
      end
    end
  end
end

local kpasar = Image{ fromFile = GND_DIR .. "/gnd_kpasar_custom.png" }
local kgate  = Image{ fromFile = GND_DIR .. "/gnd_kgate_custom.png" }

-- 3 baris x 3 kolom panel crop 180x140 @ 2x = 360x280:
-- Baris 1: BEFORE Plaza+Rumput+Tangga | AFTER Plaza+Rumput+Tangga | REF gnd_kpasar (Plaza+Rumput+Cobble)
-- Baris 2: BEFORE Kompas+Paving       | AFTER Kompas+Paving       | REF gnd_kgate  (Rumput+Cobble+Jalan)
-- Baris 3: BEFORE Taman Bunga+Border  | AFTER Taman Bunga+Border  | REF gnd_kpasar (Border Sprout+Rumput)
local cw, ch, K = 180, 140, 2
local pw, ph = cw * K, ch * K
local crop_cmp = Image(pw * 3 + pad * 4, ph * 3 + pad * 4, ColorMode.RGB)
crop_cmp:clear(Color{ r = 46, g = 42, b = 38, a = 255 })

-- Baris 1 (Plaza + rumput + fondasi bangunan + garis tangga: x=460, y=520)
blit_crop_scaled(crop_cmp, src,    460, 520, cw, ch, pad,              pad, K)
blit_crop_scaled(crop_cmp, dst,    460, 520, cw, ch, pad * 2 + pw,     pad, K)
blit_crop_scaled(crop_cmp, kpasar, 540, 340, cw, ch, pad * 3 + pw * 2, pad, K)

-- Baris 2 (Kompas + Plaza + Cobble kanan bawah: x=680, y=690)
blit_crop_scaled(crop_cmp, src,    680, 690, cw, ch, pad,              pad * 2 + ph, K)
blit_crop_scaled(crop_cmp, dst,    680, 690, cw, ch, pad * 2 + pw,     pad * 2 + ph, K)
blit_crop_scaled(crop_cmp, kgate,  1120, 420, cw, ch, pad * 3 + pw * 2, pad * 2 + ph, K)

-- Baris 3 (Taman asrama berbunga + tepi border Sprout atas-kanan: x=860, y=490)
blit_crop_scaled(crop_cmp, src,    860, 490, cw, ch, pad,              pad * 3 + ph * 2, K)
blit_crop_scaled(crop_cmp, dst,    860, 490, cw, ch, pad * 2 + pw,     pad * 3 + ph * 2, K)
blit_crop_scaled(crop_cmp, kpasar, 1400, 0,  cw, ch, pad * 3 + pw * 2, pad * 3 + ph * 2, K)

crop_cmp:saveAs(PROOF_DIR .. "/comparison_crops_1x1_batch8b.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 8B Akademi Ground Color Analysis (Before vs After)\n")
  f:write("=========================================================================\n")
  f:write(summary .. "\n")
  f:write("Palette breakdown: 8 Grass + 8 Limestone Plaza/Curb + 8 Warm Cobble + 5 Flower/Emblem Accents (max 29 colors)\n")
  f:write("Reference alignment: gnd_kpasar_custom.png, gnd_kgate_custom.png, continent_biome_grass.png\n")
  f:close()
end

print("BATCH8B_KAKADEMI_GROUND_OK")
