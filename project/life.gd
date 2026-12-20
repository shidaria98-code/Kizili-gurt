extends Node3D
# Живая деревня: прохожие, куры, коровы, овцы, собака, кошка, вороны,
# дым из труб. Всё это вдали от героя спит, чтобы не нагружать игру.

const L=preload("res://landmarks.gd")
const SMOKY=["home","stepa","katya","host","bee","school","club"]

var g
var rng=RandomNumberGenerator.new()
var folk=[]
var critters=[]
var crows=[]
var chimneys=[]
var smoke_clock=0.

func build(game):
	g=game
	rng.seed=2026
	g.add_child(self)
	spawn_folk(9)
	spawn_chickens()
	spawn_cows()
	spawn_sheep()
	spawn_dog()
	spawn_cat()
	spawn_crows()
	spawn_chimneys()

# ---------- прохожие ----------
func open_spot(p):
	var c=g.open_cell(p)
	return Vector2(c)*2.

func pick_goal():
	var keys=[]
	for k in g.sites:
		if k in ["north","south","east","west","ridge","forest","glade"]:continue
		keys.append(k)
	var k=keys[rng.randi()%keys.size()]
	var p=g.loc(k)
	if g.building(k):p.y+=g.extent(k)*.75+2.5
	return open_spot(p)

func spawn_folk(n):
	var Walker=g.Walker
	for i in n:
		var girl=i%2==0
		var style=[rng.randi()%5,rng.randi()%6,rng.randi()%4,rng.randi()%6,rng.randi()%6]
		var w=Walker.new().build(girl,style,false,"")
		w.character(rng.randf_range(.84,1.12),rng.randf_range(.1,.5),Vector3(rng.randf_range(-.4,.4),rng.randf_range(-.4,.4),rng.randf_range(-.4,.4)),["6a703a","84502c","386179","52683d","854029","49536e"][rng.randi()%6])
		w.stance=rng.randf_range(-.7,.7)
		w.clock+=rng.randf()*8.
		var root=Node3D.new()
		add_child(root)
		root.add_child(w)
		var start=pick_goal()
		root.position=g.at(start,.64)
		folk.append({"root":root,"w":w,"pos":start,"path":PackedVector2Array(),"i":0,"wait":rng.randf_range(0,6),"stride":0.,"speed":rng.randf_range(1.5,2.0),"yaw":0.})

func plan(f):
	var goal=pick_goal()
	f.path=g.grid.get_point_path(g.open_cell(f.pos),g.open_cell(goal))
	f.i=0

func step_folk(f,dt):
	var near=f.pos.distance_to(g.pos)<60.
	f.root.visible=near
	if f.wait>0.:
		f.wait-=dt
		if near:f.w.pose(dt,f.stride,false,false)
		return
	if f.path.size()<2 or f.i>=f.path.size():
		plan(f)
		if f.path.size()<2:f.wait=3.
		return
	var target=f.path[f.i]
	var d=target-f.pos
	var dist=d.length()
	var move=f.speed*dt*(1. if near else 3.)
	if dist<=move:
		f.pos=target
		f.i+=1
		if f.i>=f.path.size():
			f.wait=rng.randf_range(4.,14.)
			f.path=PackedVector2Array()
		return
	f.pos+=d/dist*move
	if near:
		var yaw=atan2(-d.x,-d.y)
		f.yaw=lerp_angle(f.yaw,yaw,1.-exp(-dt*6.))
		f.stride+=move*g.Walker.WALK_PHASE
		f.root.position=g.at(f.pos,.64)
		f.root.rotation.y=f.yaw
		f.w.pose(dt,f.stride,true,false)

# ---------- мелкие звери из простых форм ----------
func blob(parent,pos,size,color):
	var m=SphereMesh.new()
	m.radial_segments=14
	m.rings=8
	return L.piece(parent,m,pos,size,color)

func make_chicken(col):
	var c=Node3D.new()
	var body=blob(c,Vector3(0,.5,0),Vector3(.62,.52,.8),col)
	var head=Node3D.new()
	head.position=Vector3(0,.8,.34)
	c.add_child(head)
	blob(head,Vector3.ZERO,Vector3(.26,.28,.28),col)
	var beak=CylinderMesh.new()
	beak.top_radius=0.
	beak.bottom_radius=.06
	beak.height=.16
	L.piece(head,beak,Vector3(0,-.02,.18),Vector3.ONE,"e0a43a",Vector3(PI/2,0,0))
	blob(head,Vector3(0,.17,.02),Vector3(.1,.12,.2),"c9402f")
	for sx in [-1,1]:
		blob(head,Vector3(sx*.1,.04,.1),Vector3(.04,.04,.04),"2b2a28")
	blob(c,Vector3(0,.72,-.42),Vector3(.2,.5,.42),col if col!="f4efe2" else "e3d8c0").rotation.x=-.5
	for sx in [-.1,.1]:
		L.box(c,Vector3(sx,.14,.04),Vector3(.04,.28,.04),"d89a3a")
	return [c,head]

func make_cow():
	var c=Node3D.new()
	blob(c,Vector3(0,1.5,0),Vector3(1.5,1.3,2.6),"f2ede0")
	blob(c,Vector3(.35,1.7,.5),Vector3(.7,.6,.8),"2f2a28")
	blob(c,Vector3(-.45,1.5,-.6),Vector3(.8,.7,.9),"2f2a28")
	var head=Node3D.new()
	head.position=Vector3(0,1.9,1.55)
	c.add_child(head)
	blob(head,Vector3.ZERO,Vector3(.7,.7,.9),"f2ede0")
	blob(head,Vector3(0,-.18,.42),Vector3(.5,.42,.4),"e6b6a8")
	for sx in [-1,1]:
		blob(head,Vector3(sx*.42,.12,-.1),Vector3(.4,.14,.24),"2f2a28")
		L.box(head,Vector3(sx*.25,.42,-.1),Vector3(.1,.3,.1),"e8d8b0",Vector3(0,0,sx*.5))
		blob(head,Vector3(sx*.2,.1,.36),Vector3(.1,.1,.1),"2b2a28")
	for sx in [-.5,.5]:
		for sz in [-.9,.9]:
			L.box(c,Vector3(sx,.6,sz),Vector3(.3,1.3,.3),"efe9db")
			L.box(c,Vector3(sx,.05,sz),Vector3(.34,.2,.34),"2f2a28")
	var tail=L.box(c,Vector3(0,1.6,-1.4),Vector3(.1,1.1,.1),"2f2a28",Vector3(.3,0,0))
	blob(c,Vector3(0,1.0,.1),Vector3(.7,.5,.9),"f0b9ad").scale.y*=.35
	return [c,head,tail]

func make_sheep():
	var s=Node3D.new()
	for p in [Vector3(0,.95,0),Vector3(.3,1.05,.35),Vector3(-.3,1.0,.3),Vector3(.3,1.0,-.4),Vector3(-.3,1.05,-.35),Vector3(0,1.25,0)]:
		blob(s,p,Vector3(.95,.8,.95),"f1ede2")
	var head=Node3D.new()
	head.position=Vector3(0,1.1,.95)
	s.add_child(head)
	blob(head,Vector3.ZERO,Vector3(.4,.46,.52),"3b3330")
	for sx in [-1,1]:
		blob(head,Vector3(sx*.26,.0,-.04),Vector3(.3,.1,.16),"3b3330")
	for sx in [-.28,.28]:
		for sz in [-.4,.4]:
			L.box(s,Vector3(sx,.3,sz),Vector3(.12,.6,.12),"3b3330")
	return [s,head]

func make_dog():
	var d=Node3D.new()
	blob(d,Vector3(0,.7,0),Vector3(.55,.5,1.05),"b4763b")
	blob(d,Vector3(0,.62,.15),Vector3(.52,.3,.5),"efe1c8")
	var head=Node3D.new()
	head.position=Vector3(0,1.05,.62)
	d.add_child(head)
	blob(head,Vector3.ZERO,Vector3(.4,.38,.42),"b4763b")
	blob(head,Vector3(0,-.07,.24),Vector3(.2,.18,.22),"efe1c8")
	blob(head,Vector3(0,-.02,.35),Vector3(.08,.07,.08),"2b2a28")
	for sx in [-1,1]:
		blob(head,Vector3(sx*.2,.14,-.02),Vector3(.14,.3,.2),"7a4a28").rotation.z=sx*.3
		blob(head,Vector3(sx*.1,.06,.2),Vector3(.05,.05,.05),"2b2a28")
	for sx in [-.18,.18]:
		for sz in [-.3,.35]:
			L.box(d,Vector3(sx,.28,sz),Vector3(.12,.56,.12),"a06a35")
	var tail=Node3D.new()
	tail.position=Vector3(0,.85,-.55)
	d.add_child(tail)
	L.box(tail,Vector3(0,.22,-.05),Vector3(.1,.5,.1),"b4763b",Vector3(-.4,0,0))
	return [d,head,tail]

func make_cat():
	var d=Node3D.new()
	blob(d,Vector3(0,.35,0),Vector3(.45,.55,.6),"d9d4cc")
	var head=Node3D.new()
	head.position=Vector3(0,.78,.1)
	d.add_child(head)
	blob(head,Vector3.ZERO,Vector3(.36,.32,.34),"d9d4cc")
	for sx in [-1,1]:
		var ear=CylinderMesh.new()
		ear.top_radius=0.
		ear.bottom_radius=.07
		ear.height=.15
		L.piece(head,ear,Vector3(sx*.11,.18,0),Vector3.ONE,"d9d4cc")
		blob(head,Vector3(sx*.08,.04,.15),Vector3(.05,.06,.03),"4c7a3a")
	blob(d,Vector3(0,.3,.18),Vector3(.2,.35,.12),"f4f0ea")
	var tail=Node3D.new()
	tail.position=Vector3(.15,.2,-.28)
	d.add_child(tail)
	L.box(tail,Vector3(.15,.0,-.1),Vector3(.5,.08,.08),"8f8a82",Vector3(0,.5,0))
	return [d,head,tail]

func add_critter(kind,parts,center,radius,speed):
	var root=parts[0]
	add_child(root)
	root.position=g.at(center)
	critters.append({"kind":kind,"root":root,"head":parts[1],"tail":parts[2] if parts.size()>2 else null,"center":center,"radius":radius,"speed":speed,"pos":center,"goal":center,"wait":rng.randf_range(0,4),"t":rng.randf()*10.,"yaw":rng.randf()*TAU})

func ring_point(center,r):
	for i in 12:
		var a=rng.randf()*TAU
		var p=center+Vector2(cos(a),sin(a))*rng.randf_range(0,r)
		if g.can_walk(p):return p
	return center

func spawn_chickens():
	var c=g.loc("farm")+Vector2(-6,-13)
	for i in 6:
		var parts=make_chicken(["f4efe2","a8603a","3a2f28","d9a24a","f4efe2","8a4a2a"][i])
		add_critter("chicken",parts,c+Vector2(rng.randf_range(-3,3),rng.randf_range(-3,3)),6.,1.4)

func spawn_cows():
	var c=g.loc("farm")+Vector2(24,-4)
	for i in 3:
		add_critter("cow",make_cow(),c+Vector2(i*6-6,rng.randf_range(-3,3)),9.,.7)

func spawn_sheep():
	var c=g.loc("meadow")
	for i in 5:
		add_critter("sheep",make_sheep(),c+Vector2(rng.randf_range(-6,6),rng.randf_range(-6,6)),11.,.8)

func spawn_dog():
	add_critter("dog",make_dog(),g.loc("home")+Vector2(10,12),14.,2.6)

func spawn_cat():
	add_critter("cat",make_cat(),g.loc("stepa")+Vector2(0,8),2.,.5)

func step_critter(c,dt):
	var d2=c.pos.distance_to(g.pos)
	var near=d2<70.
	c.root.visible=near
	if not near:return
	c.t+=dt
	var moving=false
	if c.wait>0.:
		c.wait-=dt
	else:
		var d=c.goal-c.pos
		var dist=d.length()
		if dist<.3:
			c.wait=rng.randf_range(1.5,6.) if c.kind!="cat" else rng.randf_range(6.,16.)
			c.goal=ring_point(c.center,c.radius)
			if c.kind=="cat":c.goal=c.center
		else:
			moving=true
			c.pos+=d/dist*c.speed*dt
			c.yaw=lerp_angle(c.yaw,atan2(d.x,d.y),1.-exp(-dt*5.))
	c.root.position=g.at(c.pos)
	c.root.rotation.y=c.yaw
	var t=c.t
	match c.kind:
		"chicken":
			var peck=0. if moving else maxf(0.,sin(t*7.))*(.5+.5*sin(t*.9))
			c.head.rotation.x=.9*peck
			c.root.position.y+=.05*abs(sin(t*10.)) if moving else 0.
		"cow":
			c.head.rotation.x=(.5+.15*sin(t*1.5)) if not moving else .05*sin(t*2.)
			if c.tail:c.tail.rotation.z=.3*sin(t*2.2)
			c.root.position.y+=.03*abs(sin(t*3.)) if moving else 0.
		"sheep":
			c.head.rotation.x=(.55+.1*sin(t*3.)) if not moving else 0.
			c.root.position.y+=.06*abs(sin(t*5.)) if moving else 0.
		"dog":
			c.root.position.y+=.08*abs(sin(t*9.)) if moving else 0.
			if c.tail:c.tail.rotation.z=.6*sin(t*14.)
			c.head.rotation.x=.12*sin(t*1.7)
		"cat":
			if c.tail:c.tail.rotation.y=.4*sin(t*1.3)
			c.head.rotation.y=.5*sin(t*.4)*smoothstep(.2,.9,sin(t*.23)*.5+.5)

# ---------- вороны ----------
func spawn_crows():
	for i in 9:
		var b=Node3D.new()
		add_child(b)
		var wings=[]
		for sx in [-1,1]:
			var w=Node3D.new()
			b.add_child(w)
			var q=L.box(w,Vector3(sx*.45,0,0),Vector3(.9,.03,.34),"2a2b2f")
			wings.append(w)
		blob(b,Vector3.ZERO,Vector3(.3,.28,.6),"2a2b2f")
		L.box(b,Vector3(0,0,-.4),Vector3(.2,.03,.4),"2a2b2f")
		crows.append({"node":b,"wings":wings,"r":rng.randf_range(45,100),"a":rng.randf()*TAU,"s":rng.randf_range(.12,.2)*(1 if i%2 else -1),"h":rng.randf_range(24,40),"c":Vector2(rng.randf_range(-60,60),rng.randf_range(-60,60)),"ph":rng.randf()*6.})

func step_crows(dt):
	for c in crows:
		c.a+=c.s*dt
		var p=c.c+Vector2(cos(c.a),sin(c.a))*c.r
		c.node.position=Vector3(p.x,g.height(p)+c.h+2.*sin(c.a*3.),p.y)
		c.node.rotation.y=-c.a+(0. if c.s>0 else PI)
		var f=sin(Time.get_ticks_msec()*.012+c.ph)
		c.wings[0].rotation.z=.5*f
		c.wings[1].rotation.z=-.5*f

# ---------- дым из труб ----------
func spawn_chimneys():
	for k in SMOKY:
		if not g.sites.has(k):continue
		var p=g.loc(k)
		var base=g.at(p)
		var stack=L.box(self,base+Vector3(3.2,13.0,-1.2),Vector3(1.1,6.2,1.1),"a2573a")
		L.box(self,base+Vector3(3.2,16.2,-1.2),Vector3(1.5,.3,1.5),"6f6a5e")
		chimneys.append(base+Vector3(3.2,16.7,-1.2))

func puff(pos):
	var n=MeshInstance3D.new()
	var m=SphereMesh.new()
	m.radius=.55
	m.height=1.1
	m.radial_segments=8
	m.rings=4
	n.mesh=m
	var mt=StandardMaterial3D.new()
	mt.albedo_color=Color(.88,.88,.9,.65)
	mt.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	n.material_override=mt
	n.position=pos
	n.scale=Vector3.ONE*.45
	add_child(n)
	var t=n.create_tween()
	t.set_parallel(true)
	t.tween_property(n,"position",pos+Vector3(2.2,7.,rng.randf_range(-.8,.8)),4.5)
	t.tween_property(n,"scale",Vector3.ONE*2.3,4.5)
	t.tween_property(mt,"albedo_color:a",0.,4.5)
	t.chain().tween_callback(n.queue_free)

func _process(dt):
	if g==null:return
	for f in folk:step_folk(f,dt)
	for c in critters:step_critter(c,dt)
	step_crows(dt)
	smoke_clock-=dt
	if smoke_clock<=0.:
		smoke_clock=1.1
		for c in chimneys:
			if Vector2(c.x,c.z).distance_to(g.pos)<85.:puff(c)
