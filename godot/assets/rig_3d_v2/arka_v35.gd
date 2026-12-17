extends RefCounted
## Sudut lokal dalam radian. Dada, pilin, paha, lutut, bahu, bukaan,
## siku, miring dada dan abduksi pinggul. Satu sikap netral bersama Arka.
const POSE: Dictionary = {
"timba":[.58,-.56,-1.41,-.37,1.98,.94,-.28,.29,.94,-1.23,-.39,-.36,-.44,.54,-.54],
"bentang":[.26,.31,-.57,-1.24,1.04,1.79,-.71,-.47,1.52,-1.61,-.26,-.16,.32,.32,-.37],
"pilin":[-.13,.62,-.11,-1.64,.22,2.12,-1.43,-.54,.98,-1.21,-.57,-1.08,-.24,.21,-.39],
"tampung":[.19,-.39,-1.37,-.16,1.93,.39,-.44,-.34,.18,-.15,-2.03,-2.04,-.18,.32,-.25],
"pasang":[.62,.03,-1.43,.65,1.68,.16,-1.98,-2.01,.07,-.09,-.17,-.18,.05,.34,-.18],
"surut":[.35,.12,-1.12,.32,1.54,.17,-1.26,-1.32,.72,-.78,-.37,-.35,.09,.39,-.24],
"siap":[.12,.14,-.55,.03,.78,.32,-.62,-.42,.28,-.28,-1.36,-1.68,0,0,0],
"jaga":[.28,-.42,-.8,-.27,1.2,.56,-.73,-.92,.56,-.16,-1.92,-1.52,-.19,.14,-.08],
"kait":[.29,.91,-.97,.32,1.26,.23,-1.55,-.62,1.28,-.12,-1.42,-1.92,.29,.12,-.18],
"sikut":[.06,-1.13,.25,-.9,.45,1.18,-.47,-1.92,.22,-1.36,-1.92,-2.52,-.27,.1,-.21],
"undur":[-.31,.62,-.42,-.53,.6,.92,.32,-.23,.97,-.95,-1.46,-1.91,.14,.32,-.26],
"dobel":[.39,.01,-1.08,.5,1.36,.14,-1.95,-1.96,.09,-.09,-.14,-.12,.01,.18,-.13],
"jongkok":[.81,-.65,-1.38,-.92,2.2,1.61,.53,-1.11,.92,-.63,-.8,-.77,-.47,.27,-.66],
"sapu":[.67,.5,-1.56,-.79,2.47,.06,-.44,.74,.9,-1.38,-.38,-.3,.72,.19,-1.17],
"lutut":[-.21,-.55,.02,-2.17,.12,2.36,-1.85,-1.23,.37,-.55,-.96,-1.63,-.22,.09,-.08],
"pancang":[.24,.54,-1.33,-.33,1.65,.51,-2.55,.67,1.17,-.86,-.62,-.32,.37,.19,-.41],
"tumit":[-.69,.16,-1.91,.31,.06,.24,-.25,.8,1.28,-1.02,-.81,-.58,.48,.59,-.07],
"bangau":[-.14,-.3,-1.84,.01,2.31,.14,-.69,-2.43,1.52,-.62,-.47,-.46,.25,.46,-.06],
"sisi":[-.48,-.78,-.98,.06,.09,.25,-.34,.22,1.04,-1.61,-1.57,-.26,-.65,1.32,-.16],
"gunting":[-.47,.38,.7,-1.63,.36,.04,-.08,.41,1.48,-1.4,-.41,-.4,.34,.74,-.73],
"belah":[-.04,-.16,-1.13,-1.2,.16,.1,-2.73,-2.38,.85,-.75,-.29,-.47,.04,1.42,-1.44],
"busur":[.5,.85,-.53,.32,.88,.58,-1.88,.43,.02,-1.42,-.31,-2.08,.12,.39,-.36],
"punggung":[.34,-.96,.11,-1.16,.2,1.53,.19,-1.51,1.15,-1.24,-.64,-.17,-.38,.29,-.46],
"kapak":[.96,.47,-1.36,.4,1.79,.4,-1.33,-.93,-.21,.25,-.18,-.39,.35,.36,-.29],
"selip":[.86,.37,-1.52,.64,1.95,.21,1.37,-.24,.64,-.42,-.14,-1.85,.58,.24,-.29],
"bahu":[.89,-1.01,.52,-1.42,.21,1.76,.8,-.98,.52,-.4,-.49,-2.41,-.44,.27,-.38],
"balik":[1.01,.29,.01,1.49,.16,.09,-2.05,-.21,.39,-1.23,-.46,-.41,.46,.08,-.35],
"terkam":[.46,-.43,-1.61,.88,1.98,1.19,-2.68,-1.98,.55,.18,-.22,-.08,-.22,.26,-.22],
"bulan":[-.64,.09,.23,-2.64,.17,.05,.33,-.36,1.43,-1.58,-.22,-.35,-.3,.17,-.37],
"roda":[.25,.24,-.47,.08,.23,.19,-2.96,-2.84,.23,-.32,-.19,-.26,.1,1.16,-1.21],
"pusar":[-.16,.09,-1.45,-1.37,2.36,2.32,-1.32,-1.23,-.62,.57,-1.95,-1.75,.02,.17,-.16],
"orbit":[.15,-.29,-.07,-.16,.23,.21,-.13,-.14,1.62,-1.63,-.04,-.05,.18,1.27,-1.26],
"terjun":[.57,-.18,-.31,-.13,.21,.12,1.2,1.12,.48,-.49,-.1,-.28,-.05,.06,-.08],
"hentak":[.73,.31,-1.69,-1.43,2.45,2.37,.19,.52,1.41,-1.36,-.41,-.34,.19,.57,-.62],
"ular":[.3,1.13,-.93,-.65,1.58,1.11,-2.16,-.08,-.37,-1.19,-1.26,-2.01,.63,.36,-.19],
"patuk":[.71,-.45,.87,-1.46,.12,1.72,-.3,-2.31,1.47,.14,-1.03,-.06,-.17,.3,-.12]
}
## Bingkai, pose, maju, samping, tinggi, putar, salto, guling lateral.
const CLIPS: Dictionary = {
"pasang":[[0,"siap"],[4,"timba",-3,-1,0,-38],[7,"bentang",-3,-2,0,12],[11,"pilin",1,-1,4,145],[14,"pilin",5,1,5,269],[17,"tampung",7,1,0,341],[19,"tampung",8,0,0,352],[21,"pasang",17,0,0,360],[24,"pasang",18,0,0,360],[29,"surut",18,0,0,360],[36,"siap",18,0,0,360]],
"kait":[[0,"siap"],[3,"jaga",-2],[5,"kait",5],[7,"kait",6],[11,"siap",6]],
"sikut":[[0,"siap"],[3,"busur",1],[6,"sikut",7,1,0,-24],[8,"sikut",8,1,0,-24],[12,"siap",8]],
"dorong":[[0,"siap"],[4,"undur",-3],[6,"jaga",-2],[9,"dobel",11],[11,"dobel",12],[16,"siap",12]],
"sapu":[[0,"siap"],[4,"jongkok",0,0,0,-74],[8,"sapu",5,0,0,-12],[11,"sapu",6,0,0,73],[15,"siap",6]],
"lutut":[[0,"siap"],[3,"pancang",0],[6,"lutut",7,0,4],[8,"lutut",9,0,3],[13,"siap",10]],
"tumit":[[0,"siap"],[4,"bangau",2],[7,"tumit",7,0,3],[9,"tumit",9,0,2],[12,"bangau",10],[16,"siap",10]],
"sisi":[[0,"siap"],[3,"bangau",0],[6,"sisi",6,0,0,52],[8,"sisi",7,0,0,52],[13,"siap",7]],
"gunting":[[0,"siap"],[3,"jongkok",-1],[6,"bangau",3,0,7],[9,"gunting",9,0,11],[12,"lutut",12,0,4],[15,"siap",13]],
"belah":[[0,"siap"],[4,"hentak",0],[7,"pusar",4,0,9],[10,"belah",8,0,14],[12,"belah",9,0,12],[16,"hentak",11],[19,"siap",11]],
"rentak":[[0,"siap"],[3,"undur",-1],[6,"busur",6,0,0,18],[8,"busur",7,0,0,18],[12,"siap",7]],
"balur":[[0,"siap"],[3,"ular",-1,0,0,53],[7,"punggung",8,0,0,-16],[10,"punggung",9,0,0,-32],[14,"siap",9]],
"kapak":[[0,"siap"],[4,"pancang",0],[7,"terkam",5,0,6],[10,"kapak",11],[12,"kapak",12],[17,"siap",12]],
"bahu":[[0,"siap"],[3,"selip",-2],[6,"bahu",11],[8,"bahu",13],[12,"siap",13]],
"balik":[[0,"siap"],[4,"selip",2,0,0,104],[7,"balik",7,0,2,178],[9,"balik",8,0,1,193],[14,"siap",8,0,0,360]],
"terkam":[[0,"siap"],[4,"jongkok",-2],[7,"terkam",9,0,8,0,23],[9,"terkam",14,0,6,0,31],[12,"jaga",16],[16,"siap",16]],
"sabit":[[0,"siap"],[4,"pancang",-3],[8,"jongkok",-5],[12,"lutut",2,0,7],[15,"bulan",9,0,12],[18,"bulan",13,0,13,0,-48],[22,"pusar",16,0,12,0,-192],[26,"bangau",18,0,6,0,-338],[29,"hentak",19,0,0,0,-360],[35,"siap",19,0,0,0,-360]],
"topan":[[0,"siap"],[5,"jongkok",-2,0,0,-65],[9,"sapu",2,0,0,45],[13,"sapu",5,0,1,222],[17,"sapu",7,0,2,409],[21,"orbit",9,0,6,578],[25,"orbit",10,0,8,750],[29,"hentak",11,0,0,972],[32,"hentak",11,0,0,1040],[37,"siap",11,0,0,1080]],
"gerhana":[[0,"siap"],[5,"bangau",-1,2],[9,"roda",2,5,6,0,0,64],[13,"roda",5,7,11,0,0,180],[17,"roda",7,4,7,0,0,305],[21,"hentak",8,0,0,0,0,360],[25,"roda",9,-4,8,0,0,278],[29,"belah",11,-6,12,0,0,170],[33,"roda",12,-3,5,0,0,63],[36,"hentak",13],[39,"hentak",13],[44,"siap",13]],
"komet":[[0,"siap"],[5,"undur",-5],[9,"hentak",-5],[13,"terkam",1,0,12,0,24],[17,"pusar",7,0,22,0,73],[21,"pusar",12,0,24,0,177],[24,"gunting",16,0,21,0,281],[27,"terjun",20,0,13,0,345],[30,"terjun",23,0,0,0,360],[31,"hentak",23,0,0,0,360],[34,"hentak",23,0,0,0,360],[40,"siap",23,0,0,0,360]],
"sanca":[[0,"siap"],[5,"ular",-3,4,0,47],[10,"jongkok",0,-4,0,-35],[14,"ular",2,-7,0,-51],[18,"selip",6,1,0,22],[22,"ular",8,5,0,31],[25,"jaga",9,3],[28,"patuk",24],[31,"patuk",25],[35,"bahu",25],[40,"siap",25]]
}
static func count(anim: String) -> int:
	return CLIPS[anim][-1][0]

static func bake_specs() -> Array:
	var anim: String = OS.get_environment("ONLY_ANIMS")
	return [[anim,count(anim)]]

static func is_pose(anim: String) -> bool:
	return CLIPS.has(anim)

static func lies_on_floor(_anim: String) -> bool:
	return false

static func uses_rotated_eyes(_anim: String) -> bool:
	return true

static var _feet: Array[Vector3] = []
static var _bones: Array[int] = []

static func sample(anim: String, f: int) -> Array[float]:
	var keys: Array = CLIPS[anim]
	var p: Array[float] = [float(f)]
	for k: int in range(1,keys.size()):
		var a: Array = keys[k-1]
		var b: Array = keys[k]
		if f > b[0]:
			continue
		var u: float = float(f-a[0])/float(b[0]-a[0])
		for j: int in 15:
			p.append(lerpf(POSE[a[1]][j],POSE[b[1]][j],u))
		for j: int in range(2,8):
			p.append(lerpf(a[j] if j < a.size() else 0.0,b[j] if j < b.size() else 0.0,u))
		break
	return p

static func transforms(t: float, anim: String, piv: Array[Vector3], mesh_path: String) -> Array[Transform3D]:
	var f: int = roundi(t*count(anim)/TAU) % count(anim)
	var p: Array[float] = sample(anim,f)
	var w: Array[Transform3D] = []
	w.resize(10)
	var chest := Basis(Vector3.FORWARD,p[13]) * Basis(Vector3.UP,p[2]) * Basis(Vector3.RIGHT,p[1])
	w[0] = Transform3D(chest,piv[0])
	# Leher menyeimbangkan kemiringan dan menjaga pandangan saat bahu memuntir.
	var head := Basis(Vector3.FORWARD,p[13]*.33) * Basis(Vector3.UP,p[2]*.23) * Basis(Vector3.RIGHT,p[1]*.27)
	w[1] = Transform3D(head,w[0]*(piv[1]-piv[0]))
	for side: int in 2:
		var arm: int = 2+side*2
		var leg: int = 6+side*2
		w[arm] = w[0]*Transform3D(Basis(Vector3.FORWARD,p[9+side])*Basis(Vector3.RIGHT,p[7+side]),piv[arm]-piv[0])
		w[arm+1] = w[arm]*Transform3D(Basis(Vector3.RIGHT,p[11+side]),piv[arm+1]-piv[arm])
		var hip := Transform3D(Basis(Vector3.UP,-p[2]*.18),piv[0])
		w[leg] = hip*Transform3D(Basis(Vector3.FORWARD,p[14+side])*Basis(Vector3.RIGHT,p[3+side]),piv[leg]-piv[0])
		w[leg+1] = w[leg]*Transform3D(Basis(Vector3.RIGHT,p[5+side]),piv[leg+1]-piv[leg])
	for i: int in 10:
		w[i] = w[i].translated_local(-piv[i])
	if _feet.is_empty():
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(mesh_path))
		for v: Array in data.verts:
			if v[1] < 2.25 and int(v[3]) in [7,9]:
				_feet.append(Vector3(v[0],v[1],v[2]))
				_bones.append(int(v[3]))
	# Putaran di ruang model, dengan panggul sebagai pusat salto.
	var rot := Basis(Vector3.FORWARD,deg_to_rad(p[21]))*Basis(Vector3.UP,deg_to_rad(p[19]))*Basis(Vector3.RIGHT,deg_to_rad(p[20]))
	var spin := Transform3D(rot,piv[0]-rot*piv[0])
	for i: int in 10:
		w[i] = spin*w[i]
	var ground: float = INF
	for i: int in _feet.size():
		ground = minf(ground,(w[_bones[i]]*_feet[i]).y)
	var drop: float = ground*(1.0-clampf(p[18]/6.0,0.0,1.0))
	for i: int in 10:
		w[i].origin.y -= drop
	return w
