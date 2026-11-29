-- Ekspor seluruh tag (Idle + Walk + Atk1) dari godot/assets/aseprite/hero_combat_v2.aseprite
-- ke godot/assets/art/hero/hero_mc2_v2.png (256x504 px, 9 baris x 4 kolom).
local ase_path = "godot/assets/aseprite/hero_combat_v2.aseprite"
local out_png = "godot/assets/art/hero/hero_mc2_v2.png"
local cw, ch = 64, 56

local tag_to_row = {
  idle_down = 0, idle_up = 1, idle_side = 2,
  walk_down = 3, walk_up = 4, walk_side = 5,
  atk1_down = 6, atk2_down = 7, atk3_down = 8,
}

local spr = app.open(ase_path)
for _, lyr in ipairs(spr.layers) do
  if lyr.name == "Pivot_Guide" or lyr.name == "Silhouette_Block" then
    lyr.isVisible = false
  end
end

local out_img = Image(cw * 4, ch * 9, ColorMode.RGB)
local flat = Image(cw, ch, ColorMode.RGB)

for _, tag in ipairs(spr.tags) do
  local row = tag_to_row[tag.name]
  if row ~= nil then
    local col = 0
    for f = tag.fromFrame.frameNumber, tag.toFrame.frameNumber do
      if col < 4 then
        flat:clear()
        flat:drawSprite(spr, f)
        out_img:drawImage(flat, Point(col * cw, row * ch))
        col = col + 1
      end
    end
  end
end

out_img:saveAs(out_png)
print("Exported v2 sheet (256x504) to " .. out_png)
