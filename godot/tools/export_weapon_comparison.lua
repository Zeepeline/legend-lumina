-- Pratinjau dari PNG hasil bake; tidak mengubah aset karakter.
local root = '/Users/herlambang/Documents/legend-lumina/docs/previews/'
local sheet = Image{fromFile=root..'weapon_comparison_review.png'}
local glyph = {
 S={'111','100','111','001','111'},E={'111','100','110','100','111'},B={'110','101','110','101','110'},
 L={'100','100','100','100','111'},U={'101','101','101','101','111'},M={'101','111','111','101','101'},
 D={'110','101','101','101','110'},A={'010','101','111','101','101'},H={'101','101','111','101','101'},
 P={'110','101','110','100','100'},N={'101','111','111','111','101'},G={'111','100','101','101','111'},
 K={'101','101','110','101','101'},T={'111','010','010','010','010'},O={'111','101','101','101','111'}
}
local white=app.pixelColor.rgba(225,232,242,255)
local function text(im,s,x,y)
 for i=1,#s do
  local g=glyph[s:sub(i,i)]
  if g then for yy=1,5 do for xx=1,3 do if g[yy]:sub(xx,xx)=='1' then im:drawPixel(x+(i-1)*4+xx-1,y+yy-1,white) end end end end
 end
end
local times={{.07,.09,.045,.045,.075,.06,.06,.075},{.07,.10,.10,.04,.07,.10,.10,.08},{.08,.13,.15,.05,.09,.14,.12,.10},{.07,.08,.10,.04,.08,.09,.10,.08}}
local spr=Sprite(224,380,ColorMode.RGB)
local layer=spr.layers[1]
for step=0,28 do
 local fr=step==0 and spr.frames[1] or spr:newEmptyFrame()
 fr.duration=.04
 local im=Image(spr.spec)
 im:clear(app.pixelColor.rgba(28,34,44,255))
 text(im,'SEBELUM',39,4);text(im,'SESUDAH',151,4)
 for kind=0,2 do
  text(im,({'PEDANG','KAPAK','TOMBAK'})[kind+1],3,16+kind*122)
  for side=0,1 do
   local duration=times[side==0 and 1 or kind+2]
   local fi,acc=7,0
   for i=1,8 do acc=acc+duration[i];if step*.04<acc then fi=i-1;break end end
   local cell=Image(112,112,ColorMode.RGB)
   cell:drawImage(sheet,Point(-(side*8+fi)*112,-kind*2*112))
   im:drawImage(cell,Point(side*112,24+kind*122))
  end
 end
 spr:newCel(layer,fr,im,Point(0,0))
end
spr:resize(448,760)
spr:saveAs(root..'weapon_comparison.aseprite')
spr:saveAs(root..'weapon_comparison.gif')
