-- Membangun ikon Rantai Jurus dari frame puncak atlas eksperimen Arka V3.1/V3.3.
-- Pakai: aseprite -b --script-param root=<repo> --script-param mode=<measure|build> --script tools/art/combo/build_combo_icons.lua
local root = app.params["root"]
local mode = app.params["mode"] or "build"
local SIZE = tonumber(app.params["size"] or "48")
local MOVES = {
  {"gesit",   "eksperimen/arka_v31/atlas/gesit.png",   9},
  {"akrobat", "eksperimen/arka_v31/atlas/akrobat.png", 14},
  {"pendekar","eksperimen/arka_v32/atlas/dua.png",  12},
  {"kilat",   "eksperimen/arka_v33/atlas/kilat.png",   8},
  {"langit",  "eksperimen/arka_v33/atlas/langit.png",  10},
  {"naga",    "eksperimen/arka_v33/atlas/naga.png",    19},
  {"gema",    "eksperimen/arka_v33/atlas/gema.png",    18},
  {"meteor",  "eksperimen/arka_v33/atlas/meteor.png",  29},
  {"bangkit", "eksperimen/arka_v33/atlas/bangkit.png", 42},
}
for _, m in ipairs(MOVES) do
  local id, path, frame = m[1], m[2], m[3]
  local src = Image{ fromFile = root .. "/" .. path }
  local cell = src.height // 8
  local img = Image(cell, cell, src.colorMode)
  img:drawImage(src, Point(-frame * cell, -1 * cell))
  local minx, miny, maxx, maxy = cell, cell, -1, -1
  for it in img:pixels() do
    if app.pixelColor.rgbaA(it()) > 0 then
      if it.x < minx then minx = it.x end
      if it.y < miny then miny = it.y end
      if it.x > maxx then maxx = it.x end
      if it.y > maxy then maxy = it.y end
    end
  end
  local w, h = maxx - minx + 1, maxy - miny + 1
  if mode == "measure" then
    print(string.format("%s bbox %dx%d", id, w, h))
  else
    local spr = Sprite(SIZE, SIZE, ColorMode.RGB)
    spr.filename = root .. "/tools/art/combo/combo_" .. id .. ".aseprite"
    local cx, cy = (minx + maxx + 1) // 2, (miny + maxy + 1) // 2
    local out = Image(SIZE, SIZE, ColorMode.RGB)
    out:drawImage(img, Point(SIZE // 2 - cx, SIZE // 2 - cy))
    spr.cels[1].image = out
    spr.layers[1].name = "pose"
    spr:saveAs(spr.filename)
    spr:saveCopyAs(root .. "/godot/assets/art/ui/combo/combo_" .. id .. ".png")
    spr:close()
    print(string.format("%s bbox %dx%d -> %dx%d", id, w, h, SIZE, SIZE))
  end
end
