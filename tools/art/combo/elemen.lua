-- Setiap bingkai punya delapan baris arah dan dua lapisan yang dapat diedit.
local folder, out, src = app.params.folder, app.params.out, app.params.src
local list = assert(io.open(folder.."/daftar.json", "r"))
local moves = json.decode(list:read("*a"))
list:close()
local w,h = 104,96
local dasar = dofile(app.params.dasar or "tools/art/combo/debu_dasar.lua")
for _,q in ipairs(moves) do
  local raw
  if not q.poses then raw=assert(io.open(folder.."/"..q.id..".rgba","rb")) end
  local sprite = Sprite(w,h*8,ColorMode.RGB)
  local layers = {sprite.layers[1],sprite:newLayer()}
  layers[1].name = "Belakang"
  layers[2].name = "Depan"
  local atlases = {Image(w*q.count,h*8),Image(w*q.count,h*8)}
  local cell = Image(w,h)
  for f=1,q.count do
    if f>1 then sprite:newEmptyFrame() end
    sprite.frames[f].duration = q.ms/1000
    for j=1,2 do
      local col = Image(w,h*8)
      for d=0,7 do
        if q.poses then
          cell:clear()
          local pose=q.poses[d*q.count+f]
          if pose then dasar(cell,pose,j==2) end
        else
          raw:seek("set",((d*q.count+f-1)*2+j-1)*w*h*4)
          cell.bytes = assert(raw:read(w*h*4))
        end
        col:drawImage(cell,Point(0,d*h))
      end
      atlases[j]:drawImage(col,Point((f-1)*w,0))
      if not col:isEmpty() then sprite:newCel(layers[j],f,col,Point(0,0)) end
    end
  end
  if raw then raw:close() end
  sprite:saveAs(src.."/"..q.id..".aseprite")
  sprite:close()
  for i,name in ipairs({"belakang","depan"}) do
    assert(not atlases[i]:isEmpty(),q.id.." "..name)
    atlases[i]:saveAs(out.."/arka_"..q.id.."_"..name..".png")
  end
  if q.id=="pasang" then
    -- Pose sesaat sebelum kontak arah tenggara. Ketiga lapisan ikon tetap bisa disunting.
    local body=Image{fromFile=app.params.rig.."/arka_pasang.png"}
    local icon=Sprite(48,48,ColorMode.RGB)
    local f,d=20,7
    for i,image in ipairs({atlases[1],body,atlases[2]}) do
      local layer=i==1 and icon.layers[1] or icon:newLayer()
      layer.name=({"Arus belakang","Arka","Gelombang"})[i]
      local tile=i==2 and Rectangle(80*f+22,80*d+22,48,48) or Rectangle(w*f+34,h*d+26,48,48)
      local crop=Image(image,tile)
      if i==1 then icon.cels[1].image=crop
      else icon:newCel(layer,1,crop,Point(0,0)) end
    end
    icon:saveAs(folder.."/combo_pasang.aseprite")
    icon:saveCopyAs(folder.."/combo_pasang.png")
    icon:close()
  end
end
