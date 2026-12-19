extends Node3D
var shadow
var actor
var stick
var stride=0.
var window_view
var board
var loc=Vector2(0,1.5)
var mats={}
var old_camera
var key

func piece(p,s,colour,round_shape=false):
	var obj=MeshInstance3D.new()
	obj.mesh=SphereMesh.new() if round_shape else BoxMesh.new()
	if round_shape:obj.mesh.radial_segments=20;obj.mesh.rings=10
	obj.position=p
	obj.scale=s
	if not mats.has(colour):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(colour)
		mat.roughness=1.
		if colour in ["e2af83","b8815b","f0c391"]:
			mat.albedo_texture=board
			mat.uv1_scale=Vector3(1.7,.15,1.)
		if colour=="ffefbd":
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=Color("f8eee0")
			mat.albedo_texture=window_view
			mat.uv1_scale=Vector3(.22,.38,1.)
			mat.uv1_offset=Vector3(.34,.18,0.)
		mats[colour]=mat
	obj.material_override=mats[colour]
	add_child(obj)
	return obj

func build(g):
	window_view=g.tex("Panorama.png")
	board=g.tex("village/izba.jpg")
	position=Vector3(0,960,0)
	for j in 23:
		piece(Vector3(0,-.093,j*.6-5.),Vector3(24,.18,.595),"f0c391" if j%3 else "e2af83")
	for j in 14:
		var y=.24+j*.49
		piece(Vector3(0,y,-5),Vector3(18,.478,.47),"e2af83" if j%3 else "b8815b")
		for side in [-1,1]:
			piece(Vector3(side*7.9,y,0),Vector3(.48,.478,11),"e2af83")
	for j in 3:
		piece(Vector3(5.72,2.05+j*.89,-4.41),Vector3(2.49,.12,.58),"b8815b")
		for i in 3:
			var x=4.96+.69*i
			var y=2.36+j*.89
			var glaze=["498884","a74e2e","d6a559"][(i+j)%3]
			piece(Vector3(x,y,-4.43),Vector3(.42,.52,.42),glaze,true)
			piece(Vector3(x,y+.21,-4.43),Vector3(.33,.1,.33),"f4d18c",true)
	for x in [-1.6,2.4]:
		piece(Vector3(x,3.,-4.72),Vector3(2.4,2.95,.11),"ffefbd")
		for i in [-1,0,1]:
			piece(Vector3(x+1.18*i,3,-4.59),Vector3(.14,3.24,.23),"fff0cc")
			piece(Vector3(x,3+1.49*i,-4.55),Vector3(2.58,.13,.23),"fff0cc")
		piece(Vector3(x,1.48,-4.41),Vector3(2.94,.17,.59),"e8be85")
		for side in [-1,1]:
			var curtain=piece(Vector3(x+side*1.,3.1,-4.32),Vector3(.48,2.92,.17),"fff4d9",true)
			curtain.rotation.z=.1*side
			piece(Vector3(x+side,2.64,-4.16),Vector3(.47,.12,.08),"bc4831")
		piece(Vector3(x,4.69,-4.42),Vector3(3.,.19,.25),"f9da9c")
	# Whitewashed stove, low hearth, dark arch and glowing coals.
	piece(Vector3(-5.38,1.78,-3.22),Vector3(3.52,3.58,2.98),"f2d9ae")
	piece(Vector3(-5.38,4.85,-3.64),Vector3(2.48,2.86,2.04),"f5dfb6")
	for y in [.21,1.,3.58]:
		piece(Vector3(-5.38,y,-3.12),Vector3(3.78,.22,3.56),"fff1cf")
	piece(Vector3(-5.38,1.87,-1.7),Vector3(2.,1.98,.16),"4d3025",true)
	piece(Vector3(-5.38,1.51,-1.7),Vector3(2.,.84,.16),"4d3025")
	for j in 9:
		piece(Vector3(-6.82+j*.36,3.21,-1.709),Vector3(.166,.166,.037),"aa4b31").rotation.z=PI/4.
	for x in [-6.91,-3.85]:
		piece(Vector3(x,1.8,-1.75),Vector3(.25,3.52,.25),"f2d9ae",true)
	for i in 7:
		piece(Vector3(-6.+i*.207,1.31,-1.52),Vector3(.28,.28+.28*abs(sin(i*7.)),.24),"ffab36" if i%2 else "ce4e20",true)
	# Loom-woven runner.
	piece(Vector3(0,.012,.36),Vector3(3,.023,7.8),"8e3d33")
	for j in 25:
		piece(Vector3(0,.029,-3.28+j*.3),Vector3(2.98,.011,.078 if j%3 else .18),["f1ca82","367674","f6dfb1"][j%3])
	# Table, bench, embroidered cloth and tea setting.
	for z in [-3.62,-1.48]:
		var h=.74 if z<-3 else 1.36
		piece(Vector3(3.96,h,z),Vector3(4.44,.19,.72 if h<1. else 2.1),"f0c391")
		for side in [-1,1]:
			for dz in [-1,1]:
				piece(Vector3(3.96+side*1.86,h*.5,z+dz*h*.55),Vector3(.19,h,.19),"915131")
	piece(Vector3(4,1.47,-1.48),Vector3(1.46,.04,2.16),"fff0cb")
	piece(Vector3(4,1.08,-.399),Vector3(1.46,.81,.04),"fff0cb")
	for j in 7:
		piece(Vector3(3.4+.2*j,.94,-.37),Vector3(.125,.125,.02),"b02d22").rotation.z=PI/4.
	for y in [.75,1.14]:piece(Vector3(4,y,-.37),Vector3(1.46,.07,.02),"c03922")
	piece(Vector3(3.14,1.53,-1.31),Vector3(1.28,.14,.95),"fcdda8",true)
	piece(Vector3(3.14,1.71,-1.31),Vector3(.96,.41,.69),"cf7b32",true)
	for y in [1.71,2.05,2.24]:
		piece(Vector3(4.82,y,-1.6),Vector3(.63 if y<2 else .36,.56 if y<2 else .19,.59 if y<2 else .39),"995131",true)
	for x in [3.95,5.55]:
		piece(Vector3(x,1.63,-1.),Vector3(.37,.32,.37),"518383",true)
		piece(Vector3(x,1.75,-1.),Vector3(.36,.065,.36),"fff4d9",true)
	var light=OmniLight3D.new()
	add_child(light)
	light.position=Vector3(-1,4,1.7)
	light.light_color=Color("ffdfb4")
	light.light_energy=.78
	light.omni_range=13
	light.omni_attenuation=.64
	var fire=OmniLight3D.new()
	add_child(fire)
	fire.position=Vector3(-5.35,1.6,-.9)
	fire.light_color=Color("ff9839")
	fire.omni_range=3.
	fire.light_energy=.93
	var ink=StandardMaterial3D.new()
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.albedo_color=Color("40231765")
	shadow=piece(Vector3(0,.044,0),Vector3(1.24,.019,.78),"412714",true)
	shadow.material_override=ink
	actor=g.Walker.new().build(g.avatar=="girl",g.looks[g.avatar])
	add_child(actor)
	actor.position=Vector3(0,0,loc.y)
	shadow.position.z=loc.y
	actor.rotation.y=PI
	actor.pose(0.,0.,false,false)

func enter(g,k):
	key=k
	old_camera=g.cam.transform
	g.cam.position=position+Vector3(0,5.62,9.3)
	g.cam.look_at(position+Vector3(0,1.57,-.9))
	stick=preload("res://stick.gd").new()
	g.overlay.add_child(stick)
	g.layout(stick,22,-246,220,220,0,1)
	g.layout(g.caption(g.overlay,g.sites[k].name,31),-305,12,610,65,.5)
	g.layout(g.btn(g.overlay,"Ульчае пот",g.play,true),-302,-99,280,78,1,1)
	if k in g.Workbook.AT:g.layout(g.btn(g.overlay,"✦  Ужъёс",g.open_tasks.bind("card",k)),-302,-188,280,75,1,1)
	if k in ["home","club"]:g.layout(g.btn(g.overlay,"Лыдӟиськонниез усьты",func():g.library("card")),-427,17,405,69,1)
func tick(dt):
	var v=stick.value+Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	v+=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
	var before=loc
	var move=v.limit_length(1.)*minf(dt,.1)*3.65
	for axis in [Vector2.RIGHT,Vector2.DOWN]:
		var p=(loc+move*axis).clamp(Vector2(-5.45,-3.7),Vector2(5.45,2.15))
		if p.x< -3.1 and p.y< -.79:continue
		if p.x>1.28 and p.y<.14:continue
		loc=p
	if v.length()>.01:actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-v.x,-v.y),1.-exp(-dt*12.))
	stride+=before.distance_to(loc)*actor.WALK_PHASE
	actor.position=Vector3(loc.x,0,loc.y)
	shadow.position=actor.position+Vector3(.06,.046,.09)
	actor.pose(dt,stride,before!=loc,false,false)
