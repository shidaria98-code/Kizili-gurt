extends RefCounted
var ground=[]

var images={}
var groups=[[],[],[],[]]
var paints=[]

func texture(key):
	if not images.has(key):
		var im=Image.load_from_file("res://data/village/"+key+".webp")
		im.generate_mipmaps()
		images[key]=ImageTexture.create_from_image(im)
	return images[key]

func plant(game,p,kind,h):
	var wide=[.79,1.04,.64,1.02][kind]
	groups[kind].append(Transform3D(Basis.from_scale(Vector3(h*wide,h,1)),game.at(p,h*.434)))

func woods(game):
	var rng=RandomNumberGenerator.new()
	rng.seed=912
	# Stagger copses on the ridge, reserving paths, buildings and quest clearings.
	for hub in [Vector2(-37,-24),Vector2(35,-25),Vector2(-3,-35),Vector2(-53,2),Vector2(53,-6),Vector2(-42,23),Vector2(33,29),Vector2(-25,55),Vector2(6,80),Vector2(83,15),Vector2(-78,-31),Vector2(34,-66)]:
		for j in 23:
			var p=game.loc("home")+hub+Vector2(rng.randf_range(-15,15),rng.randf_range(-10,10))
			if not clear_site(game,p):continue
			plant(game,p,[2,2,0,1,2,3,0][j%7],rng.randf_range(7.,15.))
	for k in 4:
		var forest=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=QuadMesh.new()
		mm.instance_count=groups[k].size()
		for i in groups[k].size():mm.set_instance_transform(i,groups[k][i])
		forest.multimesh=mm
		var m=ShaderMaterial.new()
		m.shader=preload("res://assets/courtyard/grove.gdshader")
		m.set_shader_parameter("ink",texture("tree%d"%k))
		paints.append(m)
		forest.material_override=m
		forest.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		game.add_child(forest)

func clear_site(game,p):
	for key in game.sites:
		if p.distance_to(game.loc(key))<13:return false
	for edge in game.world.paths:
		for i in range(1,edge.path.size()):
			var a=edge.path[i-1]
			var b=edge.path[i]
			if Geometry2D.get_closest_point_to_segment(p,Vector2(a[0],a[1]),Vector2(b[0],b[1])).distance_to(p)<5:return false
	return true

func panel(parent,key,point,w,h,angle):
	var n=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(w,h)
	n.mesh=quad
	n.position=point
	n.rotation.y=angle
	var m=StandardMaterial3D.new()
	m.albedo_texture=texture(key)
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("f6f1e7")
	n.material_override=m
	parent.add_child(n)

func cottage(game,parent,k,center):
	var a=game.extent(k)
	var top=game.sites[k].y+6.
	for side in [-1,1]:
		var angle=PI*.5*side
		var x=center.x+side*(a+.36)
		for z in [-2.25,2.25]:
			panel(parent,"window",Vector3(x,center.y+3.35,center.z+z),2.27,3.04,angle)
		panel(parent,"window",Vector3(x,top+1.24,center.z),1.18,1.42,angle)
		var front=center.z+side*(a*.75+.34)
		for u in [-.63,.63]:
			panel(parent,"window",Vector3(center.x+a*u,center.y+3.35,front),2.62,2.91,0 if side>0 else PI)
		panel(parent,"door",Vector3(center.x,center.y+1.84,front),2.28,4.35,0 if side>0 else PI)
		for j in 3:
			var step_center=Vector3(center.x,center.y-.31-j*.18,front+side*(.35+j*.48))
			game.shape(parent,step_center,Vector3(2.7+j*.28,.44,.55),"956343")
		for u in [-1,1]:
			game.shape(parent,Vector3(center.x+side*(a-.1),top-4,center.z+u*(a*.75-.1)),Vector3(.34,8,.34),"ecd9af")
		game.shape(parent,Vector3(center.x,top-.08,center.z+side*a*.75),Vector3(a*2+.48,.24,.35),"f8e7c7")
		game.shape(parent,Vector3(center.x+side*a,top-.08,center.z),Vector3(.32,.25,a*1.54),"f8e7c7")
	game.shape(parent,Vector3(center.x-2.8,top+3.48,center.z-.88),Vector3(.92,3.6,.9),"bd795a")
	game.shape(parent,Vector3(center.x-2.8,top+5.33,center.z-.88),Vector3(1.13,.21,1.11),"813f30")

func borders(game,yard):
	var flowers=[]
	var sunflowers=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=739
	for k in ["H12","H08","H16"]:
		var rel=game.loc(k)-game.loc("home")
		for side in [-1,1]:
			for i in 12:
				var p=rel+Vector2(side*rng.randf_range(6.6,8.4),rng.randf_range(-6.,6.))
				var h=rng.randf_range(.8,1.5)
				flowers.append([p.x,h*.41,p.y,1.9*side,h,rng.randf_range(.6,2.4)])
			sunflowers.append([rel.x+side*7.,1.24,rel.y+4.,3.*side,2.7,-side*1.1])
	for i in 90:
		var z=rng.randf_range(11.,48.)
		var x=(.35*z-2.)+(1 if i%2 else -1)*rng.randf_range(4.7,12.)
		var h=rng.randf_range(.65,1.39)
		flowers.append([x,h*.4,z,h*1.62,h,rng.randf_range(-1.6,1.6)])
	var details=preload("res://yard_details.gd")
	details.batch(yard,game,"meadow",flowers,.042)
	details.batch(yard,game,"sunflowers",sunflowers,.028)

# Lane.glb packs shrubs with flowers. Its three shrub paints are linear RGB8.
func roadside(game,node):
	var arrays=node.mesh.surface_get_arrays(0)
	var colors=arrays[Mesh.ARRAY_COLOR]
	var verts=arrays[Mesh.ARRAY_VERTEX]
	var keep=PackedInt32Array()
	var roots={}
	for index in arrays[Mesh.ARRAY_INDEX]:
		var color=colors[index].to_rgba32()>>8
		if color not in [0x305209,0x173912,0xa04706]:
			keep.append(index)
			continue
		var v=verts[index]
		if v.y<game.height(Vector2(v.x,v.z))-.32:roots[v]=color
	if keep.size()==arrays[Mesh.ARRAY_INDEX].size():return
	for v in roots:
		var kind=3 if roots[v]==0xa04706 else 1
		groups[kind].append(Transform3D(Basis.from_scale(Vector3(3.2,2.4,1)),v+Vector3.UP*1.04))
	if keep.is_empty():
		node.visible=false
		return
	var mesh=ArrayMesh.new()
	arrays[Mesh.ARRAY_INDEX]=keep
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,node.mesh.surface_get_material(0))
	node.mesh=mesh

# Each pair of triangles is one strip section. Measure across the short
# cross section so the verge follows bends instead of world axes.
var verges=[]
func path_strip(node):
	var a=node.mesh.surface_get_arrays(0)
	var points=a[Mesh.ARRAY_VERTEX]
	var ids=a[Mesh.ARRAY_INDEX]
	var uv=PackedVector2Array()
	uv.resize(points.size())
	for i in range(0,ids.size(),6):
		var origin=points[ids[i]]
		# Each triangle has one vertex outside the shared diagonal.
		var across=Vector3.ZERO
		for j in 6:
			var id=ids[i+j]
			var other=i+3 if j<3 else i
			if id in [ids[other],ids[other+1],ids[other+2]]:continue
			var delta=points[id]-origin
			if delta.length_squared()>across.length_squared():across=delta
		for j in 6:
			var id=ids[i+j]
			uv[id]=Vector2(float((points[id]-origin).dot(across)>across.length_squared()*.5),0)
		if i%12==0 and absf(origin.x)<275 and absf(origin.z)<190:
			var edge=origin+across*(.96 if i%24==0 else .04)
			var phase=edge.x*.61+edge.z*1.72
			var h=.86+.27*sin(phase)
			verges.append([edge.x,h*.51,edge.z,h*2.35,h,phase])
	a[Mesh.ARRAY_TEX_UV]=uv
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	node.mesh=mesh

var names=[]
func register_name(tag):
	names.append(tag)
	tag.position.y=4.2
	tag.font_size=56
	tag.outline_size=11
	tag.outline_modulate=Color("34382e")
	tag.modulate=Color("fff3cd")

func layout_names(game):
	var cam=game.cam
	var taken=[]
	var screen=game.hud.size
	var safe=Rect2(10,109,screen.x-20,screen.y-125)
	for b in game.hud.get_children():
		if b is BaseButton and b.visible and b!=game.pickup_area:taken.append(b.get_global_rect())
	taken.append(game.tour.stick.get_global_rect())
	for obj in [game.hero]+game.tokens:
		if obj.visible and not cam.is_position_behind(obj.global_position):
			var center=cam.unproject_position(obj.global_position)
			taken.append(Rect2(center-Vector2(45,109 if obj==game.hero else 38),Vector2(90,145)))
	for tag in names+game.labels.values():
		var person=tag in names
		if person:tag.visible=tag.global_position.distance_to(game.hero.global_position)<23.
		if not tag.visible or not tag.get_parent().is_visible_in_tree():continue
		var p=tag.global_position
		if cam.is_position_behind(p) or cam.global_position.distance_to(p)<5.:
			tag.visible=false
			continue
		var center=cam.unproject_position(p)
		var size=43 if person else 38
		var w=tag.font.get_string_size(tag.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+32
		var box=Rect2(center-Vector2(w*.5,27),Vector2(w,54))
		tag.visible=safe.encloses(box)
		for other in taken:
			if other.intersects(box):tag.visible=false;break
		if tag.visible:
			var depth=-cam.to_local(p).z
			tag.pixel_size=2.*depth*tan(deg_to_rad(cam.fov*.5))*size/(screen.y*tag.font_size)
			taken.append(box)

var glow
func halo(parent,width):
	if not glow:
		glow=GradientTexture2D.new()
		glow.width=96
		glow.height=96
		glow.fill=GradientTexture2D.FILL_RADIAL
		glow.fill_from=Vector2(.5,.5)
		glow.fill_to=Vector2(1.,.5)
		glow.gradient=Gradient.new()
		glow.gradient.offsets=PackedFloat32Array([0.,.42,.61,.8,1.])
		glow.gradient.colors=PackedColorArray([Color("fff3b288"),Color("fff8ceef"),Color("ffe29999"),Color("ffdb7626"),Color("ffcf6100")])
	var s=Sprite3D.new()
	s.texture=glow
	s.pixel_size=width/96.
	s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	s.render_priority=-2
	parent.add_child(s)
	return s

func trim(game,facades):
	var shared={}
	for facade in facades.values():
		for part in facade.get_children():
			if not part is MeshInstance3D:continue
			var base=part.material_override
			if not base is StandardMaterial3D:continue
			if not shared.has(base):
				var m=game.yard_paint("trim")
				m.set_shader_parameter("stain",base.albedo_color)
				if base.albedo_texture:m.set_shader_parameter("detail",base.albedo_texture)
				shared[base]=m
			part.material_override=shared[base]

func banks(game):
	var reeds=[]
	for i in 168:
		var t=TAU*i/168.
		var p=Vector2(240,51)+Vector2(46*cos(t),53*sin(t))*(1.015+.025*sin(i*1.72))
		if p.distance_to(game.loc("pond"))<2. or p.distance_to(game.loc("bank"))<2.:continue
		if sin(t*11.)>-.48:reeds.append([p.x,.72,p.y,2.7,1.72+.32*cos(i),PI*.5-t])
		if i%2==0:
			var rim=p-Vector2(cos(t),sin(t))*1.28
			reeds.append([rim.x,.51,rim.y,2.95,1.09+.26*cos(i),PI*.5-t])
		if i%6==0:
			var root=p+Vector2(cos(t),sin(t))*(6.+3.*sin(i))
			if clear_site(game,root):plant(game,root,(i/6)%4,7.+3.*sin(i))
	preload("res://yard_details.gd").batch(game,game,"meadow",reeds,.048)

func pumpkin_beds(game,node):
	# Remove the plain fruit and stem triangles from the combined fence mesh.
	var a=node.mesh.surface_get_arrays(0)
	var keep=PackedInt32Array()
	var indices=a[Mesh.ARRAY_INDEX]
	for i in range(0,indices.size(),3):
		var id=indices[i]
		var color=a[Mesh.ARRAY_COLOR][id]
		var point=a[Mesh.ARRAY_VERTEX][id]
		if color.r>.1 and point.x>-116 and point.x<-105 and point.z>-55 and point.z<-47:continue
		for j in 3:keep.append(indices[i+j])
	a[Mesh.ARRAY_INDEX]=keep
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	node.mesh=mesh
	var beds=[]
	for row in 3:
		for col in 4:
			var x=-113.8+2.18*col+.23*sin(row+col)
			var z=-53.+row*2.+.27*cos(col*1.8)
			beds.append([x,.94,z,(2.86+.22*sin(x))*(-1 if col%2 else 1),2.27+.25*sin(x+z),.38*sin(row+col)])
	preload("res://yard_details.gd").batch(game,game,"pumpkins",beds,.016)

# Project the painted canopies into one terrain mask in sunlight coordinates.
func canopy(game):
	var sheet=Image.create(2048,2048,false,Image.FORMAT_R8)
	var axis=Vector2(game.sun.basis.z.x,game.sun.basis.z.z).normalized()
	var along=Vector2(-axis.y,axis.x)
	for k in 4:
		var src=texture("tree%d"%k).get_image()
		src.clear_mipmaps()
		src.resize(44,40,Image.INTERPOLATE_BILINEAR)
		var stamps={}
		for tr in groups[k]:
			var h=roundi(tr.basis.y.length())
			if not stamps.has(h):
				var stamp=src.duplicate()
				stamp.resize(maxi(3,int(tr.basis.x.length()*2.)),maxi(3,int(h*1.76)),Image.INTERPOLATE_BILINEAR)
				stamps[h]=stamp
			var stamp=stamps[h]
			var pt=Vector2(tr.origin.x,tr.origin.z)
			var base=Vector2i(Vector2(pt.dot(along),pt.dot(axis))*2.)+Vector2i(1024,1024)
			for y in stamp.get_height():
				for x in stamp.get_width():
					var at=base+Vector2i(x-stamp.get_width()/2,y-int(stamp.get_height()*.91))
					if at.x<0 or at.y<0 or at.x>=2048 or at.y>=2048:continue
					var alpha=stamp.get_pixel(x,y).a
					if alpha>sheet.get_pixelv(at).r:sheet.set_pixelv(at,Color(alpha,0,0))
	sheet.generate_mipmaps()
	var mask=ImageTexture.create_from_image(sheet)
	for mat in ground:
		mat.set_shader_parameter("shade_map",mask)
		mat.set_shader_parameter("axis",axis)
