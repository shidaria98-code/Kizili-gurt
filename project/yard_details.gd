extends RefCounted

# Rooted planes in small batches among the actual branches, stems and leaves.
static func batch(parent,game,key,placements,wind):
	var image=Image.load_from_file(game.ROOT+"yard/"+key+".webp")
	image.generate_mipmaps()
	var material=ShaderMaterial.new()
	material.shader=preload("res://assets/courtyard/sprays.gdshader")
	material.set_shader_parameter("paint",ImageTexture.create_from_image(image))
	material.set_shader_parameter("wind",wind)
	game.village_art.paints.append(material)
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.mesh=QuadMesh.new()
	mesh.instance_count=placements.size()
	for i in placements.size():
		var a=placements[i]
		var point=Vector3(a[0],a[1],a[2])
		if key!="glass":
			point.y+=game.height(Vector2(parent.global_position.x+a[0],parent.global_position.z+a[2]))-parent.global_position.y
		var basis=Basis(Vector3.UP,a[5])*Basis.from_scale(Vector3(a[3],a[4],1))
		mesh.set_instance_transform(i,Transform3D(basis,point))
	var plant=MultiMeshInstance3D.new()
	plant.name=key
	plant.multimesh=mesh
	plant.material_override=material
	plant.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plant.visibility_range_end=65
	parent.add_child(plant)

static func porch(game,cottage):
	# A shaded open landing with pale bargeboards, like the summer farmstead.
	var oak="785033"
	var edge="f4dfb6"
	var roof="974631"
	game.shape(cottage,Vector3(0,2.82,5.08),Vector3(2.84,4.47,.24),oak)
	game.village_art.panel(cottage,"door",Vector3(0,2.85,5.22),2.35,4.16,0.)
	game.shape(cottage,Vector3(0,.37,5.87),Vector3(3.43,.88,1.72),oak)
	for j in 3:
		game.shape(cottage,Vector3(0,.63-j*.16,6.83+j*.36),Vector3(3.51,.19,.44),"bb8150")
	for side in [-1,1]:
		var x=1.62*side
		game.shape(cottage,Vector3(x,3.04,6.57),Vector3(.19,4.7,.19),oak)
		for y in [1.01,4.79,5.14]:
			game.shape(cottage,Vector3(x,y,6.57),Vector3(.29,.145,.29),edge)
		for j in 5:game.shape(cottage,Vector3(x,1.44,5.28+.3*j),Vector3(.09,1.31,.09),oak)
		game.shape(cottage,Vector3(x,2.13,5.88),Vector3(.19,.13,1.68),edge)
		game.shape(cottage,Vector3(side*.99,5.63,5.97),Vector3(2.21,.17,2.46),roof).rotation.z=-side*.36
		game.shape(cottage,Vector3(side*.99,5.61,7.23),Vector3(2.22,.15,.13),edge).rotation.z=-side*.36
	game.shape(cottage,Vector3(0,5.2,6.6),Vector3(3.94,.18,.27),oak)

static func grow(game,yard,cottage):
	porch(game,cottage)
	game.village_art.trim(game,{"home":cottage})
	batch(cottage,game,"glass",[[-3.85,3.10,4.92,1.94,2.88,0],[3.85,3.10,4.92,1.94,2.88,0]],0.)
	var rng=RandomNumberGenerator.new()
	rng.seed=743
	var branches=[]
	var crowns=[]
	for tree in [[10.5,6],[-10,1],[-7,-6],[7,-7]]:
		for i in 8:
			var a=i*PI/4
			var width=5.1+.63*sin(i*7.3+tree[0])
			var y=7.65+sin(a)*.95+cos(i*4.3)*.65
			crowns.append([tree[0]-.55+cos(a)*4.27,y,tree[1]+sin(a)*4.27,width*(-1 if i%2 else 1),width*.91,PI/2-a])
		for i in 17:
			var angle=i*2.4
			var x=tree[0]+cos(angle)*4.1-.55
			var z=tree[1]+sin(angle)*4.1
			var size=rng.randf_range(1.7,3.2)
			branches.append([x,rng.randf_range(4.7,8.6),z,size*(-1 if i%2 else 1),size,-angle+.7])
	branches.append_array([[7.55,5.25,9.3,-3.65,3.8,-.25],[10.55,6.1,10,3.9,3.65,.3],[-8.3,5.65,5.6,4.1,4.25,.25],[-11.25,7.15,6,-3.6,3.6,-.36],[12,5.2,8,3.4,3.2,1.3]])
	batch(yard,game,"crown",crowns,.013)
	batch(yard,game,"rowan",branches,-.036)
	batch(yard,game,"sunflowers",[[-5.65,1.78,10.34,3.5,3.7,.12],[6,1.66,10.31,-3.25,3.45,-.18],[-10,1.66,8.7,3.4,3.5,.95],[9.9,1.72,7.8,3.5,3.6,-.9]],.026)
	batch(yard,game,"pumpkins",[[-5.7,.95,14.4,3.6,2.7,.2],[-3.4,.84,14.1,-2.7,2.3,-.38],[-8,.62,12.9,3,2.5,1.1]],.006)
	var clumps=[[-2.2,.46,11.3,1.7,1.18,.27],[4.42,.4,11.1,-1.47,1.06,-.18],[-3.4,.51,14.73,2,1.26,.09],[6.68,.54,12,2.1,1.32,-.24]]
	for side in [-1,1]:
		for i in 48:
			var z=rng.randf_range(6,19)
			var x=side*rng.randf_range(2.4,8.8)+z*.23
			if side==1 and x<6 and z<14:continue
			var h=rng.randf_range(.49,1.14)
			clumps.append([x,h*.41,z,h*1.36*side,h,rng.randf_range(-1.45,1.45)])
	batch(yard,game,"meadow",clumps,.05)
