extends Node3D
# Железная дорога: насыпь, шпалы и рельсы вдоль всей долины и поезд, который
# проезжает раз в 7–10 минут (первый раз — вскоре после начала игры).

const Z0=233.5
const X_MIN=-292.
const X_MAX=292.
const TUNNEL=288.
const GAUGE=.72
const STEP=2.

var game
var train:Node3D
var cars=[]
var offsets=[]
var wheels=[]
var x_front=0.
var running=false
var wait=45.
var puff_timer=0.
var speed=17.
var length=0.
var rng=RandomNumberGenerator.new()

static func raw_height(x,z):
	return 2+23*exp(-pow((x+154)/85,2)-pow((z+112)/75,2))+17*exp(-pow((x-76)/72,2)-pow((z+166)/56,2))+maxf(0,pow(abs(x)/360,4)+pow(abs(z)/270,4)-.16)*30

static func zones_for(game):
	var s=game.loc("station")
	return [
		[s,15.,12.,raw_height(s.x,Z0)],
		["line",Z0,4.6,7.,300.],
	]

func mat(color,metal=false):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(color)
	m.roughness=.85
	m.metallic=.15 if metal else 0.
	m.metallic_specular=.3
	return m

func box(parent,pos,size,color,rot=Vector3.ZERO):
	var n=MeshInstance3D.new()
	n.mesh=BoxMesh.new()
	n.material_override=mat(color)
	n.scale=size
	n.position=pos
	n.rotation=rot
	parent.add_child(n)
	return n

func cyl(parent,pos,r,h,color,rot=Vector3.ZERO,seg=16):
	var n=MeshInstance3D.new()
	var m=CylinderMesh.new()
	m.top_radius=r
	m.bottom_radius=r
	m.height=h
	m.radial_segments=seg
	n.mesh=m
	n.material_override=mat(color)
	n.position=pos
	n.rotation=rot
	parent.add_child(n)
	return n

func multi(mesh,color,xforms):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=xforms.size()
	for i in xforms.size():mm.set_instance_transform(i,xforms[i])
	var n=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=mat(color)
	add_child(n)

func ground(x):
	return raw_height(clampf(x,-250.,250.),Z0)

func river_x():
	return game.stream(Z0)

func build(g):
	game=g
	game.add_child(self)
	rng.randomize()
	var unit=BoxMesh.new()
	var ballast=[]
	var rails_a=[]
	var rails_b=[]
	var sleepers=[]
	var x=X_MIN
	while x<X_MAX:
		var x2=x+STEP
		var y1=ground(x)
		var y2=ground(x2)
		var mid=Vector3((x+x2)*.5,(y1+y2)*.5,Z0)
		var pitch=atan2(y2-y1,STEP)
		var len=sqrt(STEP*STEP+(y2-y1)*(y2-y1))+.05
		var rot=Basis(Vector3(0,0,1),pitch)
		if absf(mid.x-river_x())>10.5:
			ballast.append(Transform3D(rot*Basis.from_scale(Vector3(len,1.3,4.1)),mid+Vector3(0,-.5,0)))
		rails_a.append(Transform3D(rot*Basis.from_scale(Vector3(len,.16,.1)),mid+Vector3(0,.33,-GAUGE)))
		rails_b.append(Transform3D(rot*Basis.from_scale(Vector3(len,.16,.1)),mid+Vector3(0,.33,GAUGE)))
		for s in 2:
			var sx=x+s*1.
			var sy=ground(sx+.5)
			sleepers.append(Transform3D(Basis.from_scale(Vector3(.34,.14,2.2)),Vector3(sx+.5,sy+.2,Z0)))
		x=x2
	multi(unit,"8f8a7c",ballast)
	multi(unit,"4a4640",sleepers)
	multi(unit,"7c7f86",rails_a)
	multi(unit,"7c7f86",rails_b)
	bridge()
	portals()
	build_train()
	train.visible=false

func bridge():
	var sx=river_x()
	var y=ground(sx)
	var b=Node3D.new()
	b.position=Vector3(sx,y,Z0)
	add_child(b)
	box(b,Vector3(0,-.15,0),Vector3(22,.7,4.6),"4a5057")
	for s in [-1,1]:
		box(b,Vector3(0,1.15,s*2.2),Vector3(22,.18,.2),"59616a")
		box(b,Vector3(0,.2,s*2.2),Vector3(22,.2,.2),"59616a")
		for i in range(-5,6):
			box(b,Vector3(i*2.0,.7,s*2.2),Vector3(.14,1.0,.14),"59616a")
			if i<5:
				var d=box(b,Vector3(i*2.0+1.,.7,s*2.2),Vector3(.12,1.15,.12),"59616a",Vector3(0,0,.95*(1 if i%2 else -1)))
	for px in [-8.5,0.,8.5]:
		box(b,Vector3(px,-5.2,0),Vector3(2.0,9.,3.6),"8c8b84")
		box(b,Vector3(px,-.6,0),Vector3(2.4,.5,4.2),"6f6e68")
	for ex in [-11.5,11.5]:
		box(b,Vector3(ex,-1.2,0),Vector3(3.2,2.4,4.6),"8c8b84")

func portals():
	for sgn in [-1,1]:
		var x=TUNNEL*sgn
		var y=ground(x)
		var p=Node3D.new()
		p.position=Vector3(x,y,Z0)
		add_child(p)
		for s in [-1,1]:
			box(p,Vector3(0,3.2,s*3.4),Vector3(3.4,7.4,2.0),"8c8b84")
			box(p,Vector3(0,.3,s*3.4),Vector3(3.8,.6,2.4),"6f6e68")
		box(p,Vector3(0,7.4,0),Vector3(3.4,2.4,9.4),"8c8b84")
		box(p,Vector3(0,8.7,0),Vector3(3.8,.5,9.8),"6f6e68")
		box(p,Vector3(sgn*8.,3.3,0),Vector3(16.,7.2,5.0),"15130f")

func car(parent,x,color,roof="5b4a3d"):
	var c=Node3D.new()
	c.position=Vector3(x,0,0)
	parent.add_child(c)
	box(c,Vector3(0,1.0,0),Vector3(9.,.5,2.5),"3b3834")
	box(c,Vector3(0,2.5,0),Vector3(9.,2.6,2.5),color)
	var barrel=cyl(c,Vector3(0,3.55,0),1.4,9.3,roof,Vector3(0,0,PI/2),24)
	barrel.scale=Vector3(.42,1.,1.)
	box(c,Vector3(0,3.8,0),Vector3(9.3,.12,2.8),roof)
	for i in 5:
		var wx=-3.4+i*1.7
		for s in [-1,1]:
			box(c,Vector3(wx,2.8,s*1.27),Vector3(.95,1.0,.06),"f3e6bf")
			box(c,Vector3(wx,2.8,s*1.29),Vector3(.75,.8,.05),"46687a")
	for s in [-1,1]:
		box(c,Vector3(0,1.7,s*1.27),Vector3(9.,.12,.05),"e8d9a8")
	for bx in [-3.2,3.2]:
		var bogie=Node3D.new()
		bogie.position=Vector3(bx,.55,0)
		c.add_child(bogie)
		for ax in [-.7,.7]:
			for s in [-1,1]:
				var w=cyl(bogie,Vector3(ax,0,s*GAUGE),.5,.12,"2b2a28",Vector3(PI/2,0,0))
				wheels.append(box(w,Vector3(0,0,0),Vector3(1.,.17,.08),"b9b5aa"))
	return c

func build_train():
	train=Node3D.new()
	add_child(train)
	# паровоз смотрит вдоль +x
	var loco=Node3D.new()
	loco.position=Vector3(0,0,0)
	train.add_child(loco)
	cars.append(loco)
	box(loco,Vector3(0,1.0,0),Vector3(8.4,.5,2.5),"2f2d2a")
	cyl(loco,Vector3(1.4,2.5,0),1.15,6.0,"2f3a40",Vector3(0,0,PI/2),20)
	cyl(loco,Vector3(4.15,2.5,0),1.2,.2,"1f2326",Vector3(0,0,PI/2),20)
	cyl(loco,Vector3(3.6,4.0,0),.34,1.4,"1f2326")
	cyl(loco,Vector3(3.6,4.8,0),.5,.3,"1f2326")
	cyl(loco,Vector3(1.0,3.9,0),.42,.8,"c59a3b",Vector3.ZERO,14)
	box(loco,Vector3(-2.6,3.1,0),Vector3(3.2,3.2,2.5),"a8352b")
	var cab_roof=cyl(loco,Vector3(-2.6,4.7,0),1.5,3.9,"3e3a37",Vector3(0,0,PI/2),24)
	cab_roof.scale=Vector3(.3,1.,1.)
	for s in [-1,1]:
		box(loco,Vector3(-2.6,3.4,s*1.27),Vector3(1.4,1.1,.06),"f3e6bf")
		box(loco,Vector3(-2.6,3.4,s*1.29),Vector3(1.1,.85,.05),"46687a")
		box(loco,Vector3(.5,1.0,s*1.3),Vector3(3.2,.18,.14),"b9b5aa")
		for wx in [-2.8,-.6,1.6,3.4]:
			var big=wx<2.4
			var r=.78 if big else .5
			var w=cyl(loco,Vector3(wx,r,s*GAUGE),r,.14,"a8352b" if big else "2b2a28",Vector3(PI/2,0,0))
			wheels.append(box(w,Vector3(0,0,0),Vector3(r*1.8,.17,.1),"e9e0c6"))
	box(loco,Vector3(4.6,.6,0),Vector3(.9,.9,2.4),"3e3a37",Vector3(0,0,-.5))
	box(loco,Vector3(4.3,2.5,0),Vector3(.3,.45,.3),"f4d57a")
	var tender=Node3D.new()
	tender.position=Vector3(-9.2,0,0)
	train.add_child(tender)
	cars.append(tender)
	box(tender,Vector3(0,1.0,0),Vector3(6.,.5,2.5),"2f2d2a")
	var tank=cyl(tender,Vector3(0,2.5,0),1.2,5.8,"2f3a40",Vector3(0,0,PI/2),24)
	tank.scale=Vector3(.85,1.,1.)
	box(tender,Vector3(0,3.55,0),Vector3(5.2,.5,2.0),"3a2f28")
	for wx in [-1.8,1.8]:
		for s in [-1,1]:
			var w=cyl(tender,Vector3(wx,.5,s*GAUGE),.5,.12,"2b2a28",Vector3(PI/2,0,0))
			wheels.append(box(w,Vector3(0,0,0),Vector3(1.,.17,.08),"b9b5aa"))
	var cols=["4f7a5a","d2a64a","4f7a5a","a8603a"]
	var off=-9.2-5.7
	for i in cols.size():
		off-=4.7
		var c=car(train,off,cols[i])
		cars.append(c)
		off-=4.7
	for c in cars:offsets.append(c.position.x)
	length=-off+6.
	x_front=0.

func start_run():
	x_front=X_MIN-8.
	running=true
	train.visible=true
	speed=rng.randf_range(15.,19.)

func puff(pos):
	var n=MeshInstance3D.new()
	var m=SphereMesh.new()
	m.radius=.7
	m.height=1.4
	m.radial_segments=8
	m.rings=4
	n.mesh=m
	var mt=StandardMaterial3D.new()
	mt.albedo_color=Color(.93,.93,.9,.75)
	mt.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	n.material_override=mt
	n.position=pos
	n.scale=Vector3.ONE*.5
	game.add_child(n)
	var t=n.create_tween()
	t.set_parallel(true)
	t.tween_property(n,"position",pos+Vector3(-3.,6.,rng.randf_range(-1.,1.)),3.2)
	t.tween_property(n,"scale",Vector3.ONE*2.6,3.2)
	t.tween_property(mt,"albedo_color:a",0.,3.2)
	t.chain().tween_callback(n.queue_free)

func _process(dt):
	if game==null:return
	if not running:
		wait-=dt
		if wait<=0.:start_run()
		return
	x_front+=speed*dt
	for i in cars.size():
		var c=cars[i]
		var cx=x_front+offsets[i]
		var y1=ground(cx-2.5)
		var y2=ground(cx+2.5)
		c.visible=absf(cx)<TUNNEL+4.
		c.global_position=Vector3(cx,(y1+y2)*.5+.4,Z0)
		c.rotation=Vector3(0,0,atan2(y2-y1,5.))
	for w in wheels:w.rotation.y-=dt*speed/.7
	puff_timer-=dt
	if puff_timer<=0.:
		puff_timer=.35
		var l=cars[0]
		if l.visible:puff(l.global_position+Vector3(3.6,5.4,0))
	if x_front-length>X_MAX:
		running=false
		train.visible=false
		wait=rng.randf_range(420.,600.)
