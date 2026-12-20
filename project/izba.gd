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

var kind="izba"
var blocks=[]

const KINDS={"school":"school","farm":"farm","mill":"mill","obs":"obs","press":"press","club":"club","station":"station","work":"work","bee":"bee"}

# Круглая деталь: колесо, жернов, бочка.
func disc(p,r,h,colour,rot=Vector3.ZERO):
	var obj=MeshInstance3D.new()
	var m=CylinderMesh.new()
	m.top_radius=r
	m.bottom_radius=r
	m.height=h
	m.radial_segments=24
	obj.mesh=m
	obj.position=p
	obj.rotation=rot
	if not mats.has(colour):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(colour)
		mat.roughness=1.
		mats[colour]=mat
	obj.material_override=mats[colour]
	add_child(obj)
	return obj

func ring(p,r,thick,colour,rot=Vector3.ZERO):
	var obj=MeshInstance3D.new()
	var m=TorusMesh.new()
	m.inner_radius=r-thick
	m.outer_radius=r
	m.rings=24
	m.ring_segments=8
	obj.mesh=m
	obj.position=p
	obj.rotation=rot
	if not mats.has(colour):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(colour)
		mat.roughness=1.
		mats[colour]=mat
	obj.material_override=mats[colour]
	add_child(obj)
	return obj

func tilt(p,s,colour,rot):
	var o=piece(p,s,colour)
	o.rotation=rot
	return o

# Окрашенные стены вместо брёвен: школа, редакция, станция, клуб, обсерватория.
func painted_room(wall,wain,floor_a,floor_b):
	for j in 23:
		piece(Vector3(0,-.093,j*.6-5.),Vector3(24,.18,.595),floor_a if j%2 else floor_b)
	piece(Vector3(0,3.45,-5.1),Vector3(18,6.9,.4),wall)
	piece(Vector3(0,1.1,-4.86),Vector3(18,2.2,.12),wain)
	piece(Vector3(0,2.24,-4.84),Vector3(18,.16,.2),"f4e7c6")
	piece(Vector3(0,6.85,-4.8),Vector3(18,.3,.5),"f4e7c6")
	for side in [-1,1]:
		piece(Vector3(side*8.1,3.45,0.4),Vector3(.4,6.9,11.2),wall)
		piece(Vector3(side*7.86,1.1,0.4),Vector3(.12,2.2,11.2),wain)
		piece(Vector3(side*7.84,2.24,0.4),Vector3(.2,.16,11.2),"f4e7c6")

func window_frame(x,y,w=2.4,h=2.9):
	piece(Vector3(x,y,-4.72),Vector3(w,h,.11),"ffefbd")
	for i in [-1,0,1]:
		piece(Vector3(x+(w/2.)*i*.98,y,-4.59),Vector3(.14,h+.3,.23),"fff0cc")
		piece(Vector3(x,y+(h/2.)*i*.98,-4.55),Vector3(w+.2,.13,.23),"fff0cc")

func build(g,k=""):
	kind=KINDS.get(k,"izba")
	window_view=g.tex("Panorama.png")
	board=g.tex("village/izba.jpg")
	position=Vector3(0,960,0)
	match kind:
		"school":painted_room("f1e6c8","6f9470","c9a36a","bd9760")
		"press":painted_room("f0e3c4","9a4a3a","b8905c","a98550")
		"station":painted_room("e9d9b0","7a5a3c","a9835a","98744c")
		"club":painted_room("efdcc0","7e4a58","b88e58","a8804c")
		"obs":painted_room("2e3b5e","1d2745","5b4a3a","4d3e30")
		_:
			wooden_room()
	match kind:
		"school":furnish_school()
		"farm":furnish_farm()
		"mill":furnish_mill()
		"obs":furnish_obs()
		"press":furnish_press()
		"club":furnish_club()
		"station":furnish_station()
		"work":furnish_work()
		"bee":furnish_bee()
		_:furnish_izba(k)
	lights_and_actor(g)

func wooden_room():
	for j in 23:
		piece(Vector3(0,-.093,j*.6-5.),Vector3(24,.18,.595),"f0c391" if j%3 else "e2af83")
	for j in 14:
		var y=.24+j*.49
		piece(Vector3(0,y,-5),Vector3(18,.478,.47),"e2af83" if j%3 else "b8815b")
		for side in [-1,1]:
			piece(Vector3(side*7.9,y,0),Vector3(.48,.478,11),"e2af83")

func furnish_izba(k):
	blocks=[Rect2(-9,-9,5.9,8.21),Rect2(1.28,-9,9,9.14)]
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
	if k=="stepa":
		# аквариум на полке
		piece(Vector3(-1.2,1.9,-4.3),Vector3(2.6,1.6,.9),"6aa6a2")
		piece(Vector3(-1.2,1.9,-4.3),Vector3(2.4,1.4,.7),"9fd0cf")
		for i in 5:
			piece(Vector3(-1.9+i*.5,1.7+.25*sin(i*2.),-4.3),Vector3(.3,.18,.12),["ff9a3c","ffcf5a","e7552f"][i%3],true)
		for i in 4:
			piece(Vector3(-2.2+i*.35,1.28,-4.3),Vector3(.12,.5,.1),"4f8a4a")

# ---------- Школа ----------
func furnish_school():
	blocks=[Rect2(-9,-9,5.2,6.4),Rect2(2.0,-9,8,6.4)]
	window_frame(-6.1,3.6)
	window_frame(6.1,3.6)
	# классная доска с мелом и тряпкой
	piece(Vector3(0,3.7,-4.62),Vector3(7.6,3.0,.12),"8a5a3c")
	piece(Vector3(0,3.7,-4.54),Vector3(7.1,2.6,.1),"2f4a3e")
	piece(Vector3(0,2.18,-4.4),Vector3(7.4,.13,.35),"8a5a3c")
	for i in 5:
		piece(Vector3(-2.6+i*1.3,4.3,-4.47),Vector3(.9,.09,.03),"efe9d4")
	piece(Vector3(-1.5,3.4,-4.47),Vector3(2.4,.08,.03),"efe9d4")
	piece(Vector3(2.8,2.32,-4.3),Vector3(.5,.12,.2),"d9d3c2")
	# азбука над доской
	for i in 17:
		piece(Vector3(-5.4+i*.675,5.7,-4.7),Vector3(.5,.55,.06),["f0b44a","d96a4a","6fa6b0","8cb560"][i%4])
	# парты и скамьи двумя рядами
	for gx in [-4.0,3.6]:
		for dx in [-1.5,1.5]:
			for gz in [-1.9]:
				piece(Vector3(gx+dx,.98,gz),Vector3(1.9,.14,1.0),"d0a468")
				piece(Vector3(gx+dx,.75,gz+.5),Vector3(1.9,.14,.45),"8a5a3c")
				for sx in [-.8,.8]:
					piece(Vector3(gx+dx+sx,.5,gz),Vector3(.1,.98,.1),"7a4a2e")
					piece(Vector3(gx+dx+sx,.32,gz+.5),Vector3(.1,.64,.1),"7a4a2e")
				piece(Vector3(gx+dx-.3,1.1,gz),Vector3(.5,.09,.38),["d96a4a","6fa6b0"][int(dx>0)])
	# стол учителя, глобус, стопка тетрадей
	piece(Vector3(5.6,1.35,-3.5),Vector3(3.0,.2,1.4),"8a5a3c")
	for sx in [-1.3,1.3]:
		piece(Vector3(5.6+sx,.65,-3.5),Vector3(.2,1.3,1.2),"7a4a2e")
	piece(Vector3(4.8,1.55,-3.5),Vector3(.9,.14,.7),"c4503a")
	piece(Vector3(4.8,1.67,-3.5),Vector3(.8,.12,.6),"6fa6b0")
	disc(Vector3(6.3,1.5,-3.5),.12,.3,"3d3a34")
	piece(Vector3(6.3,2.15,-3.5),Vector3(.95,.95,.95),"4f87b5",true)
	piece(Vector3(6.3,2.2,-3.0),Vector3(.5,.3,.1),"8cb560",true)
	# книжный шкаф, карта и вешалка с курточками
	piece(Vector3(-7.4,2.6,-2.),Vector3(.6,4.8,3.4),"8a5a3c")
	for j in 4:
		piece(Vector3(-7.05,.9+j*1.1,-2.),Vector3(.2,.07,3.2),"c9a56b")
		for i in 10:
			piece(Vector3(-7.1,1.2+j*1.1,-3.4+i*.3),Vector3(.2,.55+.12*sin(i*3.+j),.2),["d96a4a","4f87b5","f0b44a","8cb560","a97bb5"][(i+j)%5])
	piece(Vector3(-6.8,4.4,-4.55),Vector3(2.6,1.8,.06),"e3cf98")
	piece(Vector3(-7.2,4.5,-4.5),Vector3(1.0,.8,.05),"7fb0c4")
	piece(Vector3(-6.2,4.2,-4.5),Vector3(.8,.7,.05),"9bc07a")
	piece(Vector3(7.5,3.0,.5),Vector3(.12,.14,3.6),"7a4a2e")
	for i in 5:
		piece(Vector3(7.35,2.4,-1.0+i*.75),Vector3(.2,1.2,.5),["d96a4a","4f87b5","f0b44a","8cb560","a97bb5"][i],true)

# ---------- Ферма: хлев с денниками ----------
func furnish_farm():
	blocks=[Rect2(-9,-9,18,6.4),Rect2(4.2,-9,6,8.6)]
	# денники: перегородки, кормушки, сено
	for x in [-6.9,-3.0,0.9]:
		piece(Vector3(x,1.2,-3.6),Vector3(.18,2.4,3.2),"9a7448")
		for h in [.5,1.2,1.9]:
			piece(Vector3(x,h,-3.6),Vector3(.24,.1,3.3),"6f5233")
	piece(Vector3(-4.95,.55,-4.4),Vector3(3.2,.5,.6),"6f5233")
	piece(Vector3(-4.95,.82,-4.4),Vector3(3.0,.2,.45),"d9b35a")
	piece(Vector3(-1.05,.55,-4.4),Vector3(3.2,.5,.6),"6f5233")
	piece(Vector3(-1.05,.82,-4.4),Vector3(3.0,.2,.45),"d9b35a")
	for i in 6:
		piece(Vector3(-6.3+i*.6,.12,-2.9),Vector3(.8,.2,.5),"d9b35a",true)
	# лошадь
	piece(Vector3(-5.0,1.35,-3.4),Vector3(2.3,1.3,1.0),"8a5a3c",true)
	for lx in [-.8,.8]:
		for lz in [-.3,.3]:
			piece(Vector3(-5.0+lx,.55,-3.4+lz),Vector3(.26,1.1,.26),"7a4c32")
	tilt(Vector3(-3.95,2.2,-3.4),Vector3(.5,1.1,.5),"8a5a3c",Vector3(0,0,-.5))
	piece(Vector3(-3.55,2.7,-3.4),Vector3(.9,.5,.5),"8a5a3c",true)
	piece(Vector3(-3.3,2.65,-3.4),Vector3(.3,.3,.35),"d9a98a",true)
	piece(Vector3(-3.7,3.1,-3.4),Vector3(.12,.3,.1),"7a4c32")
	for i in 4:
		piece(Vector3(-4.0-i*.04,2.55+.2*i*.0-i*.05,-3.4),Vector3(.1,.5,.2),"3d2a1f")
	piece(Vector3(-6.2,1.7,-3.4),Vector3(.3,.9,.2),"3d2a1f")
	# корова
	piece(Vector3(-1.0,1.3,-3.3),Vector3(2.4,1.3,1.1),"f1e8d2",true)
	piece(Vector3(-1.4,1.55,-3.0),Vector3(.9,.7,.4),"3d3a34",true)
	piece(Vector3(-.5,1.5,-3.65),Vector3(.8,.6,.4),"3d3a34",true)
	for lx in [-.8,.8]:
		for lz in [-.3,.3]:
			piece(Vector3(-1.0+lx,.5,-3.3+lz),Vector3(.26,1.0,.26),"e0d6bf")
	piece(Vector3(.4,1.9,-3.3),Vector3(.8,.8,.8),"f1e8d2",true)
	piece(Vector3(.85,1.8,-3.3),Vector3(.45,.4,.55),"e8a8a0",true)
	for sz in [-.2,.2]:
		tilt(Vector3(.3,2.4,-3.3+sz*1.4),Vector3(.1,.35,.1),"f6efd7",Vector3(.5*sz*5,0,0))
	# сено, тюки, лестница на сеновал, фонарь
	for i in 3:
		for j in 2-i%2:
			piece(Vector3(6.0+j*1.5,.55+i*1.1,-3.8),Vector3(1.4,1.0,1.9),"d6b257" if (i+j)%2 else "caa24c")
	piece(Vector3(8.0,.9,-1.2),Vector3(2.4,1.8,2.2),"d9b35a",true)
	for x in [-.4,.4]:
		piece(Vector3(7.4+x,2.9,-4.4),Vector3(.12,5.8,.12),"6f5233")
	for i in 7:
		piece(Vector3(7.4,.5+i*.8,-4.4),Vector3(.9,.1,.1),"6f5233")
	disc(Vector3(-7.2,.5,1.4),.38,1.0,"cfd6d8")
	disc(Vector3(-6.4,.5,1.8),.38,1.0,"cfd6d8")
	disc(Vector3(-7.2,1.05,1.4),.4,.1,"7d8a8f")
	disc(Vector3(-6.0,.2,.2),.3,.4,"6f5233")
	tilt(Vector3(-7.7,2.3,-2.6),Vector3(.06,4.2,.06),"6f5233",Vector3(0,0,.16))
	piece(Vector3(-7.3,.5,-2.6),Vector3(.5,.06,.06),"3f4350")
	piece(Vector3(3.0,5.2,-.5),Vector3(.1,1.8,.1),"3f4350")
	piece(Vector3(3.0,4.3,-.5),Vector3(.5,.7,.5),"ffd98a")

# ---------- Мельница ----------
func furnish_mill():
	blocks=[Rect2(-2.7,-9,5.4,6.8),Rect2(-9,-9,4.0,7.0),Rect2(4.4,-9,6,8.0)]
	# жернова, бункер и вал
	disc(Vector3(0,.95,-3.4),2.15,.5,"8d8576")
	disc(Vector3(0,1.5,-3.4),2.05,.55,"9d9585")
	for i in 14:
		var a=i*TAU/14.
		piece(Vector3(sin(a)*2.12,1.5,-3.4+cos(a)*2.12),Vector3(.1,.45,.2),"7d7466")
	disc(Vector3(0,4.5,-3.4),.28,6.,"6f5233")
	piece(Vector3(0,3.3,-3.4),Vector3(1.9,1.4,1.9),"9a7448")
	tilt(Vector3(.6,2.45,-3.4),Vector3(.8,1.6,.8),"8a6a3e",Vector3(0,0,.7))
	disc(Vector3(0,5.6,-3.4),2.4,.4,"6f5233")
	for i in 16:
		var a=i*TAU/16.
		piece(Vector3(sin(a)*2.5,5.6,-3.4+cos(a)*2.5),Vector3(.34,.55,.34),"8a6a3e")
	for i in 4:
		tilt(Vector3(0,5.6,-3.4),Vector3(4.6,.22,.24),"6f5233",Vector3(0,i*PI/4.,0))
	# мешки с мукой и зерном
	for i in 3:
		for j in (3-i):
			piece(Vector3(-6.5+j*1.5,.7+i*.95,-3.2+(i%2)*.4),Vector3(1.3,1.05,1.0),"efe3c4",true)
			piece(Vector3(-6.5+j*1.5,1.3+i*.95,-3.2+(i%2)*.4),Vector3(.4,.25,.4),"d9c89a",true)
	for i in 3:
		piece(Vector3(-6.0+i*1.4,.5,-1.4),Vector3(1.2,.95,.9),"d9b35a",true)
	piece(Vector3(-6.7,.35,-1.1),Vector3(1.3,.5,.6),"6f5233")
	# лестница на второй ярус, ларь с зерном, бочки, весы
	for i in 8:
		piece(Vector3(6.3+i*.1,.3+i*.6,-3.8+i*.0),Vector3(2.2,.14,.7),"c9a56b")
	piece(Vector3(5.2,2.6,-3.8),Vector3(.12,5.2,.12),"6f5233")
	piece(Vector3(7.4,2.6,-3.8),Vector3(.12,5.2,.12),"6f5233")
	piece(Vector3(7.8,1.0,-1.0),Vector3(1.8,1.9,1.8),"9a7448")
	piece(Vector3(7.8,2.0,-1.0),Vector3(1.9,.15,1.9),"6f5233")
	disc(Vector3(5.2,.75,-.6),.65,1.5,"7a5a3c")
	disc(Vector3(5.2,1.5,-.6),.68,.1,"3f4350")
	disc(Vector3(6.2,.7,.4),.55,1.4,"7a5a3c")
	piece(Vector3(3.2,2.8,-4.6),Vector3(.1,1.1,.1),"3f4350")
	piece(Vector3(3.2,3.3,-4.6),Vector3(1.6,.08,.08),"3f4350")
	for sx in [-.8,.8]:
		disc(Vector3(3.2+sx,2.5,-4.6),.3,.06,"c9a14a")
		piece(Vector3(3.2+sx,3.0,-4.6),Vector3(.04,.6,.04),"3f4350")
	window_frame(-6.6,3.8,1.8,2.3)
	window_frame(6.6,3.8,1.8,2.3)
	# мучная пыль на полу
	piece(Vector3(0,.03,-1.4),Vector3(6.0,.02,3.0),"f3ead3",true)

# ---------- Обсерватория ----------
func furnish_obs():
	blocks=[Rect2(-9,-9,6.2,5.4),Rect2(3.0,-9,7,3.6)]
	# звёздная карта
	disc(Vector3(2.0,3.9,-4.62),2.6,.12,"1a2240",Vector3(PI/2,0,0))
	ring(Vector3(2.0,3.9,-4.55),2.6,.12,"c9a14a",Vector3(PI/2,0,0))
	for i in 46:
		var a=i*2.399
		var r=sqrt(float(i)/46.)*2.4
		piece(Vector3(2.0+cos(a)*r,3.9+sin(a)*r,-4.52),Vector3(.12+.06*(i%3),.12+.06*(i%3),.04),"ffe58a",true)
	for i in 6:
		tilt(Vector3(1.2+i*.32,4.3+.35*sin(i*1.3),-4.5),Vector3(.5,.03,.03),"d8c88a",Vector3(0,0,.6*sin(i*2.)))
	# щель в куполе
	piece(Vector3(-5.2,4.2,-4.65),Vector3(2.2,4.2,.08),"b9d3e8")
	piece(Vector3(-5.2,4.2,-4.6),Vector3(.12,4.2,.08),"2e3b5e")
	# телескоп на треноге
	for a in [0.3,2.4,4.5]:
		round_leg(Vector3(-4.2+cos(a)*1.0,.0,-2.0+sin(a)*1.0),Vector3(-4.2,2.4,-2.0))
	var tube=tilt(Vector3(-3.7,3.3,-2.7),Vector3(.6,3.8,.6),"b8913f",Vector3(.55,0,.55))
	disc(Vector3(-4.3,2.5,-2.2),.5,.4,"6f7584")
	tilt(Vector3(-3.0,4.5,-3.6),Vector3(.8,.5,.8),"7d6a2e",Vector3(.55,0,.55))
	# стол с чертежами, лампа, глобус, армиллярная сфера
	piece(Vector3(5.6,1.3,-3.4),Vector3(4.2,.2,1.6),"6f5233")
	for sx in [-1.9,1.9]:
		piece(Vector3(5.6+sx,.65,-3.4),Vector3(.2,1.3,1.3),"5a4228")
	piece(Vector3(4.6,1.45,-3.4),Vector3(1.6,.05,1.1),"efe3c4")
	for i in 5:
		piece(Vector3(4.2+i*.3,1.5,-3.5+.1*sin(i*2.)),Vector3(.18,.02,.18),"4f87b5")
	piece(Vector3(6.7,2.0,-3.4),Vector3(.95,.95,.95),"3f6a9a",true)
	ring(Vector3(6.7,2.0,-3.4),.62,.05,"c9a14a",Vector3(.4,0,.3))
	ring(Vector3(6.7,2.0,-3.4),.62,.05,"c9a14a",Vector3(1.2,.8,0))
	disc(Vector3(5.5,1.6,-3.9),.18,.25,"c9a14a")
	piece(Vector3(5.5,2.0,-3.9),Vector3(.5,.4,.5),"ffd98a",true)
	# фазы луны вдоль стены, книги, лестница
	for i in 6:
		piece(Vector3(-7.0+i*.9,5.6,-4.7),Vector3(.55,.55,.05),"f3ecc8",true)
		piece(Vector3(-7.0+i*.9+(i-2.5)*.13,5.6,-4.66),Vector3(.5,.55,.05),"2e3b5e",true)
	piece(Vector3(-7.5,2.2,-1.0),Vector3(.6,4.2,2.6),"5a4228")
	for j in 3:
		for i in 8:
			piece(Vector3(-7.1,1.0+j*1.2,-2.0+i*.3),Vector3(.2,.7,.2),["4f87b5","d96a4a","c9a14a","8cb560"][(i+j)%4])
	tilt(Vector3(7.6,3.0,-2.0),Vector3(.1,5.8,.8),"7a4a2e",Vector3(0,0,.2))
	for i in 7:
		piece(Vector3(7.4+i*.03,.5+i*.7,-2.0),Vector3(.1,.1,.8),"7a4a2e")

func round_leg(a,b):
	var obj=MeshInstance3D.new()
	var m=CylinderMesh.new()
	m.top_radius=.06
	m.bottom_radius=.06
	m.height=a.distance_to(b)
	m.radial_segments=8
	obj.mesh=m
	obj.position=(a+b)*.5
	obj.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	if not mats.has("5a4228"):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color("5a4228")
		mats["5a4228"]=mat
	obj.material_override=mats["5a4228"]
	add_child(obj)

# ---------- Редакция «Кизили» ----------
func furnish_press():
	blocks=[Rect2(2.0,-9,8,4.8),Rect2(-9,-9,5.6,4.2),Rect2(-9,-1.6,3,3.2)]
	window_frame(-1.0,3.6)
	# печатный станок с маховиком
	piece(Vector3(4.6,.7,-3.6),Vector3(3.6,1.4,1.8),"3b3f4a")
	piece(Vector3(4.6,2.0,-3.6),Vector3(2.8,1.2,1.4),"4a4f5c")
	piece(Vector3(4.6,3.0,-3.6),Vector3(.5,1.0,.5),"3b3f4a")
	disc(Vector3(6.6,2.0,-3.6),1.25,.22,"a8342e",Vector3(0,0,PI/2))
	ring(Vector3(6.7,2.0,-3.6),1.25,.12,"2f2a26",Vector3(0,PI/2,0))
	for i in 4:
		tilt(Vector3(6.7,2.0,-3.6),Vector3(.12,2.4,.12),"2f2a26",Vector3(i*PI/4.,0,0))
	for i in 5:
		piece(Vector3(2.5,.35+i*.12,-1.8),Vector3(1.6,.1,1.1),"f4efe0")
	# кассы со шрифтом, вёрстка
	piece(Vector3(-6.2,1.9,-4.2),Vector3(4.2,3.8,1.2),"7a4a2e")
	for r in 4:
		for c in 6:
			piece(Vector3(-7.8+c*.64,.6+r*.9,-3.55),Vector3(.5,.7,.06),"a97b4a")
			piece(Vector3(-7.8+c*.64,.8+r*.9,-3.5),Vector3(.2,.06,.05),"3f3a34")
	piece(Vector3(-6.4,.9,-1.5),Vector3(2.6,.8,1.6),"8a5a3c")
	piece(Vector3(-6.4,1.35,-1.5),Vector3(2.4,.1,1.4),"3b3f4a")
	for i in 14:
		piece(Vector3(-7.4+(i%7)*.32,1.45,-1.9+(i/7)*.5),Vector3(.24,.14,.4),"b8b3a5")
	# стеллаж с номерами журнала за 2026 год и доска с обложками
	piece(Vector3(0.7,2.7,-4.65),Vector3(4.0,3.4,.5),"7a4a2e")
	for j in 3:
		piece(Vector3(0.7,1.4+j*1.1,-4.45),Vector3(3.8,.08,.5),"c9a56b")
	var covers=["f0b44a","d96a4a","6fa6b0","8cb560","a97bb5","e0c05a","c4503a","4f87b5","9bc07a","e08a5a"]
	for i in 10:
		piece(Vector3(-.9+(i%5)*.9,1.85+(i/5)*1.1,-4.38),Vector3(.7,.95,.1),covers[i])
		piece(Vector3(-.9+(i%5)*.9,2.1+(i/5)*1.1,-4.32),Vector3(.5,.24,.04),"fff4d9")
	piece(Vector3(-3.6,4.3,-4.7),Vector3(2.6,1.8,.1),"c9a56b")
	for i in 6:
		piece(Vector3(-4.4+(i%3)*.8,4.7-(i/3)*.8,-4.6),Vector3(.55,.65,.04),covers[i+2])
	# почтовый ящик, верёвка с влажными оттисками, стол редактора
	piece(Vector3(7.2,2.2,1.8),Vector3(.8,1.0,1.3),"b8312a")
	piece(Vector3(7.2,2.75,1.8),Vector3(.9,.14,1.4),"b8312a")
	piece(Vector3(7.5,2.2,1.8),Vector3(.1,.14,.8),"2f2a26")
	piece(Vector3(7.2,1.2,1.8),Vector3(.2,1.2,.2),"6f5233")
	piece(Vector3(0,5.3,-.5),Vector3(14.,.04,.04),"6f5233")
	for i in 8:
		piece(Vector3(-5.4+i*1.6,4.9,-.5),Vector3(.9,.8,.03),"f4efe0")
		piece(Vector3(-5.4+i*1.6,4.9,-.48),Vector3(.5,.04,.02),"3f3a34")
	piece(Vector3(-2.8,1.1,0.4),Vector3(2.4,.15,1.1),"8a5a3c")
	piece(Vector3(-2.8,1.35,0.4),Vector3(.9,.35,.6),"4a4f5c")
	piece(Vector3(-2.8,1.75,.2),Vector3(.8,.5,.06),"efe3c4")
	disc(Vector3(-1.9,1.35,.4),.16,.5,"c9a14a")

# ---------- Дом культуры ----------
func furnish_club():
	blocks=[Rect2(-9,-9,18,4.4)]
	window_frame(-6.8,4.2,1.8,2.3)
	window_frame(6.8,4.2,1.8,2.3)
	# сцена с занавесом
	piece(Vector3(0,.5,-3.2),Vector3(12.,1.0,3.2),"9a6b3f")
	for i in 7:
		piece(Vector3(-5.4+i*1.8,.02,-2.1),Vector3(1.7,.06,.2),"c9a56b")
	for side in [-1,1]:
		for j in 4:
			piece(Vector3(side*(5.4-j*.5),3.6,-4.35+j*.04),Vector3(.55,5.2,.5),"a8342e" if j%2 else "8f2a26",true)
	piece(Vector3(0,6.0,-4.2),Vector3(12.,.8,.6),"a8342e")
	for i in 12:
		piece(Vector3(-5.5+i*1.0,5.6,-4.1),Vector3(.5,.5,.5),"d9b35a",true)
	piece(Vector3(0,3.3,-4.7),Vector3(5.,3.8,.1),"d8c7a0")
	disc(Vector3(0,3.5,-4.6),1.1,.1,"c9a14a",Vector3(PI/2,0,0))
	# ряды стульев по бокам, оставляя проход
	for row in 2:
		for side in [-1,1]:
			for i in 3:
				var x=side*(2.0+i*1.1)
				piece(Vector3(x,.6,.4+row*1.1),Vector3(.8,.14,.7),"8a5a3c")
				piece(Vector3(x,1.1,.7+row*1.1),Vector3(.8,.9,.1),"7a4a2e")
	# книжный шкаф-читальня и витрина краеведческой коллекции
	piece(Vector3(-7.5,2.6,.5),Vector3(.6,4.8,3.8),"8a5a3c")
	for j in 4:
		for i in 11:
			piece(Vector3(-7.15,1.0+j*1.05,-1.2+i*.3),Vector3(.2,.7,.2),["d96a4a","4f87b5","f0b44a","8cb560","a97bb5"][(i+j)%5])
	piece(Vector3(7.5,1.1,.5),Vector3(.9,2.2,3.0),"6f5233")
	piece(Vector3(7.5,2.5,.5),Vector3(.9,.7,3.0),"d6e8ea")
	for i in 4:
		piece(Vector3(7.5,2.55,-.5+i*.7),Vector3(.4,.4,.4),["d96a4a","c9a14a","4f87b5","8cb560"][i],true)

# ---------- Станция ----------
func furnish_station():
	blocks=[Rect2(-9,-9,6,4.2),Rect2(3.0,-9,7,4.4),Rect2(-9,-1.2,2,5.0)]
	window_frame(-1.5,3.6,2.0,2.6)
	# часы
	disc(Vector3(0,5.3,-4.62),1.1,.12,"fff6dc",Vector3(PI/2,0,0))
	ring(Vector3(0,5.3,-4.55),1.1,.12,"3b3f4a",Vector3(PI/2,0,0))
	piece(Vector3(0,5.5,-4.5),Vector3(.1,.7,.05),"2f2a26")
	tilt(Vector3(.22,5.3,-4.5),Vector3(.6,.08,.05),"2f2a26",Vector3(0,0,.5))
	# окошко кассы и табло
	piece(Vector3(-6.0,2.6,-4.5),Vector3(3.6,3.6,.5),"6f5233")
	piece(Vector3(-6.0,2.9,-4.2),Vector3(1.6,1.2,.1),"b9d3e8")
	piece(Vector3(-6.0,2.2,-4.1),Vector3(2.0,.15,.5),"8a5a3c")
	for i in 5:
		piece(Vector3(-6.8+i*.4,2.9,-4.15),Vector3(.05,1.2,.04),"3f4350")
	piece(Vector3(5.8,3.9,-4.7),Vector3(3.6,2.0,.1),"2f4a3e")
	for r in 4:
		piece(Vector3(5.8,4.5-r*.45,-4.6),Vector3(3.2,.08,.04),"efe9d4")
	# почтовые ячейки
	piece(Vector3(5.8,1.4,-4.2),Vector3(3.0,2.2,.9),"7a4a2e")
	for r in 3:
		for c in 5:
			piece(Vector3(4.6+c*.6,.8+r*.65,-3.7),Vector3(.5,.5,.05),["efe3c4","d9b35a","c4503a","6fa6b0","8cb560"][(r+c)%5])
	# скамьи, чемоданы, печка
	for x in [-1.6,3.0]:
		piece(Vector3(x,.7,-1.6),Vector3(2.6,.12,.7),"c9a56b")
		piece(Vector3(x,1.2,-1.95),Vector3(2.6,.8,.1),"c9a56b")
		for sx in [-1.1,1.1]:
			piece(Vector3(x+sx,.35,-1.6),Vector3(.12,.7,.5),"3f4350")
	piece(Vector3(5.6,.45,-.5),Vector3(1.2,.9,.7),"a8342e",true)
	piece(Vector3(5.9,1.1,-.5),Vector3(.9,.5,.6),"4f87b5",true)
	piece(Vector3(-7.3,.9,.8),Vector3(1.4,1.8,1.4),"3b3f4a")
	round_leg(Vector3(-7.3,1.8,.8),Vector3(-7.3,6.2,.8))
	piece(Vector3(-5.2,1.0,-1.5),Vector3(.5,.9,.5),"4a7a4a",true)
	piece(Vector3(-5.2,.4,-1.5),Vector3(.7,.7,.7),"b8693f")

# ---------- Мастерская ----------
func furnish_work():
	blocks=[Rect2(-9,-9,10,4.8),Rect2(3.8,-9,6,4.4)]
	window_frame(5.6,3.6,2.0,2.6)
	piece(Vector3(-3.6,1.3,-3.8),Vector3(6.2,.22,1.5),"b88a58")
	for sx in [-2.8,2.8]:
		piece(Vector3(-3.6+sx,.65,-3.8),Vector3(.22,1.3,1.3),"8a5a3c")
	piece(Vector3(-1.4,1.65,-3.8),Vector3(.5,.5,.4),"3f4350")
	for i in 6:
		piece(Vector3(-5.6+i*.5,1.5,-3.6),Vector3(.3,.1,.3),["d96a4a","4f87b5","f0b44a","8cb560","a97bb5","e0a05a"][i],true)
	piece(Vector3(-4,4.0,-4.7),Vector3(5.6,3.0,.1),"c9a56b")
	for i in 9:
		piece(Vector3(-6.2+i*.65,4.1+.4*sin(i*2.),-4.6),Vector3(.1,.9,.08),"6b7075")
		piece(Vector3(-6.2+i*.65,3.55+.3*sin(i*2.),-4.6),Vector3(.3,.1,.08),"8a5a3c")
	piece(Vector3(5.2,3.0,-4.6),Vector3(3.2,.14,1.0),"8a5a3c")
	for i in 8:
		piece(Vector3(3.9+i*.38,3.4,-4.5),Vector3(.3,.55,.3),["d96a4a","4f87b5","f0b44a","8cb560","a97bb5","e0a05a","7fb0c4","c4503a"][i],true)
	for i in 5:
		piece(Vector3(5.4,.3+i*.0,-3.4+i*.0),Vector3(.1,.1,.1),"efe3c4")
	piece(Vector3(5.5,.8,-3.4),Vector3(3.0,.16,1.4),"b88a58")
	for sx in [-1.3,1.3]:
		piece(Vector3(5.5+sx,.4,-3.4),Vector3(.16,.8,1.2),"8a5a3c")
	piece(Vector3(4.6,1.0,-3.4),Vector3(.7,.4,.6),"d96a4a")
	piece(Vector3(6.2,1.0,-3.4),Vector3(.6,.3,.5),"6fa6b0",true)
	tilt(Vector3(-7.3,1.4,-1.0),Vector3(.12,2.8,.12),"8a5a3c",Vector3(0,0,.3))
	disc(Vector3(-6.9,.6,-.4),.7,.12,"8a5a3c",Vector3(PI/2,0,0))

# ---------- Пасека ----------
func furnish_bee():
	blocks=[Rect2(-9,-9,18,4.0)]
	window_frame(0,3.8,2.4,2.6)
	for i in 3:
		for j in 3:
			piece(Vector3(-5.8+i*2.0,.5+j*.95,-3.8),Vector3(1.6,.9,1.3),["f4d27a","8fb8c6","d9a19a"][(i+j)%3])
			piece(Vector3(-5.8+i*2.0,.5+j*.95,-3.14),Vector3(.9,.18,.05),"3f3a34")
		piece(Vector3(-5.8+i*2.0,3.5,-3.8),Vector3(1.8,.14,1.5),"efe3c4")
	disc(Vector3(5.0,1.0,-3.2),1.05,2.0,"c9a14a")
	disc(Vector3(5.0,2.05,-3.2),1.1,.12,"8a8f92")
	piece(Vector3(5.0,2.4,-3.2),Vector3(.2,.7,.2),"3f4350")
	piece(Vector3(6.2,.5,-2.2),Vector3(.5,.9,.5),"d9b35a")
	piece(Vector3(3.2,3.0,-4.55),Vector3(3.6,.14,.8),"8a5a3c")
	piece(Vector3(3.2,2.3,-4.55),Vector3(3.6,.14,.8),"8a5a3c")
	for i in 7:
		piece(Vector3(1.8+i*.5,3.35,-4.5),Vector3(.38,.55,.38),"e8a43a",true)
		piece(Vector3(1.8+i*.5,3.35+.3,-4.5),Vector3(.4,.1,.4),"fff4d9")
	for i in 6:
		piece(Vector3(1.9+i*.55,2.65,-4.5),Vector3(.4,.55,.4),"d98f2a",true)
	for i in 4:
		piece(Vector3(-6.0+i*1.1,5.2,-4.6),Vector3(.9,.8,.05),"e8c35a")
		for k in 5:
			piece(Vector3(-6.2+i*1.1+(k%3)*.3,5.0+(k/3)*.35,-4.55),Vector3(.24,.24,.03),"f0a82a")
	piece(Vector3(-7.0,2.6,-1.0),Vector3(.9,.9,.9),"efe3c4",true)
	piece(Vector3(-7.0,2.1,-1.0),Vector3(1.8,.1,1.8),"efe3c4")
	piece(Vector3(-7.0,3.1,-1.0),Vector3(.8,.3,.8),"3d5560")
	disc(Vector3(-6.0,.4,-.6),.3,.8,"8a8f92")
	piece(Vector3(-6.0,.9,-.6),Vector3(.18,.35,.18),"b8693f")

func lights_and_actor(g):
	var light=OmniLight3D.new()
	add_child(light)
	light.position=Vector3(-1,4,1.7)
	light.light_color=Color("b6c8ff") if kind=="obs" else Color("ffdfb4")
	light.light_energy=.78
	light.omni_range=13
	light.omni_attenuation=.64
	var fire=OmniLight3D.new()
	if kind not in ["izba","mill","work"]:fire.visible=false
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
		var hit=false
		for r in blocks:
			if r.has_point(p):hit=true
		if hit:continue
		loc=p
	if v.length()>.01:actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-v.x,-v.y),1.-exp(-dt*12.))
	stride+=before.distance_to(loc)*actor.WALK_PHASE
	actor.position=Vector3(loc.x,0,loc.y)
	shadow.position=actor.position+Vector3(.06,.046,.09)
	actor.pose(dt,stride,before!=loc,false,false)
