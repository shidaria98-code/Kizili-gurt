extends Node3D
# Location, route offset, ink, named speaker, object, local hint, optional Russian help.
const FINDS={
	"winter":["forest",Vector2(-12,6),"a65329","Кати","Гондыр","Гондырлэсь пыдпусъёссэ шедьты. Пусъёсъя мын.","За берёзами я видела следы медведя. Иди по широким следам лап и найди медвежонка."],
	"nests":["forest",Vector2(12,6),"217879","Кати","Шырчик уморто","Шырчиклэн пыдпусъёсыз кытчы нуо? Умортоез шедьты.","Видишь тонкие следы с тремя пальцами? Они ведут к маленькому скворечнику."],
	"rebus":["press",Vector2(-12,6),"b84a38","Нылаш","Гожтэт","Горд пусъёсъя мын. Гожтэтэз шедьты.","Я потеряла письмо с ребусами. Поищи конверт в конце красной дорожки."],
	"snake":["press",Vector2(12,6),"458442","Нылаш","Кый","Вож пусъёсъя мын. Кыйез шедьты.","Зелёные отметки ведут к змейке. На ней спрятаны буквы пословицы."],
	"fish":["stepa",Vector2(-12,6),"267faa","Стёпа","Зарни чорыг","Лыз пусъёсъя мын. Зарни чорыгез шедьты.","Я спрятал золотую рыбку. Ищи её в конце дорожки из синих капель."],
	"buttons":["work",Vector2(12,6),"875397","Пияш","Бирды","Пичи бирдыосъя мын. Бадӟым бирдыез шедьты.","Из коробки высыпались пуговицы. Пройди по маленьким и найди самую большую."]
}
var g
var paths={}
var ends={}
var people={}
var starts={}
var action
var nearby=""
var pickup=false
var wanted=""

func make(parent,p,size,col,kind=1):
	return g.shape(parent,p,size,col,kind)

func build(game):
	g=game
	action=g.layout(g.btn(g.hud,"",activate,true),-222,-229,444,60,.5,1)
	action.visible=false
	for id in FINDS:
		var info=FINDS[id]
		var key=info[0]
		var start=g.loc(key)
		if g.building(key):start.y+=g.extent(key)*.75+2.5
		starts[key]=start
		if not people.has(key):
			var person=g.Walker.new()
			add_child(person)
			person.build(key in ["forest","press"],{"forest":[1,1,1,2,4],"press":[4,3,0,1,0],"stepa":[0,0,2,0,2],"work":[2,2,1,4,5]}[key],false,"garden" if key=="forest" else key)
			var profile={"forest":"garden","press":"bee","stepa":"sport","work":"school"}[key]
			match key:
				"press":person.character(.88,.34,Vector3(.17,-.33,-.28),"466654")
				"stepa":person.character(1.13,.48,Vector3(-.38,.26,.38),"684122")
				"work":person.character(.93,.18,Vector3(.35,.15,-.41),"465b70")
				_:person.character.callv(g.residents.TEMPER[profile])
			person.face.set_shader_parameter("features",g.residents.FEATURES[profile])
			person.position=g.at(start+Vector2(0,1.8),.64)
			people[key]=person
			var name_tag=Label3D.new()
			person.add_child(name_tag)
			name_tag.text=info[3]+"   …"
			name_tag.font=g.magazine_font
			name_tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			name_tag.font_size=49
			name_tag.pixel_size=.011
			name_tag.position.y=3.45
			name_tag.outline_size=9
			g.village_art.register_name(name_tag)
		var group=Node3D.new()
		add_child(group)
		paths[id]=group
		var path=g.grid.get_point_path(g.open_cell(start),g.open_cell(start+info[1]))
		assert(path.size()>3,id)
		ends[id]=path[-1]
		scenery(path[-1],key=="forest")
		if key=="forest":
			for j in 3:scenery(start+Vector2(sign(info[1].x)*(6+j*5),-5-2*(j%2)),true)
		for j in range(1,path.size()-1):
			var mark=Node3D.new()
			group.add_child(mark)
			var v=path[j+1]-path[j]
			mark.position=g.at(path[j]+v.normalized().orthogonal()*(.23 if j%2 else -.23),.76)
			mark.rotation.y=atan2(-v.x,-v.y)
			var color=info[2]
			make(mark,Vector3.ZERO,Vector3(1.05,.08,1.12),"ffe8a5")
			if id in ["winter","nests"]:
				var bird=id=="nests"
				make(mark,Vector3(0,.06,.12),Vector3(.1 if bird else .53,.08,.52),color)
				for toe in [-1,0,1]:
					var m=make(mark,Vector3(toe*.24,.06,-.19+.1*abs(toe)),Vector3(.105 if bird else .2,.09,.59 if bird else .26),color)
					m.rotation.y=-toe*.69
			else:
				make(mark,Vector3(0,.06,0),Vector3(.7,.12,.76),color)
				for x in [-.135,.135]:make(mark,Vector3(x,.13,0),Vector3(.1,.05,.1),"fff6d2")
		var item=Node3D.new()
		group.add_child(item)
		item.position=g.at(ends[id],1.45)
		item.name="Treasure"
		sculpt(item,id)
		g.village_art.halo(item,3.8)
		var star=Label3D.new()
		item.add_child(star)
		star.text="✦"
		star.font=g.body_font
		star.modulate=g.GOLD
		star.font_size=64
		star.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		star.position.y=1.48
		star.name="Spark"

func sculpt(n,id):
	var c=FINDS[id][2]
	var ink="452e32"
	match id:
		"winter":
			make(n,Vector3.ZERO,Vector3(1.5,1.28,1.1),c)
			for side in [-1,1]:
				make(n,Vector3(.54*side,.5,0),Vector3.ONE*.49,c)
				make(n,Vector3(.28*side,.14,.53),Vector3.ONE*.13,ink)
			make(n,Vector3(0,-.17,.54),Vector3(.7,.51,.24),"ffdda3")
			make(n,Vector3(0,-.09,.68),Vector3(.24,.17,.13),ink)
		"nests":
			make(n,Vector3.ZERO,Vector3(1.12,1.38,.75),"efb342",0)
			make(n,Vector3(0,.94,0),Vector3(1.9,.85,1.75),c,2)
			make(n,Vector3(0,.16,.4),Vector3(.45,.45,.07),ink)
		"rebus":
			make(n,Vector3.ZERO,Vector3(1.8,1.2,.22),"fff0c8",0)
			for side in [-1,1]:make(n,Vector3(.43*side,.3,.13),Vector3(1.06,.06,.05),c,0).rotation.z=side*.57
			make(n,Vector3(0,0,.15),Vector3(.44,.44,.12),c)
		"snake":
			for i in 12:make(n,Vector3(.43*sin(i*.62),i*.107-.55,0),Vector3.ONE*.32,c)
			make(n,Vector3(.25,.68,0),Vector3(.7,.5,.5),c)
			for x in [.12,.4]:make(n,Vector3(x,.75,.22),Vector3.ONE*.11,ink)
		"fish":
			make(n,Vector3.ZERO,Vector3(1.32,.92,.62),"f6a526")
			make(n,Vector3(-.84,0,0),Vector3(.9,.64,.65),"df5925",2).rotation.z=-PI/2
			make(n,Vector3(.32,.09,.27),Vector3.ONE*.15,ink)
		"buttons":
			make(n,Vector3.ZERO,Vector3(1.48,1.48,.39),c)
			for x in [-.21,.21]:
				for y in [-.21,.21]:make(n,Vector3(x,y,.19),Vector3(.21,.21,.08),"fff1b7")

func tick(dt):
	nearby=""
	pickup=false
	var best=3.25
	for key in people:
		var person=people[key]
		person.visible=g.pos.distance_to(starts[key])<40
		if person.visible:
			var v=g.pos-starts[key]-Vector2(0,1.8)
			var angle=atan2(-v.x,-v.y) if v.length()>.45 else person.rotation.y
			person.attend(dt,angle_difference(person.rotation.y,angle),v.length()<5.5)
			person.rotation.y=lerp_angle(person.rotation.y,angle,1.-exp(-dt*5.))
			person.pose(dt,0.,false,false)
	for id in FINDS:
		var key=FINDS[id][0]
		var d=g.pos.distance_to(ends[id])
		var from_start=g.pos.distance_to(starts[key])
		var group=paths[id]
		group.visible=g.hidden_task(id) and minf(from_start,d)<30.
		if not group.visible:continue
		var item=group.get_node("Treasure")
		item.visible=d<10.
		item.position.y=g.height(ends[id])+1.72+.15*sin(g.elapsed*2.)+2.35*(1.-smoothstep(.2,2.6,d))
		item.rotation.y=g.yaw+.24*sin(g.elapsed)
		item.get_node("Spark").visible=d<6.
		if d<best:
			best=d
			nearby=id
			pickup=true
		elif not pickup and from_start<6.5 and (nearby=="" or wanted==id):nearby=id
	action.visible=nearby!=""
	if nearby!="":
		var info=FINDS[nearby]
		action.text=("✦  "+info[4]+"   ·   "+str(g.discovered.size())+" / 6") if pickup else (info[3]+"   ·   Вераськон")
		if pickup:
			g.title.text=info[4]
			g.direction.text="✦   "+str(g.discovered.size())+" / 6"
			g.goal_help.visible=false
		elif wanted==nearby and g.target==info[0]:
			g.title.text=info[3]+"   ·   "+info[4]
			g.goal_help.visible=false
		if pickup or (g.target==info[0] and g.near==info[0]):
			for t in g.trails:t.visible=false

func activate():
	if g.stage!="play" or nearby=="":return
	if not pickup:
		g.clue(nearby)
		return
	var id=nearby
	if g.pos.distance_to(ends[id])>=3.25:return
	g.discovered[id]=true
	g.save_game()
	g.sound("bell")
	paths[id].visible=false
	wanted=""
	g.open_tasks("play",FINDS[id][0])
	for item in g.workbook.filtered:
		if item[0]==id:g.workbook.open(item);break

func scenery(p,forest):
	g.village_art.plant(g,p,1,2.4)
	if not forest:return
	var base=p+Vector2(1.3,-2.2)
	g.village_art.plant(g,base,0,9.5)
	g.trees.append(base)
