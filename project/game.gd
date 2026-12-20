extends Node3D
const ROOT="res://data/"
const SAVE="user://kizili07.json"
const OLD_SAVE="user://kizili06.json"
const PAPER=Color("fff9e9")
# Параметры «лука» мира. Меняйте здесь, чтобы подкрутить свет.
const LOOK={"sun":.70,"shadow":.55,"ambient":"f6ead8","ambient_energy":.44}
const INK=Color("173f35")
const GOLD=Color("f6c95d")
const STEPS=["press","pond","bank","pond","home"]
const GOALS=["Редакциысь гожтэтэз кут","Ӵӧжлэсь юа, кытын Тютю","Тютюез ты дорысь шедьты","Юртты Тютюлы анаез доры бертыны","Тютю гуртаз бертиз!"]
var world=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"world.json"))
var sites=world.nodes
var hero=Node3D.new()
var cam=Camera3D.new()
var marker=Node3D.new()
var layer=CanvasLayer.new()
var hud=Control.new()
var overlay=Control.new()
var goal_help:Button
var translated_goal=-1
const GOALS_RU=["Забери письмо из редакции","Спроси у утки, где Тютю","Найди Тютю у пруда","Помоги Тютю вернуться к маме","Тютю вернулся домой!"]
var title:Label
var direction:Label
var use:Button
var pos=Vector2(-134,-86)
var near=""
var local_task_button
var local_spot=""
var target="press"
var progress=0
var pages={}
var stage="start"
var yaw=-2.72
var dist=17.0
var elapsed=0.0
const WALK_SPEED=4.8
const RUN_SPEED=12.6
const BIKE_SPEED=18.9
const SKI_SPEED=13.5
var stride=0.0
const Walker=preload("res://walker.gd")
const Hero=preload("res://hero.gd")
const USE_HERO=true
var walker
var completed_tasks={}
var discovered={}
const Search=preload("res://discoveries.gd")
var hunt=Search.new()
var residents=preload("res://residents.gd").new()

func hidden_task(id):
	return id in Search.FINDS and not discovered.has(id)

func clue(id):
	if workbook:
		workbook.hide()
		workbook.queue_free()
		workbook=null
	var info=Search.FINDS[id]
	manual_place=false
	translated_goal=-1
	hunt.wanted=id
	target=info[0]
	modal("hint")
	layout(caption(overlay,info[3]+"   ·   "+sites[target].name,35,GOLD),-500,68,1000,70,.5)
	layout(caption(overlay,"✦   "+info[4],39),-460,195,920,92,.5)
	var text=layout(caption(overlay,info[5],26),-456,300,912,145,.5)
	text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var help=layout(btn(overlay,"Перевод",func():pass),-325,519,290,70,.5)
	help.pressed.connect(func():
		text.text=info[6] if text.text==info[5] else info[5]
		help.text="Удмурт" if text.text==info[6] else "Перевод")
	layout(btn(overlay,"Шедьты",play,true),35,519,290,70,.5)
	layout(caption(overlay,"✦   %d / 6"%discovered.size(),24,GOLD),-200,620,400,60,.5)

var avatar="boy"
var looks={"girl":Walker.defaults("girl"),"boy":Walker.defaults("boy")}
var choices={}
var duckling:Sprite3D
var kitten_path=preload("res://companion_path.gd").new()
var duck_path=preload("res://companion_path.gd").new()
var labels={}
var speed=false
var pad=Vector2.ZERO
var pickup_area:Button
var steering=Vector2.ZERO
var tour=preload("res://opening.gd").new()
var run_button
var materials={}
var test=false
var guest=false
var album_from="play"
var current=1
var pg=1
var zoom=false
var map_from="play"
var timer=0.0
var seen={}
func tex(file):
	if FileAccess.file_exists(ROOT+"Panorama.webp") and file in ["Panorama.png","girl.png","cat.png","frog.png"]:file=file.get_basename()+".webp"
	var im=Image.load_from_file(ROOT+file)
	return ImageTexture.create_from_image(im)
func loc(k):
	return Vector2(sites[k].x,sites[k].z)
func height(p):
	var x=p.x
	var z=p.y
	var h=2+23*exp(-pow((x+154)/85,2)-pow((z+112)/75,2))+17*exp(-pow((x-76)/72,2)-pow((z+166)/56,2))+maxf(0,pow(abs(x)/360,4)+pow(abs(z)/270,4)-.16)*30
	return level_ground(p,h)
# Ровные площадки под болото и ферму: земля плавно выравнивается, чтобы
# камыш, кувшинки, сваи и постройки стояли на земле, а не висели над склоном.
var zones=[]
func level_ground(p,h):
	for zn in zones:
		if zn[0] is String:
			var dz=absf(p.y-zn[1])
			if dz<zn[2]+zn[3] and absf(p.x)<zn[4]:
				var keep_river=smoothstep(6.,13.,absf(p.x-stream(zn[1])))
				h=lerpf(h,preload("res://railway.gd").raw_height(clampf(p.x,-250.,250.),zn[1]),(1.-smoothstep(zn[2],zn[2]+zn[3],dz))*keep_river)
			continue
		var d=p.distance_to(zn[0])
		if d<zn[1]+zn[2]:
			h=lerpf(h,zn[3],1.-smoothstep(zn[1],zn[1]+zn[2],d))
	return h
func flatten_valley(n):
	if zones.is_empty() or n.mesh==null:return
	var arrays=n.mesh.surface_get_arrays(0)
	var verts=arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		var v=verts[i]
		var w=n.global_transform*v
		verts[i]=Vector3(v.x,level_ground(Vector2(w.x,w.z),v.y),v.z)
	arrays[Mesh.ARRAY_VERTEX]=verts
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	n.mesh=m
# Точная высота земли по сетке рельефа (а не по формуле), чтобы ноги и колёса не проваливались.
func ground_y(p):
	var space=get_world_3d().direct_space_state
	var q=PhysicsRayQueryParameters3D.create(Vector3(p.x,400.,p.y),Vector3(p.x,-100.,p.y))
	var r=space.intersect_ray(q)
	if r.is_empty():return height(p)
	return r.position.y
func at(p,up=0.0):
	return Vector3(p.x,height(p)+up,p.y)
func building(k):
	return sites[k].access=="внутрь" or k.begins_with("H")
func extent(k):
	return 10.0 if k in ["press","school","club"] else 6.0
func shape(parent,xyz,size,color,roundness=0):
	var n=MeshInstance3D.new()
	if roundness==0:
		n.mesh=BoxMesh.new()
	elif roundness==1:
		n.mesh=SphereMesh.new()
		n.mesh.radial_segments=12
		n.mesh.rings=6
	else:
		n.mesh=CylinderMesh.new()
		n.mesh.top_radius=0
		n.mesh.radial_segments=9
	n.scale=size*Vector3(1,.5,1) if roundness else size
	if not materials.has(color):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(color)
		mat.roughness=1
		materials[color]=mat
	n.material_override=materials[color]
	parent.add_child(n)
	n.position=xyz
	return n
func bird(k,file):
	var n=Sprite3D.new()
	n.texture=tex(file)
	n.modulate=Color("fff3e1")
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.pixel_size=2.3/n.texture.get_height()
	n.position=at(loc(k)+Vector2(0,2),1.9)
	add_child(n)
	return n
var sun:DirectionalLight3D
var sky_shader
var sky_env:Environment
var village_art=preload("res://village_art.gd").new()
func village_scene(key):
	var path=ROOT+key
	if FileAccess.file_exists(path+".scn"):
		return load(path+".scn").instantiate()
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	var err=doc.append_from_file(path+".glb",state)
	if err!=OK:
		push_error(path+" "+str(err))
		return null
	return doc.generate_scene(state)

func setup_world():
	var model=village_scene("Valley")
	if model==null:return
	add_child(model)
	var fc=loc('farm')
	zones.append([fc,20.,14.,height(fc)])
	for rz in preload('res://railway.gd').zones_for(self):zones.append(rz)
	for wz in preload('res://winter.gd').zones_for(self):zones.append(wz)
	var roads={}
	for edge in world.paths:
		if edge.kind=="path":roads[edge.a+"_"+edge.b]=true
	var road_material=yard_paint("road")
	var facades={}
	for n in model.get_children():
		if String(n.name).begins_with("Forest"):
			var c=n.get_meta("tree_center") if n.has_meta("tree_center") else n.get_aabb().get_center()
			village_art.plant(self,Vector2(c.x,c.z),2,16.)
			n.visible=false
			continue
		if String(n.name)=="Valley":paint_land(n)
		if String(n.name)=="Railway":
			n.visible=false
			continue
		if String(n.name)=="Boat":
			n.visible=false
			continue
		if String(n.name)=="Marsh":
			var box=n.global_transform*n.get_aabb()
			marsh_center=Vector2(box.get_center().x,box.get_center().z)
			marsh_radius=maxf(box.size.x,box.size.z)*.5
			marsh_level=box.position.y+box.size.y
			marsh_size=Vector2(box.size.x,box.size.z)*.5
			marsh_paint=ShaderMaterial.new()
			marsh_paint.shader=preload("res://assets/courtyard/marsh.gdshader")
			marsh_paint.set_shader_parameter("center",marsh_center)
			marsh_paint.set_shader_parameter("radius",marsh_radius)
			water_mats.append(marsh_paint)
			n.material_override=marsh_paint
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue
		if String(n.name) in ["Pond","River"]:
			var water_paint=ShaderMaterial.new()
			water_mats.append(water_paint)
			water_paint.shader=preload("res://assets/courtyard/water.gdshader")
			water_paint.set_shader_parameter("river",String(n.name)=="River")
			water_paint.set_shader_parameter("nest",loc("pond")+Vector2(0,2))
			water_paint.set_shader_parameter("crossing",String(n.name)=="Boat")
			n.material_override=water_paint
		if roads.has(String(n.name)):
			village_art.path_strip(n)
			n.material_override=road_material
		var key=String(n.name).trim_suffix("_roof")
		if key in ["home","club","press","mill","obs","station","farm"]:
			n.visible=false
			continue
		if sites.has(key) and building(key):
			if String(n.name)==key:facades[key]=n
			var timber=yard_paint("timber")
			timber.set_shader_parameter("roof",String(n.name).ends_with("_roof"))
			timber.set_shader_parameter("tone",float(abs(key.hash())%5)/4.)
			timber.set_shader_parameter("boards",village_art.texture("boards"))
			timber.set_shader_parameter("tin",village_art.texture("roof"))
			n.material_override=timber
		if sites.has(n.name) and not building(String(n.name)):
			n.visible=false
	preload("res://yard_details.gd").batch(self,self,"meadow",village_art.verges,.028)
	preload("res://landmarks.gd").marsh(self)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_SKY
	var sky_mat=ShaderMaterial.new()
	sky_mat.shader=preload("res://assets/courtyard/sky.gdshader")
	env.environment.sky=Sky.new()
	env.environment.sky.sky_material=sky_mat
	env.environment.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.environment.background_color=Color("bcdedc")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("fff4df")
	env.environment.ambient_light_energy=.64
	sky_env=env.environment
	sky_shader=sky_mat
	add_child(env)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-34,0)
	sun.light_color=Color("ffefd7")
	sun.light_energy=1.02
	sun.shadow_enabled=not OS.has_feature("web")
	sun.directional_shadow_max_distance=100
	add_child(sun)
	flatten_valley(model.find_child('Valley',false))
	var land_node=model.find_child('Valley',false)
	if land_node is MeshInstance3D:land_node.create_trimesh_collision()
	var rw=preload('res://railway.gd').new()
	rw.name='TrainLine'
	rw.build(self)
	for k in sites:
		var p=loc(k)
		var center=at(p)
		if k in ["H08","H12","H16"]:village_art.cottage(self,facades[k],k,center)
		if k in ["H08","H12","H16"]:
			for side in [-1,1]:
				for z in [-2.25,2.25]:
					var anchor=center+Vector3(side*6.06,3.35,z)
					shape(facades[k],anchor,Vector3(.17,2.95,2.12),"e0cba6")
					shape(facades[k],anchor+Vector3(side*.1,0,0),Vector3(.15,2.52,1.74),"446574")
					shape(facades[k],anchor+Vector3(side*.19,0,0),Vector3(.12,2.64,.11),"f3e5c7")
					shape(facades[k],anchor+Vector3(side*.19,.39,0),Vector3(.12,.13,1.94),"f3e5c7")
					shape(facades[k],anchor+Vector3(side*.11,1.54,0),Vector3(.42,.22,2.48),"f3e5c7")
		if k in ["mill","obs","station","farm"]:preload("res://landmarks.gd").build(self,k,center)
		if building(k) and not k in ["home","club","press","mill","obs","station","farm"]:
			var a=extent(k)
			for side in [-1,1]:
				var front=center+Vector3(0,0,side*(a*.75+.09))
				shape(facades[k],front+Vector3(0,1.8,0),Vector3(2.1,4.4,.18),"764634")
				for x in [-.63,.63]:
					shape(facades[k],front+Vector3(a*x,3.35,0),Vector3(2.6,2.7,.21),"fff9e9")
					shape(facades[k],front+Vector3(a*x,3.35,side*.13),Vector3(2.13,2.2,.1),"407689")
		if sites[k].no!=null:
			var label=Label3D.new()
			label.font=magazine_font
			label.text=("✦ " if k in Workbook.AT else "")+sites[k].name
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.font_size=51
			label.outline_size=6
			label.outline_modulate=INK
			label.pixel_size=.023
			label.position=center+Vector3(0,11 if building(k) else 4.8,0)
			add_child(label)
			labels[k]=label
	village_art.trim(self,facades)
	var rng=RandomNumberGenerator.new()
	rng.seed=206
	for i in 145:
		var p=Vector2(rng.randf_range(-220,121),rng.randf_range(-170,180))
		var free=true
		for k in sites:
			if loc(k).distance_to(p)<14:free=false
		for edge in world.paths:
			for j in 4:
				var a=edge.path[j]
				var b=edge.path[j+1]
				if Geometry2D.get_closest_point_to_segment(p,Vector2(a[0],a[1]),Vector2(b[0],b[1])).distance_to(p)<5:free=false
		if free:
			village_art.plant(self,p,i%4,7.8+1.6*sin(i))
	# Bridge spans and painted railings at the actual crossings.
	for z in [-64,135]:
		var x=stream(z)
		var c=at(Vector2(x,z),.7)
		shape(self,c,Vector3(17,.18,4.35),"a47346")
		for side in [-1,1]:
			shape(self,c+Vector3(0,1.25,side*2.2),Vector3(17,.17,.17),"754634")
			for j in range(-8,9,4):
				shape(self,c+Vector3(j,.65,side*2.2),Vector3(.2,1.35,.2),"754634")
	var prop_rng=RandomNumberGenerator.new()
	prop_rng.seed=71
	for j in 35:
		var a=prop_rng.randf_range(0,TAU)
		var p=Vector2(240,51)+Vector2(40*cos(a),47*sin(a))
		shape(self,at(p,.42),Vector3(1.7,.14,1.65),"45894c",1)
		if j%3==0:shape(self,at(p,.6),Vector3(.68,.4,.68),"fff5d5",1)
	for k in ["press","club","school"]:
		var p=loc(k)
		var face=extent(k)*.75+.27
		for i in [-1,1]:
			for j in range(4):
				var b=Vector2(p.x+i*(2+j*.8),p.y+face+1)
				shape(self,at(b,1.15),Vector3(.12,1.6,.12),"52713b")
				shape(self,at(b,1.95),Vector3(.65,.65,.36),"f4b531",1)
				shape(self,at(b,1.95)+Vector3(0,0,.18),Vector3(.32,.32,.11),"6e401d",1)
	add_child(hero)
	set_walker(avatar)
	add_child(marker)
	var tip=shape(marker,Vector3.ZERO,Vector3(1.7,2,1.7),"ffc132",2)
	tip.rotate_x(PI)
	var mother=bird("pond","duck.png")
	mother.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	mother.position.y-=.24
	duckling=bird("bank","little.png")
	duck_path.setup(duckling,false)
	add_child(cam)
	cam.current=true
	cam.fov=52
	cam.far=800
var magazine_font=FontFile.new()
var body_font=FontFile.new()
const PLACE_NAMES={
  "home": "Коркам",
  "club": "Культурая юрт",
  "school": "Школа но садик",
  "press": "«Кизили» редакция",
  "obs": "Обсерватория",
  "bee": "Мушвозь но бакча",
  "farm": "Ферма",
  "mill": "Вуко",
  "field": "Бусы",
  "meadow": "Возь",
  "station": "Станция",
  "pond": "Ты",
  "marsh": "Нюр",
  "forest": "Зӧк нюлэс",
  "ravine": "Гоп",
  "river": "Шур дур",
  "work": "Уж корка",
  "sport": "Шудон инты",
  "fair": "Базар инты",
  "katya": "Катилэн коркаез",
  "stepa": "Стёпалэн коркаез",
  "host": "Верӟасьлэн коркаез",
  "tree": "Вуж кызьпу",
  "glade": "Кызвозь",
  "bank": "Паллян дур",
  "ridge": "Нюлэсо гурезь",
  "garden": "Огъя бакча",
  "yard": "Пумиськон азбар",
  "south": "Лымшор сюрес",
  "north": "Уйпал выж",
  "bridge": "Лымшор выж",
  "bend": "Возь сюрес",
  "west": "Шундыпуксён пал",
  "east": "Шундыӝужан пал"
}
func _ready():
	if OS.has_feature("web"):
		print("KIZILI_STAGE 86")
		await get_tree().process_frame
	print_material.shader=preload("res://assets/courtyard/print.gdshader")
	for key in PLACE_NAMES:sites[key].name=PLACE_NAMES[key]
	body_font.data=FileAccess.get_file_as_bytes(ROOT+"type/DejaVuSans.ttf")
	magazine_font.data=FileAccess.get_file_as_bytes(ROOT+"type/Brusnika.otf")
	magazine_font.fallbacks=[body_font]
	test="--check" in OS.get_cmdline_user_args() or "--portrait-test" in OS.get_cmdline_user_args()
	guest="--guest" in OS.get_cmdline_user_args()
	var source=SAVE if FileAccess.file_exists(SAVE) else OLD_SAVE
	if not guest and not test and FileAccess.file_exists(source):
		var d=JSON.parse_string(FileAccess.get_file_as_string(source))
		if d is Dictionary:
			restore_progress(d)
	setup_world()
	if OS.has_feature("web"):
		print("KIZILI_STAGE 91")
		await get_tree().process_frame
	start_lane()
	if OS.has_feature("web"):
		print("KIZILI_STAGE 96")
		await get_tree().process_frame
	var paper=CanvasLayer.new()
	paper.layer=0
	add_child(paper)
	var sheet=ColorRect.new()
	sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
	paper.add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pigment=ShaderMaterial.new()
	pigment.shader=preload("res://assets/courtyard/paper.gdshader")
	sheet.material=pigment
	add_child(layer)
	for c in [hud,overlay]:
		layer.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(tour)
	tour.setup(self)
	setup_hud()
	lane_ui()
	setup_grid()
	add_child(hunt)
	hunt.build(self)
	preload('res://winter.gd').new().build(self)
	preload('res://lamps.gd').new().build(self)
	village_art.woods(self)
	village_art.canopy(self)
	add_child(residents)
	residents.build(self)
	preload('res://life.gd').new().build(self)
	update_world(0)
	tour.guidebook()
	if OS.has_feature("web"):print("KIZILI_READY")
	if not test:
		var veil=ColorRect.new()
		veil.color=PAPER
		veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(veil)
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var fade=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fade.tween_property(veil,"modulate:a",0.,.85)
		fade.tween_callback(veil.queue_free)
	if test and "--check" in OS.get_cmdline_user_args():call_deferred("check_game")
var player_name=""
func set_player_name(value):
	player_name=value.strip_escapes().strip_edges().left(16)
	save_game()

func restore_progress(d):
	player_name=str(d.get("player_name","")).strip_escapes().strip_edges().left(16)
	tour.earned=d.get("yard_star",false)
	tour.welcomed=d.get("welcomed",false)
	progress=clampi(int(d.step),0,4)
	pages=d.pages
	pos=Vector2(d.x,d.z)
	seen=d.get("seen",{})
	album=d.get("album",{})
	var outfits=d.get("looks",{})
	if outfits is Dictionary:
		for id in looks:looks[id]=Walker.restore(id,outfits.get(id,[]))
	if d.get("tasks") is Dictionary:completed_tasks=d.tasks
	for key in Search.FINDS:
		if completed_tasks.has(key) or (d.get("discoveries") is Dictionary and d.discoveries.get(key,false)):discovered[key]=true
	mute=d.get("mute",false)
	avatar="girl" if d.get("avatar")=="girl" else "boy"
	parked=Vector2(d.get("bike_x",-130),d.get("bike_z",-85))
	target=STEPS[progress]
	var dest=d.get("target","")
	var mission=d.get("wanted","")
	manual_place=false
	hunt.wanted=""
	if dest in sites and dest in Workbook.AT and (mission=="" or mission in Workbook.AT[dest]):
		target=dest
		hunt.wanted=mission
		manual_place=d.get("manual",false)

func save_game():
	if test or guest:return
	write_progress(SAVE)

func write_progress(path):
	var f=FileAccess.open(path,FileAccess.WRITE)
	if not f:return
	var data={"yard_star":tour.earned,"welcomed":tour.welcomed,"discoveries":discovered,"tasks":completed_tasks,"avatar":avatar,"looks":looks,"step":progress,"pages":pages,"x":pos.x,"z":pos.y,"seen":seen,"album":album,"mute":mute,"bike_x":pos.x if riding else parked.x,"bike_z":pos.y if riding else parked.y}
	data.player_name=player_name
	data.target=target
	data.manual=manual_place
	data.wanted=hunt.wanted
	f.store_string(JSON.stringify(data))
	f.close()

func layout(c,x,y,w,h,ax=0.0,ay=0.0):
	c.anchor_left=ax
	c.anchor_right=ax
	c.anchor_top=ay
	c.anchor_bottom=ay
	c.offset_left=x
	c.offset_top=y
	c.offset_right=x+w
	c.offset_bottom=y+h
	return c
func rect(parent,col):
	var r=ColorRect.new()
	parent.add_child(r)
	r.color=col
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return r
func caption(parent,s,sz=22,col=PAPER):
	var l=Label.new()
	parent.add_child(l)
	l.text=s
	l.add_theme_font_override("font",magazine_font if sz>=22 else body_font)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color",col)
	l.add_theme_font_size_override("font_size",roundi(sz*1.48) if sz>=22 else sz+4)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l
func btn(parent,s,cb,gold=false):
	var b=Button.new()
	parent.add_child(b)
	b.text=s
	b.add_theme_font_override("font",magazine_font)
	b.focus_mode=Control.FOCUS_NONE
	b.custom_minimum_size=Vector2(48,48)
	b.add_theme_font_size_override("font_size",34)
	for mode in ["normal","hover","pressed","disabled"]:
		var st=StyleBoxFlat.new()
		st.bg_color=GOLD if gold else PAPER
		if mode=="hover":st.bg_color=Color("ffdc86")
		if mode=="pressed":st.bg_color=Color("c3dca5")
		if mode=="disabled":st.bg_color=Color("7d9887")
		st.set_corner_radius_all(14)
		b.add_theme_stylebox_override(mode,st)
	for c in ["font_color","font_hover_color","font_pressed_color","font_disabled_color"]:b.add_theme_color_override(c,INK)
	b.pressed.connect(cb)
	return b
var print_material=ShaderMaterial.new()
func pic(parent,file):
	var t=TextureRect.new()
	parent.add_child(t)
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if file.begins_with("pages/") and not FileAccess.file_exists(ROOT+file):
		web_page(t,current,pg)
	else:t.texture=tex(file)
	if file.ends_with(".png") and file!="logo.png":t.material=print_material
	t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return t
var interior
func modal(s):
	if is_instance_valid(interior):
		cam.transform=interior.old_camera
		interior.hide()
		interior.queue_free()
		interior=null
	if tour.quiet:tour.photo()
	touches.clear()
	tour.stick.reset()
	steering=Vector2.ZERO
	if tour.expanded:tour.toggle()
	drag_button=0
	orbit_delta=Vector2.ZERO
	zoom_target=-1.
	if fitting_turn and fitting_turn.is_valid():fitting_turn.kill()
	for c in overlay.get_children():
		overlay.remove_child(c)
		c.queue_free()
	stage=s
	if sounds.has("orchard"):sounds.orchard.stream_paused=s!="play"
	pad=Vector2.ZERO
	hud.visible=s=="play"
	overlay.visible=not hud.visible
	if overlay.visible and s!="izba":rect(overlay,INK)
func set_walker(id):
	avatar=id
	if walker:
		hero.remove_child(walker)
		walker.queue_free()
	walker=(Hero if USE_HERO else Walker).new().build(id=="girl",looks[id])
	hero.add_child(walker)
	walker.pose(0.,stride,false,riding)

func select_walker(id):
	if avatar!=id:
		set_walker(id)
		save_game()
	for key in choices:
		var active=key==avatar
		choices[key].get_node("Name").text=("✓  " if active else "")+("Нылаш" if key=="girl" else "Пияш")
		var style=choices[key].get_theme_stylebox("disabled").duplicate()
		style.bg_color=Color("f9dfa1") if active else Color("f5e8c8")
		style.set_border_width_all(3 if active else 1)
		style.border_color=Color("a95231") if active else Color("e4c990")
		choices[key].add_theme_stylebox_override("normal",style)

func portrait(id,x):
	var card=layout(btn(overlay,"",select_walker.bind(id)),x,-164,239,264,0,.5)
	var label=layout(caption(card,"",23,INK),0,212,239,44)
	label.name="Name"
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_theme_constant_override("outline_size",0)
	choices[id]=card
	var vp=preview_world(card,231,217)
	var model=(Hero if USE_HERO else Walker).new().build(id=="girl",looks[id])
	vp.add_child(model)
	card.set_meta("portrait",model)
	model.rotation.y=PI+(.22 if id=="girl" else -.22)

func preview_world(card,w,h):
	var frame=SubViewportContainer.new()
	card.add_child(frame)
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.stretch=true
	layout(frame,(card.size.x-w)*.5,0,w,h)
	var vp=SubViewport.new()
	vp.own_world_3d=true
	vp.transparent_bg=true
	vp.msaa_3d=Viewport.MSAA_DISABLED if OS.has_feature("web") else Viewport.MSAA_4X
	frame.add_child(vp)
	var view=Camera3D.new()
	vp.add_child(view)
	view.position=Vector3(0,1.71,6)
	view.look_at(Vector3(0,1.46,0))
	view.projection=Camera3D.PROJECTION_ORTHOGONAL
	view.size=3.47
	view.environment=Environment.new()
	view.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	view.environment.ambient_light_color=Color("fcefe5")
	view.environment.ambient_light_energy=.82
	var light=DirectionalLight3D.new()
	vp.add_child(light)
	light.rotation_degrees=Vector3(-36,-32,0)
	light.light_energy=.55
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE

	return vp

var draft=[]
var fitting_view
var fitting_model
var fitting_turn:Tween
var fitting_target=PI+.19
var fitting_angle=PI+.19
var fields={}
var swatches={}

func update_fit():
	if is_instance_valid(fitting_model):
		fitting_view.remove_child(fitting_model)
		fitting_model.queue_free()
	fitting_model=(Hero if USE_HERO else Walker).new().build(avatar=="girl",draft)
	fitting_view.add_child(fitting_model)
	fitting_model.rotation.y=fitting_angle
	fitting_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	for key in fields:
		fields[key].text=[Walker.CUTS if avatar=="girl" else Walker.CUTS_BOY,[],Walker.HATS,Walker.OUTFITS if avatar=="girl" else Walker.OUTFITS_BOY][key][draft[key]]
	for key in swatches:
		for i in swatches[key].size():
			var b=swatches[key][i]
			b.text="✓" if draft[key]==i else ""

func change_fit(key,step):
	var limit=5 if key==3 and tour.stars()<3 else Walker.LIMITS[key]
	draft[key]=posmod(draft[key]+step,limit)
	update_fit()

func tint_fit(key,i):
	draft[key]=i
	update_fit()

func rotate_fit(step):
	fitting_target+=step*PI/4.
	if fitting_turn and fitting_turn.is_valid():fitting_turn.kill()
	fitting_turn=create_tween()
	fitting_turn.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fitting_turn.tween_method(show_angle,fitting_angle,fitting_target,.36)

func show_angle(angle):
	fitting_angle=angle
	fitting_model.rotation.y=fitting_angle
	fitting_view.render_target_update_mode=SubViewport.UPDATE_ONCE

func apply_fit():
	looks[avatar]=draft.duplicate()
	set_walker(avatar)
	intro()


func reset_fit():
	draft=Walker.defaults(avatar)
	update_fit()

func fitting():
	modal("fitting")
	draft=looks[avatar].duplicate()
	fields.clear()
	swatches.clear()
	fitting_angle=PI+.19
	fitting_target=fitting_angle
	var art=pic(overlay,"Panorama.png")
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout(rect(overlay,Color("153c32fa")),-454,-312,908,624,.5,.5)
	layout(caption(overlay,"Дӥськут быръён",32,GOLD),-425,-304,850,64,.5,.5)
	var panel=Panel.new()
	overlay.add_child(panel)
	layout(panel,-423,-225,351,434,.5,.5)
	var paper=StyleBoxFlat.new()
	paper.bg_color=PAPER
	paper.set_corner_radius_all(18)
	panel.add_theme_stylebox_override("panel",paper)
	fitting_view=preview_world(panel,351,372)
	fitting_model=null
	layout(btn(panel,"←",rotate_fit.bind(-1),true),22,369,68,49)
	layout(caption(panel,"Берыкты",18,INK),92,369,167,49)
	layout(btn(panel,"→",rotate_fit.bind(1),true),261,369,68,49)
	for key in 5:
		var y=-232+key*90
		layout(caption(overlay,["Йырси","Йырсилэн буёлэз","Йыркышет","Дӥськут","Дӥськутлэн буёлэз"][key],18,GOLD),-34,y,446,31,.5,.5)
		if key in [1,4]:
			var colors=Walker.HAIR if key==1 else Walker.FABRIC
			swatches[key]=[]
			for i in colors.size():
				var b=layout(btn(overlay,"",tint_fit.bind(key,i)),-29+i*74,y+33,64,49,.5,.5)
				var col=Color(colors[i])
				b.tooltip_text=(["Пеймыт курень","Курень","Гордин","Нап-курень","Югыт","Сьӧд"] if key==1 else ["Вожлыз","Горд","Лыз","Лёмзьы","Вож","Ӵуж"])[i]
				for mode in ["normal","hover","pressed"]:
					var st=StyleBoxFlat.new()
					st.bg_color=col
					st.set_border_width_all(3 if mode=="hover" else 1)
					st.border_color=PAPER
					st.set_corner_radius_all(13)
					b.add_theme_stylebox_override(mode,st)
				for prop in ["font_color","font_hover_color","font_pressed_color"]:
					b.add_theme_color_override(prop,INK if col.get_luminance()>.47 else PAPER)
				swatches[key].append(b)
		else:
			layout(btn(overlay,"‹",change_fit.bind(key,-1)),-29,y+33,61,49,.5,.5)
			fields[key]=layout(caption(overlay,"",21),33,y+33,311,49,.5,.5)
			layout(btn(overlay,"›",change_fit.bind(key,1)),345,y+33,60,49,.5,.5)
	layout(btn(overlay,"Берлань",intro),-423,233,200,56,.5,.5)
	layout(btn(overlay,"Нырысетӥез вылтус",reset_fit),-208,233,342,56,.5,.5)
	layout(btn(overlay,"Возьы",apply_fit,true),150,233,255,56,.5,.5)
	update_fit()

func cover_button(text,cb,x,y,w,h,tint,fg):
	var b=layout(btn(overlay,text,cb),x,y,w,h,0,.5)
	for state in ["normal","hover","pressed"]:
		var shape_style=StyleBoxFlat.new()
		shape_style.bg_color=tint.lightened(.11) if state=="hover" else tint.darkened(.09) if state=="pressed" else tint
		shape_style.set_corner_radius_all(20)
		shape_style.shadow_size=3
		shape_style.shadow_color=Color("57331a36")
		shape_style.shadow_offset=Vector2(0,2)
		b.add_theme_stylebox_override(state,shape_style)
	for k in ["font_color","font_hover_color","font_pressed_color"]:b.add_theme_color_override(k,fg)
	b.add_theme_font_size_override("font_size",34)
	return b

func intro():
	tour.active=false
	if tour.pin:tour.pin.visible=false
	save_game()
	modal("start")
	var art=pic(overlay,"Panorama.png")
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	choices.clear()
	var cover=preload("res://cover.gd").new()
	overlay.add_child(cover)
	cover.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout(cover,46,-327,552,654,0,.5)
	layout(pic(overlay,"logo.png"),163,-311,318,82,0,.5)
	layout(caption(overlay,"Кизили-гурт  ·  0.8",36,Color("97442b")),92,-228,460,55,0,.5)
	portrait("girl",75)
	portrait("boy",330)
	select_walker(avatar)
	var field=LineEdit.new()
	field.name="HeroName"
	field.max_length=16
	field.placeholder_text="Ним"
	field.text=player_name
	field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_font_override("font",body_font)
	field.add_theme_font_size_override("font_size",23)
	var paper=StyleBoxFlat.new()
	paper.bg_color=Color("fff9e6")
	paper.border_color=Color("ad7443")
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(18)
	field.add_theme_stylebox_override("normal",paper)
	for key in ["font_color","caret_color","font_placeholder_color"]:field.add_theme_color_override(key,INK)
	overlay.add_child(field)
	layout(field,75,111,239,51,0,.5)
	field.text_changed.connect(set_player_name)
	field.text_submitted.connect(func(_value):field.release_focus())
	cover_button("Дӥськутэз вошты",fitting,330,111,239,51,Color("f1d69d"),INK).add_theme_font_size_override("font_size",26)
	cover_button("Азьлань" if seen.size()>1 else "Гуртэ",tour.start,75,177,239,60,Color("226453"),PAPER)
	cover_button("Азбарам",tour.welcome,330,177,239,60,Color("226453"),PAPER)
	cover_button("Журналлэн ужъёсыз",open_tasks.bind("start"),75,250,239,53,Color("b54a30"),PAPER)
	cover_button("Лыдӟиськонни",func(): library("start"),330,250,239,53,Color("b54a30"),PAPER)
func restart_lane():
	pos=Vector2(-134,-86)
	parked=Vector2(-130,-83)
	riding=false
	next_goal()
	manual_blend=0.
	orbit_pitch=-1.
	yaw=-.12
	hero.rotation.y=PI+yaw
	dist=20.0
	last_goal=""
	play()
var manual_place=false
var suggested=[]
var friend_time=0.
var friend_stride=0.

func choose_place(key):
	manual_place=true
	hunt.wanted=""
	suggested=[]
	target=key
	translated_goal=-1
	last_goal=""
	play()

func next_goal():
	manual_place=false
	hunt.wanted=""
	suggested=[]
	translated_goal=-1
	last_goal=""
	target=STEPS[progress]
	if progress<4:return
	var best=INF
	for key in Workbook.AT:
		if key not in sites:continue
		var distance=pos.distance_to(loc(key))
		if distance>=best:continue
		for id in Workbook.AT[key]:
			if id in completed_tasks:continue
			best=distance
			target=key
			hunt.wanted=id
			break

func refresh_goal():
	if not manual_place and (hunt.wanted in completed_tasks or hunt.wanted==""):
		next_goal()
	suggested=[]
	for item in Workbook.ITEMS:
		if item[0]==hunt.wanted:
			suggested=item
			break

func play():
	refresh_goal()
	for key in Workbook.AT:
		if labels.has(key):labels[key].text=task_badge(key)+sites[key].name
	modal("play")
	if not sounds.orchard.playing:sound("orchard")
	update_world(0)
func setup_hud():
	pickup_area=btn(hud,"",take_encounter)
	pickup_area.modulate.a=0.
	pickup_area.visible=false
	hud.move_child(pickup_area,0)
	layout(rect(hud,Color("133f34ec")),-281,16,562,86,.5)
	goal_help=layout(btn(hud,"Перевод",func():translated_goal=-1 if translated_goal==progress else progress),289,19,143,74,.5)
	title=layout(caption(hud,"",21),-272,19,544,38,.5)
	title.add_theme_font_size_override("font_size",27)
	direction=layout(caption(hud,"",21,GOLD),-272,56,544,36,.5)
	for pair in [["Интыос",places],["Ужъёс",open_tasks.bind("play")],["Меню",intro],["◉",tour.photo]]:
		var tool=layout(btn(hud,pair[0],pair[1]),21,108+tour.tools.size()*69,198,62)
		tool.visible=false
		tour.tools.append(tool)
	use=layout(btn(hud,"",interact,true),-215,-86,430,68,.5,1)
	use.add_theme_font_size_override("font_size",43)
	run_button=layout(btn(hud,"Бызьылыны",func():pass),-209,-115,190,96,1,1)
	run_button.tooltip_text="Мыныны · Shift"
	run_button.pressed.connect(func():speed=not speed;run_button.text="Ветлы" if speed else "Бызьылыны")
	local_task_button=layout(btn(hud,"",local_tasks,true),-252,-158,504,60,.5,1)
	local_task_button.add_theme_font_size_override("font_size",38)
	local_task_button.visible=false
func issue_path(i):
	return "user://kizili-2026-%d.zip"%i

func local_issue(i):
	# редактор/ПК: выпуски лежат рядом с проектом (../issue-N.zip)
	if OS.has_feature("web"):return ""
	var p=ProjectSettings.globalize_path("res://").path_join("../issue-%d.zip"%i).simplify_path()
	return p if FileAccess.file_exists(p) else ""

func issue_image(i,n):
	var book=ZIPReader.new()
	var src=local_issue(i)
	if src=="":src=issue_path(i)
	if book.open(src)!=OK:return null
	var bytes=book.read_file("data/pages/%d-%d.jpg"%[i,n])
	book.close()
	var im=Image.new()
	if bytes.is_empty() or im.load_jpg_from_buffer(bytes)!=OK:return null
	return ImageTexture.create_from_image(im)

func web_page(t,i,n):
	var cached=issue_image(i,n) if (local_issue(i)!="" or FileAccess.file_exists(issue_path(i))) else null
	if cached:
		t.texture=cached
		return
	if not OS.has_feature("web"):
		layout(caption(overlay,"№ %d: файл issue-%d.zip не найден рядом с проектом"%[i,i],26,GOLD),-420,-30,840,60,.5,.5)
		return
	var status=layout(caption(overlay,"№ %d   …"%i,32,GOLD),-250,-40,500,80,.5,.5)
	var request=HTTPRequest.new()
	t.add_child(request)
	request.timeout=60.
	var url=str(JavaScriptBridge.get_interface("document").baseURI).split("#")[0].split("?")[0].get_base_dir()+"/issue-%d.zip"%i
	request.request_completed.connect(func(result,code,_headers,bytes):
		if result==HTTPRequest.RESULT_SUCCESS and code==200:
			var f=FileAccess.open(issue_path(i),FileAccess.WRITE)
			if f:
				f.store_buffer(bytes)
				f.close()
				t.texture=issue_image(i,n)
		status.queue_free()
		if not t.texture:layout(btn(overlay,"Выльысь ↻",read.bind(i,n),true),-135,-30,270,60,.5,.5))
	if request.request(url)!=OK:
		status.queue_free()
		layout(btn(overlay,"Выльысь ↻",read.bind(i,n),true),-135,-30,270,60,.5,.5)

func library(origin):
	album_from=origin
	modal("shelf")
	layout(caption(overlay,"Коркан лыдӟиськонни   •   2026",34),-420,22,840,58,.5)
	layout(btn(overlay,"Берлань",back),22,22,124,50)
	layout(btn(overlay,"Ужъёс",open_tasks.bind("shelf"),true),-182,22,160,50,1)
	for i in range(1,11):
		var x=-488+((i-1)%5)*202
		var y=99+int((i-1)/5)*286
		layout(pic(overlay,"covers/issue_2026_%02d.jpg"%i),x,y,168,216,.5)
		var page=clampi(int(pages.get(str(i),1)),1,20)
		var b=layout(btn(overlay,"№ %d   ·   %d-тӥ бам"%[i,page],func():read(i,page)) ,x-4,y+222,176,49,.5)
		var over=layout(btn(overlay,"",func():read(i,page)),x,y,168,216,.5)
		over.modulate.a=0
func read(i,n):
	current=i
	pg=clampi(n,1,20)
	if not showing_source:
		pages[str(i)]=pg
		save_game()
	modal("read")
	layout(btn(overlay,"Берлань" if showing_source else "Ӝажы вылэ",back),16,16,205,58)
	layout(caption(overlay,"№ %d   •   %d-тӥ бам"%[i,pg],24),-180,12,360,56,.5)
	layout(btn(overlay,"−   Пичияты" if zoom else "+   Бадӟыматы",func():zoom=not zoom;read(current,pg)), -239,16,222,58,1)
	layout(btn(overlay,"←",func():read(current,pg-1)) ,20,-35,74,70,0,.5).disabled=pg==1
	layout(btn(overlay,"→",func():read(current,pg+1)) ,-94,-35,74,70,1,.5).disabled=pg==20
	var scroll=ScrollContainer.new()
	overlay.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_top=78
	scroll.offset_bottom=-10
	scroll.offset_left=106
	scroll.offset_right=-106
	var t=pic(scroll,"pages/%d-%d.jpg"%[i,pg])
	t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	t.size_flags_vertical=Control.SIZE_EXPAND_FILL
	if zoom:t.custom_minimum_size=Vector2(1030,1430)
	if not showing_source:
		for item in Workbook.ITEMS:
			if Workbook.on_page(item,i,pg):
				layout(btn(overlay,"Ужъёс",open_tasks.bind("read"),true),184,16,148,52)
				break
func places():
	modal("places")
	layout(btn(overlay,"Берлань",back),20,20,126,54)
	layout(caption(overlay,"Кытчы мыном?",34),-360,20,720,54,.5)
	layout(caption(overlay,"✦  Ужъёс вань     ☆  Быдтэмын     ✓  Татын вал     Интыез бырйы.",20,GOLD),-500,74,1000,40,.5)
	var i=0
	for k in sites:
		if sites[k].no==null:continue
		var b=layout(btn(overlay,task_badge(k)+("✓ " if seen.has(k) else "")+sites[k].name,choose_place.bind(k),k==target),-590+int(i/9)*298,120+(i%9)*65,282,56,.5)
		var width=magazine_font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,35).x
		b.add_theme_font_size_override("font_size",mini(35,int(35.*259./maxf(1.,width))))
		i+=1
func task_host(k):
	if k in Workbook.HOSTS:return Workbook.HOSTS[k]
	return sites[k].name

func left_at(k):
	var count=0
	for id in Workbook.AT[k]:
		if not completed_tasks.has(id):count+=1
	return count

func task_badge(k):
	if not k in Workbook.AT:return ""
	return "✦ " if left_at(k)>0 else "☆ "

func local_tasks():
	if stage!="play" or local_spot=="":return
	if local_spot=="apple":apple_garden()
	else:open_tasks("play",local_spot)

func apple_garden():
	open_tasks("play","apple")
	workbook.open(workbook.filtered[0])

func show_local_tasks(k):
	local_spot=k
	local_task_button.visible=k!=""
	if k=="" :return
	var n=left_at(k)
	var action="Ужъёс · %d"%n if n else "Выльысь"
	local_task_button.text="✦  "+task_host(k)+"   ·   "+action

func card(k):
	if building(k):
		modal("izba")
		interior=preload("res://izba.gd").new()
		add_child(interior)
		interior.build(self,k)
		interior.enter(self,k)
		return
	modal("card")
	layout(caption(overlay,sites[k].name,39),-530,67,1060,65,.5)
	if k=="home" or k=="club":
		layout(pic(overlay,"room.png" if k=="home" else "covers/issue_2026_07.jpg"),-220,202,190,258,.5)
		layout(pic(overlay,"little.png" if progress==4 else "logo.png"),20,232,210,185,.5)
		layout(btn(overlay,"Лыдӟиськонниез усьты",func():library("card"),true),-190,475,380,58,.5)
	elif k in Workbook.AT:
		label_tasks(k)
	else:
		layout(pic(overlay,"Panorama.png"),-255,223,510,308,.5)
	if k in Workbook.AT:
		layout(btn(overlay,"✦  Ужъёс",open_tasks.bind("play",k),true),-190,538,380,55,.5)
	layout(btn(overlay,"Ульчае пот",play),-190,601,380,58,.5)
func label_tasks(k):
	var y=132
	for item in Workbook.ITEMS:
		if item[0] in Workbook.AT[k]:
			var line=("✓  " if completed_tasks.has(item[0]) else "✦  ")+item[3]
			layout(caption(overlay,line,24),-470,y,940,46,.5)
			layout(caption(overlay,Workbook.source(item),18,GOLD),-470,y+43,940,38,.5)
			y+=77

func interact():
	if found>=0:
		collect(found)
		return
	if near=="":return
	if progress<4 and near==STEPS[progress]:
		progress+=1
		next_goal()
		save_game()
		modal("quest")
		var story=["","Редакциысь гожтэт","Ты дорын","Тютю!","Ваньзы ӵош!"]
		var line=["","Тютю ышиз. Ты дорысь мумы ӵӧжез шедьты.","Тютю ты ортчы пылаз. Тыез котырты.","Юртты Тютюлы анаез но атаез доры бертыны.","Тютю гуртаз бертиз. Тау тыныд!"]
		layout(caption(overlay,story[progress],40),-500,65,1000,64,.5)
		layout(pic(overlay,"duck.png" if progress==2 else "little.png"),-155,160,310,244,.5)
		translation_line(line[progress],["","Тютю потерялся. Найди маму-утку у пруда.","Тютю на другом берегу. Обойди пруд.","Помоги Тютю вернуться к маме и папе.","Тютю вернулся домой. Спасибо!"][progress],420)
		layout(caption(overlay,"«Кизили», 2026  ·  № 7  ·  7-тӥ бам",19,GOLD),-420,488,840,40,.5)
		layout(btn(overlay,"Азьлань",play,true),-346,563,326,60,.5)
		layout(btn(overlay,"Азьпалын ужъёс",open_tasks.bind("play",near)),20,563,326,60,.5)
		if progress==4:
			layout(btn(overlay,"Бамез усьты",func():album_from="play";read(7,7)),-170,640,340,52,.5)
	else:card(near)
func back():
	match stage:
		"guidebook":intro()
		"fitting":intro()
		"start":play()
		"tasks":workbook.go_back()
		"read":
			zoom=false
			if showing_source:
				showing_source=false
				stage="tasks"
				workbook.visible=true
				overlay.visible=false
			else:library(album_from)
		"shelf":
			if album_from=="start":intro()
			elif album_from=="card":card(near)
			else:play()
		"play":save_game();intro()
		_:play()
func _unhandled_input(e):
	if stage=="guidebook" and e is InputEventKey and e.pressed and e.keycode in [KEY_ENTER,KEY_SPACE]:
		intro()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE and tour.quiet:tour.photo()
		elif e.keycode==KEY_ESCAPE:back()
		elif stage=="play":
			if tour.active:return
			if e.physical_keycode==KEY_T:local_tasks()
			if e.physical_keycode==KEY_H:hunt.activate()
			if e.physical_keycode==KEY_R:residents.talk()
			if e.physical_keycode==KEY_F:interact()
			if e.physical_keycode==KEY_B:toggle_bike()
			if e.physical_keycode==KEY_V:
				orbit_pitch=.16
				zoom_target=7.
				yaw=wrapf(yaw+1.2,-PI,PI)
			if e.physical_keycode==KEY_N:
				orbit_pitch=.12
				zoom_target=2.6
				yaw=wrapf(yaw+PI,-PI,PI)
			if e.physical_keycode==KEY_J:notebook()
			if e.physical_keycode==KEY_M:places()
		elif stage=="read":
			if e.keycode==KEY_LEFT and pg>1:read(current,pg-1)
			if e.keycode==KEY_RIGHT and pg<20:read(current,pg+1)

# Begin only over scenery. Once a drag starts, crossing a HUD button is harmless.
var drag_button=0
var manual_blend=0.
var orbit_pitch=-1.
var zoom_target=-1.
var orbit_delta=Vector2.ZERO

var touches={}
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:save_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		pad=Vector2.ZERO
		tour.stick.reset()
		steering=Vector2.ZERO
		touches.clear()
		drag_button=0
		if not test and stage=="play":save_game()

func _input(e):
	if stage=="izba" and interior.stick.handle(e):
		get_viewport().set_input_as_handled()
		return
	if stage=="play" and not tour.quiet and tour.stick.handle(e):
		pad=tour.stick.value
		get_viewport().set_input_as_handled()
		return
	if e is InputEventScreenTouch and not e.pressed:touches.erase(e.index)
	if stage=="play" and e is InputEventScreenDrag and touches.has(e.index):
		if touches.size()==2:
			var other=touches.values()[1] if touches.keys()[0]==e.index else touches.values()[0]
			var before=touches[e.index].distance_to(other)
			var after=e.position.distance_to(other)
			if minf(before,after)>20:set_zoom(before/after)
		else:orbit_delta+=e.relative
		touches[e.index]=e.position
		get_viewport().set_input_as_handled()
		return
	if stage=="play" and e is InputEventScreenTouch and e.pressed:
		if tour.quiet and tour.restore.get_global_rect().has_point(e.position):return
		# Match drawing order. The transparent world target is behind every HUD button.
		for i in range(hud.get_child_count()-1,-1,-1):
			var c=hud.get_child(i)
			if c is BaseButton and c.is_visible_in_tree() and c.get_global_rect().has_point(e.position):
				get_viewport().set_input_as_handled()
				if not c.disabled:c.pressed.emit()
				return
		touches[e.index]=e.position
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouse and e.device==InputEvent.DEVICE_ID_EMULATION:return
	if e is InputEventMouseButton and not e.pressed and e.button_index==drag_button:
		drag_button=0
	if stage!="play":return
	if e is InputEventMouseMotion and drag_button!=0:
		if e.button_mask & (1 << (drag_button-1)):
			orbit_delta+=e.screen_relative if e.screen_relative!=Vector2.ZERO else e.relative
			get_viewport().set_input_as_handled()
		else:drag_button=0
		return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for c in hud.get_children():
			if c is BaseButton and c.is_visible_in_tree() and c.get_global_rect().has_point(e.position):return
	var hovered=get_viewport().gui_get_hovered_control()
	if hovered is BaseButton:return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
			drag_button=e.button_index
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var amount=maxf(e.factor,.05)*(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			set_zoom(exp(amount*.115))
		else:return
		get_viewport().set_input_as_handled()
	elif e is InputEventMagnifyGesture:
		set_zoom(1./maxf(.1,e.factor))
	elif e is InputEventPanGesture:
		set_zoom(exp(clampf(e.delta.y*.045,-1.,1.)))

func set_zoom(factor):
	zoom_target=clampf((dist if zoom_target<0. else zoom_target)*factor,5.,52.)

var dev_cam_t=0.
func dev_cam(dt):
	# отладка: камера из файла tools/cam.txt (yaw pitch dist); без файла ничего не делает
	dev_cam_t-=dt
	if dev_cam_t>0. or OS.has_feature("web"):return
	dev_cam_t=.4
	var p="/Users/dariashiliaeva/Documents/Kizili-gurt/tools/cam.txt"
	if not FileAccess.file_exists(p):return
	var parts=FileAccess.get_file_as_string(p).strip_edges().split(" ")
	if parts.size()<3:return
	yaw=float(parts[0]);orbit_pitch=float(parts[1]);dist=float(parts[2]);zoom_target=-1.

func orbit(dt):
	dev_cam(dt)
	var blend=1.-exp(-9.5*dt)
	if zoom_target>=0.:
		dist=lerpf(dist,zoom_target,blend)
		if abs(dist-zoom_target)<.01:
			dist=zoom_target
			zoom_target=-1.
	if orbit_delta.length_squared()>.001:
		if orbit_pitch<0.:orbit_pitch=clampf(-cam.rotation.x,.09,1.34)
		var d=orbit_delta*blend
		orbit_delta-=d
		yaw=wrapf(yaw-d.x*.0042,-PI,PI)
		orbit_pitch=clampf(orbit_pitch+d.y*.0036,.09,1.34)

func stream(z):return 155+11*sin(z/39)
func can_walk(p):
	if abs(p.x)>350 or p.y>228 or p.y<-262:return false
	if wade_depth(p)>-.35 or marsh_wet(p)>0.:return false
	for k in sites:
		if not building(k):continue
		var a=extent(k)
		var off=(p-loc(k)).abs()
		if off.x<a+.55 and off.y<a*.75+.55:return false
	return true
var grid=AStarGrid2D.new()
var route=PackedVector2Array()
var last_goal=""
var route_start=Vector2(900,900)
var route_clock=0.
var trails=[]
func cell(p):
	return Vector2i((p/2).round())
func setup_grid():
	grid.region=Rect2i(-175,-114,351,229)
	grid.cell_size=Vector2(2,2)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for z in range(-114,115):
		for x in range(-175,176):
			var p=Vector2(2*x,2*z)
			if water(p) or marsh_wet(p)>0.:grid.set_point_solid(Vector2i(x,z))
	for k in sites:
		if not building(k):continue
		var c=cell(loc(k))
		var a=extent(k)
		for j in range(-6,7):
			for i in range(-7,8):
				var u=c+Vector2i(i,j)
				var d=(Vector2(u)*2-loc(k)).abs()
				if d.x<a+1.6 and d.y<a*.75+1.6:grid.set_point_solid(u)
	for x in range(-78,49):
		for z in range(-50,30):
			grid.set_point_weight_scale(Vector2i(x,z),3.0)
	for i in range(lane.size()-1):
		var a=Vector2(lane[i][0],lane[i][1])
		var b=Vector2(lane[i+1][0],lane[i+1][1])
		for j in 60:
			var c=cell(a.lerp(b,j/60.0))
			grid.set_point_weight_scale(c,1.0)
			for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if grid.get_point_weight_scale(c+offset)>1.0:grid.set_point_weight_scale(c+offset,1.15)
	for i in 12:
		trails.append(shape(self,Vector3.ZERO,Vector3(.51,.21,.51),"ffe59c",1))
const SHALLOW=1.0
var marsh_center=Vector2(9999,9999)
var marsh_radius=14.
var marsh_level=0.
var marsh_size=Vector2(30,30)
var marsh_paint
var water_mats=[]
var wet=0.
# Глубина воды под ногами в метрах от кромки: больше нуля — уже в воде.
func wade_depth(p):
	var d=-99.
	if abs(p.y+64)>2.1 and abs(p.y-135)>2.1:d=6.-abs(p.x-stream(p.y))
	d=maxf(d,(1.-((p-Vector2(240,51))/Vector2(46,53)).length())*46.)
	return d
# Болото Нюр: ходить можно, но мокро везде, кроме настила.
func marsh_wet(p):
	var c=marsh_center
	if ((p-c)/(marsh_size*.96)).length()>1.:return 0.
	if abs(p.x-c.x)<1.3 and p.y>c.y-2. and p.y<c.y+marsh_size.y+1.:return 0.
	return 1.
func water(p):
	if abs(p.x-stream(p.y))<6 and abs(p.y+64)>2.1 and abs(p.y-135)>2.1:return true
	return ((p-Vector2(240,51))/Vector2(46,53)).length()<1
func open_cell(p):
	var c=cell(p)
	for r in range(0,12):
		var best=INF
		var id=c
		for i in range(-r,r+1):
			for j in range(-r,r+1):
				var a=c+Vector2i(i,j)
				if grid.is_in_boundsv(a) and not grid.is_point_solid(a):
					var d=(Vector2(a)*2-p).length()
					if d<best:best=d;id=a
		if best<INF:return id
	return c
func guide():
	var stop=tour.stop
	var key=target if stop<0 else encounters[stop][0]
	var seeking=hunt.wanted in Search.FINDS and hidden_task(hunt.wanted) and Search.FINDS[hunt.wanted][0]==target
	if stop<0 and near==target and (not seeking or pos.distance_to(hunt.starts[target])<6.5):
		for t in trails:t.visible=false
		last_goal=""
		return loc(target)
	if key!=last_goal or (pos.distance_to(route_start)>1.4 and elapsed-route_clock>.18):
		route_clock=elapsed
		var goal=loc(target) if stop<0 else encounters[stop][1]
		if stop<0 and building(target):goal.y+=extent(target)*.75+2.5
		route=grid.get_point_path(open_cell(pos),open_cell(goal))
		route_start=pos
		last_goal=key
		for i in trails.size():
			trails[i].visible=i+1<route.size()
			if trails[i].visible:trails[i].position=at(route[i+1],.12 if USE_HERO else .85)
	if route.size()>1:
		for p in route:
			if p.distance_to(pos)>3:return p
	return loc(target) if stop<0 else encounters[stop][1]
# Время суток берётся из часов игрока: рассвет, день, закат, ночь.
# Временно: постоянный день для отладки. -1. = по часам игрока.
const FORCE_HOUR=12.8
func day_state():
	var t=Time.get_time_dict_from_system()
	var d=Time.get_date_dict_from_system()
	var hour=t.hour+t.minute/60.+t.second/3600.
	if FORCE_HOUR>=0.:
		hour=FORCE_HOUR
		d.month=6;d.day=21
	var doy=float(d.day)+30.4*(d.month-1)
	var season=sin(TAU*(doy-80.)/365.)
	var daylen=12.+4.6*season
	var noon=12.5
	var rise=noon-daylen*.5
	var p=(hour-rise)/daylen
	var peak=35.+20.*season
	var elev=peak*sin(PI*p)
	if p<0. or p>1.:elev=-peak*.5*absf(sin(PI*p))-2.
	var night=1.-smoothstep(-7.,1.,elev)
	var dusk=smoothstep(-6.,0.,elev)*(1.-smoothstep(1.,14.,elev))
	var az=lerpf(70.,-170.,clampf(p,0.,1.))
	var el=deg_to_rad(clampf(elev,-12.,80.))
	var yaw=deg_to_rad(az)
	var dir=Vector3(-sin(yaw)*cos(el),sin(el),-cos(yaw)*cos(el)).normalized()
	return {"elev":elev,"night":night,"dusk":dusk,"az":az,"dir":dir,"hour":hour}
func update_world(dt):
	elapsed+=dt
	if tour.active and tour.entry_time<1. and orbit_pitch<0 and zoom_target<0.:dist=lerpf(23.,17.,smoothstep(0.,1.,tour.entry_time))
	if USE_HERO:
		var hf=Vector2(-sin(hero.rotation.y),-cos(hero.rotation.y))
		var gy=maxf(ground_y(pos),maxf(ground_y(pos+hf*.35),ground_y(pos-hf*.3)))
		hero.position=Vector3(pos.x,gy+.02,pos.y)
	else:hero.position=at(pos,.68)
	var aim=hero.position+Vector3.UP*1.35
	var local_light=1.-smoothstep(13.,35.,pos.distance_to(loc("home")))
	# Чистый тёплый свет: солнце даёт объём, окружение лишь подсвечивает тени. Туман выключен.
	var day=day_state()
	var ldir=Vector3(day.dir.x,maxf(day.dir.y,.38),day.dir.z).normalized()
	sun.basis=Basis.looking_at(-ldir,Vector3.UP)
	sun.light_color=Color("ffefd7").lerp(Color("ffb070"),day.dusk).lerp(Color("9fb4e6"),day.night)
	sun.light_energy=lerpf(LOOK.sun,LOOK.sun-.04,local_light)*lerpf(1.,.34,day.night)*lerpf(1.,.78,day.dusk)
	sun.shadow_opacity=lerpf(LOOK.shadow,LOOK.shadow-.05,local_light)
	sky_env.ambient_light_color=Color(LOOK.ambient).lerp(Color("ffd9b8"),day.dusk*.6).lerp(Color("7f92cc"),day.night)
	sky_env.ambient_light_energy=lerpf(LOOK.ambient_energy,LOOK.ambient_energy+.03,local_light)*lerpf(1.,1.05,day.night)
	if sky_shader:
		sky_shader.set_shader_parameter("night",day.night)
		sky_shader.set_shader_parameter("dusk",day.dusk)
		sky_shader.set_shader_parameter("sun_dir",day.dir)
	# Только дальняя кромка поля уходит в дымку: вблизи картинка чистая.
	sky_env.fog_enabled=true
	sky_env.fog_mode=Environment.FOG_MODE_DEPTH
	sky_env.fog_depth_begin=250.
	sky_env.fog_depth_end=620.
	sky_env.fog_depth_curve=1.7
	sky_env.fog_sky_affect=0.
	sky_env.fog_light_color=Color("d3dfd0").lerp(Color("e9b58f"),day.dusk*.7).lerp(Color("2b3556"),day.night)
	var yard=(1.0-smoothstep(10.,21.,pos.distance_to(loc("home"))))*smoothstep(.15,.83,cos(yaw))
	manual_blend=lerpf(manual_blend,1. if orbit_pitch>=0. else 0.,1.-exp(-8.*dt))
	aim.y+=yard*2.7*smoothstep(6.,16.,dist)*(1.-manual_blend)
	var offset=Vector3(sin(yaw),lerpf(1.16,.20,yard),cos(yaw)).normalized()
	if orbit_pitch>=0.:
		offset=Vector3(sin(yaw)*cos(orbit_pitch),sin(orbit_pitch),cos(yaw)*cos(orbit_pitch))
	cam.position=aim+offset*dist
	cam.position.y=maxf(cam.position.y,height(Vector2(cam.position.x,cam.position.z))+1.1)
	# Ease up over the two rows of sunflowers when orbiting beside the gate.
	var gate=1.-smoothstep(2.,6.,pos.distance_to(loc("home")+Vector2(0,9)))
	var side_view=smoothstep(.41,.96,abs(sin(yaw)))
	cam.position.y+=gate*side_view*maxf(0.,aim.y+dist*.57-cam.position.y)
	cam.look_at(aim)
	var cp=Vector2(cam.position.x,cam.position.z)
	near=""
	var best=999.0
	for k in labels:
		var p=loc(k)
		var diff=pos-p
		var d=diff.length()
		labels[k].visible=labels[k].position.distance_to(cam.position)>8. and not (k=="home" and d<15.) and d<minf(dist*1.3,36)
		if building(k):
			var a=extent(k)
			d=(diff.abs()-Vector2(a,a*.75)).max(Vector2.ZERO).length()
		if d<5.4 and d<best:
			near=k
			best=d
	if near!="":seen[near]=true
	tour.next_stop()
	var point=guide()
	var rel=(point-pos).rotated(yaw)
	var idx=posmod(roundi((rel.angle()+PI/2)/(PI/4)),8)
	var bearing=["↑","↗","→","↘","↓","↙","←","↖"][idx]
	goal_help.visible=target==STEPS[progress] or not suggested.is_empty()
	if not goal_help.visible and not tour.active:translated_goal=-1
	goal_help.text="Удмурт" if translated_goal==progress else "Перевод"
	var prompt=GOALS[progress] if goal_help.visible else "Гурт кузя ветлон"
	if translated_goal==progress:prompt=GOALS_RU[progress]
	if not suggested.is_empty():
		prompt=Workbook.RU[suggested[0]][0] if translated_goal==progress else "✦  "+suggested[3]
	if tour.stop<0 and not tour.active and title.text!=prompt:
		title.text=prompt
		var width=title.get_theme_font("font").get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x
		title.add_theme_font_size_override("font_size",clampi(int(28.*530./maxf(width,1.)),18,28))
	direction.text="%s   %s   ·   %d м  %s"%[bearing,sites[target].name,roundi(pos.distance_to(loc(target))),"· выж вамен" if (pos.x-stream(pos.y))*(loc(target).x-stream(loc(target).y))<0 else ""]
	if near==target and last_goal=="":direction.text="Вуид!  ·  "+sites[target].name
	marker.position=at(loc(target),(13 if building(target) else 6)+.36*sin(elapsed*3))
	duckling.visible=progress>=2
	var nest=loc("pond")+Vector2(1.6,2) if progress==4 else loc("bank")+Vector2(0,2)
	duck_path.tick(self,duckling,nest,progress==3,dt)
	tick_lane(dt,cp)
	hunt.tick(dt)
	residents.tick(dt)
	marker.visible=true
	if tour.stop>=0:tour.waypoint(bearing)
	log_button.visible=true
	run_button.visible=true
	tour.tick(dt)
	arrange_actions()
	village_art.layout_names(self)
var preview_dt=0.
func _process(dt):
	if stage=="izba":
		interior.tick(dt)
		return
	if stage=="start" and choices.has(avatar):
		# Only refresh the selected child's small portrait while the cover is open.
		preview_dt+=dt
		if preview_dt>=.067:
			var model=choices[avatar].get_meta("portrait")
			model.attend(preview_dt,0.,true)
			model.pose(preview_dt,0.,false,false)
			model.get_parent().render_target_update_mode=SubViewport.UPDATE_ONCE
			preview_dt=0.
	if stage=="resident":residents.animate(dt)
	if stage=="fitting" and is_instance_valid(fitting_model):
		preview_dt+=dt
		if preview_dt>=.04:
			fitting_model.pose(preview_dt,0.,false,false)
			fitting_view.render_target_update_mode=SubViewport.UPDATE_ONCE
			preview_dt=0.
	if stage!="play":return
	orbit(dt)
	var v=pad+Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	v+=Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
	yaw+=(int(Input.is_physical_key_pressed(KEY_E))-int(Input.is_physical_key_pressed(KEY_Q)))*dt*1.9
	v=v.limit_length(1.).rotated(-yaw)
	if v==Vector2.ZERO:
		steering=Vector2.ZERO
	elif steering==Vector2.ZERO:
		steering=v
	else:
		steering=steering.lerp(v,1.-exp(-dt*10.))
	v=steering
	var start=pos
	var running=speed or Input.is_key_pressed(KEY_SHIFT)
	var turn_angle=0.
	if v!=Vector2.ZERO:
		var rate=BIKE_SPEED if riding else SKI_SPEED if skiing else RUN_SPEED if running else WALK_SPEED
		# Keep low frame rates playable without jumping over collision boundaries.
		var distance=rate*minf(dt,.2)
		var steps=maxi(1,ceili(distance/.4))
		var move=v*distance/steps
		var stuck=not can_walk(pos)
		for i in steps:
			if stuck or can_walk(pos+Vector2(move.x,0)):pos.x+=move.x
			if stuck or can_walk(pos+Vector2(0,move.y)):pos.y+=move.y
			if stuck and can_walk(pos):stuck=false
		var heading=atan2(-v.x,-v.y)
		turn_angle=angle_difference(hero.rotation.y,heading)
		hero.rotation.y=lerp_angle(hero.rotation.y,heading,1.-exp(-dt*9.))
		if riding:wheel_phase=fmod(wheel_phase+pos.distance_to(start)/1.25,TAU)
		stride+=pos.distance_to(start)*(1. if riding else lerpf(Walker.WALK_PHASE,Walker.RUN_PHASE,walker.running_mix))
	walker.attend(dt,turn_angle,false)
	walker.pose(dt,stride,pos!=start,riding,running)
	var in_water=wade_depth(pos)>-.9 or marsh_wet(pos)>0.
	wet=move_toward(wet,1. if in_water else 0.,dt*(1.6 if in_water else .06))
	walker.set_wet(wet,height(pos))
	var splashing=in_water and pos!=start
	for m in water_mats:
		m.set_shader_parameter("splash",pos)
		m.set_shader_parameter("splash_power",1. if splashing else 0.)
	update_world(dt)
	timer+=dt
	if timer>4:timer=0;save_game()
func check_game():
	play()
	assert(near=="home")
	assert(trees.size()>30)
	interact()
	library("card")
	for i in range(1,11):
		for j in range(1,21):
			var im=Image.load_from_file(ROOT+"pages/%d-%d.jpg"%[i,j])
			assert(not im.is_empty())
		read(i,20)
	back()
	back()
	play()
	places()
	play()
	toggle_bike()
	assert(riding)
	toggle_bike()
	assert(not riding)
	for k in ["press","pond","bank","pond"]:
		target=k
		update_world(.25)
		var test_route=route.duplicate()
		assert(test_route.size()>1)
		for p in test_route:
			for j in range(1,11):
				var q=pos.lerp(p,j/10.0)
				assert(can_walk(q),str(q))
			pos=p
			if k=="press":
				update_world(.01)
				if found>=0:
					interact()
					assert(stage=="discovery")
					play()
		if k=="press":
			print("Finds: ",album.keys())
			assert(album.size()==5)
		print("Walkable path ",k," ",test_route.size())
		update_world(.25)
		assert(near==k)
		interact()
		play()
	assert(progress==4)
	notebook()
	play()
	restart_lane()
	assert(progress==4 and hunt.wanted!="" and hunt.wanted in Workbook.AT[target])
	print("Trees: ",trees.size())
	for k in labels:
		var g=loc(k)
		if building(k):g.y+=extent(k)*.75+2.5
		assert(grid.get_point_path(open_cell(pos),open_cell(g)).size()>0)
	print("Reachable: ",labels.size())
	assert(not can_walk(loc("press")))
	assert(not can_walk(Vector2(240,51)))
	print("PASS 10 issues, village, menu, 4 quest checkpoints")
	get_tree().quit()

var album={}
var encounters=[
	["apple",Vector2(-118,-54),"Улмоез кут","Бакчаысь улмо","Одӥг улмо кылем. Тылобурдоослы кыльтом-а?",6,6],
	["cat",Vector2(-78,-43),"Коӵышез ӧть","Коӵыш","Коӵыш тонэн ӵош мынэ.",8,8],
	["ball",Vector2(-36,-41),"Тупез кут","Турын пӧлын туп","Ойдо тупен шудом!",6,2],
	["girl",Vector2(12,-24),"Ӟечбур!","Лыкты куное!","Мон легоен шудӥсько. Лыкты куное, ӵош шудом.",6,7],
	["frog",Vector2(45,15),"Бакаез шедьты","Гармонэн бака","Кин гармонэн шудэ? Кин эктэ?",6,18]]
var tokens=[]
var animals=[]
var bike=Node3D.new()
var pedals=[]
var spokes=[]
var wheel_phase=0.
var bike_pitch=0.
var bike_y=0.
var treads=[]
var parked=Vector2(-130,-85)
var riding=false
var found=-1
var sounds={}
var mute=false
var log_button
var bike_button
var ski_button
var skiing=false
var lane=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"lane.json"))
var trees=[]
var wings=[]
const friend_style=[3,1,0,2,5]
var friend_node=(Hero if USE_HERO else Walker).new()
var chimney=[]
func audio_clip(key,db,loop=false):
	var stream_wav=AudioStreamWAV.load_from_file(ROOT+key+".wav")
	if loop:
		stream_wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream_wav.loop_end=int(stream_wav.get_length()*stream_wav.mix_rate)
	var player=AudioStreamPlayer.new()
	player.stream=stream_wav
	player.volume_db=db
	add_child(player)
	sounds[key]=player
func sound(key):
	if not mute and not test:sounds[key].play()
func start_lane():
	var courtyard_loaded=load_courtyard()
	var detail=village_scene("lane")
	if detail==null:return
	add_child(detail)
	var lane_house=yard_paint("house")
	var lane_garden=yard_paint("garden")
	for obj in detail.get_children():
		var id=String(obj.name)
		if courtyard_loaded and id in ["House_home","Flowers01","Flowers101"]:
			obj.visible=false
			continue
		if id.begins_with("Flowers") or id.begins_with("Grove") or id=="Hedge":village_art.roadside(self,obj)
		# Угловатые травинки и кубики-цветы заменены нарисованными кустами того же стиля, что деревья.
		if id.begins_with("Flowers") or id.begins_with("Grove"):
			obj.visible=false
			continue
		if id=="Yards":village_art.pumpkin_beds(self,obj)
		if id.begins_with("House_"):obj.material_override=lane_house
		elif id=="Yards" or id=="Hedge" or id.begins_with("Flowers") or id.begins_with("Grove"):
			obj.material_override=lane_garden
		if id.begins_with("Birch_"):
			var point=id.split("_")
			village_art.plant(self,Vector2(float(point[1]),float(point[2])),[0,1,3][trees.size()%3],9.8)
			obj.visible=false
			var box=obj.get_meta("tree_center") if obj.has_meta("tree_center") else obj.get_aabb().get_center()
			trees.append(Vector2(box.x,box.z))
		if obj is MeshInstance3D:
			var mat=obj.get_active_material(0)
			if mat is StandardMaterial3D:
				mat.vertex_color_use_as_albedo=true
				mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	village_art.banks(self)
	audio_clip("orchard",-8,true)
	audio_clip("bell",-12)
	for item in encounters:
		var s=Sprite3D.new()
		s.texture=tex(item[0]+".png")
		s.modulate=Color("fff3e1")
		s.pixel_size=(2.65 if item[0]=="apple" else 2.25)/s.texture.get_height()
		s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		s.position=at(item[1],1.53)
		add_child(s)
		animals.append(s)
		if item[0]=="cat":
			s.pixel_size=1.38/s.texture.get_height()
			kitten_path.setup(s,true)
		if item[0] not in ["girl","cat"]:village_art.halo(s,4.4 if item[0]=="apple" else 3.55)
		var pin=Label3D.new()
		pin.font=body_font
		pin.text="✦"
		pin.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		pin.modulate=GOLD
		pin.outline_modulate=INK
		pin.outline_size=10
		pin.font_size=54
		pin.pixel_size=.027
		pin.position=at(item[1],3.7)
		add_child(pin)
		tokens.append(pin)
	for p in [Vector2(-127,-70),Vector2(-99,-41),Vector2(-55,-40),Vector2(-15,-42),Vector2(25,-10),Vector2(60,27)]:
		for j in 3:
			var flutter=Node3D.new()
			add_child(flutter)
			for side in [-1,1]:
				shape(flutter,Vector3(.19*side,0,0),Vector3(.39,.1,.52),["d88b47","699eba","e5b961"][j],1)
			wings.append([flutter,p,j+float(wings.size())*.7])
	add_child(friend_node)
	friend_node.build(true,friend_style,true)
	add_child(bike)
	for z in [-.88,.88]:
		var wheel=MeshInstance3D.new()
		wheel.mesh=TorusMesh.new()
		wheel.mesh.inner_radius=.37
		wheel.mesh.outer_radius=.49
		wheel.material_override=walker.ink("254561")
		wheel.rotation.z=PI/2
		wheel.position=Vector3(0,.5,z)
		bike.add_child(wheel)
		for a in 4:
			spokes.append(shape(bike,wheel.position,Vector3(.03,.81,.03),"f3eacc"))
		var tp=Node3D.new()
		tp.position=wheel.position
		bike.add_child(tp)
		treads.append(tp)
		for k in 12:
			var ang=k*TAU/12.
			var blk=shape(tp,Vector3(0,cos(ang)*.43,sin(ang)*.43),Vector3(.12,.075,.075),"7f99b3" if k%3==0 else "254561")
			blk.rotation.x=-ang
		shape(bike,Vector3(0,.83,z*.76),Vector3(.09,.91,.09),"D74325").rotation.x=-signf(z)*.6
	shape(bike,Vector3(0,1,0),Vector3(.12,.12,1.42),"D74325")
	shape(bike,Vector3(0,1.5,-.59),Vector3(.078,1.0,.078),"355460").rotation.x=.17
	shape(bike,Vector3(0,2.0,-.52),Vector3(.93,.085,.085),"293642")
	shape(bike,Vector3(0,1.42,.04),Vector3(.084,.96,.084),"355460")
	shape(bike,Vector3(0,1.9,.04),Vector3(.36,.13,.42),"674523",1)
	for side in [-1,1]:
		var crank=Node3D.new()
		bike.add_child(crank)
		crank.position=Vector3(side*.12,.72,-.21)
		shape(crank,Vector3(0,side*.0775,0),Vector3(.052,.165,.052),"355460")
		var pedal=shape(crank,Vector3(side*.018,side*.155,0),Vector3(.165,.052,.21),"744732")
		pedals.append([crank,pedal])
	for k in ["press","home","club"]:
		var origin=at(loc(k)+Vector2(-extent(k)*.68,-1),11.1)
		if k=="home":origin=at(loc(k))+Vector3(-4.08,11.12,-1)
		for j in 4:
			var puff=MeshInstance3D.new()
			puff.mesh=QuadMesh.new()
			puff.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var mist=ShaderMaterial.new()
			mist.shader=preload("res://assets/courtyard/smoke.gdshader")
			puff.material_override=mist
			add_child(puff)
			chimney.append([puff,origin,float(j)])
		if k!="press":continue
		for side in [-1,1]:
			var signboard=Sprite3D.new()
			signboard.texture=tex("logo.png")
			signboard.pixel_size=4.5/signboard.texture.get_width()
			signboard.position=at(loc(k)+Vector2(0,side*(extent(k)*.75+2.64)),5.12)
			signboard.rotation.y=0 if side==1 else PI
			add_child(signboard)
func lane_ui():
	log_button=layout(btn(hud,"Альбом",notebook),-194,18,172,76,1)
	bike_button=layout(btn(hud,"Велосипед",toggle_bike),-335,-228,316,100,1,1)
	bike_button.add_theme_font_size_override("font_size",30)
	ski_button=layout(btn(hud,"Лыжи ❄",toggle_ski),-335,-340,316,100,1,1)
	ski_button.add_theme_font_size_override("font_size",30)
	ski_button.visible=false
	var audio=layout(btn(hud,"Куара",func():pass),21,386,174,54)
	audio.visible=false
	tour.tools.append(audio)
	audio.text="Куаратэк" if mute else "Куараен"
	audio.pressed.connect(func():
		mute=not mute
		audio.text="Куаратэк" if mute else "Куараен"
		if mute:
			for s in sounds.values():s.stop()
		else:sound("orchard")
		save_game())
func toggle_ski():
	if stage!="play":return
	if skiing:
		skiing=false
	elif pos.y<-196.:
		if riding:
			riding=false
			parked=pos
		skiing=true
		sound("bell")
	save_game()

func toggle_bike():
	if stage!="play":return
	if skiing:skiing=false
	if riding:
		riding=false
		parked=pos
	elif pos.distance_to(parked)<8:
		riding=true
		sound("bell")
	else:
		parked=pos
		sound("bell")
	save_game()
	update_world(0)
func tick_lane(dt,cp):
	var bp=pos if riding else parked
	var by=hero.rotation.y if riding else -1.35
	if USE_HERO:
		var bf=Vector2(-sin(by),-cos(by))
		var hf=ground_y(bp+bf*.88)
		var hb=ground_y(bp-bf*.88)
		var target_pitch=atan2(hf-hb,1.76)
		bike_pitch=lerpf(bike_pitch,target_pitch,1.-exp(-dt*12.))
		bike_y=lerpf(bike_y,maxf((hf+hb)*.5,ground_y(bp))-.01,1.-exp(-dt*18.)) if absf(bike_y-(hf+hb)*.5)<2. else (hf+hb)*.5
		bike.position=Vector3(bp.x,bike_y,bp.y)
		bike.rotation=Vector3(bike_pitch,by,0)
	else:
		bike.position=at(bp,.69)
		bike.rotation.y=by
	if skiing and pos.y>-190.:skiing=false
	ski_button.visible=pos.y<-196. and not riding
	ski_button.text="Лыжи ❄ ✕" if skiing else "Лыжи ❄"
	walker.set("bike_ref",bike if riding else null)
	walker.set("pedal_refs",pedals)
	if walker.has_method("set_skis") and walker.skiing!=skiing:walker.set_skis(skiing)
	if riding and not USE_HERO:
		hero.position.y+=.46
	if riding:
		for pair in pedals:
			pair[0].rotation.x=PI-stride
			pair[1].rotation.x=stride-PI
	for i in spokes.size():spokes[i].rotation.x=i*PI/4.-wheel_phase
	for tp in treads:tp.rotation.x=-wheel_phase
	bike_button.text="Велосипедез кельты" if riding else ("Велосипеден мыныны" if parked.distance_to(pos)<8 else "Велосипедэз ӧть")
	log_button.text="Альбом  ★ %d"%tour.stars()
	for entry in chimney:
		var age=fmod(elapsed*.21+entry[2]*.25,1.)
		entry[0].position=entry[1]+Vector3(age*3.1,age*4.5,.4*sin(age*6.28))
		entry[0].material_override.set_shader_parameter("age",age)
	for paint in village_art.paints:paint.set_shader_parameter("hero_position",hero.position)
	for a in wings:
		a[0].visible=pos.distance_squared_to(a[1])<1600.
		if not a[0].visible:continue
		var t=elapsed*.58+a[2]
		a[0].position=at(a[1]+Vector2(2.6*sin(t),1.6*cos(1.7*t)),2.18+.65*sin(2*t))
		a[0].rotation=Vector3(.24*cos(t),t,.3*sin(6*t))
		var beat=.72+.56*sin(t*19.)
		for wing in a[0].get_children():
			var side=signf(wing.position.x)
			wing.rotation.z=side*beat
			wing.position=Vector3(side*.19*cos(beat),.19*sin(beat),0.)
	var visiting=pos.distance_to(Vector2(12,-24))<9.
	var last_u=sin(.22*friend_time)
	if not visiting:friend_time+=dt
	var u=sin(.22*friend_time)
	var fp=Vector2(12+1.6*u,-24+2.2*u)
	friend_node.position=at(fp,.64)
	var facing=atan2(-1.6,-2.2)+(PI if cos(.22*friend_time)<0 else 0.)
	if visiting:facing=atan2(fp.x-pos.x,fp.y-pos.y) if fp.distance_to(pos)>.45 else friend_node.rotation.y
	friend_node.rotation.y=lerp_angle(friend_node.rotation.y,facing,1.-exp(-dt*8.))
	friend_stride+=absf(u-last_u)*Vector2(1.6,2.2).length()*Walker.WALK_PHASE
	friend_node.attend(dt,angle_difference(friend_node.rotation.y,facing),visiting)
	friend_node.pose(dt,friend_stride,not visiting and absf(cos(.22*friend_time))>.13,false)
	found=-1
	var closest=8.0
	var task_distance=8.0
	var spot=near if near in Workbook.AT else ""
	for i in encounters.size():
		var entry=encounters[i]
		var d=pos.distance_to(entry[1])
		var done=album.has(entry[0])
		animals[i].visible=i!=3 and (not done or i==1 or i==4)
		tokens[i].visible=d<32 and (not done or (i in [1,3,4] and left_at(entry[0])>0))
		tokens[i].position=at(entry[1],3.35+.14*sin(elapsed*1.65+i))
		animals[i].position=at(entry[1],1.58+.14*sin(elapsed*1.65+i))
		if i not in [1,3] and not done and d<12. and not cam.is_position_behind(animals[i].global_position):
			var gap=cam.unproject_position(animals[i].global_position).distance_to(cam.unproject_position(hero.position+Vector3.UP*1.35))
			var offset=Vector3.UP*1.6
			offset*=1.-smoothstep(52.,124.,gap)
			animals[i].position+=offset
			tokens[i].position+=offset
		if i==1:
			kitten_path.tick(self,animals[i],entry[1],done and d<(14. if kitten_path.active else 12.),dt)
		if i==3:
			tokens[i].position=friend_node.position+Vector3.UP*3.3
			d=pos.distance_to(fp)
		if d<task_distance and (not done or i in [1,3,4] or (i==0 and left_at("apple")>0)):
			spot=entry[0]
			task_distance=d
		if d<closest and not done:
			found=i
			closest=d
	if near in ["pond","bank"] or (near==target and near in Workbook.AT):spot=near
	if spot=="" and pos.distance_to(loc("pond"))<9.:spot="pond"
	# Do not hide and re-show a held button every frame. Godot cancels its press.
	show_local_tasks("" if found>=0 and spot==encounters[found][0] else spot)
	use.visible=found>=0 or near!=""
	if found<0 and near!="":
		use.text=(["Гожтэтэз кут","Ӵӧжен вераськы","Тютюез ӧть","Тютюез берлань вай"][progress] if progress<4 and near==STEPS[progress] else ("Пыр · " if building(near) else "")+sites[near].name)
	var show_pickup=false
	if found>=0:
		use.text=encounters[found][2]
		var obj=friend_node if found==3 else animals[found]
		var point=obj.global_position+(Vector3.UP*1.5 if found==3 else Vector3.ZERO)
		if obj.is_visible_in_tree() and not cam.is_position_behind(point):
			var screen=cam.unproject_position(point)
			if screen.y>109. and screen.y<hud.size.y-105. and screen.x>0 and screen.x<hud.size.x:
				layout(pickup_area,screen.x-79,screen.y-79,158,158)
				show_pickup=true
	pickup_area.visible=show_pickup and not tour.active

func arrange_actions():
	var bottom=24
	var actions=[use,local_task_button,hunt.action,residents.action]
	if found<0 and not (progress<4 and near==STEPS[progress]):
		if hunt.action.visible:actions.push_front(actions.pop_at(2))
		elif local_task_button.visible:actions.push_front(actions.pop_at(1))
	for button in actions:
		if not button.visible:continue
		var h=104 if bottom==24 else 98
		var style=button.get_theme_stylebox("normal")
		var color=GOLD if bottom==24 else PAPER
		if style.bg_color!=color:style.bg_color=color
		layout(button,-282,-bottom-h,564,h,.5,1)
		bottom+=h+14

func take_encounter():
	if stage=="play" and found>=0 and not album.has(encounters[found][0]):collect(found)

func collect(i):
	var e=encounters[i]
	album[e[0]]=true
	save_game()
	sound("bell")
	modal("discovery")
	layout(caption(overlay,e[3],36),-480,54,960,60,.5)
	layout(pic(overlay,e[0]+".png"),-170,140,340,235,.5)
	translation_line(e[4],{"apple":"Осталось одно яблоко. Оставим его птицам?","cat":"Кот идёт с тобой.","ball":"Давай поиграем в мяч!","girl":"Я играю в лего. Приходи в гости, поиграем вместе.","frog":"Кто играет на гармошке? Кто танцует?"}[e[0]],395)
	layout(caption(overlay,"Альбомын %d / 5   •   «Кизили», 2026  ·  № %d  ·  %d-тӥ бам"%[album.size(),e[5],e[6]],21,GOLD),-400,464,800,48,.5)
	layout(btn(overlay,"Азьлань",play,true),-354,520,332,85,.5)
	layout(btn(overlay,"Журналэз усьты",func():album_from="play";read(e[5],e[6])),10,520,344,85,.5)
	var task_action=apple_garden if e[0]=="apple" else open_tasks.bind("play",e[0])
	layout(btn(overlay,"✦  "+("Катилэн бакчаез" if e[0]=="apple" else "Уж"),task_action,true),-272,616,544,88,.5)
func translation_line(ud,ru,y):
	var line=layout(caption(overlay,ud,23),-580,y,1160,54,.5)
	var toggle=layout(btn(overlay,"Перевод",func():pass),430,y+66,170,54,.5)
	toggle.pressed.connect(func():
		line.text=ru if line.text==ud else ud
		toggle.text="Удмурт" if line.text==ru else "Перевод")

func notebook():
	modal("album")
	var spread=pic(overlay,"paint/spread.webp")
	spread.stretch_mode=TextureRect.STRETCH_SCALE
	layout(spread,-620,7,1240,705,.5)
	layout(caption(overlay,player_name+"   Альбом    ★  %d / %d"%[tour.stars(),Workbook.ITEMS.size()+1],34,INK),-480,20,960,55,.5)
	tour.stickers()
	layout(caption(overlay,"Люкамын %d / 5. Сюрес дурын кизилиос улэ учкы."%album.size(),22,INK),-540,173,1080,50,.5)
	for i in encounters.size():
		var e=encounters[i]
		var x=-528+i*216
		if album.has(e[0]):
			layout(pic(overlay,e[0]+".png"),x,235,192,168,.5)
			layout(btn(overlay,"№%d  ·  %d-тӥ бам"%[e[5],e[6]],func():album_from="play";read(e[5],e[6])),x,434,192,51,.5)
			layout(btn(overlay,"➜  Уж",follow_task.bind(Workbook.destination_for(e[0]),Workbook.AT[e[0]][0]),true),x,496,192,50,.5)
		else:
			layout(caption(overlay,"?",65,Color("be7638")),x,234,192,168,.5)
			var clue=layout(caption(overlay,["Убо дорын","Ӝӧк дорын","Кенер дорын","Культурая юрт дорын","Берытскон дорын"][i],19,INK),x,420,186,88,.5)
			clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	layout(btn(overlay,"Берлань",play,true),-345,581,306,70,.5)
	layout(btn(overlay,"Дӥськут   ★ 3" if tour.stars()<3 else "★  Дӥськутэз вошты",fitting),12,581,335,70,.5).disabled=tour.stars()<3


func paint_land(n):
	if FileAccess.file_exists(ROOT+"Valley.scn"):
		n.material_override=yard_paint("grass")
		return
	var arrays=n.mesh.surface_get_arrays(0)
	var colors=PackedColorArray()
	var noise=FastNoiseLite.new()
	noise.seed=813
	noise.frequency=.066
	for v in arrays[Mesh.ARRAY_VERTEX]:
		var f=noise.get_noise_2d(v.x,v.z)
		var warm=clampf(.42+f*.79+.14*sin(v.z*.28+v.x*.13),0.,1.)
		colors.append(Color("719749").lerp(Color("d4c365"),warm))
	arrays[Mesh.ARRAY_COLOR]=colors
	var painted=ArrayMesh.new()
	painted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat=yard_paint("grass")
	n.mesh=painted
	n.material_override=mat

func load_courtyard():
	var yard=village_scene("courtyard")
	if yard==null:return false
	add_child(yard)
	yard.position=at(loc("home"))
	var garden_material=yard_paint("garden")

	for part in yard.get_children():
		var mat=part.get_active_material(0)
		mat.vertex_color_use_as_albedo=true
		mat.albedo_color=Color("dfdcd9")
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		if String(part.name).begins_with("Spruces"):
			part.visible=false
			continue
		if part.name!="Cottage":
			part.material_override=garden_material
		else:
			part.material_override=yard_paint("house")
			preload("res://yard_details.gd").grow(self,yard,part)
	village_art.borders(self,yard)
	return true

func yard_paint(kind):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://assets/courtyard/paint.gdshader")
	if kind in ["grass","garden","road"]:village_art.ground.append(mat)
	if kind!="grass":mat.set_shader_parameter(kind,true)
	if kind=="house":mat.set_shader_parameter("boards",village_art.texture("boards"))
	if kind in ["garden","timber","house","trim"]:village_art.paints.append(mat)
	return mat

const Workbook=preload("res://workbook.gd")
var workbook
var showing_source=false
var task_return=[]
func at_task(spot,id):
	if spot=="" or spot not in Workbook.AT or id not in Workbook.AT[spot]:return false
	if id in hunt.ends and pos.distance_to(hunt.ends[id])<3.25:return true
	if spot in sites:return spot==residents.nearby or spot==near or spot==local_spot
	for e in encounters:
		if e[0]==spot:
			var point=Vector2(friend_node.position.x,friend_node.position.z) if spot=="girl" else e[1]
			return pos.distance_to(point)<8.
	return false

func follow_task(place_id,id=""):
	manual_place=id in completed_tasks
	translated_goal=-1
	hunt.wanted=id
	if place_id not in sites:return
	if workbook:
		workbook.hide()
		workbook.queue_free()
		workbook=null
	target=place_id
	last_goal=""
	play()

func open_tasks(origin,spot=""):
	task_return=[origin,current,pg,zoom]
	modal("tasks")
	overlay.visible=false
	workbook=Workbook.new()
	layer.add_child(workbook)
	workbook.setup(self,current if origin=="read" else 0,pg,spot)

func source_page(i,n):
	workbook.visible=false
	showing_source=true
	zoom=false
	read(i,n)

func close_tasks():
	workbook.queue_free()
	workbook=null
	current=task_return[1]
	pg=task_return[2]
	zoom=task_return[3]
	match task_return[0]:
		"card":card(near)
		"resident":
			play()
			if residents.nearby==residents.talking:residents.talk()
		"start":intro()
		"shelf":library(album_from)
		"read":read(current,pg)
		_:play()
