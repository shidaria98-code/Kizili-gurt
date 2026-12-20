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
		"farm":farm(root)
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

# Болото Нюр: нарисованные камыш, кочки и кувшинки стоят прямо в воде,
# а деревянный настил идёт на сваях к навесу для наблюдения за птицами.
static func sprite_material(game,name):
	var image=Image.load_from_file(game.ROOT+"yard/"+name+".webp")
	image.generate_mipmaps()
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold=.45
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.albedo_texture=ImageTexture.create_from_image(image)
	m.albedo_color=Color(.97,.96,.92)
	return m

static func scatter(root,mesh,material,transforms):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=transforms.size()
	for i in transforms.size():mm.set_instance_transform(i,transforms[i])
	var inst=MultiMeshInstance3D.new()
	inst.multimesh=mm
	inst.material_override=material
	inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(inst)

static func marsh(game):
	# Болото лежит на склоне, поэтому каждое растение и каждая доска
	# ставятся на высоту земли в своей точке и чуть уходят под воду.
	var c=game.marsh_center
	var ex=game.marsh_size.x
	var ez=game.marsh_size.y
	var root=Node3D.new()
	root.position=Vector3(c.x,0,c.y)
	game.add_child(root)
	var rng=RandomNumberGenerator.new()
	rng.seed=41
	var upright=QuadMesh.new()
	upright.size=Vector2(1,1)
	upright.center_offset=Vector3(0,.5,0)
	var flat=PlaneMesh.new()
	flat.size=Vector2(1,1)
	var reeds=[]
	var tufts=[]
	var pads=[]
	var count=int(ex*ez/9.)
	for i in int(count*2.4):
		var a=rng.randf()*TAU
		var d=sqrt(rng.randf())*.93
		var p=Vector3(cos(a)*d*ex,0,sin(a)*d*ez)
		if abs(p.x)<2.3 and p.z>-3.:continue
		p.y=game.height(Vector2(c.x+p.x,c.y+p.z))-.14
		var edge=d
		var size=rng.randf_range(1.5,2.6)*(1.1-.3*edge)
		for k in 2:
			var b=Basis(Vector3.UP,rng.randf()*PI+k*PI*.5)*Basis.from_scale(Vector3(size*.9,size*1.15,1))
			reeds.append(Transform3D(b,p))
	for i in int(count*1.1):
		var a=rng.randf()*TAU
		var d=sqrt(rng.randf())*.9
		var p=Vector3(cos(a)*d*ex,0,sin(a)*d*ez)
		if abs(p.x)<2.3 and p.z>-3.:continue
		p.y=game.height(Vector2(c.x+p.x,c.y+p.z))-.1
		var size=rng.randf_range(.9,1.6)
		for k in 2:
			var b=Basis(Vector3.UP,rng.randf()*PI+k*PI*.5)*Basis.from_scale(Vector3(size*1.3,size*.8,1))
			tufts.append(Transform3D(b,p))
	for i in count:
		var a=rng.randf()*TAU
		var d=sqrt(rng.randf())*.85
		var p=Vector3(cos(a)*d*ex,0,sin(a)*d*ez)
		if abs(p.x)<2.3 and p.z>-3.:continue
		p.y=game.height(Vector2(c.x+p.x,c.y+p.z))+.24
		var size=rng.randf_range(2.2,3.6)
		pads.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU)*Basis.from_scale(Vector3(size,1,size)),p))
	scatter(root,upright,sprite_material(game,"reeds"),reeds)
	scatter(root,upright,sprite_material(game,"tussock"),tufts)
	scatter(root,flat,sprite_material(game,"pads"),pads)
	# настил на сваях: каждая доска стоит по высоте земли, сваи уходят в воду
	var n=int(ez)+1
	for i in n:
		var z=ez+1.-i*1.05
		var y=game.height(Vector2(c.x,c.y+z))
		box(root,Vector3(0,y+.38,z),Vector3(2.4,.12,.9),PLANK)
		if i%3==0:
			for sx in [-1.05,1.05]:
				box(root,Vector3(sx,y-.4,z),Vector3(.18,1.7,.18),LOG_DARK)
	var y0=game.height(Vector2(c.x,c.y-2.))
	box(root,Vector3(0,y0+.44,-2.),Vector3(5.,.2,4.),PLANK)
	for sx in [-2.2,2.2]:
		for sz in [-3.8,-.2]:
			box(root,Vector3(sx,y0-.2+1.2,sz),Vector3(.2,3.2,.2),LOG)
	var prism=PrismMesh.new()
	prism.left_to_right=.5
	piece(root,prism,Vector3(0,y0+2.6,-2.),Vector3(5.6,1.3,4.6),ROOF,Vector3(0,PI/2,0))
	box(root,Vector3(0,y0+1.0,-3.8),Vector3(4.4,.7,.12),LOG)

static func disc(parent,pos,r,h,color,rot=Vector3.ZERO,segments=20):
	var m=CylinderMesh.new()
	m.top_radius=r
	m.bottom_radius=r
	m.height=h
	m.radial_segments=segments
	return piece(parent,m,pos,Vector3.ONE,color,rot)

# Стог: приземистое основание, острый конус из соломы, перевязи и жердь.
static func haystack(root,p):
	var base=CylinderMesh.new()
	base.top_radius=2.15
	base.bottom_radius=2.3
	base.height=1.5
	base.radial_segments=14
	piece(root,base,p+Vector3(0,.75,0),Vector3.ONE,"c79d45")
	var body=CylinderMesh.new()
	body.top_radius=.12
	body.bottom_radius=2.15
	body.height=3.6
	body.radial_segments=14
	piece(root,body,p+Vector3(0,3.3,0),Vector3.ONE,"d6b157")
	for k in 4:
		var r=2.15-k*.5
		var ring=CylinderMesh.new()
		ring.top_radius=r
		ring.bottom_radius=r+.04
		ring.height=.09
		ring.radial_segments=14
		piece(root,ring,p+Vector3(0,1.7+k*.75,0),Vector3(1.0,1.,1.),"a97f33")
	round_tube(root,p+Vector3(0,4.4,0),p+Vector3(0,6.6,0),.07,LOG_DARK)
	box(root,p+Vector3(.9,.2,1.4),Vector3(.9,.18,.12),"d6b157",Vector3(0,.5,0))

# Ферма: бревенчатый хлев с сеновалом, пристройка для лошадей, загон,
# колодец-журавль, стога и бочка для воды, телега и курятник.
static func farm(root):
	var wall="b5693f"
	var trim="f1e0bd"
	box(root,Vector3(0,.35,0),Vector3(12.2,.7,8.6),"8d8576")
	box(root,Vector3(0,3.2,0),Vector3(11.6,5.0,8.),wall)
	for i in range(-5,6):
		box(root,Vector3(i*1.05,3.2,4.03),Vector3(.12,5.0,.06),"8f4d2d")
		box(root,Vector3(i*1.05,3.2,-4.03),Vector3(.12,5.0,.06),"8f4d2d")
	var prism=PrismMesh.new()
	prism.left_to_right=.5
	piece(root,prism,Vector3(0,7.35,0),Vector3(9.6,3.8,12.8),"6e4c39",Vector3(0,PI/2,0))
	box(root,Vector3(0,9.3,0),Vector3(13.0,.18,.35),"4b3527")
	# большие ворота со св-образным раскосом, чердачная дверца, балка с блоком
	box(root,Vector3(0,2.5,4.12),Vector3(3.8,4.2,.2),"7a4a2e")
	box(root,Vector3(0,2.5,4.24),Vector3(.12,4.2,.08),trim)
	for s in [-1,1]:
		box(root,Vector3(s*.95,2.5,4.26),Vector3(.12,4.5,.08),trim,Vector3(0,0,s*.52))
	box(root,Vector3(0,4.85,4.12),Vector3(4.2,.2,.3),trim)
	box(root,Vector3(0,6.7,4.1),Vector3(1.7,1.7,.2),"4b3527")
	piece(root,SphereMesh.new(),Vector3(0,6.35,4.4),Vector3(1.6,.9,.9),"d9b35a")
	box(root,Vector3(0,8.0,4.6),Vector3(.16,.16,1.4),"4b3527")
	for x in [-4.2,4.2]:
		box(root,Vector3(x,3.2,4.1),Vector3(1.1,1.2,.14),"3d5560")
		box(root,Vector3(x,3.2,4.16),Vector3(1.4,.14,.1),trim)
	for j in 3:
		box(root,Vector3(0,.15+j*.28,5.3-j*.5),Vector3(4.4,.3,.7),PLANK)
	# флюгер-петух на коньке
	round_tube(root,Vector3(5.6,9.2,0),Vector3(5.6,10.4,0),.05,IRON)
	piece(root,SphereMesh.new(),Vector3(5.6,10.6,0),Vector3(.7,.4,.18),"d8a03a")
	# пристройка для лошадей с односкатной крышей
	box(root,Vector3(-8.2,1.7,0),Vector3(4.,3.4,6.8),"c47a49")
	box(root,Vector3(-8.2,3.75,0),Vector3(4.6,.22,7.6),"6e4c39",Vector3(0,0,.24))
	box(root,Vector3(-6.18,1.4,2.2),Vector3(.12,2.4,1.9),"4b3527")
	piece(root,SphereMesh.new(),Vector3(-9.6,1.5,2.5),Vector3(1.6,1.5,2.4),"8a5a3c")
	piece(root,SphereMesh.new(),Vector3(-8.7,2.7,2.5),Vector3(.7,1.3,.7),"8a5a3c",Vector3(0,0,-.6))
	piece(root,SphereMesh.new(),Vector3(-8.3,3.2,2.5),Vector3(.8,.6,.55),"7a4c32")
	# загон с жердями, кормушка, бочка
	for i in 9:
		var z=-5.+i*1.4
		box(root,Vector3(14.,1.0,z),Vector3(.22,2.0,.22),LOG)
		for h in [.65,1.4]:
			box(root,Vector3(14.,h,z+.7),Vector3(.12,.12,1.4),LOG_DARK)
	for i in 8:
		var x=7.5+i*1.0
		for zz in [-5.,6.6]:
			box(root,Vector3(x,1.0,zz),Vector3(.22,2.0,.22),LOG)
			for h in [.65,1.4]:
				box(root,Vector3(x+.5,h,zz),Vector3(1.0,.12,.12),LOG_DARK)
	box(root,Vector3(10.5,.5,-2.),Vector3(3.0,.35,.8),LOG)
	box(root,Vector3(10.5,.75,-2.),Vector3(2.8,.2,.5),"d9b35a")
	disc(root,Vector3(12.4,.8,3.),.8,1.6,"6f5233",Vector3.ZERO,16)
	disc(root,Vector3(12.4,1.62,3.),.84,.12,"3f4350",Vector3.ZERO,16)
	# колодец с журавлём
	disc(root,Vector3(-3.6,.55,8.6),1.0,1.1,"8d8576",Vector3.ZERO,12)
	box(root,Vector3(-3.6,.1,8.6),Vector3(1.9,.3,1.9),"6f6a5e")
	box(root,Vector3(-3.6,3.0,8.6),Vector3(.26,5.2,.26),LOG)
	round_tube(root,Vector3(-6.4,5.4,8.6),Vector3(-1.2,2.6,8.6),.12,LOG_DARK)
	round_tube(root,Vector3(-6.2,5.2,8.6),Vector3(-6.2,3.0,8.6),.04,IRON)
	disc(root,Vector3(-6.2,2.8,8.6),.36,.5,"6f5233",Vector3.ZERO,12)
	# стога и копна с вилами
	for p in [Vector3(15.5,0,10.),Vector3(11.5,0,12.5),Vector3(-12.,0,8.5)]:
		haystack(root,p)
	for i in 4:
		box(root,Vector3(-12.5+i*1.2,.55+(i%2)*.0,-6.),Vector3(1.1,1.1,1.6),"caa24c")
	box(root,Vector3(-12.,1.65,-6.),Vector3(1.1,1.1,1.6),"d6b257")
	round_tube(root,Vector3(-11.2,0.1,-5.),Vector3(-10.6,3.0,-5.3),.05,LOG_DARK)
	# телега
	box(root,Vector3(7.5,1.3,-8.),Vector3(3.4,.18,1.7),PLANK)
	for sz in [-1,1]:
		disc(root,Vector3(7.5,.8,-8.+sz*1.0),.8,.14,LOG_DARK,Vector3(PI/2,0,0),14)
		box(root,Vector3(7.5,1.5,-8.+sz*.84),Vector3(3.4,.5,.08),PLANK)
	round_tube(root,Vector3(9.2,1.2,-8.),Vector3(11.8,.5,-8.),.07,LOG_DARK)
	# курятник
	box(root,Vector3(-3.5,.8,-8.5),Vector3(2.2,1.6,1.8),"c9a56b")
	var roof=PrismMesh.new()
	roof.left_to_right=.5
	piece(root,roof,Vector3(-3.5,1.95,-8.5),Vector3(2.0,.8,2.6),RED,Vector3(0,PI/2,0))
	for j in 3:
		box(root,Vector3(-3.5,.2+j*.0,-7.2+j*.3),Vector3(1.0,.1,.28),PLANK)
