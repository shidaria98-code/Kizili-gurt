extends RefCounted

# Особые постройки деревни. Строятся из простых форм и красятся теми же
# матовыми красками, что и остальной двор: мельница Вуко (шатровая, как в
# музее-заповеднике «Лудорвай»), обсерватория и станция.

const LOG="9a7448"
const LOG_DARK="6f5233"
const PLANK="c9a56b"
const ROOF="6c5a46"
const PLASTER="eadfc4"
const RED="9a4a36"
const IRON="3f4350"

static var mats={}

static func paint(color):
	if not mats.has(color):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(color)
		m.roughness=1.
		mats[color]=m
	return mats[color]

static func piece(parent,mesh,pos,size,color,rot=Vector3.ZERO):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=paint(color)
	n.scale=size
	n.position=pos
	n.rotation=rot
	parent.add_child(n)
	return n

static func box(parent,pos,size,color,rot=Vector3.ZERO):
	return piece(parent,BoxMesh.new(),pos,size,color,rot)

static func octagon(parent,pos,r_top,r_bottom,h,color):
	var m=CylinderMesh.new()
	m.top_radius=r_top
	m.bottom_radius=r_bottom
	m.height=h
	m.radial_segments=8
	m.rings=1
	return piece(parent,m,pos,Vector3.ONE,color,Vector3(0,PI/8,0))

static func round_tube(parent,a,b,r,color):
	var m=CylinderMesh.new()
	m.top_radius=r
	m.bottom_radius=r
	m.height=a.distance_to(b)
	m.radial_segments=10
	var n=piece(parent,m,(a+b)*.5,Vector3.ONE,color)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

static func build(game,key,center):
	var root=Node3D.new()
	root.position=center
	game.add_child(root)
	match key:
		"mill":
			mill(game,root)
			root.rotation.y=-PI*.3
		"obs":observatory(root)
		"station":station(root)
	return root

# Шатровая ветряная мельница: восьмигранный сруб, расширяющийся книзу,
# шатёр, ось с четырьмя решётчатыми крыльями и хвост для поворота.
static func mill(game,root):
	box(root,Vector3(0,.3,0),Vector3(8.2,.6,8.2),"8d8576")
	octagon(root,Vector3(0,.95,0),3.6,4.1,.7,LOG_DARK)
	octagon(root,Vector3(0,4.9,0),2.55,3.55,7.2,LOG)
	for i in 7:
		var y=1.9+i*1.0
		var r=3.55-(y-1.3)/7.2*1.0+.06
		octagon(root,Vector3(0,y,0),r,r,.14,LOG_DARK)
	octagon(root,Vector3(0,8.7,0),3.05,2.7,.5,LOG_DARK)
	octagon(root,Vector3(0,11.1,0),.08,3.2,4.4,ROOF)
	piece(root,SphereMesh.new(),Vector3(0,13.4,0),Vector3(.5,.5,.5),LOG_DARK)
	box(root,Vector3(0,2.5,3.52),Vector3(1.7,3.4,.22),"5a3b27")
	box(root,Vector3(0,4.28,3.55),Vector3(2.1,.2,.4),LOG_DARK)
	for j in 3:
		box(root,Vector3(0,.25+j*.3,4.3-j*.55),Vector3(2.4,.3,.6),PLANK)
	for a in [-PI*.5,PI*.5,PI]:
		box(root,Vector3(sin(a)*3.0,5.6,cos(a)*3.0),Vector3(.8,1.0,.8),"3d4f55",Vector3(0,a,0))
	var hub=Vector3(3.75,9.4,0)
	round_tube(root,Vector3(1.4,9.4,0),hub+Vector3(.7,0,0),.28,LOG_DARK)
	var sails=Node3D.new()
	sails.position=hub+Vector3(.35,0,0)
	root.add_child(sails)
	for i in 4:
		var arm=Node3D.new()
		arm.rotation.x=i*PI/2
		sails.add_child(arm)
		box(arm,Vector3(0,4.6,0),Vector3(.22,9.2,.22),LOG)
		box(arm,Vector3(0,5.4,1.0),Vector3(.08,7.2,.1),PLANK)
		box(arm,Vector3(0,5.4,-1.0),Vector3(.08,7.2,.1),PLANK)
		for k in 7:
			box(arm,Vector3(0,2.2+k*.95,0),Vector3(.1,.09,2.2),PLANK)
	piece(sails,SphereMesh.new(),Vector3.ZERO,Vector3(.9,.9,.9),LOG_DARK)
	var tween=game.create_tween().set_loops()
	tween.tween_property(sails,"rotation:x",TAU,48.).from(0.)
	round_tube(root,Vector3(-2.6,9.0,0),Vector3(-10.5,.9,0),.16,LOG_DARK)
	box(root,Vector3(-10.5,.5,0),Vector3(.5,1.0,.5),LOG_DARK)

# Обсерватория: круглая башня, купол с прорезью и телескоп.
static func observatory(root):
	octagon(root,Vector3(0,.5,0),4.4,4.6,1.0,"8d8576")
	var tower=CylinderMesh.new()
	tower.top_radius=3.3
	tower.bottom_radius=3.7
	tower.height=8.
	tower.radial_segments=20
	piece(root,tower,Vector3(0,5.0,0),Vector3.ONE,PLASTER)
	var band=CylinderMesh.new()
	band.top_radius=3.55
	band.bottom_radius=3.55
	band.height=.35
	band.radial_segments=20
	piece(root,band,Vector3(0,9.1,0),Vector3.ONE,RED)
	piece(root,band,Vector3(0,1.5,0),Vector3(1.1,1.,1.1),RED)
	var dome=SphereMesh.new()
	dome.radial_segments=24
	dome.rings=12
	piece(root,dome,Vector3(0,9.0,0),Vector3(7.4,7.0,7.4),"5f8f86")
	box(root,Vector3(0,11.2,2.7),Vector3(1.1,3.6,1.2),"26302f",Vector3(.62,0,0))
	round_tube(root,Vector3(0,10.6,1.4),Vector3(0,13.3,4.9),.42,IRON)
	round_tube(root,Vector3(0,10.6,1.4),Vector3(0,9.4,-.2),.55,"6f7584")
	piece(root,SphereMesh.new(),Vector3(0,13.45,0),Vector3(.5,.5,.5),"d8b45a")
	for i in 4:
		var a=i*PI/2+PI/4
		box(root,Vector3(sin(a)*3.45,5.2,cos(a)*3.45),Vector3(.95,1.7,.35),"3d5560",Vector3(0,a,0))
	box(root,Vector3(0,2.8,3.65),Vector3(1.9,3.5,.3),"5a3b27")
	for j in 3:
		box(root,Vector3(0,.25+j*.3,4.5-j*.55),Vector3(3.0,.3,.6),PLANK)
	box(root,Vector3(0,6.9,3.62),Vector3(.9,.9,.12),"e0b03c",Vector3(0,0,PI/4))
	box(root,Vector3(0,6.9,3.62),Vector3(.9,.9,.14),"e0b03c")

# Станция: длинный вокзальчик с навесом над платформой, часами и рельсами.
static func station(root):
	box(root,Vector3(0,.3,0),Vector3(15.6,.6,6.6),"8d8576")
	box(root,Vector3(0,2.6,0),Vector3(14.6,4.4,5.6),"e1c27c")
	box(root,Vector3(0,.95,0),Vector3(14.8,.9,5.8),LOG_DARK)
	var prism=PrismMesh.new()
	prism.left_to_right=.5
	piece(root,prism,Vector3(0,6.2,0),Vector3(7.4,3.2,16.4),RED,Vector3(0,PI/2,0))
	box(root,Vector3(0,7.9,0),Vector3(2.6,3.2,2.6),"e1c27c")
	var cap=PrismMesh.new()
	cap.left_to_right=.5
	piece(root,cap,Vector3(0,10.2,0),Vector3(3.2,1.8,3.2),RED)
	for sgn in [-1,1]:
		var face=CylinderMesh.new()
		face.top_radius=.95
		face.bottom_radius=.95
		face.height=.14
		face.radial_segments=24
		piece(root,face,Vector3(0,8.2,sgn*1.35),Vector3.ONE,"fff6dc",Vector3(PI/2,0,0))
		box(root,Vector3(0,8.45,sgn*1.45),Vector3(.1,.75,.06),IRON)
		box(root,Vector3(.28,8.2,sgn*1.45),Vector3(.6,.08,.06),IRON,Vector3(0,0,.5))
	for x in [-5.2,-2.6,2.6,5.2]:
		box(root,Vector3(x,3.1,2.85),Vector3(1.4,1.9,.22),"3d5560")
		box(root,Vector3(x,3.1,2.9),Vector3(1.7,.18,.12),PLASTER)
	box(root,Vector3(0,2.5,2.88),Vector3(2.0,3.5,.24),"5a3b27")
	box(root,Vector3(0,.45,5.6),Vector3(18.,.9,4.4),PLANK)
	box(root,Vector3(0,4.6,5.5),Vector3(15.,.25,4.1),ROOF,Vector3(.09,0,0))
	for x in range(-6,7,3):
		box(root,Vector3(x*1.1,2.7,7.3),Vector3(.3,3.6,.3),LOG)
	for z in [9.4,10.6]:
		box(root,Vector3(0,.18,z),Vector3(30.,.2,.14),IRON)
	for i in range(-14,15):
		box(root,Vector3(i*1.05,.1,10.),Vector3(.35,.14,2.3),LOG_DARK)

# Болото Нюр: тёмная вода с ряской, кочки, камыш и деревянный настил
# с площадкой для наблюдения за птицами.
static func marsh(game):
	var c=game.marsh_center
	var R=game.marsh_radius
	var ground=game.height(c)
	var root=Node3D.new()
	root.position=Vector3(c.x,ground+.07,c.y)
	game.add_child(root)
	var rng=RandomNumberGenerator.new()
	rng.seed=41
	for i in int(R*3.):
		var a=rng.randf()*TAU
		var d=sqrt(rng.randf())*R*.9
		var p=Vector3(cos(a)*d,0,sin(a)*d)
		if abs(p.x)<2.0 and p.z>-2.:continue
		piece(root,SphereMesh.new(),p+Vector3(0,.05,0),Vector3(rng.randf_range(.8,1.7),.5,rng.randf_range(.8,1.7)),["52662f","6b7a38","4a5a2a"][i%3])
	for i in int(R*5.):
		var a=rng.randf()*TAU
		var d=sqrt(rng.randf())*R*.93
		var p=Vector3(cos(a)*d,0,sin(a)*d)
		if abs(p.x)<2.0 and p.z>-2.:continue
		var h=rng.randf_range(1.6,2.8)
		var lean=Vector3(rng.randf_range(-.12,.12),0,rng.randf_range(-.12,.12))
		round_tube(root,p,p+Vector3(0,h,0)+lean*h,.04,"7a8a3e")
		if i%2==0:round_tube(root,p+Vector3(0,h*.62,0)+lean*h*.62,p+Vector3(0,h*.88,0)+lean*h*.88,.11,"6b3f22")
	var n=int(R)+1
	for i in n:
		box(root,Vector3(0,.12,R+1.-i*1.05),Vector3(2.4,.12,.9),PLANK)
	box(root,Vector3(1.2,.0,R*.5+.5),Vector3(.14,.5,R+1.),LOG_DARK)
	box(root,Vector3(-1.2,.0,R*.5+.5),Vector3(.14,.5,R+1.),LOG_DARK)
	box(root,Vector3(0,.2,-2.),Vector3(5.,.2,4.),PLANK)
	for sx in [-2.2,2.2]:
		for sz in [-3.8,-.2]:
			box(root,Vector3(sx,.9,sz),Vector3(.2,1.8,.2),LOG)
	var prism=PrismMesh.new()
	prism.left_to_right=.5
	piece(root,prism,Vector3(0,2.2,-2.),Vector3(5.6,1.3,4.6),ROOF,Vector3(0,PI/2,0))
	box(root,Vector3(0,.82,-3.8),Vector3(4.4,.7,.12),LOG)
