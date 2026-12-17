// Dari akar repo, jalankan bash tools/art/combo/elemen.sh.
// Canvas hanya menghitung pose. Komposisi atlas, sumber berlapis dan PNG lewat Aseprite.
const fs = require('node:fs')
const {createCanvas, Path2D, loadImage} = require('@napi-rs/canvas')
const path = require('node:path')
const work = process.argv[2]
const exp = path.resolve(__dirname,'../../../eksperimen')
const rig = path.resolve(__dirname,'../../../godot/assets/rig_3d_v2/v3_jurus')
const rules = require('../../../godot/core/kombo.json')
const tracks = {...require(exp+'/arka_v32/atlas/gerak.json'), ...require(exp+'/arka_v33/atlas/gerak.json'), ...require(work+'/gerak.json')}
const roots = require(rig+'/lintasan.json')
const {sin,cos,PI,round,floor,min,max,abs} = Math
const document = {createElement:()=>createCanvas(1,1)}
const source = file => fs.readFileSync(exp+'/'+file,'utf8')
function study(file,name) {
  return new Function('document','Path2D',source(file)+'\nreturn '+name)(document,Path2D)
}
const wind = study('angin.js','Angin')
const water = study('pusaran_air.js','PusaranAir')
const bolt = study('petir_v22.js','PetirV22')

// Ambil fungsi gambar saja dari studi lokal. Tidak menjalankan pemutar atau UI.
function part(file,start,end) {
  const html=source(file), i=html.indexOf(start), j=html.indexOf(end,i)
  if(i<0||j<i) throw Error('Bagian studi berubah: '+file+' / '+start)
  return html.slice(i,j)
}
const art = new Function('document','Path2D',`
  let c,t,X,Y,lit=false,previous=false
  const W=208,H=168,PI=Math.PI,tau=2*PI,{cos,sin,pow,round,abs,min,max,hypot,floor,atan2,sqrt}=Math
  ${part('Empat_Pamungkas.html','const mint=','const ground=')}
  ${part('Empat_Pamungkas.html','const mix=','function burst(')}
  ${part('Komet_Senja.html','const poses=[','function smoke(')}
  return {mint,violet,ice,sun,jade,trail,ribbon,star,arc,line,diamond,bez,
    set(ctx){c=ctx},
    move(id,s,front){moves[id](s,front)},
    fire(s,track){
      X=s.X;Y=s.Y;t=track
      if(s.m<0)airFire(s.m,s.n,s.x,s.z,false)
      else fireFlow(s.m,false)
    }}
`)(document,Path2D)
const W=104,H=96,x=52,y=64
const stage=createCanvas(208,168), brush=stage.getContext('2d')
const layer=createCanvas(W,H), c=layer.getContext('2d')
c.imageSmoothingEnabled=brush.imageSmoothingEnabled=false
const warm=['#b63622','#ff7108','#ffb400','#ffea12','#fffccc']
// Indeks di gerak.json. Gesit berbagi atlas untuk tinju lurus dan tinju naik.
const joints={gesit:[5],akrobat:[7],kait:[5],sikut:[11],dorong:[3,5],sapu:[7],lutut:[13],
  tumit:[9],sisi:[9],gunting:[7],belah:[7,9],rentak:[5],balur:[3],kapak:[3,5],
  bahu:[15],balik:[7],terkam:[3,5]}
const clamp=v=>min(1,max(0,v))
const smooth=v=>clamp(v)**2*(3-2*clamp(v))
const clips = new Map()
for(const [style,steps] of Object.entries(rules.dasar)) {
  // Potongan klasik memakai efek asli. Jangan timpa atlas Langkah Lumina.
  if(style.startsWith('klasik_') || style.startsWith('v31_'))continue
  for(const [i,rule] of steps.entries()) {
    const id=rule.klip
    if(!clips.has(id)) clips.set(id,[])
    clips.get(id).push({...rule,style,i,hit:rule.pose?.[rule.kena]??rule.kena})
  }
}
for(const [id,q] of Object.entries(rules.pamungkas))clips.set(id,[{...q,hit:q.kena}])

function place(cx,cy,sx,sy,fn,opacity=1) {
  if(opacity<=0||!sx||!sy)return
  c.save()
  c.globalAlpha*=clamp(opacity)
  c.translate(round(cx),round(cy))
  c.scale(sx,sy)
  fn()
  c.restore()
}
function aura(cx,cy,r,color,alpha) {
  if(alpha<=0)return
  // Tingkat alfa tetap, tanpa derau warna di antara piksel yang bersebelahan.
  c.save()
  const peak=c.globalAlpha*clamp(alpha)
  c.fillStyle=color
  for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++) {
    const distance=Math.sqrt(i*i+j*j)/r
    if(distance>=1)continue
    c.globalAlpha=round(peak*(1-smooth(distance))*48)/48
    c.fillRect(round(cx)+i,round(cy)+j,1,1)
  }
  c.restore()
}
function impact(cx,cy,m,p,r) {
  if(m<0||m>=165)return
  const q=m/165
  art.star(cx,cy,r*(1-smooth(q*1.6)),p)
  for(let j=0;j<6;j++) {
    const a=2*PI*j/6+.39, k=r*(.62+1.6*q), l=k+r*(1-q)*.76
    art.line(cx+cos(a)*k,cy+sin(a)*k,cx+cos(a)*l,cy+sin(a)*l,p[2+j%3])
  }
}
// Gerak bahan berasal dari studi. Siluetnya ditentukan oleh sendi yang bergerak.
// Titik lintasan adalah koordinat layar relatif terhadap Arka di bingkai sekarang.
const air=water.warna, angin=wind.warna
const listrik=[bolt.biru[0],bolt.biru[1],bolt.warna[2],bolt.biru[2],bolt.biru[3]]
const cahaya=[art.sun[1],...bolt.emas]
const mix=(a,b,t)=>a+(b-a)*t
const lerp=(a,b,t)=>[mix(a[0],b[0],t),mix(a[1],b[1],t)]
const add=([u,v],a,b)=>[u+a,v+b]
const norm=([u,v],[a,b])=>Math.hypot(u-a,v-b)
const aim=d=>[-sin(d*PI/4),cos(d*PI/4)*.65]
function offset(p,dir,length,side=0) {
  return add(p,dir[0]*length-dir[1]*side,dir[1]*length+dir[0]*side)
}
function curve(a,b,bow) {
  const k=bow/max(1,norm(a,b))
  return u=>add(lerp(a,b,u),(a[1]-b[1])*sin(u*PI)*k,(b[0]-a[0])*sin(u*PI)*k)
}
// Interpolasi Catmull-Rom melewati pose sebelumnya dan berujung tepat di sendi.
function track(s,joint,end,span) {
  const point=i=>s.at(max(0,min(end,i)),joint)
  return u=>{
    const f=max(0,end-span*(1-u)), i=floor(f), t=f-i
    const a=point(i-1),b=point(i),d=point(i+1),e=point(i+2)
    return [0,1].map(k=>b[k]+.5*t*(d[k]-a[k]+t*(2*a[k]-5*b[k]+4*d[k]-e[k]+t*(3*(b[k]-d[k])+e[k]-a[k]))))
  }
}
function edge(fn,width,p,side=1,head=.52) {
  art.ribbon(fn,width,p,{side,head,n:68,slit:width>3.6})
}
// Cabang pendek merambat searah kecepatan, lalu putus dari pangkal.
function spark(a,b,p,w,phase,cut=0) {
  const length=norm(a,b)
  if(length<3||w<.2)return
  const dir=[(b[0]-a[0])/length,(b[1]-a[1])/length]
  const path=[a]
  for(let i=1;i<6;i++) {
    const t=i/6
    const delta=sin(phase*1.9+i*5.6)*min(4,length*.16)
    path.push(offset(lerp(a,b,t),dir,(i%2?1:-1)*1.8,delta+(i%2?1:-1)*1.1))
  }
  path.push(b)
  const line=u=>{const f=5.999*mix(cut,1,u);return lerp(path[floor(f)],path[floor(f)+1],f%1)}
  edge(line,w,p,1,.28)
  for(const i of [2,4])if(cut<i/6) {
    const side=i===2?-1:1
    const tip=offset(path[i],dir,length*.23,side*min(8,length*.25))
    const knee=offset(lerp(path[i],tip,.55),dir,-1,side*1.3)
    art.line(...path[i],...knee,p[3]);art.line(...knee,...tip,p[2])
  }
}
// Serangan dasar hanya mengirim koordinat ke Aseprite. Sapuan dan debu
// digambar di debu_dasar.lua. Dua ketukan Gesit memakai atlas yang sama.
function basicPose(s,q) {
  const {n,m,at,id,d,hit}=s
  // Pose 2 juga merupakan awal ketukan ketiga, sedangkan pose 21
  // dipakai untuk pemulihan keduanya. Jangan bawa sisa debu antar-ketukan.
  if((id==='gesit'&&(q.pose[n]===2||q.pose[n]>=21))||n===0||n>=q.lanjut)return false
  const name=id==='gesit'&&q.i===2?'naik':id
  const limbs=name==='naik'?[3]:joints[id]
  const lift=i=>q.pose?(q.tinggi?.[i]??0):s.t[i][2]
  let launch=hit-3
  while(launch>0&&lift(launch)>0)launch--
  const push=add(at(launch),0,lift(launch))
  const end=min(n,hit)
  const paths=limbs.map(limb=>{
    const head=at(end,limb), prev=at(max(0,end-2),limb)
    return {head,prev,tail:at(max(0,end-4),limb)}
  })
  return {name,m,paths,push,dir:aim(d),sign:s.sign,age:(n-launch)*q.ms,ground:y+lift(n)}
}

function lightning(s,front) {
  const {at,n,m,hit,d}=s
  const dir=aim(d)
  for(const f of [4,8,12]) {
    const age=n-f
    if(age<0||age>4)continue
    const head=min(n,f+2), k=1-smooth((age-1)/3)
    const a=add(at(f-1),0,-14), b=at(head,3)
    if(!front) {
      aura(...b,17,listrik[1],k*.52)
      spark(a,b,listrik,3*k,f,smooth(age/5))
      spark(add(a,0,-7),add(b,0,2),listrik,1.45*k,f+1,smooth(age/5))
    } else if(age<3) {
      const palm=at(head,3)
      spark(lerp(a,palm,.65),palm,listrik,1.45*k,f+2)
    }
  }
  const k=1-smooth(m/260)
  if(m>=0&&k) {
    const b=at(hit,3)
    if(front)art.star(...b,k*6,listrik)
    else for(const side of [-1,1])spark(b,offset(b,dir,18+(1-k)*11,side*13),listrik,k*2.6,side+floor(m/80),1-k)
  }
}

function ascension(s,front) {
  const {n,m,at,hit}=s
  const k=smooth((m+495)/370)*(1-smooth((m-55)/380))
  if(!k)return
  for(const limb of [3,5]) {
    const side=limb===3?1:-1, hand=at(min(n,hit),limb)
    const stretch=clamp((m+160)/190)
    if(!front) {
      aura(...hand,21,cahaya[1],k*.65)
      edge(track(s,limb,min(n,hit),5),k*3.6,cahaya,side)
      if(m>=-163) {
        const release=smooth(m/320)
        for(let i=0;i<3;i++) {
          const ray=add(hand,side*(11+i*6)*(stretch+.43*release),stretch*(i*9-13)+release*5)
          spark(hand,ray,cahaya,(i===1?2.5:1.36)*k,floor(m/80)+i,release)
        }
      }
    } else if(m>=-100) {
      art.star(...hand,k*5,cahaya)
      if(m>=0) {
        const t=smooth(m/400)
        for(let i=0;i<5;i++) {
          const pos=add(hand,side*(4+t*(8+i*4)),(i-2)*5-8*t)
          art.diamond(...pos,k*(i%2?2:1.5),cahaya)
        }
      }
    }
  }
}

function echoes(s,front) {
  const {n,m,at,hit}=s
  const k=smooth((m+570)/325)*(1-smooth((m-70)/378))
  if(!k)return
  const reach=min(1,(n-5)/5,(33-n)/5)
  const release=smooth(m/320)
  // Kedua bayangan Gema terlambat tiga dan enam pose.
  for(const side of [-1,1]) {
    const i=max(0,n-(side<0?3:6)), [u,v]=at(i)
    const hand=add(at(i,3),side*round(19*reach)+(x-u)*(1-.6*reach),(y-v)*(1-.85*reach)-2*reach)
    const punch=at(min(n,hit),side<0?3:5)
    const b=add(punch,side*release*22,release*10)
    const flow=art.bez(hand,add(hand,side*19,-side*18),add(b,side*16,-side*20),b)
    const strip=t=>flow(mix(release*.7,1,t))
    const wave=u=>sin(PI*u)*sin(u*8-n*.56)*3.2
    if(!front) {
      aura(...hand,15,air[1],k*.48)
      edge(strip,4.8*k,air,side,.32)
      edge(u=>add(strip(u),side*wave(u),side*(4.6+wave(u))),1.45*k,air,side,.1)
      for(let j=0;j<5;j++) {
        const t=(j*.2+n*.061)%1, a=add(strip(t),side*4,wave(t)+side*6)
        art.diamond(...a,(j%2?1.6:1)*k,air)
      }
    } else {
      edge(u=>strip(.91+.09*u),1.8*k,air,side,.42)
      if(m>=0&&m<250) {
        const rip=clamp(m/250)
        for(let i=0;i<4;i++) {
          const a=add(punch,side*(5+18*rip),-i*4*rip+14*rip*rip)
          edge(curve(a,add(a,side*(1-rip)*8,2-i*2),side*1.5),2*(1-rip),air,side,0)
        }
      }
    }
  }
}

function sky(s,front) {
  const {at,n,m,hit,sign}=s
  const spin=smooth((n-6)/5)*(1-smooth((m+170)/122))
  if(!front&&spin) {
    // Salto mengangkat ujung kaki melewati kepala, tangan menyusul saat menukik.
    const foot=track(s,7,n,4.5)
    const center=add(at(n),0,-14)
    const start=lerp(center,foot(0),1.28), tip=foot(1)
    const fan=art.bez(start,add(center,-sign*30,12),add(center,-sign*28,-30),tip)
    edge(fan,4.1*spin,angin,sign,.25)
    edge(u=>lerp(center,fan(u),1.23),1.34*spin,angin,sign,0)
    edge(foot,2.4*spin,angin,sign)
    aura(...foot(1),16,angin[2],spin*.4)
  }
  const k=smooth((m+230)/184)*(1-smooth((m-21)/242))
  if(!k)return
  const b=at(min(n,hit),3)
  if(!front) {
    const pull=1-smooth(m/114)
    const path=track(s,3,min(n,hit),4)
    edge(u=>path(mix(1-pull,1,u)),5*k*pull,angin,sign)
  }
  if(m<0)return
  const r=1-(1-clamp(m/270))**3
  for(const side of [-1,1]) {
    const w=side===sign?1:.72
    const end=add(b,side*(12+18*r)*w,-(4+12*r)*w)
    const path=art.bez(b,add(b,side*10,5),add(end,side*5,14),end)
    if(front)edge(u=>path(mix(.6*r,1,u)),k*4.4,angin,side,.1)
    else edge(u=>add(path(u),side*1,-4),k*1.5,angin,side,0)
  }
}
function cyclone(s,front) {
  const {m,n,hit,at,sign}=s
  const k=smooth((n-5)/6)*(1-smooth((m-37)/301))
  if(!k)return
  const release=1-(1-clamp(m/300))**3
  for(const limb of [7,9]) {
    // Lengkung sapuan mengikuti putaran kedua kaki.
    const side=limb===7?sign:-sign
    const path=track(s,limb,min(n,hit),4.6)
    const foot=path(1)
    if(!front) {
      edge(path,4.3*k*(1-release),angin,side)
      aura(...foot,19,angin[1],k*.44)
    }
    const center=add(at(min(n,hit)),0,-8)
    const start=add(center,-side*(23+release*14),-side*(8+sin(n*.84)*6))
    const tip=lerp(foot,add(center,side*40,-side*11),release)
    const swing=art.bez(start,add(center,-side*22,side*22),
      add(center,side*(12+18*release),side*(13+sin(n*.76)*5)),tip)
    const arc=u=>swing(mix(release*.48,1,u))
    if(front===(side>0)) {
      edge(arc,(front?3.65:5)*k,angin,side,.1)
      edge(u=>add(arc(u),0,side*(5+2*sin(PI*u))),k*1.3,angin,side,0)
      for(let i=0;i<6;i++) {
        const u=(n*.094+i/6)%1, p=add(arc(u),side*3,side*(5+5*cos(i)))
        art.line(...p,...add(p,side*3*k,1),angin[1+i%4])
      }
    }
  }
}
function meteor(s,front) {
  const {n,m,at,hit}=s
  const k=smooth((m+380)/297)*(1-smooth((m-80)/349))
  if(!k)return
  // Kedua tangan menyatu, lalu momentum terjun menyebar dari titik kontak.
  const center=i=>lerp(at(i,3),at(i,5),.5)
  const end=min(n,hit), b=center(end), a=center(max(0,end-4))
  const phase=floor(m/40)*.71
  if(!front) {
    aura(...b,27,'#ff7d00',k*.82)
    const tail=1-smooth(m/127)
    if(tail) {
      const point=lerp(b,[a[0],max(7,a[1]-9*k,b[1]-45)],tail)
      const ridge=lerp(point,b,.52)
      edge(art.bez(point,add(ridge,9,-3),add(b,-5,-7),b),7.5*k*tail,warm,1,.68)
      for(const side of [-1,1]) {
        const pen=add(point,side*(9+sin(phase)*4),7+side*5)
        const streak=art.bez(pen,add(ridge,side*4,1),add(b,side*16,-14),b)
        edge(streak,3.4*k*tail,warm,side,.1)
        art.diamond(...add(ridge,side*13,side*3),2.4*k*tail,warm)
      }
    }
  }
  if(m<0) {
    if(front)for(const j of [3,5])edge(track(s,j,n,2.2),2.1*k,warm)
    return
  }
  const r=1-(1-clamp(m/325))**3
  if(front)impact(...b,m,warm,8)
  for(const side of [-1,1]) {
    for(let i=0;i<4;i++) {
      if(front!==(i===0))continue
      const far=side*(7+24*r)*(1-.16*i)
      const top=add(b,far,(-.7-i*8)*(.35+.65*r)+sin(phase+i)*2)
      const arc=art.bez(b,add(b,far*.45,3),add(top,-side*6,3+i*3),top)
      edge(u=>arc(mix(.62*r*r,1,u)),(5.1-i*.52)*k,warm,side,.04)
      if(!front&&m>40) {
        const t=m/412
        const chip=add(top,side*(i+1)*t*4,-(i+3)*sin(PI*t)+9*t*t)
        art.diamond(...chip,(i%2?2.4:1.6)*k,warm)
      }
    }
  }
}
// Telapak Pasang. Satu arus menyatukan sapuan dua tangan dengan pecahan
// gelombang. Tidak ada lapisan efek dari klip lain.
function tide(s,front) {
  const {d,n,m,hit,at,sign}=s
  const dir=aim(d), depth=cos(d*PI/4), side=abs(dir[0])
  const palm=i=>lerp(at(i,3),at(i,5),.5)
  const ink=['#183c9a',...air.slice(0,3),air[4]]
  const build=smooth((n-1)/6)*(1-smooth((n-16)/5))
  if(build) {
    // Angkat air dari tanah. Saat tubuh berputar, pindahkan bagian arus
    // yang dekat kamera ke depan dan sisakan ekor di belakang.
    for(const j of [3,5]) {
      const spin=j===3?1:-1
      const hand=at(n,j)
      const rise=smooth((n-3)/7)
      const floorPoint=add(at(max(0,n-3)),spin*16,0)
      const follow=track(s,j,n,4)
      const scoop=art.bez(floorPoint,add(floorPoint,spin*9,2),add(hand,spin*9,4),hand)
      const flow=u=>lerp(scoop(u),follow(u),rise)
      if(!front) {
        edge(flow,3.6*build,air,spin,.55)
        edge(u=>add(flow(u),spin*3*sin(u*PI),-3*sin(u*PI)),1.2*build,air,spin,0)
        aura(...hand,12,air[1],build*.43)
      } else {
        const near=clamp((hand[1]-y+26)/12)
        edge(u=>flow(.7+.3*u),2.4*near*build,air,spin,.63)
      }
    }
  }
  // Arus menyempit di sela telapak sebelum dorongan.
  const charge=smooth((n-12)/6)*(1-smooth((n-19)/4))
  if(charge) {
    const a=at(n,3), b=at(n,5)
    const turn=front?1:-1
    const cross=curve(a,b,turn*(3+2*sin(n*.9)))
    edge(cross,charge*(front?1.8:3.8),air,turn,.3)
    if(!front)aura(...palm(n),17,air[2],.7*charge)
  }
  if(m< -66||m>=420)return
  const grow=smooth((m+66)/104), drain=smooth((m-120)/290)
  const k=grow*(1-drain), roll=smooth((m+33)/305)
  const base=palm(min(n,hit)), drift=3+roll*7
  const center=offset(base,dir,drift)
  const crest=front===(depth>.35)
  if(!front)aura(...center,24,air[1],k*.59)
  if(crest&&k>0) {
    // Tampak samping menggulung, tampak depan membuka seperti kipas.
    const size=.49+.51*grow, phase=m*.014
    const project=(a,b)=>{
      const lateral=a*size*sign
      const high=b*size
      const profile=[center[0]+lateral,center[1]+high+drain*6]
      const fan=[center[0]+high*1.08*sign,center[1]+depth*(lateral*sign*.65+4+drain*6)]
      return lerp(fan,profile,Math.sqrt(side))
    }
    const reach=1-.36*drain
    const wave=u=>{
      const t=u*.98
      const a=-2.45+t*(4.66+1.83*roll)
      const r=1-.66*t*t
      return project((6+14*cos(a)*r)*reach,-1-20*sin(a)*r+6*(1-t)**3)
    }
    const main=u=>wave(mix(drain*.68,1,u))
    edge(main,7.6*k,ink,sign,.44)
    edge(u=>add(main(u),sign*1,-1),4.15*k,air,sign,.33)
    // Tiga kilau pendek meluncur mengikuti arah gulungan.
    for(let j=0;j<3;j++) {
      const t=.05+.276*j+.046*sin(phase+j)
      const line=u=>lerp(center,main(t+u*.247),1.26+.05*sin(phase+PI*u))
      edge(line,k*1.62,air,sign,0)
    }
    const foot=project(-11,16), lip=main(.43)
    const push=art.bez(foot,project(1,15),project(8,11),lip)
    edge(u=>push(mix(drain*.8,1,u)),4.7*k,air,sign,.17)
    // Lengan arus masih tersambung ke telapak selama dorongan.
    const flow=art.bez(base,project(4,8),project(10,9),main(.35))
    edge(flow,4.2*k*(1-smooth((m-55)/137)),air,sign,.14)
    for(let i=0;i<8;i++) {
      const t=.06+((i*.119+phase*.043+1)%1)*.85
      const drop=lerp(center,wave(t),1.41+.25*sin(i+phase)+.29*drain)
      art.diamond(...drop,k*(i%3===0?2:1.23),air)
    }
  }
  if(front&&m>=-33&&m<124) {
    // Kilatan kontak hanya di dekat pergelangan.
    const pulse=1-smooth(m/124)
    for(const j of [3,5]) {
      const point=at(min(n,hit),j)
      const stream=curve(point,center,j===3?3:-3)
      edge(stream,2.7*pulse,air,sign,.23)
    }
    if(m>=0)art.star(...base,5*pulse,air)
  }
}

// Proyeksikan panggung studi yang lebih luas terhadap poros tubuh.
function scene(s,zoom,fn,opacity=1) {
  const sign=s.sign
  const map=([a,b])=>[104+(a-x)*sign/zoom,100+(b-y)/zoom]
  const [X,Y]=map([s.X,s.Y])
  const big={...s,x:104,z:100,y:100+(s.y-y)/zoom,X,Y,at:(i,j)=>map(s.at(i,j))}
  brush.clearRect(0,0,stage.width,stage.height)
  art.set(brush)
  fn(big)
  art.set(c)
  place(x,y,sign*zoom,zoom,()=>c.drawImage(stage,-104,-100),opacity)
}
function finisher(s,front,original) {
  const {id,m,n,X,Y,t,sign,d,at}=s
  const [dx,dy,h]=t[n]
  const power=smooth((m+370)/370)*(1-smooth(m/350))
  if(!front&&original) {
    const scale=id==='naga'?.79:1
    place(x,y,scale,scale,()=>c.drawImage(original,n*W,d*H,W,H,-52-round(dx),-73-round(dy-h),W,H))
  }
  if(['sabit','sanca','gerhana'].includes(id)) {
    const zoom={sabit:.68,sanca:.7,gerhana:.73}[id]
    if(!front)aura(x,y-16,36,{sabit:'#ffb000',sanca:'#42ef8a',gerhana:'#983af9'}[id],power*.62)
    scene(s,zoom,big=>art.move(id,big,front))
    return
  }
  if(id==='kilat')return lightning(s,front)
  if(id==='bangkit')return ascension(s,front)
  if(id==='gema')return echoes(s,front)
  if(id==='topan')return cyclone(s,front)
  if(id==='langit')return sky(s,front)
  if(id==='meteor')return meteor(s,front)
  if(id==='pasang')return tide(s,front)
  if(id==='komet') {
    // Komet Senja punya animasi khusus dua kaki pada studi aslinya.
    if(!front) {
      aura(x,y-11,35,'#ff6800',.83*power)
      const local=t.map(row=>row.map((v,i)=>[0,7,9].includes(i)?v*sign/.78:v/.78))
      scene(s,.78,big=>art.fire(big,local))
    } else if(m>=0) {
      const r=1-(1-clamp(m/300))**3
      art.ribbon(art.arc(X,Y,8+32*r,3+10*r,.12,2.86),3.2*(1-r),warm)
      impact(X,Y-2,m,warm,7)
    } else {
      for(const j of [7,9])art.trail(s,j,3,2,warm,power)
    }
  } else if(id==='naga') {
    if(!front)aura(x,y-20,35,'#ffac00',power*.65)
    else {
      for(const [f,j] of [[7,5],[11,3],[15,5],[18,3],[24,7],[31,3]]) {
        const dt=(n-f)*42
        art.trail(s,j,4,2.7,art.sun,smooth((dt+126)/112)*(1-smooth(dt/146)))
        impact(...at(f,j),dt,art.sun,4)
      }
    }
  } else throw Error(id)
}

async function bake() {
  const list=[]
  const selected=process.env.PILIH?.split(',')
  for(const [id,steps] of clips) {
    if(selected && !selected.includes(id) && !(selected.includes('dasar') && steps[0].style))continue
    const dirs=tracks[id]
    const original=['kilat','bangkit','gema','naga'].includes(id)?
      await loadImage(exp+'/arka_v33/atlas/'+id+'_belakang.png'):null
    const count=dirs[0].length
    const png=fs.readFileSync(rig+'/arka_'+id+'.png')
    if(dirs.length!==8||png.readUInt32BE(16)!==80*count||png.readUInt32BE(20)!==640)throw Error(id)
    const poses=steps[0].style?[]:null
    const out=poses?null:fs.openSync(work+'/'+id+'.rgba','w')
    for(const [d,t] of dirs.entries()) {
      for(const [n,v] of t.entries()) {
        if(v.slice(0,3).some((a,i)=>abs(a-roots[id][d][n][i])>.5))throw Error('Lintasan berbeda '+id)
        const q=steps.find(step=>step.pose?.includes(n))??steps[0]
        // Lumina melompati dan menahan beberapa pose. Ikuti urutan ketukan yang
        // benar agar jejak tidak mengambil ruas dari pose yang tidak dimainkan.
        const index=q.pose?q.pose.indexOf(n):n
        if(index<0) {
          poses.push(false)
          continue
        }
        const m=(index-q.kena)*q.ms
        const at=(i,j=0)=>{
          if(q.pose) {
            const a=d*PI/4, u=t[q.pose[i]], dist=q.maju[i]-q.maju[index]
            const lift=(q.tinggi?.[index]??0)-(q.tinggi?.[i]??0)
            return [x-round(sin(a)*dist)+(j?u[j]:0),y+round(cos(a)*dist)+lift+(j?u[j+1]:0)]
          }
          return [x+round(t[i][0]-v[0])+(j?t[i][j]:0),y+round(t[i][1]-t[i][2]-v[1]+v[2])+(j?t[i][j+1]:0)]
        }
        const [X,Y]=at(q.kena)
        const s={id,n,d,t,at,m,hit:q.hit,X,Y:Y+round(t[q.hit][2]),x,y:y+round(v[2]),z:y,sign:d>0&&d<4?-1:1}
        if(poses) {
          poses.push(basicPose({...s,n:index,hit:q.kena},q))
          continue
        }
        for(const front of [false,true]) {
          c.clearRect(0,0,W,H)
          art.set(c)
          c.save()
          // Tutup efek pada akhir klip, termasuk pemulihan Gerhana dan Komet yang singkat.
          c.globalAlpha=clamp((count-1-n)/3)
          finisher(s,front,original)
          c.restore()
          const rgba=c.getImageData(0,0,W,H).data
          // Redam ujung jejak paling jauh agar tidak terpotong antar-sel.
          for(let j=0;j<H;j++)for(let i=0;i<W;i++) {
            const edge=min(i,j,W-i-1,H-j-1)
            if(edge<4)rgba[(j*W+i)*4+3]*=edge/4
          }
          fs.writeSync(out,rgba)
        }
      }
    }
    if(out!==null)fs.closeSync(out)
    list.push({id,count,ms:steps[0].ms,poses:poses??undefined})
  }
  fs.writeFileSync(work+'/daftar.json',JSON.stringify(list))
}
bake().catch(err=>{console.error(err);process.exitCode=1})
