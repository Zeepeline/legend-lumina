-- ============================================================================
-- Legenda Lumina — Batch 9A: Sapu Bersih 10 Ornamen UI Grimoire & Combo
-- Target (dimensi persis asli, 0 #000000, 0 semi-alpha):
--   - 5 ikon mikro Grimoire (<= 10 warna): flourish, ic_heart, cursor, ic_leaf, star4
--   - 4 sulur sudut Grimoire (<= 14 warna): vine_tl, vine_tr, vine_bl, vine_br
--   - 1 ikon kombo (<= 12 warna): combo/combo_pasang.png
-- 0 .py! Murni Aseprite Lua.
-- ============================================================================

local ROOT      = "/Users/herlambang/Documents/legend-lumina"
local UI_DIR    = ROOT .. "/godot/assets/art/ui"
local SRC_DIR   = ROOT .. "/tools/art/buildings_50deg/ui_grimoire_batch9a"
local PROOF_DIR = ROOT .. "/docs/previews/ui_grimoire_batch9a"
local BEFORE    = "/tmp/batch9a_before"

app.fs.makeDirectory(SRC_DIR)
app.fs.makeDirectory(PROOF_DIR)

local pc = app.pixelColor

local function hex(h)
  h = h:gsub("#", "")
  return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) }
end

local function pack(c)
  return pc.rgba(c[1], c[2], c[3], 255)
end

local function nearest_color(r, g, b, palette)
  local best_c = palette[1]
  local best_d = 1e18
  for _, c in ipairs(palette) do
    -- Jarak RGB berbobot persepsi
    local dr, dg, db = r - c[1], g - c[2], b - c[3]
    local d = 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
    if d < best_d then best_d = d; best_c = c end
  end
  return pack(best_c)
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

-- Helper buang piksel terisolasi 1 px (speckle noise pasca-threshold alpha)
local function remove_isolated_specks(img, min_neighbors)
  local W, H = img.width, img.height
  local drop = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if pc.rgbaA(img:getPixel(x, y)) > 0 then
        local nb = 0
        for dy = -1, 1 do
          for dx = -1, 1 do
            if not (dx == 0 and dy == 0) then
              local nx, ny = x + dx, y + dy
              if nx >= 0 and nx < W and ny >= 0 and ny < H then
                if pc.rgbaA(img:getPixel(nx, ny)) > 0 then nb = nb + 1 end
              end
            end
          end
        end
        if nb < min_neighbors then drop[#drop + 1] = { x, y } end
      end
    end
  end
  local zero = pc.rgba(0, 0, 0, 0)
  for _, pt in ipairs(drop) do img:drawPixel(pt[1], pt[2], zero) end
end

-- Kuantisasi presisi berbasis palet diskrit + hard alpha cutoff
local function quantize_crisp(src, palette, alpha_cutoff, clean_specks)
  local W, H = src.width, src.height
  local dst = Image(W, H, ColorMode.RGB)
  dst:clear(Color{ r = 0, g = 0, b = 0, a = 0 })
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local p = src:getPixel(x, y)
      local a = pc.rgbaA(p)
      if a >= alpha_cutoff then
        local r, g, b = pc.rgbaR(p), pc.rgbaG(p), pc.rgbaB(p)
        dst:drawPixel(x, y, nearest_color(r, g, b, palette))
      end
    end
  end
  if clean_specks and clean_specks > 0 then
    remove_isolated_specks(dst, clean_specks)
  end
  return dst
end

-- Palet khusus per kelompok (semua bebas #000000, selaras ivory_hud & Grimoire hangat)
local PAL_VINE = {
  hex("#2b1d14"), -- tinta outline hangat
  hex("#433221"), -- batang / urat gelap
  hex("#566c31"), -- daun teduh dalam
  hex("#708c3e"), -- daun sedang
  hex("#8fab52"), -- daun cerah
  hex("#b0c970"), -- sorotan daun
}

local PAL_VINE_BR = {
  hex("#2b1d14"), -- tinta outline hangat
  hex("#433221"), -- batang / urat gelap
  hex("#566c31"), -- daun teduh dalam
  hex("#708c3e"), -- daun sedang
  hex("#8fab52"), -- daun cerah
  hex("#b0c970"), -- sorotan daun
  hex("#cbb694"), -- kelopak bunga teduh
  hex("#ebe0c9"), -- kelopak bunga utama
  hex("#faf4e4"), -- sorotan kelopak bunga
  hex("#c98f2e"), -- inti bunga emas teduh
  hex("#f2c64b"), -- inti bunga emas terang
}

local PAL_FLOURISH = {
  hex("#2b1d14"), -- outline tinta
  hex("#566c31"), -- daun gelap
  hex("#769442"), -- daun sedang
  hex("#9eb85d"), -- daun terang
  hex("#b38e54"), -- pita emas teduh
  hex("#d9b980"), -- pita emas sedang
  hex("#f2deb4"), -- pita krem terang
}

local PAL_HEART = {
  hex("#2b1d14"), -- outline tinta
  hex("#8f2c22"), -- bayangan hati rubi
  hex("#cc4b39"), -- merah hati utama
  hex("#ea6e57"), -- sorotan hati
  hex("#f7b29e"), -- kilau atas
}

local PAL_CURSOR = {
  hex("#2b1d14"), -- outline tinta
  hex("#6e5338"), -- bevel gelap
  hex("#bfa47c"), -- bayangan gading
  hex("#eadcc0"), -- isi gading hangat
  hex("#fbf6e8"), -- sorotan gading
}

local PAL_LEAF = {
  hex("#2b1d14"), -- outline tinta
  hex("#52682f"), -- urat / bayangan daun
  hex("#728f40"), -- daun utama
  hex("#95b257"), -- daun cerah
  hex("#bbd47a"), -- sorotan daun
}

local PAL_STAR4 = {
  hex("#2b1d14"), -- outline tinta
  hex("#8c6020"), -- ujung emas teduh
  hex("#d49e35"), -- emas utama
  hex("#f5cf5e"), -- emas terang
  hex("#fff6d1"), -- inti kilau bintang
}

local PAL_COMBO_PASANG = {
  hex("#241410"), -- 1: outline cokelat gelap Arka
  hex("#4d2d1d"), -- 2: rambut/celana gelap
  hex("#78482a"), -- 3: rambut/sabuk terang
  hex("#d48e66"), -- 4: kulit teduh
  hex("#f7c598"), -- 5: kulit terang
  hex("#284a2a"), -- 6: tunik hijau gelap
  hex("#48753d"), -- 7: tunik hijau sedang
  hex("#d6a43e"), -- 8: aksen emas/kerah
  hex("#1c52b8"), -- 9: air pasang biru dalam
  hex("#2f80ed"), -- 10: air pasang biru cerah
  hex("#7ad4f6"), -- 11: busa cyan air
  hex("#eef8ff"), -- 12: busa putih & putih mata
}

-- Pemrosesan khusus grimoire_flourish (garis horizontal tipis punya alpha ~80-130, jadi threshold 72 menjaga garis utuh!)
local JOBS = {
  { rel = "grimoire_flourish.png",  pal = PAL_FLOURISH,     cut = 76,  specks = 1, max_w = 10 },
  { rel = "grimoire_ic_heart.png",  pal = PAL_HEART,        cut = 128, specks = 2, max_w = 10 },
  { rel = "grimoire_cursor.png",    pal = PAL_CURSOR,       cut = 124, specks = 2, max_w = 10 },
  { rel = "grimoire_ic_leaf.png",   pal = PAL_LEAF,         cut = 124, specks = 2, max_w = 10 },
  { rel = "grimoire_star4.png",     pal = PAL_STAR4,        cut = 118, specks = 2, max_w = 10 },
  { rel = "grimoire_vine_tl.png",   pal = PAL_VINE,         cut = 108, specks = 1, max_w = 14 },
  { rel = "grimoire_vine_tr.png",   pal = PAL_VINE,         cut = 108, specks = 1, max_w = 14 },
  { rel = "grimoire_vine_bl.png",   pal = PAL_VINE,         cut = 108, specks = 1, max_w = 14 },
  { rel = "grimoire_vine_br.png",   pal = PAL_VINE_BR,      cut = 108, specks = 1, max_w = 14 },
  { rel = "combo/combo_pasang.png", pal = PAL_COMBO_PASANG, cut = 148, specks = 1, max_w = 12 },
}

local before_imgs, after_imgs, report = {}, {}, {}

for _, j in ipairs(JOBS) do
  local b_spr = app.open(BEFORE .. "/" .. j.rel)
  if not b_spr then error("Gagal membuka backup: " .. j.rel) end
  local b_img = Image(b_spr.width, b_spr.height, ColorMode.RGB)
  b_img:drawSprite(b_spr, 1, Point(0, 0))
  b_spr:close()

  local a_img = quantize_crisp(b_img, j.pal, j.cut, j.specks)

  local base_name = j.rel:gsub("/", "_"):gsub("%.png$", "")
  local spr = Sprite(a_img.width, a_img.height, ColorMode.RGB)
  spr.layers[1].name = "CrispUI"
  spr:newCel(spr.layers[1], 1, a_img, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/" .. base_name .. ".aseprite")
  spr:saveCopyAs(UI_DIR .. "/" .. j.rel)
  spr:saveCopyAs(PROOF_DIR .. "/" .. base_name .. "_after.png")
  spr:close()

  before_imgs[j.rel] = b_img
  after_imgs[j.rel]  = a_img

  local bc, bb, bs = count_stats(b_img)
  local ac, ab, as = count_stats(a_img)
  local line = string.format("%-24s %3dx%-3d | BEFORE=%4dw (semi=%4d) -> AFTER=%2dw (blk=%d semi=%d) limit<=%2d",
    j.rel, a_img.width, a_img.height, bc, bs, ac, ab, as, j.max_w)
  report[#report + 1] = line
  print(line)
end

-- ============================================================================
-- Lembar Bukti Before vs After di atas latar perkamen hangat (2x & 1x)
-- ============================================================================
local function alpha_blend(dst_c, src_c)
  local sa = pc.rgbaA(src_c)
  if sa == 0 then return dst_c end
  if sa == 255 then return src_c end
  local inv = 255 - sa
  local nr = math.floor((pc.rgbaR(src_c) * sa + pc.rgbaR(dst_c) * inv + 127) / 255)
  local ng = math.floor((pc.rgbaG(src_c) * sa + pc.rgbaG(dst_c) * inv + 127) / 255)
  local nb = math.floor((pc.rgbaB(src_c) * sa + pc.rgbaB(dst_c) * inv + 127) / 255)
  return pc.rgba(nr, ng, nb, 255)
end

local function blit_scaled(dst, src, dx, dy, scale)
  for y = 0, src.height - 1 do
    for x = 0, src.width - 1 do
      local sc = src:getPixel(x, y)
      if pc.rgbaA(sc) > 0 then
        for sy = 0, scale - 1 do
          for sx = 0, scale - 1 do
            local tx, ty = dx + x * scale + sx, dy + y * scale + sy
            if tx >= 0 and tx < dst.width and ty >= 0 and ty < dst.height then
              dst:drawPixel(tx, ty, alpha_blend(dst:getPixel(tx, ty), sc))
            end
          end
        end
      end
    end
  end
end

local function draw_rect(img, x0, y0, w, h, col)
  for y = y0, y0 + h - 1 do
    for x = x0, x0 + w - 1 do
      if x >= 0 and x < img.width and y >= 0 and y < img.height then
        img:drawPixel(x, y, col)
      end
    end
  end
end

-- Kanvas bukti 1160x660 (latar perkamen hangat #efe2c8 + panel gelap untuk cek tepi halo)
-- Baris 1 (y=16..180): 6 ikon kecil (5 Grimoire + combo_pasang), tiap sel: Before 2x | After 2x | After 1x
-- Baris 2 (y=196..412): 4 sulur sudut BEFORE 1x (kiri) vs AFTER 1x (kanan) di atas perkamen
-- Baris 3 (y=424..640): 4 sulur sudut AFTER 1x di atas latar gelap UI (#33271e) untuk bukti 0 halo!
local CW, CH = 1160, 660
local cmp = Image(CW, CH, ColorMode.RGB)
local parch   = pc.rgba(239, 226, 200, 255)
local dark_bg = pc.rgba(51, 39, 30, 255)
local sep     = pc.rgba(148, 122, 86, 255)
local frame   = pc.rgba(104, 82, 56, 255)
draw_rect(cmp, 0, 0, CW, CH, parch)
draw_rect(cmp, 0, 420, CW, CH - 420, dark_bg)
draw_rect(cmp, 0, 188, CW, 2, sep)
draw_rect(cmp, 0, 418, CW, 2, sep)

-- Baris 1: 6 ikon mikro + combo_pasang (slot 186 px)
local small_keys = {
  "grimoire_flourish.png",
  "grimoire_ic_heart.png",
  "grimoire_cursor.png",
  "grimoire_ic_leaf.png",
  "grimoire_star4.png",
  "combo/combo_pasang.png",
}
for i, k in ipairs(small_keys) do
  local x0 = 14 + (i - 1) * 190
  draw_rect(cmp, x0, 14, 182, 162, pc.rgba(229, 214, 184, 255))
  draw_rect(cmp, x0, 114, 182, 62, dark_bg)
  local bi, ai = before_imgs[k], after_imgs[k]
  local sc = (bi.width >= 40) and 2 or 3
  -- Atas: Before (kiri) vs After (kanan) di perkamen
  blit_scaled(cmp, bi, x0 + 44 - math.floor(bi.width * sc / 2), 62 - math.floor(bi.height * sc / 2), sc)
  blit_scaled(cmp, ai, x0 + 136 - math.floor(ai.width * sc / 2), 62 - math.floor(ai.height * sc / 2), sc)
  -- Bawah: After 1x (kiri) & After 2x (kanan) di latar gelap
  blit_scaled(cmp, ai, x0 + 44 - math.floor(ai.width / 2), 145 - math.floor(ai.height / 2), 1)
  local sc2 = (bi.width >= 40) and 1 or 2
  blit_scaled(cmp, ai, x0 + 136 - math.floor(ai.width * sc2 / 2), 145 - math.floor(ai.height * sc2 / 2), sc2)
end

-- Baris 2 (perkamen): 4 sulur BEFORE (atas-kiri) & AFTER (kanan) berdampingan 1x
local vine_keys = { "grimoire_vine_tl.png", "grimoire_vine_tr.png", "grimoire_vine_bl.png", "grimoire_vine_br.png" }
for i, k in ipairs(vine_keys) do
  local x0 = 16 + (i - 1) * 284
  draw_rect(cmp, x0, 206, 272, 198, pc.rgba(232, 218, 190, 255))
  draw_rect(cmp, x0 + 136, 206, 1, 198, frame)
  blit_scaled(cmp, before_imgs[k], x0 + 4,   240, 1)
  blit_scaled(cmp, after_imgs[k],  x0 + 140, 240, 1)
  -- Baris 3 (latar gelap): BEFORE (kiri) vs AFTER (kanan) untuk cek 0 halo putih!
  draw_rect(cmp, x0 + 136, 434, 1, 198, sep)
  blit_scaled(cmp, before_imgs[k], x0 + 4,   468, 1)
  blit_scaled(cmp, after_imgs[k],  x0 + 140, 468, 1)
end

cmp:saveAs(PROOF_DIR .. "/comparison_before_after_batch9a.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 9A UI Grimoire & Combo Crisp Color Analysis (Before vs After)\n")
  f:write("====================================================================================\n")
  for _, l in ipairs(report) do f:write(l .. "\n") end
  f:close()
end

print("BATCH9A_UI_GRIMOIRE_OK")
