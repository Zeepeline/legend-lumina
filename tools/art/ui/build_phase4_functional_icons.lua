-- Bangun 31 Ikon Fungsional Khusus Fase 4 (Tab Menu, Kartografi Peta, Badge Overhead NPC 6-frame, & Glyph Input)
-- 100% Aseprite CLI Lua (0 .py), outline #1d1519 Ivory HUD, 0 semi-alpha
-- Jalankan: /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script-param root=/Users/herlambang/Documents/legend-lumina --script tools/art/ui/build_phase4_functional_icons.lua

local root = app.params["root"]
local pc = app.pixelColor

local function hexToColor(hex)
  local h = hex:gsub("#", "")
  local r = tonumber(h:sub(1, 2), 16)
  local g = tonumber(h:sub(3, 4), 16)
  local b = tonumber(h:sub(5, 6), 16)
  return pc.rgba(r, g, b, 255)
end

local function drawGridTo(img, ox, oy, legend, rows)
  local colMap = {}
  for k, v in pairs(legend) do colMap[k] = hexToColor(v) end
  for y = 1, #rows do
    local row = rows[y]
    for x = 1, #row do
      local ch = row:sub(x, x)
      local c = colMap[ch]
      if c then img:drawPixel(ox + x - 1, oy + y - 1, c) end
    end
  end
end

local function buildIcon(relPath, w, h, legend, rows)
  local spr = Sprite(w, h, ColorMode.RGB)
  drawGridTo(spr.cels[1].image, 0, 0, legend, rows)
  spr.layers[1].name = "icon"
  spr:saveAs(root .. "/tools/art/ui/" .. relPath .. ".aseprite")
  spr:saveCopyAs(root .. "/godot/assets/art/ui/" .. relPath .. ".png")
  spr:close()
  print("BUILT " .. relPath)
end

-- Palet bersama Ivory HUD (outline #1d1519)
local P = {
  O = "#1d1519",
  -- Emas
  g1 = "#965d24", g2 = "#d49234", g3 = "#f4c45a", g4 = "#fff2b2",
  -- Perkamen / Putih
  w1 = "#8c7660", w2 = "#cbb796", w3 = "#f3e6cb", w4 = "#ffffff",
  -- Baja / Biru-Es
  s1 = "#4c6278", s2 = "#7c95ad", s3 = "#b8cee0", s4 = "#eef7fc",
  -- Kayu / Kulit
  b1 = "#593118", b2 = "#8f522b", b3 = "#c98142", b4 = "#ebb16e",
  -- Merah / Api
  r1 = "#8a1e24", r2 = "#cc3535", r3 = "#f26b38", r4 = "#ffcf66",
  -- Hijau / Zamrud
  e1 = "#1e5c34", e2 = "#389c4a", e3 = "#72db63", e4 = "#d4ff9c",
  -- Sian / Biru Langit
  c1 = "#1f5482", c2 = "#3a8cd4", c3 = "#7dd4ff", c4 = "#e0f7ff",
  -- Ungu
  p1 = "#4c2c66", p2 = "#824cb0", p3 = "#c084f5",
}

-- ============================================================================
-- A. 11 IKON TAB MENU (12x12, outline #1d1519)
-- ============================================================================

-- 1. tabs/ic_tab_items: Kantong serut barang
buildIcon("tabs/ic_tab_items", 12, 12, {
  O=P.O, ["1"]=P.b1, ["2"]=P.b2, ["3"]=P.b3, ["4"]=P.b4, G=P.g3, H=P.g4
}, {
  "....OOOO....",
  "...O4321O...",
  "....O32O....",
  "...OHGGGO...",
  "..O433221O..",
  ".O43332211O.",
  ".O43322211O.",
  ".O33222211O.",
  ".O32222111O.",
  "..O222111O..",
  "...OOOOOO...",
  "............",
})

-- 2. tabs/ic_tab_weapons: Pedang mini 45°
buildIcon("tabs/ic_tab_weapons", 12, 12, {
  O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, ["4"]=P.w4, G=P.g3, H=P.g4, B=P.b2
}, {
  "........OOO.",
  ".......O44O.",
  "......O432O.",
  ".....O4321O.",
  "....O4321O..",
  "..OO4321O...",
  ".OHO321O....",
  "..OOG1O.....",
  "..OBOGGO....",
  ".OHO..OO....",
  ".OO.........",
  "............",
})

-- 3. tabs/ic_tab_armors: Perisai ksatria berlis emas
buildIcon("tabs/ic_tab_armors", 12, 12, {
  O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, ["4"]=P.w4, G=P.g3, H=P.g4, g=P.g1
}, {
  "..OOOOOOOO..",
  ".OHGGGGGGgO.",
  ".OG433221gO.",
  ".OG332221gO.",
  ".OG322211gO.",
  ".OG322211gO.",
  "..OG2211gO..",
  "..OG2211gO..",
  "...OG11gO...",
  "....OGgO....",
  ".....OO.....",
  "............",
})

-- 4. tabs/ic_tab_charms: Cincin emas bertatah permata ungu-sian
buildIcon("tabs/ic_tab_charms", 12, 12, {
  O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4, C=P.c3, P=P.p2
}, {
  "....OOOO....",
  "...O4W3CO...",
  "...O4CP2O...",
  "..OO3OO2OO..",
  ".O43O..O21O.",
  ".O32O..O21O.",
  ".O32O..O11O.",
  ".O22O..O11O.",
  "..O22OO11O..",
  "...O2211O...",
  "....OOOO....",
  "............",
})

-- 5. tabs/ic_tab_story: Buku kisah terbuka
buildIcon("tabs/ic_tab_story", 12, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, B=P.b2, G=P.g3
}, {
  "............",
  ".OOOO..OOOO.",
  "O4332OO3321O",
  "O4312OO3121O",
  "O4332OO3321O",
  "O4312OO3121O",
  "O4332OO3321O",
  "O3222OO2211O",
  "OBBBBOO1BBBO",
  ".OOOOOGOOOO.",
  ".....OO.....",
  "............",
})

-- 6. tabs/ic_tab_quests: Gulungan misi dengan segel merah
buildIcon("tabs/ic_tab_quests", 12, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, R=P.r2, Y=P.g3
}, {
  "...OOOOOOO..",
  "..O443332O..",
  ".O4333321OO.",
  ".O43OOOO21O.",
  "..O43RR21O..",
  "..O43RY21O..",
  "..O433321O..",
  "..O333221O..",
  ".OO333221O..",
  "O43332211O..",
  ".OOOOOOOO...",
  "............",
})

-- 7. tabs/ic_tab_skills: Bintang jurus cahaya 4-ujung
buildIcon("tabs/ic_tab_skills", 12, 12, {
  O=P.O, ["1"]=P.c1, ["2"]=P.c2, ["3"]=P.c3, ["4"]=P.w4
}, {
  ".....OO.....",
  "....O43O....",
  "....O43O....",
  "...O4322O...",
  ".OO433211OO.",
  "O4434432111O",
  "O3323422111O",
  ".OO222111OO.",
  "...O2211O...",
  "....O21O....",
  "....O21O....",
  ".....OO.....",
})

-- 8. tabs/ic_tab_craft: Palu tempa diagonal
buildIcon("tabs/ic_tab_craft", 12, 12, {
  O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, ["4"]=P.w4, b=P.b1, B=P.b3, H=P.b4
}, {
  ".....OOOO...",
  "....O4432O..",
  "...O433211O.",
  "...O322111O.",
  "....OO211O..",
  "....OHBO1O..",
  "...OHBO.O...",
  "..OHBO......",
  ".OHBO.......",
  ".OBbO.......",
  "..OO........",
  "............",
})

-- 9. tabs/ic_tab_bestiary: Kepala/tengkorak bertanduk bestiarium
buildIcon("tabs/ic_tab_bestiary", 12, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, R=P.r2, g=P.g2
}, {
  ".OO......OO.",
  "O43O....O32O",
  ".O32OOOO21O.",
  "..O443332O..",
  ".O44333221O.",
  ".O43O33O21O.",
  ".O33R33R11O.",
  "..O332221O..",
  "..O22OO21O..",
  "...O2211O...",
  "....OOOO....",
  "............",
})

-- 10. tabs/ic_tab_buy: Koin emas berkilau
buildIcon("tabs/ic_tab_buy", 12, 12, {
  O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4
}, {
  "...OOOOOO...",
  "..O443322O..",
  ".O4W333221O.",
  ".O43343211O.",
  ".O33433211O.",
  ".O33332211O.",
  ".O33322211O.",
  ".O22222111O.",
  "..O222111O..",
  "...OOOOOO...",
  "............",
  "............",
})

-- 11. tabs/ic_tab_sell: Kantong koin emas keluar
buildIcon("tabs/ic_tab_sell", 12, 12, {
  O=P.O, ["1"]=P.b1, ["2"]=P.b2, ["3"]=P.b3, ["4"]=P.b4, G=P.g3, H=P.g4, g=P.g1
}, {
  ".....OOOO...",
  "....O432O...",
  "....OHGGO...",
  "...O43221O..",
  "..O4332211O.",
  ".OO3322111O.",
  "OHGO322111O.",
  "OGgO22111O..",
  ".OO.O211O...",
  ".....OOO....",
  "............",
  "............",
})

-- ============================================================================
-- B. 13 IKON KARTOGRAFI PETA BENUA (12x12, outline #1d1519)
-- ============================================================================

-- 1. map/map_camp: Api unggun perkemahan hangat
buildIcon("map/map_camp", 12, 12, {
  O=P.O, r=P.r2, o=P.r3, y=P.r4, w=P.w4, b=P.b1, B=P.b3
}, {
  ".....OO.....",
  "....OyoO....",
  "...OyyrO....",
  "..OywyorO...",
  "..OyywroO...",
  ".OorywwroO..",
  ".OorryyroO..",
  "..OOorroO...",
  ".OBbOOOObbO.",
  "OBBbO..ObbbO",
  ".OOO....OOO.",
  "............",
})

-- 2. map/map_shrine: Kristal Kuil Cahaya sian berpendar
buildIcon("map/map_shrine", 12, 12, {
  O=P.O, ["1"]=P.c1, ["2"]=P.c2, ["3"]=P.c3, ["4"]=P.w4
}, {
  ".....OO.....",
  "....O43O....",
  "...O4432O...",
  "..O443321O..",
  ".O44332211O.",
  ".O34332211O.",
  "..O332211O..",
  "...O3221O...",
  "....O21O....",
  "....O11O....",
  ".....OO.....",
  "............",
})

-- 3. map/map_runestone: Batu Prasasti (belum dibaca - rune biru menyala)
buildIcon("map/map_runestone", 12, 12, {
  O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, C=P.c3, W=P.c4
}, {
  "....OOOO....",
  "...O3322O...",
  "..O33WW21O..",
  "..O32CC21O..",
  "..O322C21O..",
  "..O32CC21O..",
  "..O22C211O..",
  "..O222211O..",
  ".O32221111O.",
  ".O21111111O.",
  "..OOOOOOOO..",
  "............",
})

-- 4. map/map_runestone_read: Batu Prasasti (sudah dibaca - rune emas hangat)
buildIcon("map/map_runestone_read", 12, 12, {
  O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, G=P.g3, W=P.g4
}, {
  "....OOOO....",
  "...O3322O...",
  "..O33WW21O..",
  "..O32GG21O..",
  "..O322G21O..",
  "..O32GG21O..",
  "..O22G211O..",
  "..O222211O..",
  ".O32221111O.",
  ".O21111111O.",
  "..OOOOOOOO..",
  "............",
})

-- 5. map/map_ritual: Lentera/Pedupaan Ritual menyala emas
buildIcon("map/map_ritual", 12, 12, {
  O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4, R=P.r3
}, {
  "....OOOO....",
  "...O3221O...",
  "..OO4321OO..",
  "..O24WW31O..",
  "..O24WR31O..",
  "..O23RR21O..",
  "..O223211O..",
  "..OO2211OO..",
  "...O2211O...",
  "..O221111O..",
  "..OOOOOOOO..",
  "............",
})

-- 6. map/map_ritual_idle: Lentera/Pedupaan Ritual padam (biru-abu)
buildIcon("map/map_ritual_idle", 12, 12, {
  O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, C=P.c2, L=P.c3
}, {
  "....OOOO....",
  "...O3221O...",
  "..OO3221OO..",
  "..O23LL21O..",
  "..O22LC21O..",
  "..O22CC11O..",
  "..O222111O..",
  "..OO2111OO..",
  "...O2111O...",
  "..O211111O..",
  "..OOOOOOOO..",
  "............",
})

-- 7. map/map_landmark: Monumen/Bintang Landmark Benua emas
buildIcon("map/map_landmark", 12, 12, {
  O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4
}, {
  ".....OO.....",
  "....O43O....",
  "...O4W32O...",
  ".OO433211OO.",
  "O443W432111O",
  ".O33332211O.",
  "..O332211O..",
  "..O32OO21O..",
  ".O32O..O11O.",
  ".OOO....OOO.",
  "............",
  "............",
})

-- 8. map/map_cart: Gerobak Kafilah Niaga kayu-emas
buildIcon("map/map_cart", 12, 12, {
  O=P.O, ["1"]=P.b1, ["2"]=P.b2, ["3"]=P.b3, ["4"]=P.w3, G=P.g3, W=P.w4
}, {
  "............",
  "..OOOOOOOO..",
  ".OW4444332O.",
  "OW444333221O",
  "O3333332221O",
  "OGGGGGGGGGGO",
  "O3333222211O",
  "O2222221111O",
  ".OOGOOOOOGO.",
  "..O3O..O2O..",
  "..OOO..OOO..",
  "............",
})

-- 9. map/map_boat: Perahu Dagang Layar-Dayung
buildIcon("map/map_boat", 12, 12, {
  O=P.O, ["1"]=P.b1, ["2"]=P.b2, ["3"]=P.b3, W=P.w4, S=P.w3, C=P.c3, c=P.c2
}, {
  ".....OO.....",
  "....O3WO....",
  "...O3WSWO...",
  "..O3WSSSWO..",
  "..O3SSSSSO..",
  ".....O3O....",
  "OOOOOOOOOOOO",
  "O3333222211O",
  ".O22222111O.",
  ".OCcCCCCcCO.",
  "..OOOOOOOO..",
  "............",
})

-- 10. map/map_beacon: Suar Darurat Merah-Emas (!)
buildIcon("map/map_beacon", 12, 12, {
  O=P.O, r=P.r1, R=P.r2, o=P.r3, G=P.g3, W=P.g4
}, {
  "....OOOO....",
  "...ORooRO...",
  "..ORoWWoRO..",
  ".ORooWWooRO.",
  ".ORRoWWoRRO.",
  ".ORRoGGoRRO.",
  ".ORrOOOOrrO.",
  "..ORoWWoRO..",
  "..ORrGGrRO..",
  "...ORrrRO...",
  "....OOOO....",
  "............",
})

-- 11. map/map_pin: Bendera Pin Tujuan Kustom
buildIcon("map/map_pin", 12, 12, {
  O=P.O, R=P.r2, L=P.r3, H=P.r4, G=P.g3, W=P.w4
}, {
  "..OOOOOO....",
  "..OWHLLRO...",
  "..OWLLRRRO..",
  "..OWLRRRRO..",
  "..OWRRRRRO..",
  "..OWOOOOO...",
  "..OWO.......",
  "..OWO.......",
  ".OOGOO......",
  ".OGGGO......",
  "..OOO.......",
  "............",
})

-- 12. map/map_lost_gold: Kantong Emas Gugur Bercahaya
buildIcon("map/map_lost_gold", 12, 12, {
  O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4
}, {
  "....OOOO....",
  "...O4W32O...",
  "....O32O....",
  "...O4432O...",
  "..O4W4322O..",
  ".O4W433221O.",
  ".O43343211O.",
  ".O33332211O.",
  "..O322211O..",
  "...O2211O...",
  "....OOOO....",
  "............",
})

-- 13. map/map_quest: Wajik Bintang Misi Utama Emas
buildIcon("map/map_quest", 12, 12, {
  O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4
}, {
  ".....OO.....",
  "....O43O....",
  "...O4W32O...",
  "..O4WW321O..",
  ".O4WW43211O.",
  "O44W4332111O",
  "O3333322111O",
  ".O33222111O.",
  "..O322111O..",
  "...O2211O...",
  "....O11O....",
  ".....OO.....",
})

-- ============================================================================
-- C. SPRITESHEET BADGE OVERHEAD NPC (72x12 = 6 frame x 12x12)
-- Frame 0: ! Emas (Cerita Utama)
-- Frame 1: ? Hijau-Emas (Misi Siap Serah)
-- Frame 2: ! Biru-Langit (Misi Sampingan)
-- Frame 3: Koin Amber (Toko)
-- Frame 4: Bintang Sian (Guru Jurus)
-- Frame 5: Palu/Tempa (Kafilah/Pandai Besi)
-- ============================================================================
do
  local spr = Sprite(72, 12, ColorMode.RGB)
  local img = spr.cels[1].image

  -- Frame 0: ! Emas
  drawGridTo(img, 0, 0, { O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4 }, {
    "...OOOOOO...",
    "..O4W3321O..",
    "..O4W3321O..",
    "..O433221O..",
    "...O3321O...",
    "...O3221O...",
    "....O21O....",
    "....OOOO....",
    "...O4W31O...",
    "...O3211O...",
    "....OOOO....",
    "............",
  })

  -- Frame 1: ? Hijau Zamrud
  drawGridTo(img, 12, 0, { O=P.O, ["1"]=P.e1, ["2"]=P.e2, ["3"]=P.e3, ["4"]=P.e4, W=P.w4 }, {
    "..OOOOOOOO..",
    ".O4W333221O.",
    ".O43OOOO21O.",
    ".O32O..O21O.",
    "..OO..O321O.",
    ".....O432O..",
    "....O432O...",
    "....OOOO....",
    "....O431O...",
    "....O211O...",
    ".....OOO....",
    "............",
  })

  -- Frame 2: ! Biru Langit (Misi Sampingan)
  drawGridTo(img, 24, 0, { O=P.O, ["1"]=P.c1, ["2"]=P.c2, ["3"]=P.c3, ["4"]=P.c4, W=P.w4 }, {
    "...OOOOOO...",
    "..O4W3321O..",
    "..O4W3321O..",
    "..O433221O..",
    "...O3321O...",
    "...O3221O...",
    "....O21O....",
    "....OOOO....",
    "...O4W31O...",
    "...O3211O...",
    "....OOOO....",
    "............",
  })

  -- Frame 3: Koin Emas (Toko)
  drawGridTo(img, 36, 0, { O=P.O, ["1"]=P.g1, ["2"]=P.g2, ["3"]=P.g3, ["4"]=P.g4, W=P.w4 }, {
    "...OOOOOO...",
    "..O4W3322O..",
    ".O4W333221O.",
    ".O43343211O.",
    ".O33433211O.",
    ".O33332211O.",
    ".O33322211O.",
    ".O22222111O.",
    "..O222111O..",
    "...OOOOOO...",
    "............",
    "............",
  })

  -- Frame 4: Bintang Sian (Guru Jurus)
  drawGridTo(img, 48, 0, { O=P.O, ["1"]=P.c1, ["2"]=P.c2, ["3"]=P.c3, ["4"]=P.w4 }, {
    ".....OO.....",
    "....O43O....",
    "....O43O....",
    "...O4322O...",
    ".OO433211OO.",
    "O4434432111O",
    "O3323422111O",
    ".OO222111OO.",
    "...O2211O...",
    "....O21O....",
    "....O21O....",
    ".....OO.....",
  })

  -- Frame 5: Palu (Tempa / Kafilah)
  drawGridTo(img, 60, 0, { O=P.O, ["1"]=P.s1, ["2"]=P.s2, ["3"]=P.s3, ["4"]=P.w4, b=P.b1, B=P.b3, H=P.b4 }, {
    ".....OOOO...",
    "....O4432O..",
    "...O433211O.",
    "...O322111O.",
    "....OO211O..",
    "....OHBO1O..",
    "...OHBO.O...",
    "..OHBO......",
    ".OHBO.......",
    ".OBbO.......",
    "..OO........",
    "............",
  })

  spr.layers[1].name = "badges"
  spr:saveAs(root .. "/tools/art/ui/world_npc_badges.aseprite")
  spr:saveCopyAs(root .. "/godot/assets/art/ui/world_npc_badges.png")
  spr:close()
  print("BUILT world_npc_badges (72x12)")
end

-- ============================================================================
-- D. 6 GLYPH TOMBOL INPUT (Keyboard Ivory, Xbox A, PlayStation Cross)
-- ============================================================================

-- 1. ivory_hud/ic_key_e (12x12 Keycap gading "E")
buildIcon("ivory_hud/ic_key_e", 12, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, K="#2b2128"
}, {
  ".OOOOOOOOOO.",
  "O4444444443O",
  "O4333333332O",
  "O43KKKKK332O",
  "O43K3333332O",
  "O43KKKK3332O",
  "O43K3333332O",
  "O43KKKKK332O",
  "O3222222221O",
  "O2111111111O",
  ".OOOOOOOOOO.",
  "............",
})

-- 2. ivory_hud/ic_pad_a (12x12 Tombol bulat hijau "A" Xbox)
buildIcon("ivory_hud/ic_pad_a", 12, 12, {
  O=P.O, ["1"]=P.e1, ["2"]=P.e2, ["3"]=P.e3, ["4"]=P.e4, W=P.w4
}, {
  "...OOOOOO...",
  "..O433322O..",
  ".O433WW221O.",
  ".O33W22W11O.",
  ".O33W22W11O.",
  ".O33WWWW11O.",
  ".O22W22W11O.",
  ".O22W11W11O.",
  "..O211111O..",
  "...OOOOOO...",
  "............",
  "............",
})

-- 3. ivory_hud/ic_pad_cross (12x12 Tombol bulat biru "X" PlayStation — kontras tinggi)
buildIcon("ivory_hud/ic_pad_cross", 12, 12, {
  O=P.O, ["1"]="#183d66", ["2"]="#245c96", ["3"]="#347ac2", ["4"]="#5aa4e6", W=P.w4
}, {
  "...OOOOOO...",
  "..O433322O..",
  ".O32222221O.",
  ".O32W22W21O.",
  ".O222WW221O.",
  ".O222WW221O.",
  ".O22W22W11O.",
  ".O22222111O.",
  "..O211111O..",
  "...OOOOOO...",
  "............",
  "............",
})

-- 4. ivory_hud/ic_key_q (12x12 Keycap gading "Q")
buildIcon("ivory_hud/ic_key_q", 12, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, K="#2b2128"
}, {
  ".OOOOOOOOOO.",
  "O4444444443O",
  "O433KKK3332O",
  "O43K333K332O",
  "O43K333K332O",
  "O43K3K3K332O",
  "O433KKK3332O",
  "O433333K332O",
  "O3222222221O",
  "O2111111111O",
  ".OOOOOOOOOO.",
  "............",
})

-- 5. ivory_hud/ic_key_tab (16x12 Keycap gading "TAB" — jarak huruf 1px bersih)
buildIcon("ivory_hud/ic_key_tab", 16, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, K="#2b2128"
}, {
  ".OOOOOOOOOOOOOO.",
  "O44444444444443O",
  "O43333333333332O",
  "O4KKK33K33KK332O",
  "O43K33K3K3K3K32O",
  "O43K33KKK3KK332O",
  "O43K33K3K3K3K32O",
  "O43K33K3K3KK332O",
  "O32222222222221O",
  "O21111111111111O",
  ".OOOOOOOOOOOOOO.",
  "................",
})

-- 6. ivory_hud/ic_key_esc (16x12 Keycap gading "ESC" — jarak huruf 1px bersih)
buildIcon("ivory_hud/ic_key_esc", 16, 12, {
  O=P.O, ["1"]=P.w1, ["2"]=P.w2, ["3"]=P.w3, ["4"]=P.w4, K="#2b2128"
}, {
  ".OOOOOOOOOOOOOO.",
  "O44444444444443O",
  "O43333333333332O",
  "O4KKK33KK33KK32O",
  "O4K333K333K3332O",
  "O4KK333K33K3332O",
  "O4K33333K3K3332O",
  "O4KKK3KK333KK32O",
  "O32222222222221O",
  "O21111111111111O",
  ".OOOOOOOOOOOOOO.",
  "................",
})
