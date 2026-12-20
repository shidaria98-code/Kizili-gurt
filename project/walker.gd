extends Node3D
# Local forward is -Z. The same articulated model appears in the menu and the world.
var girl:bool
var legs=[]
const SEGMENT=.59
const LIFT=2.*(SEGMENT-.408)
var arms=[]
var elbows=[]
var hands=[]
var digits=[]
var thumbs=[]
var drape
var cape
var fabric_lag=0.
var tempo=1.
var expression=Vector3(.0,.0,.0)
var iris=Color("69422b")
static var heads={}

static func read_portraits():
	var file=FileAccess.open("res://data/heads.bin",FileAccess.READ)
	for item in file.get_16():
		var key=file.get_pascal_string()
		var points=PackedVector3Array()
		var normals=PackedVector3Array()
		points.resize(file.get_32())
		normals.resize(points.size())
		for axis in 3:
			for i in points.size():points[i][axis]=(file.get_16()-4096)/4096.
			for i in normals.size():normals[i][axis]=(file.get_8()-127)/127.
		for i in normals.size():normals[i]=normals[i].normalized()
		var ids=PackedInt32Array()
		ids.resize(file.get_32())
		for i in ids.size():ids[i]=file.get_16()
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=points
		data[Mesh.ARRAY_NORMAL]=normals
		data[Mesh.ARRAY_INDEX]=ids
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		heads[key]=mesh

static func portrait_mesh(id):
	if heads.is_empty() and FileAccess.file_exists("res://data/heads.bin"):read_portraits()
	if heads.is_empty():
		var doc=GLTFDocument.new()
		var state=GLTFState.new()
		var err=doc.append_from_file("res://data/Heads.glb",state)
		if err!=OK:
			push_error("Heads.glb: "+error_string(err))
			return null
		var library=doc.generate_scene(state)
		for obj in library.get_children():
			if obj is MeshInstance3D:heads[String(obj.name)]=obj.mesh
		library.free()
	return heads[id]

static var patterns={}
var shins=[]
var feet=[]
var hair_paints=[]
var plaits=[]
var head
var scarf
var gait=0.
var turn=0.
var focus=0.
var gaze=0.
var head_look=0.
var tilt=0.
var phase_time=0.
var previous_focus=false
# Phase advances with ground travel, not frame count. During stance the ankle
# travels backwards at the same speed as the hips travel forwards.
const WALK_PHASE=3.12
const RUN_PHASE=1.56
var running_mix=0.
var companion=false
var base_smile=0.
var stance=.0
var face=ShaderMaterial.new()
var torso=Node3D.new()
var clock=0.
var palette={}
# Размер головы относительно тела: 1.0 было слишком кукольно.
const HEAD_SCALE=.85
const SKIN="efb180"
const INK="412f32"
const HONEY="efa936"
const CREAM="fff0c7"

const HAIR=["402c29","75412b","bc5728","dba657","eecb83","241e2a"]
const CUTS=["Вакчи","Кык йырси","Бӧдра","Кык гыры","Каре"]
const HATS=["Изьытэк","Берет","Кепка","Пыж"]
const OUTFITS=["Куртка","Гожо кофта","Сарафан","Кизилиё плащ","Жилет","Кизилиё кофта"]
# Названия по полу. Русские слова в скобках-заглушках: перевод на удмуртский ждёт носителя.
const CUTS_BOY=["Вакчи","Пробор (рус.)","Бӧдра","Вихры (рус.)","Каре"]
const OUTFITS_BOY=["Куртка","Нарядная рубашка (рус.)","Косоворотка (рус.)","Кизилиё плащ","Жилет","Кизилиё кофта"]
const FABRIC=["22696e","b44738","4869a2","875387","597649","d38724"]
const ACCENTS=["b7382d","31777b","bd553d","384d85","923e30","26566b"]
const LIMITS=[5,6,4,6,6]

static func defaults(id):
	return [1,1,1,0,0] if id=="girl" else [0,2,2,0,1]

static func restore(id,data):
	var result=defaults(id)
	if data is Array and data.size()==result.size():
		for i in result.size():
			if typeof(data[i]) in [TYPE_INT,TYPE_FLOAT] and data[i]>=0 and data[i]<LIMITS[i]:
				result[i]=int(data[i])
	return result

func ink(color):
	if not palette.has(color):
		var m=ShaderMaterial.new()
		m.shader=preload("res://assets/characters/pencil.gdshader")
		m.set_shader_parameter("pigment",Color(color))
		m.set_shader_parameter("locks",color in hair_paints)
		m.set_shader_parameter("fabric",color not in [SKIN,"dd9873","d97b5a"])
		palette[color]=m
	return palette[color]

# Мокрая одежда и обувь: тёмнее и с блеском до линии воды.
func set_wet(amount,ground):
	for m in palette.values():
		m.set_shader_parameter("wet",amount)
		m.set_shader_parameter("ground",ground)

func joint(parent,p):
	var node=Node3D.new()
	parent.add_child(node)
	node.position=p
	return node

func part(parent,mesh,p,color):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=ink(color)
	parent.add_child(node)
	node.position=p
	return node

func oval(parent,p,r,color,tilt=0.):
	var sphere=SphereMesh.new()
	sphere.radial_segments=32 if parent==head else 26
	sphere.rings=20 if parent==head else 14
	var node=part(parent,sphere,p,color)
	node.scale=r*2.
	node.rotation.z=tilt
	return node

func line(parent,a,b,r,color):
	var m=CylinderMesh.new()
	m.top_radius=r
	m.bottom_radius=r
	m.height=a.distance_to(b)
	m.radial_segments=16
	var node=part(parent,m,(a+b)*.5,color)
	node.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func cloth(parent,y,h,top,bottom,color):
	# Shape the garment and its embroidered bands in the same height coordinates.
	var cut="coat" if parent==torso else "arm" if parent in arms else "sleeve" if parent in elbows else "thigh" if parent in legs else "calf"
	var key=str(cut,"/",y,"/",h,"/",top,"/",bottom)
	if not patterns.has(key):
		var m=CylinderMesh.new()
		m.height=h
		m.top_radius=top
		m.bottom_radius=bottom
		m.radial_segments=44 if cut=="coat" else 24
		m.rings=16 if h>.25 else 1
		var data=m.get_mesh_arrays()
		var points=data[Mesh.ARRAY_VERTEX]
		for i in points.size():
			var v=points[i]
			var level=y+v.y
			var u=clampf(.5-v.y/h,0.,1.)
			var curve=sin(PI*u)
			match cut:
				"coat":
					var waist=exp(-pow((level-1.22)/.139,2.))
					var chest=exp(-pow((level-1.49)/.116,2.))
					var pleat=sin(atan2(v.x,v.z)*9.+.47*level)
					var fold_size=(1.-smoothstep(.76,1.36,level))*(.044 if top>.3 and bottom>.43 else .017)
					v*=Vector3(1.+pleat*fold_size,1.,1.+pleat*fold_size)
					v.x*=1.-.072*waist+.095*chest
					v.z*=.77-.033*waist+.065*chest
					v.z-=.015*chest+.012*waist
					v.y+=.014*sin(atan2(v.x,v.z)*3.+.4)*(1.-smoothstep(1.,1.48,level)) if v.x*v.x+v.z*v.z>.001 else 0.
				"arm","sleeve":
					v.x*=.93+.055*curve
					v.z=v.z*(.85+.11*curve)+.009*curve
				"thigh":
					v.x*=.96+.065*curve
					v.z=v.z*(.98+.073*curve)-.018*curve
				"calf":
					var calf=curve*(1.-u)
					v.x*=.94+.14*calf
					v.z=v.z*(.92+.31*calf)+.048*calf
			points[i]=v
		data[Mesh.ARRAY_VERTEX]=points
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		patterns[key]=mesh
	if cut=="coat":
		part(drape,patterns[key],Vector3(0,y-drape.position.y,0),color)
	else:part(parent,patterns[key],Vector3(0,y,0),color)

func fold(parent,points,color):
	var m=ImmediateMesh.new()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in points:
		m.surface_set_normal(Vector3(0,.35,-.94))
		m.surface_add_vertex(p)
	m.surface_end()
	part(parent,m,Vector3.ZERO,color)

func character(speed,smile,shape,eyes):
	tempo=speed
	base_smile=smile
	expression=shape
	# Keep the skull, ears, hairline and cap together at every viewing angle.
	var skull=(Vector3(.586,.628,.627) if girl else Vector3(.605,.634,.646))*HEAD_SCALE
	head.scale=skull*Vector3(1.+shape.x*.134,1.-shape.x*.064+shape.y*.051,1.+shape.z*.115)
	iris=Color(eyes)
	face.set_shader_parameter("character",shape)
	face.set_shader_parameter("iris",iris)

func curl(i,amount):
	var side=2*i-1
	for j in 4:
		var pair=digits[i][j]
		var bend=amount*(.91+.055*j)
		pair[0].rotation.z=-side*(.10+.59*bend)
		pair[1].rotation.z=-side*(.12+1.23*bend)
	thumbs[i].rotation.z=-side*(.38+.96*amount)
	thumbs[i].rotation.x=-.38*amount

# Solve the two arm segments in unscaled torso space. Palm axes stay in
# actor coordinates, so a moving shoulder does not twist the held object.
var grip_targets=[null,null]
func grip(i,target,fingers,palm,amount):
	grip_targets[i]=target
	var side=2*i-1
	var upper=arms[i]
	var lower=elbows[i]
	var ray=torso.transform.affine_inverse()*target-upper.position
	var d=clampf(ray.length(),.04,.812)
	var axis=ray.normalized()
	var pole=Vector3(side*.46,-1.,.17).slide(axis).normalized()
	var along=(d*d+.405*.405-.408*.408)/(2.*d)
	var hinge=axis*along+pole*sqrt(maxf(0.,.405*.405-along*along))
	upper.basis=Basis(Quaternion(Vector3.DOWN,hinge.normalized()))
	lower.basis=upper.basis.inverse()*Basis(Quaternion(Vector3.DOWN,(axis*d-hinge).normalized()))
	var y=-fingers.normalized()
	var x=-side*palm.slide(y).normalized()
	hands[i].basis=(torso.basis*upper.basis*lower.basis).inverse()*Basis(x,y,x.cross(y))
	curl(i,amount)

func build(is_girl,style,is_friend=false,portrait_id=""):
	companion=is_friend
	base_smile=.05 if companion else (.2 if is_girl else .51)
	clock=.83 if companion else (.42 if is_girl else .0)
	girl=is_girl
	stance=-.62 if companion else (.55 if girl else -.48)
	add_child(torso)
	var cut=style[0]
	var hat=style[2]
	var outfit=style[3]
	var coat=FABRIC[style[4]]
	var trim=ACCENTS[style[4]]
	var hair=HAIR[style[1]]
	var glint=Color(hair).lerp(Color("ffd092"),.16).to_html(false)
	hair_paints=[hair,glint]
	torso.position.y=LIFT
	torso.scale=Vector3(.80,1.,.84)
	oval(torso,Vector3(0,1.767,-.024),Vector3(.126,.218,.14),"dd9873")
	head=joint(torso,Vector3(0,2.073 if companion else 2.107,-.024))
	head.scale=(Vector3(.586,.628,.627) if is_girl else Vector3(.605,.634,.646))*HEAD_SCALE
	if portrait_id=="":portrait_id="friend" if companion else ("girl" if girl else "boy")
	var cheeks=part(head,portrait_mesh(portrait_id),Vector3.ZERO,SKIN)
	cheeks.scale=Vector3(1.,1.055,.94)
	face.shader=preload("res://assets/characters/face.gdshader")
	face.set_shader_parameter("brow",Color(hair).darkened(.32))
	face.set_shader_parameter("girl",girl)
	face.set_shader_parameter("smile",base_smile)
	face.set_shader_parameter("friend_face",companion)
	if companion:character(.94,.13,Vector3(.14,-.3,.24),"637342")
	elif girl:character(1.,.22,Vector3(-.09,.17,-.18),"7e4227")
	else:character(1.05,.48,Vector3(.18,-.12,.1),"39596a")
	cheeks.material_override=face
	oval(head,Vector3(0,.136,.07),Vector3(.527,.474,.464),hair)
	# Carry the hairline behind the ears to the nape, leaving the forehead clear.
	oval(head,Vector3(0,.006,.192),Vector3(.49,.395,.353),hair)
	for side in [-1,1]:
		oval(head,Vector3(.352*side,-.087,.186),Vector3(.103,.178,.189),hair,side*.33)
	for s in [-1,1]:
		oval(head,Vector3(.455*s,-.06,.01),Vector3(.079,.111,.066),SKIN)
		oval(head,Vector3(.477*s,-.06,-.044),Vector3(.037,.061,.018),"d97b5a")
		if companion:
			oval(head,Vector3(.484*s,-.193,-.043),Vector3(.045,.054,.04),CREAM)
		if cut==4:
			oval(head,Vector3(.418*s,-.029,.134),Vector3(.129,.386,.258),hair,s*.17)
		if cut==3:
			oval(head,Vector3(.491*s,.374,.07),Vector3(.239,.24,.235),hair)
			oval(head,Vector3(.487*s,.257,-.077),Vector3(.14,.056,.117),trim,s*.28)
			for i in 4:
				oval(head,Vector3(s*(.446+i*.039),.424,.0),Vector3(.039,.162,.169),glint,s*.45)
		if cut==1:
			var braid=joint(head,Vector3(.443*s,-.047,.138))
			plaits.append(braid)
			for i in 5:
				oval(braid,Vector3((.037*(i%2)+i*.017)*s,-i*.122,.026*i),Vector3(.124-i*.009,.143,.11),hair if i%2 else glint,s*.31)
			for j in [-1,1]:
				oval(braid,Vector3(.088*s+j*.07,-.568,.11),Vector3(.09,.058,.068),trim,j*.37)
			oval(braid,Vector3(.12*s,-.674,.13),Vector3(.067,.104,.073),hair,s*.21)

	if companion:
		for j in 4:
			oval(head,Vector3(-.2+.102*j,.235+.04*j,-.333),Vector3(.204,.064,.071),glint if j%2 else hair,.49)
	elif cut==0 and not girl:
		# Short side part, clear forehead under the cap.
		if hat==0:
			for i in 4:
				oval(head,Vector3(-.2+i*.096,.453+.024*i,-.232),Vector3(.145,.168,.132),glint if i%2 else hair,-.88)
	if cut==0 and girl:
		for j in 6:
			var x=-.352+j*.14
			oval(head,Vector3(x,(.286 if hat==3 else .329)-.08*abs(x),-.344+.83*x*x),Vector3(.133,.178,.105),hair if j%2 else glint,-.52)
	if cut==4:
		oval(head,Vector3(0,.023,.24),Vector3(.513,.506,.36),hair)
	if cut==2:
		for i in 17:
			var a=TAU*i/17
			oval(head,Vector3(.46*sin(a),.235+.041*cos(a*3.),.375*cos(a)),Vector3(.126,.114,.117),glint if i%3==0 else hair)
		for i in (9 if hat==0 else 0):
			oval(head,Vector3(.29*sin(i*2.4),.462,.285*cos(i*2.4)),Vector3(.182,.176,.173),hair)
	if hat==1:
		oval(head,Vector3(0,.441,.047),Vector3(.545,.271,.464),trim,-.16)
		oval(head,Vector3(.153,.699,.035),Vector3(.084,.067,.089),HONEY)
		for i in 6:
			var a=i*PI/3
			oval(head,Vector3(-.292+.066*cos(a),.455+.066*sin(a),-.346),Vector3(.04,.04,.034),CREAM)
		oval(head,Vector3(-.292,.455,-.38),Vector3(.047,.047,.03),HONEY)
	elif hat==2:
		oval(head,Vector3(0,.428,.03),Vector3(.523,.256,.459),trim)
		oval(head,Vector3(0,.344,-.379),Vector3(.43,.055,.234),"24585d")
		oval(head,Vector3(0,.675,.04),Vector3(.058,.036,.055),HONEY)
		for j in 4:
			oval(head,Vector3(0,.462,-.431),Vector3(.022,.086,.016),HONEY,j*PI/4.)
		if cut==0:
			for j in 3:
				oval(head,Vector3(-.17+.083*j,.271+.019*j,-.332),Vector3(.135,.059,.069),hair if j==1 else glint,.42)
	elif hat==3:
		for s in [-1,1]:
			var peak=Vector3(0,.947,0)
			var left=Vector3(-.68,.56,0)
			var right=Vector3(.68,.56,0)
			var mid=Vector3(0,.373,.65*s)
			fold(head,[left,right,peak],"e5e5f4")
			fold(head,[left,peak,mid],"e6e2eb")
			fold(head,[right,mid,peak],"fff6da")
			fold(head,[left,mid,Vector3(-.46,.288,.42*s)],"c2cce3")
			fold(head,[right,mid,Vector3(.46,.288,.42*s)],"faf0ef")
			line(head,left,peak,.012,"82778f")
			line(head,right,peak,.012,"82778f")
			line(head,mid,peak,.009,"a391aa")
	if outfit==3:
		cape=joint(torso,Vector3(0,1.605,.35))
		oval(cape,Vector3(0,-.52,0),Vector3(.547,.675,.123),"704282")
		for s in [-1,1]:
			oval(torso,Vector3(s*.219,1.538,-.138),Vector3(.254,.138,.219),"954f8f",s*.43)
	drape=joint(torso,Vector3(0,1.51,0))
	cloth(torso,1.278,.706,.286,.381,coat)
	oval(torso,Vector3(0,1.548,0),Vector3(.357,.146,.245),coat)
	cloth(torso,1.033,.048,.381,.388,CREAM)
	cloth(torso,1.097,.028,.37,.377,HONEY)
	if outfit==1:
		for i in range(4):
			cloth(torso,1.17+i*.106,.051,.357-i*.014,.365-i*.014,CREAM)
	elif outfit==2:
		cloth(torso,1.024,.52,.314,.54,coat)
		cloth(torso,.833,.05,.52,.543,CREAM)
		cloth(torso,.89,.025,.49,.5,HONEY)
	elif outfit==3:
		cloth(torso,1.15,.095,.37,.38,HONEY)
		for j in 4:
			oval(torso,Vector3(0,1.512,-.374),Vector3(.036,.16,.022),HONEY,j*PI/4.)
	elif outfit==4:
		for s in [-1,1]:
			oval(torso,Vector3(.15*s,1.276,-.241),Vector3(.092,.061,.032),trim)
	for k in range(-2,3) if outfit in [0,4] else []:
		oval(drape,Vector3(0,1.235+k*.065-drape.position.y,-.265),Vector3(.021,.022,.022),HONEY)
	if companion:
		for i in range(-3,4):
			oval(torso,Vector3(i*.077,1.457+.018*i*i,-.268+.009*i*i),Vector3.ONE*.064,CREAM)
		oval(torso,Vector3(0,1.346,-.283),Vector3(.063,.078,.028),CREAM)
	else:
		oval(torso,Vector3(0,1.682,0),Vector3(.33,.102,.289),HONEY)
		scarf=joint(torso,Vector3(-.088,1.658,-.277))
		oval(scarf,Vector3(-.056,-.162,0),Vector3(.074,.21,.048),"e09423",-.35)
		for i in 2:
			oval(scarf,Vector3(-.094-.011*i,-.256-.031*i,-.036),Vector3(.064,.009,.012),CREAM,-.35)
	if outfit==5:
		for i in 4:
			oval(torso,Vector3(.058,1.327,-.276),Vector3(.027,.14,.012),HONEY,i*PI/4.)
		for i in [-1,1]:
			oval(torso,Vector3(i*.187,1.257,-.235),Vector3(.028,.05,.019),CREAM)
		cloth(torso,1.035,.069,.389,.395,trim)
	# Diamond stitching follows the round hem.
	var hem=.95 if outfit==2 else 1.123
	var radius=.49 if outfit==2 else .36
	for j in range(-3,4):
		var a=j*.34
		var stitch=oval(drape,Vector3(radius*sin(a),hem-drape.position.y,-radius*.75*cos(a)),Vector3(.022,.036,.012),CREAM if j%2 else HONEY)
		stitch.rotation.y=-a
	# Satchel with contrasting flap, clasp and embroidered star.
	oval(torso,Vector3(0,1.336,.275),Vector3(.309,.314,.161),"794024")
	oval(torso,Vector3(0,1.33,.304),Vector3(.29,.284,.162),"c07132")
	oval(torso,Vector3(0,1.428,.39),Vector3(.278,.16,.093),"e29945")
	for i in 4:
		oval(torso,Vector3(0,1.414,.484),Vector3(.015,.097,.009),CREAM,i*PI/4.)
	oval(torso,Vector3(0,1.247,.469),Vector3(.036,.039,.023),INK)
	for s in [-1,1]:
		if not companion:
			oval(torso,Vector3(.25*s,1.423,-.165),Vector3(.044,.239,.05),"77462c",-s*.15)
			oval(torso,Vector3(.263*s,1.337,-.198),Vector3(.046,.032,.019),"efb75c")
		var arm=joint(torso,Vector3(s*.355,1.55,.007))
		arms.append(arm)
		var sleeve=CREAM if outfit in [2,4] else coat
		arm.rotation.z=s*.102
		arm.rotation.x=-.11
		oval(arm,Vector3(0,-.083,0),Vector3(.106,.161,.104),sleeve)
		cloth(arm,-.256,.305,.106,.09,sleeve)
		oval(arm,Vector3(0,-.4,0),Vector3(.092,.099,.09),sleeve)
		var elbow=joint(arm,Vector3(0,-.405,0))
		elbows.append(elbow)
		elbow.rotation.x=.24
		cloth(elbow,-.16,.325,.098,.09,sleeve)
		oval(elbow,Vector3(0,-.308,0),Vector3(.099,.05,.093),HONEY)
		var hand=joint(elbow,Vector3(0,-.408,0))
		hands.append(hand)
		oval(hand,Vector3(0,.026,0),Vector3(.064,.098,.07),SKIN)
		var thumb=joint(hand,Vector3(-.028*s,.041,-.052))
		thumbs.append(thumb)
		oval(thumb,Vector3(0,-.044,0),Vector3(.029,.059,.03),SKIN)
		var row=[]
		for j in 4:
			var length=.061-.007*abs(j-1)
			var knuckle=joint(hand,Vector3(0,-.021+.003*j,.034*j-.051))
			var tip=joint(knuckle,Vector3(0,-length,0))
			oval(knuckle,Vector3(0,-length*.48,0),Vector3(.024,length*.68,.019),SKIN)
			oval(tip,Vector3(0,-.024,0),Vector3(.019,.037-.002*j,.017),SKIN)
			row.append([knuckle,tip])
		digits.append(row)
		var leg=joint(self,Vector3(s*.138,.966+LIFT,0))
		legs.append(leg)
		leg.rotation.z=s*.024
		leg.rotation.x=.062 if s==1 else -.046
		# Overlap the tapered denim panels at a round articulated knee.
		var denim="314c69" if not companion else "64415a"
		oval(leg,Vector3(0,-.064,0),Vector3(.132,.176,.141),denim)
		cloth(leg,-.327,.555,.132,.102,denim)
		oval(leg,Vector3(0,-SEGMENT,0),Vector3(.102,.104,.096),denim)
		var shin=joint(leg,Vector3(0,-SEGMENT,0))
		shins.append(shin)
		cloth(shin,-.236,.473,.101,.084,denim)
		oval(shin,Vector3(0,-.171,.029),Vector3(.089,.176,.076),denim)
		cloth(shin,-.423,.062,.1,.101,"54728c" if not companion else "966681")
		oval(shin,Vector3(0,-.476,0),Vector3(.099,.052,.098),CREAM)
		var foot=joint(shin,Vector3(0,-SEGMENT,0))
		foot.scale.x=.744
		foot.rotation.y=-s*.12
		feet.append(foot)
		oval(foot,Vector3(0,-.005,-.062),Vector3(.146,.114,.211),trim)
		oval(foot,Vector3(0,-.099,-.066),Vector3(.151,.046,.218),"623d2a")
		for j in [-1,1]:
			oval(foot,Vector3(0,.068,-.24),Vector3(.088,.012,.02),CREAM,j*.26)
	pose(0.,0.,false,false)
	return self

func attend(dt,angle,nearby):
	turn=lerpf(turn,clampf(angle,-1.,1.),1.-exp(-dt*12.))
	focus=lerpf(focus,float(nearby),1.-exp(-dt*5.))
	if nearby and not previous_focus:phase_time=0.
	previous_focus=nearby
	phase_time+=dt

func pose(dt,phase,moving,bike,running=false):
	clock+=dt
	var blend=1.-exp(-dt*(13. if moving else 10.))
	gait=lerpf(gait,1. if moving else 0.,blend)
	running_mix=lerpf(running_mix,1. if moving and running and not bike else 0.,blend)
	var swing=sin(phase-.11)*gait
	# Distinct rest rhythms. Keep glances ahead of the accompanying head turn.
	var rest=0. if bike else 1.-gait
	var t=clock*tempo*(.88 if companion else (1. if girl else 1.16))
	var idle=sin(t*1.83)*rest
	var breath=sin(t*2.13+.28*sin(.63*t))*rest
	var cycle=fposmod(t+.105*sin(t*.71)+.08*sin(t*1.16),10.8)
	var look=(smoothstep(.7,1.35,cycle)-smoothstep(3.,3.82,cycle))
	var answer=(smoothstep(5.,5.55,cycle)-smoothstep(7.,7.68,cycle))
	var glance=(look-answer)*rest*(-1. if companion else 1.)*(1.-.91*focus)
	var nod=focus*(smoothstep(.15,.43,phase_time)-smoothstep(.43,.88,phase_time))
	var attention=clampf(glance+turn,-1.,1.)
	gaze=lerpf(gaze,attention,1.-exp(-dt*24.))
	head_look=lerpf(head_look,attention,1.-exp(-dt*7.))
	tilt=lerpf(tilt,turn*gait,1.-exp(-dt*5.))
	var blink=0.
	for moment in [1.12,3.98,4.24 if companion else 7.43,9.17]:
		var d=cycle-moment
		blink=maxf(blink,smoothstep(-.072,0.,d)*(1.-smoothstep(.025,.153,d)))
	face.set_shader_parameter("blink",blink)
	face.set_shader_parameter("interest",.53*focus+.36*nod+.25*absf(gaze))
	face.set_shader_parameter("gaze",gaze)
	face.set_shader_parameter("smile",clampf(base_smile+.09*gait+rest*(answer*.28+look*.12)+.042*idle+.24*focus+.12*nod,0.,1.))
	head.rotation.y=.028*idle-.034*swing+.32*head_look
	head.rotation.z=.021*swing+rest*((-.14 if companion else (.11 if girl else -.055))*look+.032*sin(t*1.43))
	head.rotation.x=.024*sin(phase*2.)*gait+.022*idle+rest*(.079*look-.053*answer)-.125*nod+.12*running_mix
	var shift=rest*(stance+.27*sin(t*.94))
	head.rotation.z-=.072*shift
	head.rotation.z+=expression.z*(.25*focus+.16*look)
	head.rotation.x+=expression.x*.16*answer*rest
	head.rotation.y+=.038*shift
	# Running has a shorter contact interval and a brief flight on each step.
	var half_contact=lerpf(PI*.5,.76,running_mix)
	var cadence=lerpf(WALK_PHASE,RUN_PHASE,running_mix)
	var reach=half_contact/cadence
	var contact=absf(wrapf(phase+PI*.5,0.,PI)-PI*.5)
	var extension=minf(contact,half_contact)/cadence
	var minimum=2.*SEGMENT-sqrt(4.*SEGMENT*SEGMENT-extension*extension)
	var compression=.147-.168*smoothstep(.43,PI*.5,contact)
	var hip_drop=lerpf(.021,lerpf(minimum+.014,compression,running_mix),gait)
	if bike:hip_drop=0.
	var lean=0. if bike else -.14*running_mix-.035*gait
	# Lean around the hips rather than the model origin.
	torso.rotation.x=lean+.009*breath
	torso.position.z=-sin(lean)*.966
	torso.position.y=LIFT-hip_drop+.009*breath+.966*(1.-cos(lean))
	torso.position.x=.092*shift+.033*cos(phase)*gait*(0. if bike else 1.)
	torso.rotation.y=-.112*swing+.066*head_look if not bike else 0.
	torso.rotation.z=(.034*swing-.019*shift if not bike else 0.)+.084*tilt
	fabric_lag=lerpf(fabric_lag,swing,1.-exp(-dt*11.))
	drape.rotation=Vector3(-.039*gait-.047*running_mix+.009*breath,.084*fabric_lag-.042*tilt,.029*fabric_lag+.012*idle)
	if cape:cape.rotation=Vector3(-.34-.28*gait-.18*running_mix+.038*sin(t*2.7),.12*fabric_lag,.09*tilt)
	if scarf:
		scarf.rotation.z=.10*idle+.21*fabric_lag-.11*tilt
		scarf.rotation.x=.066+.17*gait+.07*fabric_lag
	for i in 2:
		var s=1-2*i
		# Offset the hips over the supporting shoe, keeping the ankles under the stance.
		legs[i].position.x=-s*.138+.072*shift
		legs[i].rotation.z=0. if bike else -s*.041*rest-.061*shift
		feet[i].rotation.z=-legs[i].rotation.z
		feet[i].rotation.y=0. if bike else (s*.124+.12*shift)*rest
		if bike:
			legs[i].position.y=.966+LIFT
			# Equal thigh and shin lengths reach the ankle above each pedal.
			var drop=.55+LIFT-.155*s*cos(phase)
			var forward=.15+.155*s*sin(phase)
			var bend=acos(clampf(Vector2(drop,forward).length()/(2.*SEGMENT),0.,1.))
			legs[i].rotation.x=atan2(forward,drop)+bend
			shins[i].rotation.x=-2.*bend
			feet[i].rotation.x=-legs[i].rotation.x-shins[i].rotation.x
		else:
			var step_angle=wrapf(phase-i*PI-PI,-PI,PI)
			var forward=-step_angle/cadence
			var lift=0.
			var pitch=0.
			if absf(step_angle)>half_contact:
				var u=fposmod(step_angle-half_contact,TAU)/(TAU-2.*half_contact)
				var arc=sin(PI*u)
				# Follow through behind the body before bringing the knee through.
				var follow=sin(TAU*u)*arc
				forward=reach*(2.*smoothstep(0.,1.,u)-1.)-(.09+.19*running_mix)*follow
				lift=arc*arc*(.165+.28*running_mix)*(1.+.32*cos(PI*u))
				pitch=arc*arc*(-.31-.33*running_mix+.48*(u-.5))
			forward=lerpf(s*(.11+.074*shift),forward,gait)
			var drop=2.*SEGMENT-hip_drop-lift*gait
			var bend=acos(clampf(Vector2(drop,forward).length()/(2.*SEGMENT),0.,1.))
			legs[i].position.y=.966+LIFT-hip_drop
			legs[i].rotation.x=atan2(forward,drop)+bend
			shins[i].rotation.x=-2.*bend
			feet[i].rotation.x=bend-atan2(forward,drop)+pitch*gait
		arms[i].position.y=1.55+.028*s*shift+.011*s*swing
		grip_targets[i]=null
		arms[i].rotation=Vector3.ZERO
		elbows[i].rotation=Vector3.ZERO
		arms[i].rotation.z=-s*.18 if bike else -s*(.16+.022*idle)
		arms[i].rotation.x=.55 if bike else -.16-.38*running_mix-s*(.51+.30*running_mix)*swing+.04*sin(clock*2.+i*.65)
		elbows[i].rotation.x=.44 if bike else .33+.88*running_mix+.16*gait+.14*s*sin(phase-.37)*gait
		# Hands behind the back, a loose arm by one hip, or a small greeting.
		if companion and i==0:
			arms[i].rotation.z-=rest*answer*1.08
			elbows[i].rotation.z=-rest*answer*(1.68+.26*sin(9.*t))
		elif girl:
			arms[i].rotation.x-=rest*(.31+.12*look)
			elbows[i].rotation.z=s*.62*rest
		elif i==1:
			arms[i].rotation.z+=.28*rest
			elbows[i].rotation.z=-.66*rest
			elbows[i].rotation.x+=.23*rest
		if bike:
			grip(i,Vector3(-s*.36,1.438,-.494),Vector3.FORWARD,Vector3.DOWN,.96)
		else:
			hands[i].basis=Basis.from_euler(Vector3(-.08+.13*sin(phase-.48)*s*gait,.17*s,.07*s*rest))
			curl(i,.13+.37*running_mix+.044*idle)
		if not plaits.is_empty():
			plaits[i].rotation.x=.19*s*sin(phase-.49)*gait+.044*sin(clock*2.7)+.13*running_mix
			plaits[i].rotation.z=.085*tilt+.026*sin(clock*2.1+i)
