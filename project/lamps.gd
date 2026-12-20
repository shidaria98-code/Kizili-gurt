extends Node3D
# Уличные фонари вдоль дорожек. Лампы зажигаются, когда по часам игрока темнеет:
# светящиеся стёкла видны у всех фонарей, настоящий свет есть у ближайших к герою.

const SPACING=30.
const SIDE=2.7
const POOL=6

var game
var glass:StandardMaterial3D
var halo:StandardMaterial3D
var spots=[]
var lights=[]
var timer=0.
var level=0.
var pool_mat:ShaderMaterial

func build(g):
	game=g
	game.add_child(self)
	name="StreetLamps"
	var rng=RandomNumberGenerator.new()
	rng.seed=5
	var side=1
	for edge in game.world.paths:
		if edge.kind!="path":continue
		var carry=rng.randf_range(0.,SPACING)
		var pts=edge.path
		for i in pts.size()-1:
			var a=Vector2(pts[i][0],pts[i][1])
			var b=Vector2(pts[i+1][0],pts[i+1][1])
			var seg=a.distance_to(b)
			if seg<.01:continue
			var dir=(b-a)/seg
			var nrm=Vector2(-dir.y,dir.x)
			var d=SPACING-carry
			while d<seg:
				var p=a+dir*d+nrm*SIDE*side
				side=-side
				if game.can_walk(p) and not near_other(p):spots.append(p)
				d+=SPACING
			carry=seg-(d-SPACING)
	build_meshes()
	add_glows(spots.size())
	for i in POOL:
		var l=OmniLight3D.new()
		l.light_color=Color("ffc068")
		l.omni_range=15.
		l.omni_attenuation=1.4
		l.light_energy=0.
		l.shadow_enabled=false
		l.visible=false
		add_child(l)
		lights.append(l)

func near_other(p):
	for q in spots:
		if q.distance_to(p)<SPACING*.55:return true
	return false

func build_meshes():
	var dark=StandardMaterial3D.new()
	dark.albedo_color=Color("3a2f28")
	dark.roughness=.9
	glass=StandardMaterial3D.new()
	glass.albedo_color=Color("fff0c2")
	glass.emission_enabled=true
	glass.emission=Color("ffb64a")
	glass.emission_energy_multiplier=0.
	var pole=multi(BoxMesh.new(),dark)
	var arm=multi(BoxMesh.new(),dark)
	var cap=multi(BoxMesh.new(),dark)
	var head=multi(BoxMesh.new(),glass)
	var count=spots.size()
	for m in [pole,arm,cap,head]:m.multimesh.instance_count=count
	for i in count:
		var p=spots[i]
		var y=game.ground_y(p)
		var base=Vector3(p.x,y,p.y)
		var yaw=Basis(Vector3.UP,float(i)*1.7)
		pole.multimesh.set_instance_transform(i,Transform3D(yaw*Basis.from_scale(Vector3(.16,4.0,.16)),base+Vector3(0,2.0,0)))
		arm.multimesh.set_instance_transform(i,Transform3D(yaw*Basis.from_scale(Vector3(.8,.12,.12)),base+Vector3(0,4.05,0)))
		cap.multimesh.set_instance_transform(i,Transform3D(yaw*Basis.from_scale(Vector3(.62,.1,.62)),base+Vector3(0,4.62,0)))
		head.multimesh.set_instance_transform(i,Transform3D(yaw*Basis.from_scale(Vector3(.4,.5,.4)),base+Vector3(0,4.3,0)))

func glow_shader(billboard):
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float level=0.;
uniform vec3 tint=vec3(1.,.66,.28);
uniform float power=1.6;
void fragment(){
	float d=length(UV-vec2(.5))*2.;
	float a=pow(clamp(1.-d,0.,1.),power);
	ALBEDO=tint*a*level;
}
"""
	return sh

func add_glows(count):
	var m=ShaderMaterial.new()
	m.shader=glow_shader(false)
	pool_mat=m
	var pm=PlaneMesh.new()
	pm.size=Vector2(1,1)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=pm
	mm.instance_count=count
	for i in count:
		var p=spots[i]
		var b=Vector3(p.x,game.ground_y(p)+.3,p.y)
		mm.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(17,1,17)),b))
	var n=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func multi(mesh,mat):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	var n=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=mat
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func _process(dt):
	if game==null or game.stage!="play":return
	var day=game.day_state()
	var want=clampf(day.night+day.dusk*.85,0.,1.)
	level=lerpf(level,want,1.-exp(-dt*2.))
	glass.emission_energy_multiplier=level*3.2
	if pool_mat:pool_mat.set_shader_parameter('level',level*.55)
	timer-=dt
	if timer>0.:return
	timer=.35
	var hp=Vector2(game.hero.position.x,game.hero.position.z)
	var near=[]
	for p in spots:
		var d=p.distance_to(hp)
		if d<60.:near.append([d,p])
	near.sort_custom(func(a,b):return a[0]<b[0])
	for i in POOL:
		var l=lights[i]
		if i<near.size() and level>.02:
			var p=near[i][1]
			l.global_position=Vector3(p.x,game.ground_y(p)+4.2,p.y)
			l.light_energy=level*2.4
			l.visible=true
		else:
			l.visible=false
