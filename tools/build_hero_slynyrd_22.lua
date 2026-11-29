-- True pixel-for-pixel Slynyrd Pixelblog 22 sculpt for Legenda Lumina Hero
-- Matches media_1795884932879_9f650524.png:
--   - NO harsh dark border around hair (hair silhouette uses mid/dark hair tones directly)
--   - V-shaped bangs dipping between 2px-tall expressive eyes (white sclera + colored iris)
--   - Soft warm-brown outline on outer body, NO thick dark vertical walls between arms & torso
--   - Smooth top-down highlights on bangs, shoulders, chest, wrists, and boots

local out_path = "/Users/herlambang/Documents/legend-lumina/godot/assets/aseprite/hero_slynyrd_22.aseprite"
local spr = Sprite(32, 32, ColorMode.RGB)

local hexes = {
  -- Hair (3 lush tones, NO harsh black border!)
  "#d9de6a", -- h: bright yellow-green bang highlight
  "#9fa83e", -- H: main Lumina hair green
  "#5d6e36", -- g: deep olive hair shadow/outer
  -- Skin (4 warm tones)
  "#fff0d8", -- w: bright specular / eye sclera
  "#f5d2a6", -- s: light skin
  "#e2a872", -- S: mid peach skin
  "#b56e4b", -- b: warm chin/crease shadow
  -- Tunic Red (3 soft tones)
  "#d95241", -- r: bright tunic highlight
  "#a83228", -- R: main tunic red
  "#6e222a", -- m: tunic shadow / scarf / shorts
  -- Soft muted body outline & boots
  "#594143", -- O: Slynyrd's signature soft warm-taupe outline!
  "#8a4e3e", -- l: boot/leather light
  "#542b29", -- L: boot/leather dark
  -- Eye iris
  "#4a282c", -- E: dark warm iris
}

local pal = Palette(#hexes)
local function rgba_hex(h)
  return app.pixelColor.rgba(tonumber(h:sub(2,3),16), tonumber(h:sub(4,5),16), tonumber(h:sub(6,7),16), 255)
end
for i, h in ipairs(hexes) do
  pal:setColor(i - 1, Color{ r=tonumber(h:sub(2,3),16), g=tonumber(h:sub(4,5),16), b=tonumber(h:sub(6,7),16), a=255 })
end
spr:setPalette(pal)

local hero_layer = spr.layers[1]
hero_layer.name = "Hero_Slynyrd"

while #spr.frames < 39 do spr:newFrame() end

local C = {
  h = rgba_hex("#d9de6a"),
  H = rgba_hex("#9fa83e"),
  g = rgba_hex("#5d6e36"),
  w = rgba_hex("#fff0d8"),
  s = rgba_hex("#f5d2a6"),
  S = rgba_hex("#e2a872"),
  b = rgba_hex("#b56e4b"),
  r = rgba_hex("#d95241"),
  R = rgba_hex("#a83228"),
  m = rgba_hex("#6e222a"),
  O = rgba_hex("#594143"),
  l = rgba_hex("#8a4e3e"),
  L = rgba_hex("#542b29"),
  E = rgba_hex("#4a282c"),
}

local function draw_rows(img, x0, y0, rows)
  for r = 1, #rows do
    local line = rows[r]
    for col = 1, #line do
      local ch = line:sub(col, col)
      local color = C[ch]
      if color then
        local px, py = x0 + col - 1, y0 + r - 1
        if px >= 0 and px < 32 and py >= 0 and py < 32 then
          img:drawPixel(px, py, color)
        end
      end
    end
  end
end

-- Exact 16x26 Slynyrd Pixelblog 22 sculpt (Hero DOWN)
local DOWN_P1 = {
  ".....gg.........",
  "......gg........",
  "....ggghgggg....",
  "...ggHHHHHHgg...",
  "..gHhhhhhhhhHg..",
  "..gHhHHHHHHhHg..",
  "..ggHhhHHhhHgg..",
  "..ggbHgHHgHbgg..",
  "...gbwEbbEwbgg..",
  "....bwESSEwb....",
  "...OSsSbbSsSO...",
  "..Orrmmmmmmrro..", -- fix lowercase o below
  "..OrRrRRRRrRrO..",
  "..ORRbRRRRbRRO..",
  ".OORRbRRRRbRROO.",
  ".OSsRbmmmmbRsSO.",
  ".OSwbmmmmmmbwSO.",
  ".OOSbmmLLmmbSOO.",
  "..OO.mmLLmm.OO..",
  "....OmmLLmmO....",
  "....Omb..bmO....",
  "....OSb..bSO....",
  "...OllL..LllO...",
  "...OllL..LllO...",
  "...OLLL..LLLO...",
  "....OOO..OOO....",
}
DOWN_P1[12] = "..OrrmmmmmmrRO.."

local UP_P1 = {
  ".....gg.........",
  "......gg........",
  "....gggggggg....",
  "...ggHHHHHHgg...",
  "..gHhhhhhhhhHg..",
  "..gHHHHHHHHHHg..",
  "..ggHHHHHHHHgg..",
  "..gggHHHHHHggg..",
  "...gggggggggg...",
  "....ggmmmmgg....",
  "...OmmmmmmmmO...",
  "..OrrRRRRRRrrO..",
  "..OrRRRRRRRRrO..",
  "..ORRbRRRRbRRO..",
  ".OORRbRRRRbRROO.",
  ".OSsRbmmmmbRsSO.",
  ".OSwbmmmmmmbwSO.",
  ".OOSbmmmmmmbSOO.",
  "..OO.mmmmmm.OO..",
  "....OmmmmmmO....",
  "....Omb..bmO....",
  "....OSb..bSO....",
  "...OllL..LllO...",
  "...OllL..LllO...",
  "...OLLL..LLLO...",
  "....OOO..OOO....",
}

local SIDE_P1 = {
  ".....gg.........",
  "......gg........",
  "....gggggggg....",
  "...ggHHHHHHgg...",
  "..gHhhhhhhhhHg..",
  "..gHhHHHHHHhHg..",
  "..ggHhhHHggbgg..",
  "..gggHHgbbwEb...",
  "...gggggbSwEb...",
  "....gggObbbbO...",
  "....OmmmmmmmO...",
  "...OrrRRRRrmO...",
  "...OrRRRRRRrO...",
  "...ORRRbRRRO....",
  "...ORRRbRRRO....",
  "...OSsRbmmmO....",
  "...OSwbmmmmO....",
  "....OObmmmmO....",
  ".....OmmLmO.....",
  ".....OmmLmO.....",
  ".....Omb.mO.....",
  ".....OSb.SO.....",
  ".....OllLlO.....",
  ".....OllLlO.....",
  ".....OLLLLO.....",
  "......OOOO......",
}

local function make_pose(base, dir, p)
  local out = {}
  for i = 1, #base do out[i] = base[i] end
  if p == 1 then return out end

  if dir == "down" or dir == "up" then
    if p == 2 then
      out[21] = "....Oll..bmO...."
      out[22] = "...OllL..bSO...."
      out[23] = "...OLLL..LllO..."
      out[24] = "....OOO..LllO..."
      out[25] = ".........LLLO..."
      out[26] = "..........OOO..."
    elseif p == 3 then
      out[21] = "...OllL..bmO...."
      out[22] = "...OLLL..LllO..."
      out[23] = "....OOO..LllO..."
      out[24] = ".........LLLO..."
      out[25] = "..........OOO..."
      out[26] = "................"
    elseif p == 4 then
      out[21] = "....Omb..llO...."
      out[22] = "....OSb..LllO..."
      out[23] = "...OllL..LLLO..."
      out[24] = "...OllL..OOO...."
      out[25] = "...OLLL........."
      out[26] = "....OOO........."
    elseif p == 5 then
      out[21] = "....Omb..LllO..."
      out[22] = "...OllL..LLLO..."
      out[23] = "...OllL..OOO...."
      out[24] = "...OLLL........."
      out[25] = "....OOO........."
      out[26] = "................"
    end
  elseif dir == "side" then
    if p == 2 then
      out[21] = "....Omb..bmO...."
      out[22] = "...OSb....bSO..."
      out[23] = "...OllL..LllO..."
      out[24] = "...OLLL..LLLO..."
      out[25] = "....OOO..OOO...."
      out[26] = "................"
    elseif p == 3 then
      out[16] = "..OSsRbmmbRsSO.."
      out[17] = "..OSwbmmmmbwSO.."
      out[21] = "...Omb....bmO..."
      out[22] = "..OllL....LllO.."
      out[23] = "..OLLL....LLLO.."
      out[24] = "...OOO....OOO..."
      out[25] = "................"
      out[26] = "................"
    elseif p == 4 then
      out[21] = "....Omb..bmO...."
      out[22] = "....OSb..bSO...."
      out[23] = "...OllL..LllO..."
      out[24] = "...OLLL..LLLO..."
      out[25] = "....OOO..OOO...."
      out[26] = "................"
    elseif p == 5 then
      out[16] = "..OSsRbmmbRsSO.."
      out[17] = "..OSwbmmmmbwSO.."
      out[21] = "...Omb....bmO..."
      out[22] = "..OllL....LllO.."
      out[23] = "..OLLL....LLLO.."
      out[24] = "...OOO....OOO..."
      out[25] = "................"
      out[26] = "................"
    end
  end
  return out
end

local function put_frame(f, rows, bob)
  local img = Image(32, 32, ColorMode.RGB)
  draw_rows(img, 8, 3 + bob, rows)
  spr:newCel(hero_layer, f, img, Point(0, 0))
end

-- Idle (1..3)
put_frame(1, DOWN_P1, 0)
put_frame(2, UP_P1,   0)
put_frame(3, SIDE_P1, 0)

-- Walk (4 frames: P1, P2, P1, P4)
local walk_seq = { {1,0}, {2,-1}, {1,0}, {4,-1} }
for i, s in ipairs(walk_seq) do
  put_frame(3 + i,  make_pose(DOWN_P1, "down", s[1]), s[2])
  put_frame(7 + i,  make_pose(UP_P1,   "up",   s[1]), s[2])
  put_frame(11 + i, make_pose(SIDE_P1, "side", s[1]), s[2])
end

-- Run (8 frames: P1, P2, P3, P2, P1, P4, P5, P4)
local run_seq = { {1,0}, {2,-1}, {3,1}, {2,-1}, {1,0}, {4,-1}, {5,1}, {4,-1} }
for i, s in ipairs(run_seq) do
  put_frame(15 + i, make_pose(DOWN_P1, "down", s[1]), s[2])
  put_frame(23 + i, make_pose(UP_P1,   "up",   s[1]), s[2])
  put_frame(31 + i, make_pose(SIDE_P1, "side", s[1]), s[2])
end

local tags = {
  { name="idle_down", from=1,  to=1,  dur=0.40, col=Color{r=120,g=210,b=140} },
  { name="idle_up",   from=2,  to=2,  dur=0.40, col=Color{r=100,g=190,b=245} },
  { name="idle_side", from=3,  to=3,  dur=0.40, col=Color{r=245,g=195,b=95}  },
  { name="walk_down", from=4,  to=7,  dur=0.14, col=Color{r=90, g=200,b=120} },
  { name="walk_up",   from=8,  to=11, dur=0.14, col=Color{r=80, g=165,b=235} },
  { name="walk_side", from=12, to=15, dur=0.14, col=Color{r=235,g=175,b=75}  },
  { name="run_down",  from=16, to=23, dur=0.08, col=Color{r=255,g=110,b=90}  },
  { name="run_up",    from=24, to=31, dur=0.08, col=Color{r=230,g=90, b=140} },
  { name="run_side",  from=32, to=39, dur=0.08, col=Color{r=255,g=150,b=60}  },
}
for _, t in ipairs(tags) do
  local tag = spr:newTag(t.from, t.to)
  tag.name = t.name
  tag.color = t.col
  for f = t.from, t.to do spr.frames[f].duration = t.dur end
end

spr:saveCopyAs(out_path)
print("Built true Slynyrd-sculpted hero_slynyrd_22.aseprite!")
