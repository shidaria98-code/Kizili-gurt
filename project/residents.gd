extends Node3D
# Local encounters use the same workbook and progress as the village map.
const CAST={
	"garden":["Кати",true,[1,3,0,2,4],"garden","Мон бакчаын ужасько. Юрттод-а?","Я работаю в огороде. Поможешь?"],
	"mill":["Вани",false,[2,1,3,4,5],"bread","Кызьы нянь пыжо?","Как пекут хлеб?"],
	"sport":["Саша",false,[0,0,2,1,2],"balls","Ойдо тупен шудом!","Давай поиграем в мяч!"],
	"bee":["Лиза",true,[4,2,1,3,3],"berries","Мон емыш люкасько. Юрттод-а?","Я собираю ягоды. Поможешь?"],
	"club":["Люся",true,[3,0,0,4,1],"memo","Одӥг кадь суредъёсты шедьты.","Найди одинаковые картинки."],
	"school":["Миша",false,[2,4,0,0,0],"flag","Кыӵе кизили Удмуртилэн кункышетын суредамын?","Какая звезда изображена на флаге Удмуртии?"]
}
# Jaw taper, eye spacing and brow height stay with the resident in close-ups.
const FEATURES={
	"garden":Vector3(-.043,.009,-.008),"mill":Vector3(.049,-.006,.013),
	"sport":Vector3(-.037,.012,-.014),"bee":Vector3(.042,-.009,.008),
	"club":Vector3(-.015,.002,.017),"school":Vector3(.016,-.011,-.004)
}
# Tempo, resting smile, cheek fullness / brow arch / smile tilt, iris.
const TEMPER={
	"garden":[.91,.16,Vector3(.32,.23,-.33),"6a703a"],
	"mill":[.84,.23,Vector3(.46,-.24,.15),"84502c"],
	"sport":[1.19,.56,Vector3(-.12,-.36,.41),"386179"],
	"bee":[.95,.11,Vector3(-.31,.39,-.27),"52683d"],
	"club":[1.08,.44,Vector3(.27,.44,.28),"854029"],
	"school":[1.01,.26,Vector3(-.37,.11,-.18),"49536e"]
}
var g
var actors={}
var nearby=""
var action
var portrait
var held
var talking=""
var preview_time=0.

func build(game):
	g=game
	action=g.layout(g.btn(g.hud,"",talk,true),-219,-229,438,60,.5,1)
	action.visible=false
	for key in CAST:
		var p=g.loc(key)
		if g.building(key):p.y+=g.extent(key)*.75+2.5
		var point=p+Vector2(1.6,.6)
		if not g.can_walk(point):point=p
		var root=Node3D.new()
		add_child(root)
		root.position=g.at(point,.64)
		var a=make_actor(key)
		root.add_child(a)
		var tag=Label3D.new()
		root.add_child(tag)
		tag.font=g.magazine_font
		tag.text=CAST[key][0]+"  …"
		tag.font_size=46
		tag.pixel_size=.011
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.position.y=3.45
		tag.outline_size=9
		g.village_art.register_name(tag)
		actors[key]=[root,a,point,props(a,key)]

func make_actor(key):
	var c=CAST[key]
	var a=g.Walker.new().build(c[1],c[2],false,key)
	a.face.set_shader_parameter("features",FEATURES[key])
	a.stance=[.6,-.38,.79,-.67,.33,-.77][CAST.keys().find(key)]
	a.clock+=CAST.keys().find(key)*1.71
	a.character.callv(TEMPER[key])
	return a

func props(a,key):
	var prop=a.joint(a,Vector3(0,1.42,-.57))
	match key:
		"sport":
			prop.position.x=-.44
			a.oval(prop,Vector3.ZERO,Vector3.ONE*.245,"c75239")
			a.oval(prop,Vector3.ZERO,Vector3(.249,.072,.249),"ffda87")
		"mill","bee":
			a.oval(prop,Vector3.ZERO,Vector3(.49,.117,.26),"ac6434")
			if key=="mill":
				a.oval(prop,Vector3(0,.1,0),Vector3(.4,.18,.23),"d58935")
				for i in [-1,0,1]:
					a.oval(prop,Vector3(.16*i,.235,-.05),Vector3(.03,.036,.087),"ffe19a",.35)
			else:
				for i in 12:
					a.oval(prop,Vector3((i%4-1.5)*.165,.12+.03*sin(i),(.95-int(i/4))*.123),Vector3.ONE*.097,"ac3340" if i%2 else "64375a")
		"garden":
			a.oval(prop,Vector3.ZERO,Vector3(.29,.25,.23),"36807c")
			a.line(prop,Vector3(.2,0,0),Vector3(.62,.27,0),.059,"36807c")
			a.oval(prop,Vector3(.62,.27,0),Vector3(.08,.121,.1),"edba66",-.95)
			for i in 4:a.oval(prop,Vector3.ZERO,Vector3(.026,.06,.026),"70c3c4")
			for y in [-.125,.125]:a.line(prop,Vector3(-.2,y,0),Vector3(-.367,y,0),.026,"27615b")
			a.line(prop,Vector3(-.367,-.125,0),Vector3(-.367,.125,0),.029,"27615b")
		"club":
			for i in [-1,1]:
				var card=g.shape(prop,Vector3(.19*i,0,0),Vector3(.33,.45,.04),"fff1c8")
				card.rotation.z=-i*.18
				a.oval(card,Vector3(0,0,-.55),Vector3(.32,.23,.12),"c34632")
		"school":
			a.line(prop,Vector3(-.4,-.17,0),Vector3(-.4,1.45,0),.025,"925831")
			for i in 3:
				g.shape(prop,Vector3(-.52-.24*i,1.14,0),Vector3(.24,.57,.03),["282438","fff6dd","bc392f"][i])
			for i in 4:
				g.shape(prop,Vector3(-.76,1.14,-.024),Vector3(.044,.21,.019),"bc392f").rotation.z=i*PI/4
	return prop

func carry(a,prop,key,in_dialogue):
	var t=a.clock
	var bob=.019*sin(2.1*t)
	prop.position=Vector3(a.torso.position.x*.5,1.48+bob,-.495)
	match key:
		"mill","bee":
			var offer=.5+.5*sin(t*(1.72 if key=="mill" else 1.15))
			prop.position+=Vector3(0,.068*offer,-.044*offer)
			prop.rotation.z=.038*sin(t*1.72)
			for i in 2:
				var p=prop.transform*Vector3((2*i-1)*.302,-.135,.018)
				a.grip(i,p,Vector3.FORWARD,Vector3.UP,.27)
		"club":
			for i in 2:
				var side=2*i-1
				var card=prop.get_child(i)
				card.rotation.y=-side*.36*sin(t*1.85)
				var p=prop.transform*card.transform*Vector3(side*.121,-.119,.046)
				a.grip(i,p,Vector3.DOWN,Vector3.FORWARD,.78)
		"garden":
			prop.rotation.z=-.12 if in_dialogue else -.49-.31*sin(t*1.6)
			prop.position.z=-.447
			prop.position.y+=.135
			prop.position.x+=.061
			a.grip(0,prop.transform*Vector3(-.425,.025,.033),Vector3.FORWARD,Vector3.RIGHT,.97)
			a.grip(1,prop.transform*Vector3(.213,-.195,.012),Vector3.FORWARD,Vector3.UP,.42)
			for j in 4:
				var f=fmod(t*1.8+j*.25,1.)
				var drop=prop.get_child(3+j)
				drop.position=Vector3(.62,.27,0)+Vector3(.19*f,-f*f,0).rotated(Vector3.BACK,-prop.rotation.z)
				drop.visible=not in_dialogue and prop.rotation.z<-.54
		"school":
			prop.rotation.z=.085*sin(t*2.15)
			a.grip(0,prop.transform*Vector3(-.46,0,.043),Vector3.FORWARD,Vector3.RIGHT,1.)
		"sport":
			if in_dialogue:
				for i in 2:
					var side=2*i-1
					a.grip(i,prop.position+Vector3(side*.26,-.094,.043),Vector3.FORWARD,Vector3(-side,.41,0),.54)
			else:
				var bounce=1.-pow(2.*fposmod(t*.99,1.)-1.,2.)
				prop.position=Vector3(-.41,.25+1.01*bounce,-.339)
				prop.rotation.z=t*2.
				var palm=Vector3(-.41,1.29+.283*bounce,-.307)
				a.grip(0,palm,Vector3.FORWARD,Vector3.DOWN,.09+.21*bounce)
				a.head.rotation.x-=.19*(1.-a.focus)*(1.-bounce)

func tick(dt):
	nearby=""
	var best=4.8
	for key in actors:
		var row=actors[key]
		var root=row[0]
		var v=g.pos-row[2]
		var d=v.length()
		root.visible=d<38.
		if not root.visible:continue
		if d<best:
			best=d
			nearby=key
		var a=row[1]
		var t=a.clock
		var angle=lerp_angle(PI+.27*sin(t*.71),atan2(-v.x,-v.y),1.-smoothstep(5.,9.,d))
		if d<.45:angle=root.rotation.y
		a.attend(dt,angle_difference(root.rotation.y,angle),d<5.5)
		root.rotation.y=lerp_angle(root.rotation.y,angle,1.-exp(-dt*6.)) if dt>0 else angle
		a.pose(dt,0.,false,false)
		var prop=row[3]
		if key=="bee":a.head.rotation.x-=.18*(1.-a.focus)
		if key=="mill":a.head.rotation.x+=.057*sin(t*1.7)
		carry(a,prop,key,false)
	action.visible=nearby!="" and not g.hunt.action.visible
	if action.visible:
		action.text=CAST[nearby][0]+"   ·   Вераськон"

func talk():
	if not action.visible or g.stage!="play":return
	talking=nearby
	var c=CAST[talking]
	g.modal("resident")
	var spread=g.pic(g.overlay,"paint/spread.webp")
	spread.stretch_mode=TextureRect.STRETCH_SCALE
	g.layout(spread,-600,23,1200,670,.5)
	g.layout(g.caption(g.overlay,c[0],36,g.INK),-510,99,430,72,.5)
	var frame=g.layout(Control.new(),-505,180,430,376,.5)
	g.overlay.add_child(frame)
	var view=g.preview_world(frame,430,376)
	portrait=make_actor(talking)
	view.add_child(portrait)
	portrait.rotation.y=PI+.135*portrait.stance
	held=props(portrait,talking)
	carry(portrait,held,talking,true)
	var camera=view.get_child(0)
	camera.size=3.52
	camera.position.y=1.68
	camera.look_at(Vector3(0,1.45,0))
	var done=c[3] in g.completed_tasks
	var ud="Тау тыныд!\nВыльысь?" if done else "Ӟечбур!\n"+c[4]
	var ru="Спасибо тебе!\nСыграем ещё раз?" if done else "Привет!\n"+c[5]
	var line=g.layout(g.caption(g.overlay,ud,26,g.INK),57,122,460,182,.5)
	line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var toggle=g.layout(g.btn(g.overlay,"Перевод",func():pass),192,310,186,55,.5)
	toggle.pressed.connect(func():
		line.text=ru if line.text==ud else ud
		toggle.text="Удмурт" if line.text==ru else "Перевод")
	for item in g.Workbook.ITEMS:
		if item[0]!=c[3]:continue
		var label=("✓  " if done else "✦  ")+item[3]
		g.layout(g.btn(g.overlay,label,accept,true),72,405,430,66,.5)
		g.layout(g.caption(g.overlay,g.Workbook.source(item),17,g.INK),55,482,466,40,.5)
	g.layout(g.btn(g.overlay,"Берлань",g.play),150,533,272,55,.5)

func animate(dt):
	preview_time+=dt
	if preview_time<.045:return
	portrait.attend(preview_time,0.,true)
	portrait.pose(preview_time,0.,false,false)
	carry(portrait,held,talking,true)
	portrait.get_parent().render_target_update_mode=SubViewport.UPDATE_ONCE
	preview_time=0.

func accept():
	if g.stage!="resident" or nearby!=talking:return
	g.open_tasks("resident",talking)
	for item in g.workbook.filtered:
		if item[0]==CAST[talking][3]:
			g.workbook.open(item)
			return
