extends Node3D
# Северный край: снег, ёлки, каток, снеговики, горка для санок и зимний дом.
# Здесь удобно разместить все зимние игры; надписей на удмуртском нет.

const L=preload("res://landmarks.gd")
const RINK=Vector2(-30,-238)
const CABIN=Vector2(72,-240)
const SNOWMEN=Vector2(24,-226)
const SLED_HILL=Vector2(-122,-236)
const SNOW="f4f7fb"
const SNOW_SHADE="cfdbea"

var game
var smoke_timer=0.
var snowfall:CPUParticles3D
var rng=RandomNumberGenerator.new()
var chimney=Vector3.ZERO

static func zones_for(game):
	return [
		[RINK,17.,10.,game.height(RINK)],
		[CABIN,13.,9.,game.height(CABIN)],
		[SNOWMEN,10.,8.,game.height(SNOWMEN)],
	]

func at(p,up=0.):
	return game.at(p,up)

func node_at(p,yaw=0.):
	var n=Node3D.new()
	n.position=at(p)
	n.rotation.y=yaw
	game.add_child(n)
	return n

func ball(parent,pos,r,color=SNOW):
	var m=SphereMesh.new()
	m.radius=.5
	m.height=1.
	m.radial_segments=14
	m.rings=8
	return L.piece(parent,m,pos,Vector3.ONE*r*2.,color)

func cone(parent,pos,r,h,color,rot=Vector3.ZERO):
	var m=CylinderMesh.new()
	m.top_radius=0.
	m.bottom_radius=r
	m.height=h
	m.radial_segments=10
	return L.piece(parent,m,pos,Vector3.ONE,color,rot)

func build(g):
	game=g
	rng.seed=5
	game.add_child(self)
	rink()
	snowmen()
	cabin()
	sled_hill()
	drifts()
	forest()
	signpost()
	snowfall_setup()

func rink():
	var r=node_at(RINK)
	var m=StandardMaterial3D.new()
	m.albedo_color=Color("bfe0f0")
	m.roughness=.12
	m.metallic=.25
	var d=CylinderMesh.new()
	d.top_radius=13.
	d.bottom_radius=13.2
	d.height=.5
	d.radial_segments=48
	var ice=MeshInstance3D.new()
	ice.mesh=d
	ice.material_override=m
	ice.position=Vector3(0,.12,0)
	r.add_child(ice)
	var edge=CylinderMesh.new()
	edge.top_radius=13.9
	edge.bottom_radius=14.4
	edge.height=.6
	edge.radial_segments=48
	L.piece(r,edge,Vector3(0,.05,0),Vector3.ONE,SNOW)
	# борта: стойки и жерди по кругу, с воротами со стороны юга
	for i in 40:
		var a=i*TAU/40.
		if a>PI*.42 and a<PI*.58:continue
		var p=Vector3(cos(a)*13.6,.9,sin(a)*13.6)
		L.box(r,p,Vector3(.22,1.6,.22),L.LOG)
		var q=Vector3(cos(a+TAU/80.)*13.6,1.15,sin(a+TAU/80.)*13.6)
		L.box(r,q,Vector3(.14,.14,2.15),L.PLANK,Vector3(0,-(a+PI/40.),0))
	# следы коньков на льду
	for k in 7:
		var m2=StandardMaterial3D.new()
		m2.albedo_color=Color(1,1,1,.55)
		m2.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m2.roughness=.3
		var t=TorusMesh.new()
		var rr=rng.randf_range(3.,10.)
		t.inner_radius=rr
		t.outer_radius=rr+.07
		t.rings=40
		t.ring_segments=3
		var s=MeshInstance3D.new()
		s.mesh=t
		s.material_override=m2
		s.position=Vector3(rng.randf_range(-2,2),.39,rng.randf_range(-2,2))
		s.scale=Vector3(1,.02,rng.randf_range(.5,.9))
		s.rotation.y=rng.randf()*TAU
		r.add_child(s)
	# скамья с коньками и фонарь
	L.box(r,Vector3(0,.7,16.),Vector3(4.,.18,.9),L.PLANK)
	for sx in [-1.7,1.7]:
		L.box(r,Vector3(sx,.35,16.),Vector3(.2,.7,.8),L.LOG)
	L.box(r,Vector3(-.6,.9,16.),Vector3(.5,.18,.3),"b73b2d")
	L.box(r,Vector3(-.6,.78,16.),Vector3(.62,.05,.07),L.IRON)
	L.box(r,Vector3(.4,.9,16.),Vector3(.5,.18,.3),"2f6f76")
	L.box(r,Vector3(.4,.78,16.),Vector3(.62,.05,.07),L.IRON)
	for sx in [-8.,8.]:
		lantern(r,Vector3(sx,0,15.))
	# хоккейные ворота
	for sx in [-1,1]:
		L.box(r,Vector3(sx*1.1,.75,-11.6),Vector3(.12,1.4,.12),"c9402f")
	L.box(r,Vector3(0,1.45,-11.6),Vector3(2.3,.12,.12),"c9402f")
	L.box(r,Vector3(0,.8,-12.1),Vector3(2.2,1.4,.05),"e9eef3")

func lantern(parent,p):
	L.box(parent,p+Vector3(0,2.2,0),Vector3(.16,4.4,.16),L.LOG_DARK)
	L.box(parent,p+Vector3(0,4.55,0),Vector3(.6,.7,.6),"2f2d2a")
	var glow=StandardMaterial3D.new()
	glow.albedo_color=Color("ffd98a")
	glow.emission_enabled=true
	glow.emission=Color("ffb64a")
	glow.emission_energy_multiplier=1.6
	var n=MeshInstance3D.new()
	n.mesh=BoxMesh.new()
	n.material_override=glow
	n.scale=Vector3(.42,.5,.42)
	n.position=p+Vector3(0,4.55,0)
	parent.add_child(n)
	L.box(parent,p+Vector3(0,5.05,0),Vector3(.8,.14,.8),"3a2f28")
	var cap=ball(parent,p+Vector3(0,5.2,0),.4)
	cap.scale=Vector3(.9,.35,.9)

func snowmen():
	var specs=[[Vector2(0,0),1.0,0.0],[Vector2(4.5,2.5),.75,-.6],[Vector2(-4.5,2.),.6,.5],[Vector2(.5,5.5),1.15,PI]]
	for sp in specs:
		var s=node_at(SNOWMEN+sp[0],sp[2])
		var k=sp[1]
		ball(s,Vector3(0,.85*k,0),.95*k)
		ball(s,Vector3(0,2.2*k,0),.7*k)
		ball(s,Vector3(0,3.2*k,0),.5*k)
		for sx in [-1,1]:
			ball(s,Vector3(sx*.17*k,3.3*k,.42*k),.07*k,"2b2a28")
		cone(s,Vector3(0,3.15*k,.75*k),.09*k,.6*k,"e8863a",Vector3(PI/2,0,0))
		for j in 4:
			ball(s,Vector3(0,(2.4-j*.28)*k,.66*k),.06*k,"2b2a28")
		L.round_tube(s,Vector3(-.5*k,2.4*k,0),Vector3(-1.5*k,3.3*k,0),.04*k,L.LOG_DARK)
		L.round_tube(s,Vector3(.5*k,2.4*k,0),Vector3(1.5*k,3.0*k,0),.04*k,L.LOG_DARK)
		var col=["c9402f","2f6f76","d19a2c","8b4f9a"][specs.find(sp)]
		var ring=TorusMesh.new()
		ring.inner_radius=.42*k
		ring.outer_radius=.58*k
		L.piece(s,ring,Vector3(0,2.75*k,0),Vector3(1,.8,1),col)
		L.box(s,Vector3(.5*k,2.35*k,.1*k),Vector3(.22*k,.9*k,.12*k),col,Vector3(0,0,.1))
		var bucket=CylinderMesh.new()
		bucket.top_radius=.3*k
		bucket.bottom_radius=.38*k
		bucket.height=.5*k
		L.piece(s,bucket,Vector3(0,3.8*k,0),Vector3.ONE,"6e7378")
	# горка из мелких комьев — лепить снеговиков
	ball(node_at(SNOWMEN+Vector2(-8,-3)),Vector3(0,.35,0),1.2)

func cabin():
	var r=node_at(CABIN,-.35)
	L.box(r,Vector3(0,.3,0),Vector3(13.,.6,9.6),"8d8576")
	for i in 11:
		L.box(r,Vector3(0,1.0+i*.5,0),Vector3(11.6,.52,8.2),["8a5a3a","7a4a2e"][i%2])
	for sx in [-1,1]:
		L.box(r,Vector3(sx*5.9,3.5,0),Vector3(.6,6.,.6),L.LOG_DARK)
	var prism=PrismMesh.new()
	prism.left_to_right=.5
	L.piece(r,prism,Vector3(0,7.4,0),Vector3(9.,3.2,12.6),"5b4a3d",Vector3(0,PI/2,0))
	# толстая снежная шапка на крыше
	L.piece(r,prism,Vector3(0,7.8,0),Vector3(9.4,2.5,13.),SNOW,Vector3(0,PI/2,0))
	for sx in [-1,1]:
		var drift=ball(r,Vector3(sx*3.6,6.3,0),1.)
		drift.scale=Vector3(1.4,1.1,12.8)
	# дверь, окна с тёплым светом, венок
	L.box(r,Vector3(0,2.1,4.2),Vector3(2.1,3.4,.25),"4b3527")
	var glow=StandardMaterial3D.new()
	glow.albedo_color=Color("ffd98a")
	glow.emission_enabled=true
	glow.emission=Color("ffb64a")
	glow.emission_energy_multiplier=1.4
	for x in [-3.6,3.6]:
		L.box(r,Vector3(x,3.3,4.2),Vector3(2.1,1.8,.2),"f1e0bd")
		var w=MeshInstance3D.new()
		w.mesh=BoxMesh.new()
		w.material_override=glow
		w.scale=Vector3(1.7,1.4,.1)
		w.position=Vector3(x,3.3,4.32)
		r.add_child(w)
	var wreath=TorusMesh.new()
	wreath.inner_radius=.28
	wreath.outer_radius=.5
	L.piece(r,wreath,Vector3(0,3.3,4.4),Vector3(1,1,.7),"3f6b3b",Vector3(PI/2,0,0))
	# ступени, крыльцо, снег у порога
	L.box(r,Vector3(0,.5,5.2),Vector3(3.2,.4,1.6),L.PLANK)
	ball(r,Vector3(2.6,.3,5.4),1.1).scale=Vector3(3.,.8,2.)
	# печная труба
	L.box(r,Vector3(-2.6,8.6,-1.),Vector3(1.2,3.4,1.2),"8d8576")
	L.box(r,Vector3(-2.6,10.4,-1.),Vector3(1.5,.3,1.5),"6f6a5e")
	chimney=r.to_global(Vector3(-2.6,10.9,-1.))
	# поленница и колода
	for j in 3:
		for i in 6-j:
			L.disc(r,Vector3(-7.2,.45+j*.78,-2.4+i*.85+j*.42),.38,2.,L.LOG,Vector3(0,0,PI/2),10)
	L.box(r,Vector3(-7.2,3.4,-1.),Vector3(2.4,.5,4.8),SNOW)
	L.disc(r,Vector3(6.8,.45,3.4),.75,.9,L.LOG,Vector3.ZERO,12)
	L.box(r,Vector3(6.8,1.05,3.4),Vector3(1.6,.2,1.6),SNOW)
	L.round_tube(r,Vector3(6.7,1.0,3.4),Vector3(6.2,2.9,3.6),.07,L.LOG_DARK)
	lantern(r,Vector3(-4.5,0,5.8))
	var light=OmniLight3D.new()
	light.light_color=Color("ffb866")
	light.light_energy=1.3
	light.omni_range=22.
	light.position=Vector3(0,4.,6.)
	r.add_child(light)

func sled_hill():
	var base=SLED_HILL
	# трасса, размеченная флажками, и санки на старте
	for i in 8:
		for sx in [-3.,3.]:
			var p=base+Vector2(sx,i*7.-14.)
			var f=node_at(p)
			L.round_tube(f,Vector3.ZERO,Vector3(0,3.2,0),.07,L.LOG_DARK)
			L.box(f,Vector3(.5,2.9,0),Vector3(1.0,.6,.05),["c9402f","e0a43a"][(i+int(sx>0))%2])
	var s=node_at(base+Vector2(0,-13.),PI)
	L.box(s,Vector3(0,.6,0),Vector3(1.3,.14,3.),L.PLANK)
	for sx in [-.5,.5]:
		L.box(s,Vector3(sx,.3,0),Vector3(.1,.1,3.4),L.IRON)
		L.box(s,Vector3(sx,.45,1.6),Vector3(.1,.5,.14),L.IRON,Vector3(.5,0,0))
	for z in [-.9,0.,.9]:
		L.box(s,Vector3(0,.72,z),Vector3(1.4,.06,.3),"b8683a")
	L.round_tube(s,Vector3(-.5,.5,1.6),Vector3(.5,.5,1.6),.05,L.IRON)
	# второй столб с канатом для финиша
	var fin=node_at(base+Vector2(0,44.))
	for sx in [-4,4]:
		L.round_tube(fin,Vector3(sx,0,0),Vector3(sx,4.2,0),.12,L.LOG)
	L.box(fin,Vector3(0,4.1,0),Vector3(8.,.5,.12),"c9402f")

func drifts():
	for i in 70:
		var p=Vector2(rng.randf_range(-320,320),rng.randf_range(-258,-204))
		if p.distance_to(RINK)<18 or p.distance_to(CABIN)<14:continue
		var d=node_at(p,rng.randf()*TAU)
		var m=ball(d,Vector3(0,0,0),rng.randf_range(.9,2.2),SNOW if i%3 else SNOW_SHADE)
		m.scale=Vector3(m.scale.x*1.3,m.scale.y*.34,m.scale.z*1.1)
	# сосульки-ёлки поменьше у катка — детские ёлочки
	for i in 14:
		var a=rng.randf()*TAU
		var p=RINK+Vector2(cos(a),sin(a))*rng.randf_range(20.,27.)
		var t=node_at(p)
		for lv in 4:
			cone(t,Vector3(0,1.1+lv*.95,0),1.5-lv*.3,1.5,"2f5b3d")
			cone(t,Vector3(0,1.35+lv*.95,0),1.1-lv*.25,.7,SNOW)
		L.box(t,Vector3(0,.4,0),Vector3(.3,.8,.3),L.LOG_DARK)

func forest():
	var rg=RandomNumberGenerator.new()
	rg.seed=77
	for i in 170:
		var p=Vector2(rg.randf_range(-335,335),rg.randf_range(-262,-200))
		if p.distance_to(RINK)<24 or p.distance_to(CABIN)<19 or p.distance_to(SNOWMEN)<16:continue
		if abs(p.x-SLED_HILL.x)<9 and p.y>-260:continue
		game.village_art.plant(game,p,[2,0,2,3][i%4],rg.randf_range(8.,16.))

func signpost():
	var s=node_at(Vector2(-5,-196))
	L.box(s,Vector3(0,2.2,0),Vector3(.3,4.4,.3),L.LOG)
	L.box(s,Vector3(.9,3.8,0),Vector3(2.4,.8,.18),L.PLANK,Vector3(0,0,.08))
	L.box(s,Vector3(-.9,3.0,0),Vector3(2.4,.8,.18),L.PLANK,Vector3(0,0,-.08))
	ball(s,Vector3(0,4.5,0),.55).scale=Vector3(1.5,.45,1.5)
	var t=Label3D.new()
	t.text="❄"
	t.font_size=96
	t.pixel_size=.012
	t.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	t.modulate=Color("2a4a70")
	t.outline_size=6
	t.position=Vector3(0,6.2,0)
	s.add_child(t)

func snowfall_setup():
	snowfall=CPUParticles3D.new()
	snowfall.amount=700
	snowfall.lifetime=5.5
	snowfall.preprocess=5.
	snowfall.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	snowfall.emission_box_extents=Vector3(22,.2,22)
	snowfall.direction=Vector3(.25,-1,.1)
	snowfall.spread=12.
	snowfall.initial_velocity_min=2.2
	snowfall.initial_velocity_max=3.6
	snowfall.gravity=Vector3(.35,-.4,0)
	snowfall.scale_amount_min=.7
	snowfall.scale_amount_max=1.5
	var q=QuadMesh.new()
	q.size=Vector2(.12,.12)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color(1,1,1,.9)
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	q.material=m
	snowfall.mesh=q
	snowfall.emitting=false
	game.add_child(snowfall)

func puff(pos):
	var n=MeshInstance3D.new()
	var m=SphereMesh.new()
	m.radius=.6
	m.height=1.2
	m.radial_segments=8
	m.rings=4
	n.mesh=m
	var mt=StandardMaterial3D.new()
	mt.albedo_color=Color(.9,.9,.92,.7)
	mt.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	n.material_override=mt
	n.position=pos
	n.scale=Vector3.ONE*.5
	game.add_child(n)
	var t=n.create_tween()
	t.set_parallel(true)
	t.tween_property(n,"position",pos+Vector3(1.5,6.,rng.randf_range(-1.,1.)),4.)
	t.tween_property(n,"scale",Vector3.ONE*2.4,4.)
	t.tween_property(mt,"albedo_color:a",0.,4.)
	t.chain().tween_callback(n.queue_free)

func _process(dt):
	if game==null:return
	var hero=game.pos
	var near=hero.y<-185.
	if snowfall.emitting!=near:snowfall.emitting=near
	if near:
		var cam=game.cam.global_position
		snowfall.global_position=Vector3(hero.x,cam.y+9.,hero.y)
	smoke_timer-=dt
	if smoke_timer<=0. and hero.distance_to(CABIN)<110.:
		smoke_timer=.7
		puff(chimney)
