-- Aseprite: VFX putih dari anchor/atlas aktual; gameplay=1 mengekspor delapan arah.
local root='/Users/herlambang/Documents/legend-lumina/'
local out=root..'docs/previews/'
local gameplay=app.params['gameplay']=='1'
local views=gameplay and 8 or 2
local function readJson(path)
 local f=assert(io.open(path,'r'));local d=json.decode(f:read('*a'));f:close();return d
end
local anchors=readJson(root..'godot/assets/rig_3d_v2/v2_hand_anchors.json').anims
local base=not gameplay and Image{fromFile=out..'weapon_combo_123.png'}or nil
local dummy=Image{fromFile=root..'godot/assets/art/buildings/sp_b_gar_target.png'}
local weapons={
 Image{fromFile=root..'godot/assets/rig/weapons/iron_sword_hand_rot.png'},
 Image{fromFile=root..'godot/assets/rig/weapons/battle_axe_hand_rot.png'},
 Image{fromFile=root..'godot/assets/rig_3d_v2/iron_spear_long_hand_rot.png'}
}
local names={'weapon_sword','weapon_axe','weapon_spear'}
local contacts={}
local review=gameplay and Image(8*144,9*144,ColorMode.RGB)or nil
local C=144
local WHITE=app.pixelColor.rgba(255,255,255,255)
local DUST=app.pixelColor.rgba(190,200,204,255)
local DIM=app.pixelColor.rgba(121,138,148,255)
local clear=app.pixelColor.rgba(0,0,0,0)
local function v(x,y)return {x=x,y=y}end
local function add(a,b)return v(a.x+b.x,a.y+b.y)end
local function sub(a,b)return v(a.x-b.x,a.y-b.y)end
local function mul(a,s)return v(a.x*s,a.y*s)end
local function lerp(a,b,t)return add(mul(a,1-t),mul(b,t))end
local function norm(a)local d=math.sqrt(a.x*a.x+a.y*a.y);return d>.001 and mul(a,1/d) or v(0,1)end
local function round(n)return math.floor(n+.5)end
local function alpha(p)return app.pixelColor.rgbaA(p)end
local function put(im,x,y,color)
 x,y=round(x),round(y)
 if x>=0 and y>=0 and x<im.width and y<im.height then im:drawPixel(x,y,color) end
end
local function disk(im,p,r,color)
 for y=math.floor(p.y-r),math.ceil(p.y+r) do for x=math.floor(p.x-r),math.ceil(p.x+r) do
  if (x-p.x)^2+(y-p.y)^2<=r*r then put(im,x,y,color)end
 end end
end
local function bezier(a,b,c,t)return add(add(mul(a,(1-t)^2),mul(b,2*(1-t)*t)),mul(c,t*t))end
local function streak(im,a,b,c,width,color)
 for i=0,40 do local t=i/40;disk(im,bezier(a,b,c,t),math.max(.55,width*(1-t)),color)end
end
local function polygon(im,poly,color)
 local miny,maxy=C,0
 for _,p in ipairs(poly)do miny=math.min(miny,p.y);maxy=math.max(maxy,p.y)end
 for y=math.max(0,math.floor(miny)),math.min(C-1,math.ceil(maxy))do
  local cuts={};local scan=y+.5
  for i=1,#poly do local a,b=poly[i],poly[i%#poly+1]
   if (a.y<=scan and b.y>scan)or(b.y<=scan and a.y>scan)then table.insert(cuts,a.x+(scan-a.y)*(b.x-a.x)/(b.y-a.y))end
  end
  table.sort(cuts)
  for i=1,#cuts-1,2 do for x=math.ceil(cuts[i]-.5),math.floor(cuts[i+1]-.5)do put(im,x,y,color)end end
 end
end
local function pose(kind,stage,frame,view)
 local anim=names[kind]..(stage>1 and '_'..stage or '')
 local dir=gameplay and view or (view==0 and 2 or 1)
 local a=anchors[anim][dir+1][frame+1]
 local deg=(math.floor(a[9]/15+.5)%24)*15
 local angle=math.rad(deg)
 local axis=v(math.sin(angle),-math.cos(angle))
 local hand=v(round(a[1])+32,round(a[2])+32)
 local sheet=weapons[kind];local index=deg/15
 local sx,sy=(index%6)*64,math.floor(index/6)*64
 local reach,tail=-1,1
 local tp,bp=v(0,0),v(0,0)
 for y=0,63 do for x=0,63 do if alpha(sheet:getPixel(sx+x,sy+y))>0 then
  local p=v(x-32,y-32);local dot=p.x*axis.x+p.y*axis.y
  if dot>reach then reach=dot;tp=p end
  if dot<tail then tail=dot;bp=p end
 end end end
 return {hand=hand,axis=axis,angle=angle,reach=reach,tip=add(hand,tp),butt=add(hand,bp),front=a[3]==1}
end
local function smear(back,front,prev,cur,kind,stage,body)
 local thrust=(kind==1 and stage==3)or(kind==3 and stage==1)
 local butt=kind==3 and stage==3
 if butt then
  local p0,p1=prev.butt,cur.butt
  local n=mul(norm(v(-(p1.y-p0.y),p1.x-p0.x)),2)
  streak(back,add(p0,n),lerp(p0,p1,.55),p1,1.3,WHITE)
  streak(back,sub(p0,n),lerp(p0,p1,.55),p1,.8,WHITE)
 elseif thrust then
  local n=v(-cur.axis.y,cur.axis.x);local poly={}
  for i=0,32 do local t=i/32;local p=add(cur.hand,mul(cur.axis,cur.reach*(.2+.8*t)+2*t))
   poly[#poly+1]=add(p,mul(n,math.sin(math.pi*t)^1.3*(stage==3 and 2.6 or 2)))
  end
  for i=32,0,-1 do local t=i/32;local p=add(cur.hand,mul(cur.axis,cur.reach*(.2+.8*t)+2*t))
   poly[#poly+1]=sub(p,mul(n,math.sin(math.pi*t)^1.3*(stage==3 and 2.6 or 2)))
  end
  polygon(back,poly,WHITE)
 else
  local delta=(cur.angle-prev.angle+math.pi)%(2*math.pi)-math.pi
  local outer,inner={},{}
  local width=kind==2 and (stage==3 and 4 or 3.2)or 2.5
  for i=0,48 do local t=i/48;local a=prev.angle+delta*t
   local axis=v(math.sin(a),-math.cos(a));local h=lerp(prev.hand,cur.hand,t)
   local radius=prev.reach+(cur.reach-prev.reach)*t
   local w=width*(.75*math.sin(t*math.pi*.82)+.25*t)*t^.45
   outer[#outer+1]=add(h,mul(axis,radius+.5))
   inner[#inner+1]=add(h,mul(axis,math.max(1,radius-w)))
  end
  local poly={};for _,p in ipairs(outer)do poly[#poly+1]=p end
  for i=#inner,1,-1 do poly[#poly+1]=inner[i]end
  polygon(back,poly,WHITE)
 end
 -- Jejak putih dekat ujung hanya untuk sisi depan; wajah/badan tetap terbaca.
 if cur.front and not butt then
  -- Sapuan sisi dekat melintas DI DEPAN pinggang/kaki. Menaruh seluruh
  -- jejak di belakang karakter membuat busur terlihat putus/melayang.
  -- Bagian kepala tetap dilindungi; hanya area bawah pinggang yang dilewati.
  for y=74,C-1 do for x=0,C-1 do
   local p=back:getPixel(x,y)
   if alpha(p)>0 then front:drawPixel(x,y,p)end
  end end
  local p=cur.tip;local n=v(-cur.axis.y,cur.axis.x)
  streak(front,add(p,mul(n,1.3)),add(p,mul(cur.axis,.5)),sub(p,mul(cur.axis,2)),.8,WHITE)
 end
 for y=0,C-1 do for x=0,C-1 do
  if y<74 and alpha(front:getPixel(x,y))>0 and alpha(body:getPixel(x,y))>0 then front:drawPixel(x,y,clear)end
 end end
end
local function impact(im,p,direction,power)
 local a=math.atan(direction.y,direction.x)
 local offsets={-1.1,-.65,-.2,.35,.8,2.8}
 local lengths={4,6,8,6,4,2}
 disk(im,p,1.5,WHITE)
 for i=1,#offsets do
  local ang=a+offsets[i];local dir=v(math.cos(ang),math.sin(ang));local n=v(-dir.y,dir.x)
  local tip=add(p,mul(dir,lengths[i]*power))
  streak(im,p,add(lerp(p,tip,.55),mul(n,i%2==0 and 1 or -1)),tip,1.15,WHITE)
 end
end
local function dust(im,p,frame,power)
 local t=(frame-4)*.5
 for i=-1,1 do
  local q=add(p,v(i*(3+5*t)*power,-1-math.sin((t+.15)*math.pi)*2))
  disk(im,q,math.max(.65,(2.1-t)*power),DUST)
  put(im,q.x-1,q.y-1,WHITE)
 end
 if frame==4 then
  for side=-1,1,2 do streak(im,add(p,v(side*2,0)),add(p,v(side*5,-2)),add(p,v(side*8,-1)),.8,WHITE)end
 elseif frame==6 then
  for i=-2,2 do put(im,p.x+i*4,p.y+(i%2),DIM)end
 end
end
local layerNames={'Target','Hit_Flash','Ground_Dust','Angular_Motion_Smear','Character_Sword','Smear_Front','Hit_Impact','Cloak_Dynamics','Cyber_Lightning'}
local atlases={}
if gameplay then
 out=root..'godot/assets/art/vfx/weapon_combo/'
 layerNames={'Ground_Dust','Angular_Motion_Smear','Smear_Front','Hit_Impact'}
end
for _,name in ipairs(layerNames)do
 local cols=gameplay and (name=='Ground_Dust' and 9 or 3)or 24
 atlases[name]=Image(cols*C,3*views*C,ColorMode.RGB)
end
local stats={smear_windup_pixels=0,smear_recovery_pixels=0,edge_pixels=0,semi_alpha_pixels=0,closest_tip=0,min_visible_smear_pixels=999999,min_visible_ground_pixels=999999,cell=C}
for kind=1,3 do for stage=1,3 do for view=0,views-1 do
 local previous,contact=pose(kind,stage,2,view),pose(kind,stage,4,view)
 local ground=kind==3 and stage==3
 local hitPoint=ground and contact.butt or contact.tip
 contacts[names[kind]..'_'..stage..'_'..view]={hitPoint.x,hitPoint.y}
 local force=norm(sub(hitPoint,ground and previous.butt or previous.tip))
 for frame=0,7 do
  local layers={};for _,name in ipairs(layerNames)do layers[name]=Image(C,C,ColorMode.RGB)end
  if gameplay then
   for _,name in ipairs({'Character_Sword','Target','Hit_Flash'})do layers[name]=Image(C,C,ColorMode.RGB)end
  end
  local body=layers.Character_Sword
  if gameplay then
   local anim=names[kind]..(stage>1 and '_'..stage or '')
   local native=Image{fromFile=root..'godot/assets/rig_3d_v2/human_doll_2d_v2_'..anim..'_8dir.png'}
   local crop=Image(80,80,ColorMode.RGB)
   crop:drawImage(native,Point(-frame*80,-view*80))
   body:drawImage(crop,Point(32,32))
  else
  local old=Image(112,112,ColorMode.RGB)
  old:drawImage(base,Point(-((stage-1)*8+frame)*112,-((kind-1)*2+view)*112))
  -- Atlas preview lama memiliki latar solid. Layer karakter harus transparan
  -- supaya sasaran dan jejak di belakang tubuh tidak tertutup kotak latar.
  local bg=app.pixelColor.rgba(28,34,44,255)
  for y=0,111 do for x=0,111 do if old:getPixel(x,y)==bg then old:drawPixel(x,y,clear)end end end
  body:drawImage(old,Point(16,16))
  end
  local cur=pose(kind,stage,frame,view)
  if frame==3 then smear(layers.Angular_Motion_Smear,layers.Smear_Front,previous,cur,kind,stage,body)end
  if gameplay and frame==3 and not ground then
   -- Pertahankan sambungan bilah pada proyeksi pendek/arah jauh juga.
   disk(cur.front and layers.Smear_Front or layers.Angular_Motion_Smear,cur.tip,1.1,WHITE)
  end
  if stage==3 and (kind==2 or kind==3)and frame>=4 and frame<=6 then dust(layers.Ground_Dust,v(hitPoint.x,91),frame,kind==3 and 1.2 or .8)end
  if not ground then
   local origin=v(round(hitPoint.x)-13,round(hitPoint.y)-17)
   layers.Target:drawImage(dummy,Point(origin.x,origin.y))
   if frame==4 then for y=0,dummy.height-1 do for x=0,dummy.width-1 do
    local p=dummy:getPixel(x,y)
    -- Garis tepi dan cincin sasaran dipertahankan agar kilatan tidak menjadi
    -- gumpalan putih tanpa bentuk; bidang kayu menyala selama 60 ms saja.
    if alpha(p)>0 and app.pixelColor.rgbaR(p)+app.pixelColor.rgbaG(p)+app.pixelColor.rgbaB(p)>240 then
     put(layers.Hit_Flash,origin.x+x,origin.y+y,WHITE)
    end
   end end end
  end
  if frame==4 then
   impact(layers.Hit_Impact,hitPoint,force,stage==3 and 1.2 or .85)
   if not gameplay then for y=0,C-1 do for x=0,C-1 do if alpha(body:getPixel(x,y))>0 then layers.Hit_Impact:drawPixel(x,y,clear)end end end end
  end
  if gameplay and frame==3 then
   local tile=Image(C,C,ColorMode.RGB)
   for y=0,C-1 do for x=0,C-1 do tile:drawPixel(x,y,app.pixelColor.rgba(28,34,44,255))end end
   tile:drawImage(layers.Angular_Motion_Smear,Point(0,0))
   local dir=view
   local anim=names[kind]..(stage>1 and '_'..stage or '')
   local anchor=anchors[anim][dir+1][frame+1]
   local deg=(math.floor(anchor[9]/15+.5)%24)
   local wpn=Image(64,64,ColorMode.RGB)
   wpn:drawImage(weapons[kind],Point(-(deg%6)*64,-math.floor(deg/6)*64))
   if not cur.front then tile:drawImage(wpn,Point(cur.hand.x-32,cur.hand.y-32))end
   tile:drawImage(body,Point(0,0))
   if cur.front then tile:drawImage(wpn,Point(cur.hand.x-32,cur.hand.y-32))end
   tile:drawImage(layers.Smear_Front,Point(0,0))
   review:drawImage(tile,Point(view*C,((kind-1)*3+stage-1)*C))
  end
  local nearest=999
  for _,name in ipairs({'Ground_Dust','Angular_Motion_Smear','Smear_Front','Hit_Impact'})do
   local im=layers[name]
   for y=0,C-1 do for x=0,C-1 do local a=alpha(im:getPixel(x,y));if a>0 then
    if a<255 then stats.semi_alpha_pixels=stats.semi_alpha_pixels+1 end
    if x==0 or y==0 or x==C-1 or y==C-1 then stats.edge_pixels=stats.edge_pixels+1 end
    if name=='Angular_Motion_Smear'or name=='Smear_Front'then
     if frame<3 then stats.smear_windup_pixels=stats.smear_windup_pixels+1 end
     if frame>3 then stats.smear_recovery_pixels=stats.smear_recovery_pixels+1 end
     nearest=math.min(nearest,math.sqrt((x-cur.tip.x)^2+(y-cur.tip.y)^2))
    end
   end end end
  end
  if frame==3 and not ground then stats.closest_tip=math.max(stats.closest_tip,nearest)end
  -- Hentakan gagang dibaca dari debu lantai, bukan jejak bilah di belakang badan.
  if frame==3 and not ground then
   local visible=0
   for y=0,C-1 do for x=0,C-1 do
    if alpha(layers.Smear_Front:getPixel(x,y))>0 or (alpha(layers.Angular_Motion_Smear:getPixel(x,y))>0 and alpha(body:getPixel(x,y))==0)then visible=visible+1 end
   end end
   stats.min_visible_smear_pixels=math.min(stats.min_visible_smear_pixels,visible)
   if not gameplay then assert(visible>=3,string.format('Jejak tidak terbaca: senjata %d tahap %d arah %d (%d piksel)',kind,stage,view,visible))end
  end
  if ground and frame==5 then
   local visible=0
   for y=0,C-1 do for x=0,C-1 do
    if alpha(layers.Ground_Dust:getPixel(x,y))>0 and alpha(body:getPixel(x,y))==0 then visible=visible+1 end
   end end
   stats.min_visible_ground_pixels=math.min(stats.min_visible_ground_pixels,visible)
  end
  local origin=Point(((stage-1)*8+frame)*C,((kind-1)*views+view)*C)
  for _,name in ipairs(layerNames)do
   if gameplay then
    local relevant=(name=='Ground_Dust' and frame>=4 and frame<=6)or(name=='Hit_Impact' and frame==4)or((name=='Angular_Motion_Smear'or name=='Smear_Front')and frame==3)
    if relevant then
     local col=name=='Ground_Dust' and ((stage-1)*3+frame-4)or(stage-1)
     atlases[name]:drawImage(layers[name],Point(col*C,origin.y))
    end
   else atlases[name]:drawImage(layers[name],origin)end
  end
 end
end end end
assert(stats.smear_windup_pixels==0 and stats.smear_recovery_pixels==0,'Jejak muncul pada fase yang salah')
assert(stats.edge_pixels==0 and stats.semi_alpha_pixels==0,'VFX terpotong/alpha tidak tajam')
assert(stats.closest_tip<=2.5,'Smear terlepas dari ujung bilah')
if not gameplay then
 assert(stats.min_visible_smear_pixels>=3,'Jejak tertutup tubuh/tidak terbaca')
 assert(stats.min_visible_ground_pixels>=3,'Debu hentakan tertutup tubuh/tidak terbaca')
end
if gameplay then
 local meta=assert(io.open(out..'contacts.json','w'));meta:write(json.encode(contacts));meta:close()
 local s=Sprite(review.width,review.height,ColorMode.RGB)
 s:newCel(s.layers[1],s.frames[1],review,Point(0,0))
 s:saveAs(root..'docs/previews/weapon_gameplay_8dir_review.png');s:close()
end
local atlas=Sprite(24*C,3*views*C,ColorMode.RGB)
for i,name in ipairs(layerNames)do
 local l=i==1 and atlas.layers[1]or atlas:newLayer();l.name=name
 atlas:newCel(l,atlas.frames[1],atlases[name],Point(0,0))
 local s=Sprite(atlases[name].width,atlases[name].height,ColorMode.RGB)
 s:newCel(s.layers[1],s.frames[1],atlases[name],Point(0,0))
 s:saveAs(out..'weapon_vfx_'..name:lower()..'.png');s:close()
end
atlas:saveAs(out..'weapon_vfx_layers.aseprite')
local report=assert(io.open(out..'weapon_vfx_audit.json','w'));report:write(json.encode(stats));report:close()
atlas:close()
