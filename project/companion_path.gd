extends RefCounted

var trail:Array[Vector2]=[]
var point:Vector2
var speed=0.
var phase=0.
var direction=Vector2.ZERO
var active=false
var mat=ShaderMaterial.new()
var cat=false
var size=0.

func setup(sprite,is_cat):
	cat=is_cat
	size=sprite.texture.get_height()*sprite.pixel_size
	mat.shader=preload("res://assets/characters/paws.gdshader")
	mat.set_shader_parameter("picture",sprite.texture)
	mat.set_shader_parameter("cat",cat)
	sprite.material_override=mat
	sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	point=Vector2(sprite.position.x,sprite.position.z)

func tick(g,sprite,home,follow,dt):
	var step=clampf(dt,0.,.2)
	var goal=g.pos if follow else home
	if follow!=active:
		active=follow
		trail.clear()
	if point.distance_to(goal)>35.:
		# Reloading a saved escort away from the starting bank.
		point=goal
		trail.clear()
		speed=0.
	if trail.is_empty() or trail.back().distance_to(goal)>.16:trail.append(goal)
	elif not follow:trail[-1]=goal
	var lag=(3.35 if cat and g.progress==3 else (2.05 if cat else 1.65)) if follow else 0.
	var length=point.distance_to(trail[0])
	for j in range(1,trail.size()):length+=trail[j-1].distance_to(trail[j])
	var gap=maxf(0.,length-lag)
	var rate=minf(22.,gap*5.2) if follow else minf(6.,gap*4.)
	speed=move_toward(speed,rate,step*37.)
	var budget=minf(gap,speed*step)
	var previous=point
	while budget>.0001 and not trail.is_empty():
		var dist=point.distance_to(trail[0])
		point=point.move_toward(trail[0],budget)
		budget-=dist
		if budget>=0.:trail.pop_front()
	var moved=point.distance_to(previous)
	if moved>.001:
		direction=(point-previous).normalized()
		phase=fmod(phase+minf(moved*(3.4 if cat else 5.6),step*(24. if cat else 29.)),TAU)
	var right=g.cam.global_basis.x
	var side=direction.dot(Vector2(right.x,right.z))
	if absf(side)>.23:mat.set_shader_parameter("mirror",side>0.)
	mat.set_shader_parameter("stride",sin(phase)*minf(1.,speed*.42))
	mat.set_shader_parameter("lift",minf(1.,speed*.42))
	# Transparent margins below the ink differ in the two original illustrations.
	sprite.position=g.at(point,size*(.43 if cat else .18)+.70)
