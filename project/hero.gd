extends "res://walker.gd"
# Герой из Blender (assets/heroes/*.glb): реалистичный ребёнок со скелетом.
# Те же методы, что у Walker, поэтому game.gd работает без изменений.
# style = [причёска, цвет волос, шапка, наряд, цвет ткани] (как в редакторе).

const MODELS={"girl":preload("res://assets/heroes/hero_girl.glb"),"boy":preload("res://assets/heroes/hero_boy.glb")}
const SCALE=1.88
const BASE={"under":"f2ead3","denim":"3f5575","shoe":"3b2a22","eye_white":"f8f5ee","iris":"7a6a45","pupil":"15110f","lip":"b4605a","ski":"c8a15a","pole":"6c7a86","metal":"9aa3aa","sole":"e9e2d0"}

var rig
var skel:Skeleton3D
var player:AnimationPlayer
var state=""
var last_phase=0.
var skiing=false
var bike_ref=null
var pedal_refs=[]
var look_yaw=0.
var mats={}
var base_albedo={}
var bones={}
var foot_rest={}
var blink_t=0.
var face_meshes=[]
var brow_meshes=[]
var sm_cur=0.

func bone_id(n):
	var i=skel.find_bone(n)
	if i<0:i=skel.find_bone(n.replace(".","_"))
	return i

func build(is_girl,style,is_friend=false,portrait_id=""):
	companion=is_friend
	girl=is_girl
	base_smile=.05 if companion else (.2 if is_girl else .51)
	clock=.83 if companion else (.42 if is_girl else .0)
	stance=-.62 if companion else (.55 if girl else -.48)
	var hair=HAIR[style[1]]
	var coat=FABRIC[style[4]]
	var trim=ACCENTS[style[4]]
	hair_paints=[hair,Color(hair).lerp(Color("ffd092"),.16).to_html(false)]
	rig=MODELS["girl" if is_girl else "boy"].instantiate()
	rig.rotation.y=PI
	rig.scale=Vector3(1.08,1.,1.06)*SCALE
	add_child(rig)
	skel=rig.find_children("*","Skeleton3D",true,false)[0]
	for n in ["hips","spine","chest","neck","head","upper_arm.L","upper_arm.R","forearm.L","forearm.R","hand.L","hand.R","thigh.L","thigh.R","shin.L","shin.R","foot.L","foot.R","lid.L","lid.R"]:
		bones[n]=bone_id(n)
	for s in ["L","R"]:
		foot_rest[s]=skel.get_bone_global_rest(bones["foot."+s]).basis
	var tint={"hair":hair,"brow":Color(hair).darkened(.35).to_html(false),"cloth":coat,"trim":trim}
	for mi in rig.find_children("*","MeshInstance3D",true,false):
		var nm=String(mi.name)
		for s in mi.mesh.get_surface_count():
			var src=mi.mesh.surface_get_material(s)
			var key=src.resource_name if src else "skin"
			if key=="face" and src is BaseMaterial3D:
				mi.set_surface_override_material(s,face_material(src))
			else:
				mi.set_surface_override_material(s,paint(key,tint))
		mi.visible=part_visible(nm,style)
		if nm=="Head" and mi.mesh.get_blend_shape_count()>0:face_meshes.append(mi)
		if nm.begins_with("Brow_") and mi.mesh.get_blend_shape_count()>0:brow_meshes.append(mi)
	var players=rig.find_children("*","AnimationPlayer",true,false)
	if players.size()>0:
		player=players[0]
		player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for n in player.get_animation_list():
			player.get_animation(n).loop_mode=Animation.LOOP_LINEAR
		play("idle",0.)
		player.advance(0.)
	return self

func part_visible(nm,style):
	if nm.begins_with("Hair_"):return int(nm.substr(5,1))==style[0]
	if nm.begins_with("Hat_"):return int(nm.substr(4,1))==style[2]
	if nm.begins_with("Out"):return int(nm.substr(3,1))==style[3]
	if nm.begins_with("Ski_") or nm.begins_with("Pole_"):return skiing
	return true

func face_material(src):
	var m=StandardMaterial3D.new()
	m.albedo_texture=src.albedo_texture
	m.roughness=.7
	m.rim_enabled=true
	m.rim=.18
	m.rim_tint=.6
	m.diffuse_mode=BaseMaterial3D.DIFFUSE_BURLEY
	return m

func paint(key,tint):
	if mats.has(key):return mats[key]
	var m=StandardMaterial3D.new()
	var c=Color("cccccc")
	if key=="skin":
		m.vertex_color_use_as_albedo=true
		c=Color.WHITE
		m.roughness=.7
		m.rim_enabled=true
		m.rim=.18
		m.rim_tint=.6
	else:
		if tint.has(key):c=Color(tint[key])
		elif BASE.has(key):c=Color(BASE[key])
		m.roughness=.82
		if key in ["eye_white","iris","pupil"]:
			m.roughness=.18
		if key in ["cloth","trim","under","denim"]:
			m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.albedo_color=c
	m.diffuse_mode=BaseMaterial3D.DIFFUSE_BURLEY
	mats[key]=m
	base_albedo[key]=c
	return m

func set_wet(amount,ground):
	for k in mats:
		var m=mats[k]
		if k=="skin":m.albedo_color=Color.WHITE.lerp(Color(.82,.76,.72),amount)
		else:m.albedo_color=base_albedo[k].lerp(base_albedo[k].darkened(.42),amount)
		m.roughness=lerpf(.82,.35,amount)

func clip(want):
	for n in player.get_animation_list():
		if String(n).ends_with(want):return n
	return ""

func play(want,blend):
	if not player:return
	var n=clip(want)
	if n!="":
		state=want
		player.play(n,blend)

func set_skis(on):
	skiing=on
	for mi in rig.find_children("*","MeshInstance3D",true,false):
		var nm=String(mi.name)
		if nm.begins_with("Ski_") or nm.begins_with("Pole_"):mi.visible=on

func gpose(i):return skel.get_bone_global_pose(i)

func aim(i,child,target):
	var G=gpose(i)
	var cur=(gpose(child).origin-G.origin).normalized()
	var des=(target-G.origin).normalized()
	if cur.length()<.001 or des.length()<.001:return
	var nb=Basis(Quaternion(cur,des))*G.basis
	var p=skel.get_bone_parent(i)
	var pb=gpose(p).basis if p>=0 else Basis.IDENTITY
	skel.set_bone_pose_rotation(i,(pb.inverse()*nb).orthonormalized().get_rotation_quaternion())

func set_gbasis(i,b):
	var p=skel.get_bone_parent(i)
	var pb=gpose(p).basis if p>=0 else Basis.IDENTITY
	skel.set_bone_pose_rotation(i,(pb.inverse()*b).orthonormalized().get_rotation_quaternion())

func rot_global(i,axis,angle):
	set_gbasis(i,Basis(axis,angle)*gpose(i).basis)

func two_bone(a,b,c,target,pole):
	var H=gpose(a).origin
	var l1=(gpose(b).origin-H).length()
	var l2=(gpose(c).origin-gpose(b).origin).length()
	var to=target-H
	var d=clampf(to.length(),absf(l1-l2)+.01,l1+l2-.005)
	var dir=to.normalized()
	var cos_a=clampf((l1*l1+d*d-l2*l2)/(2.*l1*d),-1.,1.)
	var sin_a=sqrt(1.-cos_a*cos_a)
	var perp=(pole-dir*pole.dot(dir)).normalized()
	var knee=H+dir*(cos_a*l1)+perp*(sin_a*l1)
	aim(a,b,knee)
	aim(b,c,H+dir*d)

func ride_ik():
	if not bike_ref or pedal_refs.size()<2:return
	rig.position=Vector3.ZERO
	var seat=bike_ref.to_global(Vector3(0,2.0,.07))
	var hip_w=skel.global_transform*gpose(bones["hips"]).origin
	rig.global_position+=seat-hip_w
	rot_global(bones["spine"],Vector3.RIGHT,.2)
	rot_global(bones["chest"],Vector3.RIGHT,.16)
	rot_global(bones["neck"],Vector3.RIGHT,-.14)
	rot_global(bones["head"],Vector3.RIGHT,-.18)
	var inv=skel.global_transform.affine_inverse()
	var fwd=(inv.basis*(-bike_ref.global_transform.basis.z)).normalized()
	var sidev=Vector3.UP.cross(fwd).normalized()
	for i in 2:
		var s="L" if i==0 else "R"
		var pedal=pedal_refs[i][1]
		var tgt=pedal.global_position+Vector3(0,.20,0)+bike_ref.global_transform.basis.z*.06
		var knee_pole=fwd+Vector3(0,.15,0)+sidev*(.25 if i==0 else -.25)
		two_bone(bones["thigh."+s],bones["shin."+s],bones["foot."+s],inv*tgt,knee_pole)
		set_gbasis(bones["foot."+s],foot_rest[s])
		var grip=bike_ref.to_global(Vector3(.46*(-1 if i==0 else 1),2.02,-.50))
		var gt=inv*(grip+bike_ref.global_transform.basis.z*.04+Vector3(0,.02,0))
		two_bone(bones["upper_arm."+s],bones["forearm."+s],bones["hand."+s],gt,Vector3(0,-.6,.2)+sidev*(.7 if i==0 else -.7))

func shape(mi,name,v):
	var i=mi.find_blend_shape_by_name(name)
	if i>=0:mi.set_blend_shape_value(i,clampf(v,0.,1.))

func face_expr(dt):
	var target=clampf(base_smile*.9+.12*gait+.3*focus,0.,1.)
	sm_cur=lerpf(sm_cur,target,1.-exp(-dt*6.))
	var talk=.16*focus*(.5+.5*sin(clock*9.))
	for mi in face_meshes:
		shape(mi,"smile",sm_cur)
		shape(mi,"open",talk)
		shape(mi,"sad",0.)
	for mi in brow_meshes:
		shape(mi,"up",.6*focus+.15*sm_cur)
		shape(mi,"frown",0.)

func head_extras(dt):
	face_expr(dt)
	var yaw=clampf(head_look,-1.,1.)*.6
	look_yaw=lerpf(look_yaw,yaw,1.-exp(-dt*8.))
	if absf(look_yaw)>.001:
		rot_global(bones["head"],Vector3.UP,look_yaw)
		rot_global(bones["neck"],Vector3.UP,look_yaw*.35)
	blink_t+=dt
	var cyc=fposmod(blink_t,4.3)
	var closed=0.
	if cyc<.2:closed=smoothstep(.0,.05,cyc)*(1.-smoothstep(.09,.17,cyc))
	if closed>.01:
		for s in ["L","R"]:
			rot_global(bones["lid."+s],Vector3.RIGHT,-closed*1.05)

func pose(dt,phase,moving,bike,running=false):
	clock+=dt
	var blend=1.-exp(-dt*(13. if moving else 10.))
	gait=lerpf(gait,1. if moving else 0.,blend)
	running_mix=lerpf(running_mix,1. if moving and running and not bike else 0.,blend)
	head_look=lerpf(head_look,clampf(turn*.6+gaze*.4,-1.,1.),1.-exp(-dt*7.))
	if not player:return
	var want="idle"
	if bike:want="ride"
	elif skiing:want="ski" if moving else "idle"
	elif moving:want="run" if running else "walk"
	if want!=state:play(want,.18)
	for bi in skel.get_bone_count():skel.reset_bone_pose(bi)
	var step=absf(phase-last_phase)
	last_phase=phase
	var length=maxf(player.current_animation_length,.01)
	if state=="idle" or state=="ski":
		player.advance(dt)
	elif state=="ride":
		player.advance(0.)
	else:
		player.advance(step/TAU*length if dt>0. else 0.)
	if bike:ride_ik()
	else:
		rig.position=Vector3.ZERO
		var lean=.05*gait+.30*running_mix+(.28 if state=="ski" else 0.)
		if lean>.001:
			rot_global(bones["spine"],Vector3.RIGHT,lean*.6)
			rot_global(bones["chest"],Vector3.RIGHT,lean*.5)
	head_extras(dt)
