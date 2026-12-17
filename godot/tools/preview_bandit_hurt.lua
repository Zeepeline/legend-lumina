local root='/Users/herlambang/Documents/legend-lumina/'
local dir=root..'godot/assets/rig/bandit_melee_v7/'
local f=assert(io.open(dir..'anim_meta.json','r'));local meta=json.decode(f:read('*a'));f:close()
local sources={Image{fromFile=dir..'sheet.png'},Image{fromFile=dir..'combat.png'}}
local function pose(direction,action,frame)
 local index=meta.packed[direction..'_'..action][frame+1]
 local r=meta.rects[index+1]
 local im=Image(88,88,ColorMode.RGB)
 local crop=Image(r[4],r[5],ColorMode.RGB)
 crop:drawImage(sources[r[1]+1],Point(-r[2],-r[3]))
 im:drawImage(crop,Point(r[6],r[7]));return im
end
local review=Image(88*10,88*2,ColorMode.RGB)
for row,direction in ipairs({'W','SW'})do
 for frame=0,9 do
  review:drawImage(pose(direction,frame==0 and 'idle'or 'windup',frame==0 and 0 or frame),Point(frame*88,(row-1)*88))
 end
end
local s=Sprite(review.width,review.height,ColorMode.RGB)
s:newCel(s.layers[1],s.frames[1],review,Point(0,0))
s:saveAs(root..'docs/previews/bandit_hurt_sources.png');s:close()
local im=pose('W','idle',0)
local zoom=Image(88*5,88*5,ColorMode.RGB)
for y=0,87 do for x=0,87 do for yy=0,4 do for xx=0,4 do zoom:drawPixel(x*5+xx,y*5+yy,im:getPixel(x,y))end end end end
local z=Sprite(440,440,ColorMode.RGB);z:newCel(z.layers[1],z.frames[1],zoom,Point(0,0));z:saveAs(root..'docs/previews/bandit_hurt_source_zoom.png');z:close()
-- Prototipe pose khusus: kepala tertinggal, dada melipat, langkah penahan dari walk asli.
-- Pedang dipindah kaku bersama genggaman, bukan dilengkungkan bersama torso.
local directions={'S','SW','W','NW','N','NE','E','SE'}
local awayX={0,.707,1,.707,0,-.707,-1,-.707}
local awayY={-1,-.707,0,.707,1,.707,0,-.707}
local phases={
 {head=2,chest=4,bend=3,leg=2},
 {head=7,chest=4,bend=4,leg=4},
 {head=6,chest=2,bend=3,leg=6},
 {head=2,chest=-1,bend=2,leg=8},
 {head=-1,chest=0,bend=1,leg=0},
 {head=0,chest=0,bend=0,leg=0}
}
local function round(n)return math.floor(n+.5)end
local function lerp(a,b,t)return a+(b-a)*math.max(0,math.min(1,t))end
local function displacement(y,power,p,di)
 local h
 if y<45 then h=p.head+(38-y)*.18*p.head
 elseif y<51 then h=lerp(p.head*.66,p.chest,(y-45)/6)
 elseif y<60 then h=lerp(p.chest,-.6,(y-51)/9)
 else h=lerp(-.6,0,(y-60)/12)end
 local bend=p.bend*math.min(1,math.max(0,(72-y)/11))
 return round(h*power*awayX[di]),round(bend*power+h*power*awayY[di]*.25)
end
local atlas=Image(6*88,24*88,ColorMode.RGB)
local silhouette=Image(6*88,3*88,ColorMode.RGB)
local allReview=Image(8*88,3*88,ColorMode.RGB)
local allAudit={directions={},issues={}}
local audit={semi_alpha=0,edge_pixels=0,max_secondary_component=0,reviewed_direction='W',prototype_only=true}
local function auditPose(im)
 local seen={};local sizes={};local boxes={}
 for y=0,87 do for x=0,87 do
  local alpha=app.pixelColor.rgbaA(im:getPixel(x,y))
  if alpha>0 then
   if alpha<255 then audit.semi_alpha=audit.semi_alpha+1 end
   if x==0 or y==0 or x==87 or y==87 then audit.edge_pixels=audit.edge_pixels+1 end
   local key=y*88+x
   if not seen[key]then
    local queue={{x,y}};seen[key]=true;local n=0;local i=1
    local minx,miny,maxx,maxy=x,y,x,y
    while i<=#queue do
     local p=queue[i];i=i+1;n=n+1
     minx=math.min(minx,p[1]);miny=math.min(miny,p[2]);maxx=math.max(maxx,p[1]);maxy=math.max(maxy,p[2])
     for dy=-1,1 do for dx=-1,1 do local xx,yy=p[1]+dx,p[2]+dy
      local k=yy*88+xx
      if xx>=0 and xx<88 and yy>=0 and yy<88 and not seen[k]and app.pixelColor.rgbaA(im:getPixel(xx,yy))>0 then seen[k]=true;queue[#queue+1]={xx,yy}end
     end end
    end
    sizes[#sizes+1]=n
    boxes[#boxes+1]={area=n,bounds={minx,miny,maxx,maxy}}
   end
  end
 end end
 table.sort(sizes,function(a,b)return a>b end)
 audit.max_secondary_component=math.max(audit.max_secondary_component,sizes[2]or 0)
 return sizes[2]or 0,boxes
end
for di,direction in ipairs(directions)do
 local idle=pose(direction,'idle',0)
 local baseline=auditPose(idle)
 allAudit.directions[direction]={baseline=baseline,phases={}}
 if direction=='W'then audit.baseline_secondary_component=auditPose(idle);audit.phases={}end
 for stage=1,3 do for fi,p in ipairs(phases)do
  local power=({.6,.8,1})[stage]
  local leg=pose(direction,'walk',p.leg)
  local dst=Image(88,88,ColorMode.RGB)
  -- Pemetaan balik baris torso menjaga leher dan dada tetap menyambung.
  for ty=24,73 do
   local best,dist=ty,999
   for sy=24,72 do
    local dx,dy=displacement(sy,power,p,di)
    local d=math.abs(sy+dy-ty)
    if d<dist then best,dist=sy,d end
   end
   if dist<=1 then
    local dx=displacement(best,power,p,di)
    for x=24,63 do
     local source=(best>=63 and p.leg>0)and leg or idle
     local color=source:getPixel(x,best)
     -- Bilah barat tetap kaku dan dipindah bersama titik genggam.
     local blade=direction=='W' and x<=37 and best>=47 and best<=57
     if best>=47 and not blade and app.pixelColor.rgbaA(color)>0 and x+dx>=0 and x+dx<88 then dst:drawPixel(x+dx,ty,color)end
    end
   end
  end
  -- Kepala bergerak utuh agar wajah tidak meregang seperti karet.
  local angle=math.rad(p.head*1.65*power*awayX[di])
  local co,si=math.cos(angle),math.sin(angle)
  local hx=p.head*power*awayX[di]
  local hy=p.bend*power+p.head*.12*power*awayY[di]
  for ty=25,55 do for tx=24,65 do
   local dx,dy=tx-43.5-hx,ty-39-hy
   local sx,sy=round(43.5+co*dx+si*dy),round(39-si*dx+co*dy)
   if sx>=0 and sx<88 and sy>=28 and sy<=46 then
    local color=idle:getPixel(sx,sy)
    if app.pixelColor.rgbaA(color)>0 then dst:drawPixel(tx,ty,color)end
   end
  end end
  if direction=='N' then
   local _,body_dy=displacement(47,power,p,di)
   local head_bottom=round(46+hy)
   for yy=head_bottom+1,47+body_dy-1 do for xx=43,44 do
    local color=idle:getPixel(xx,47)
    if app.pixelColor.rgbaA(color)>0 then dst:drawPixel(xx,yy,color)end
   end end
  end
  if direction=='W' then
   local dx,dy=displacement(53,power,p,di)
   for y=47,57 do for x=24,37 do local color=idle:getPixel(x,y)
    if app.pixelColor.rgbaA(color)>0 then dst:drawPixel(x+dx,y+dy,color)end
   end end
  end
  if fi==6 then dst=idle end
  local detached,boxes=auditPose(dst)
  table.insert(allAudit.directions[direction].phases,detached)
  if detached>baseline then table.insert(allAudit.issues,{direction=direction,stage=stage,frame=fi,secondary=detached,components=boxes})end
  if fi==2 then allReview:drawImage(dst,Point((di-1)*88,(stage-1)*88))end
  atlas:drawImage(dst,Point((fi-1)*88,((di-1)*3+stage-1)*88))
  if direction=='W' then audit.phases[#audit.phases+1]={stage=stage,frame=fi,secondary=auditPose(dst)};silhouette:drawImage(dst,Point((fi-1)*88,(stage-1)*88))end
 end end
end
local af=assert(io.open(root..'docs/previews/bandit_hurt_8dir_audit.json','w'));af:write(json.encode(allAudit));af:close()
assert(audit.semi_alpha==0 and audit.edge_pixels==0,'Pose kabur/terpotong')
local a=Sprite(atlas.width,atlas.height,ColorMode.RGB);a:newCel(a.layers[1],a.frames[1],atlas,Point(0,0));a:saveAs(root..'docs/previews/bandit_hurt_prototype.aseprite');a:saveAs(root..'docs/previews/bandit_hurt_prototype.png');a:close()
local log=assert(io.open(root..'docs/previews/bandit_hurt_audit.json','w'));log:write(json.encode(audit));log:close()
local opaque=Image(528*3,264*3,ColorMode.RGB)
for y=0,263 do for x=0,527 do
 local p=silhouette:getPixel(x,y)
 if app.pixelColor.rgbaA(p)==0 then p=app.pixelColor.rgba(45,58,53,255)end
 for yy=0,2 do for xx=0,2 do opaque:drawPixel(x*3+xx,y*3+yy,p)end end
end end
local peak=Sprite(opaque.width,opaque.height,ColorMode.RGB);peak:newCel(peak.layers[1],peak.frames[1],opaque,Point(0,0));peak:saveAs(root..'docs/previews/bandit_hurt_pose_review.png');peak:close()
local all=Sprite(allReview.width,allReview.height,ColorMode.RGB);all:newCel(all.layers[1],all.frames[1],allReview,Point(0,0));all:saveAs(root..'docs/previews/bandit_hurt_8dir_review.png');all:close()
if app.params['install']=='1'then
 assert(#allAudit.issues==0,'Ada bagian pose delapan arah yang terlepas')
 local production=Sprite(atlas.width,atlas.height,ColorMode.RGB)
 production:newCel(production.layers[1],production.frames[1],atlas,Point(0,0))
 production:saveAs(dir..'hurt_combo.aseprite');production:saveAs(dir..'hurt_combo.png');production:close()
end
