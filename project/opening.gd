extends Node
const POINT=Vector2(-132,-81)
var g
var active=false
var earned=false
var welcomed=false
var pin
var tools=[]
var expanded=false
var stick=preload("res://stick.gd").new()
var menu
var birds=[]
var entry_time=0.
var skip
var help_button

func setup(game):
	g=game
	neighbours_build()
	restore=g.layout(g.btn(g.layer,"☰",photo),19,19,80,74)
	restore.add_theme_font_override("font",g.body_font)
	restore.visible=false
	g.hud.add_child(stick)
	stick.mouse_filter=Control.MOUSE_FILTER_IGNORE
	g.layout(stick,28,-265,236,236,0,1)
	menu=g.layout(g.btn(g.hud,"☰",toggle),21,18,85,79)
	menu.add_theme_font_override("font",g.body_font)
	menu.add_theme_font_size_override("font_size",37)
	help_button=g.layout(g.btn(g.hud,"?",welcome),117,18,78,79)
	skip=g.layout(g.btn(g.hud,"Азьлань",leave),-193,18,172,78,1)
	skip.visible=false
	pin=Label3D.new()
	g.add_child(pin)
	pin.font=g.body_font
	pin.text="★"
	pin.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	pin.font_size=90
	pin.pixel_size=.027
	pin.modulate=g.GOLD
	pin.outline_modulate=Color("953b20")
	pin.outline_size=13
	pin.no_depth_test=true
	pin.visible=false
	for i in 3:
		var hen=Node3D.new()
		g.add_child(hen)
		var feather=["ffedc5","bc673b","edbb64"][i]
		g.shape(hen,Vector3(0,.39,0),Vector3(.68,.57,.88),feather,1)
		g.shape(hen,Vector3(0,.64,-.33),Vector3(.43,.46,.44),feather,1)
		g.shape(hen,Vector3(0,.9,-.35),Vector3(.16,.18,.27),"b84030",1)
		g.shape(hen,Vector3(0,.6,-.59),Vector3(.19,.18,.24),"efa532",2).rotation.x=-PI/2
		for side in [-1,1]:
			g.shape(hen,Vector3(.153*side,.7,-.477),Vector3.ONE*.065,"39221d",1)
			g.shape(hen,Vector3(.12*side,.13,0),Vector3(.042,.25,.045),"d78932")
			g.shape(hen,Vector3(.3*side,.43,.06),Vector3(.19,.32,.54),"ae5a32",1)
		g.shape(hen,Vector3(0,.55,.41),Vector3(.27,.59,.22),"704437",1).rotation.x=.64
		birds.append(hen)

func toggle():
	expanded=not expanded
	for b in tools:b.visible=expanded
	menu.text="×" if expanded else "☰"

func start():
	if welcomed or g.progress>0 or g.seen.size()>1 or not g.completed_tasks.is_empty():g.play()
	else:welcome()

func welcome():
	g.modal("welcome")
	var art=g.pic(g.overlay,"paint/spread.webp")
	art.stretch_mode=TextureRect.STRETCH_SCALE
	g.layout(art,-600,22,1200,676,.5)
	g.layout(g.caption(g.overlay,"Ӟечбур!",41,g.INK),-535,94,490,72,.5)
	g.layout(g.pic(g.overlay,"girl.png"),-480,172,371,337,.5)
	g.layout(g.caption(g.overlay,"Кизили-гурт   ·   0.8",25,g.INK),-525,515,470,60,.5)
	var label=g.layout(g.caption(g.overlay,"",26,g.INK),46,115,465,213,.5)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var ud="Азбарысь кизилиез шедьты!\n\n◉   ↑   ↓   ←   →      ✦"
	var ru="Найди звезду во дворе!\nВеди круг слева к звезде или нажимай стрелки. Проведи по экрану, чтобы осмотреться."
	label.text=ud
	var change=g.layout(g.btn(g.overlay,"Перевод",func():pass),160,339,235,70,.5)
	change.pressed.connect(func():
		label.text=ru if label.text==ud else ud
		change.text="Удмурт" if label.text==ru else "Перевод")
	g.layout(g.btn(g.overlay,"✦   Азбарам",begin,true),76,435,408,87,.5)
	g.layout(g.btn(g.overlay,"Берлань",g.intro),150,541,263,68,.5)
	art.pivot_offset=Vector2(600,338)
	art.scale=Vector2(.86,1)
	art.create_tween().tween_property(art,"scale",Vector2.ONE,.36).set_trans(Tween.TRANS_SINE)

func begin():
	active=true
	g.pos=Vector2(-134,-86)
	g.riding=false
	g.yaw=-2.76
	g.orbit_pitch=-1.
	g.manual_blend=0.
	g.hero.rotation.y=PI+g.yaw
	g.dist=23.
	entry_time=0.
	g.translated_goal=-1
	g.play()

func leave():
	active=false
	welcomed=true
	g.translated_goal=-1
	g.last_goal=""
	g.play()
	g.save_game()

func reward():
	earned=true
	welcomed=true
	active=false
	g.sound("bell")
	g.save_game()
	g.modal("reward")
	var spread=g.pic(g.overlay,"paint/spread.webp")
	spread.stretch_mode=TextureRect.STRETCH_SCALE
	g.layout(spread,-600,22,1200,676,.5)
	g.layout(g.pic(g.overlay,"girl.png"),-489,140,390,375,.5)
	g.layout(g.caption(g.overlay,"Альбом   ★  %d / %d"%[stars(),g.Workbook.ITEMS.size()+1],30,g.INK),-505,526,450,72,.5)
	var star=g.layout(g.caption(g.overlay,"★",80,Color("d98718")),147,74,270,140,.5)
	star.pivot_offset=Vector2(135,70)
	star.scale=Vector2.ONE*.45
	star.create_tween().tween_property(star,"scale",Vector2.ONE,.52).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	g.layout(g.caption(g.overlay,"Кизилиез шедьтид!",33,g.INK),54,205,463,78,.5)
	g.next_goal()
	next_stop()
	var msg=g.encounters[stop][2] if stop>=0 else g.GOALS[g.progress]
	var ru=CALLS[stop] if stop>=0 else g.GOALS_RU[g.progress]
	var prompt=g.layout(g.caption(g.overlay,msg,23,g.INK),49,272,474,90,.5)
	prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var toggle_ru=g.layout(g.btn(g.overlay,"Перевод",func():pass),169,367,227,63,.5)
	toggle_ru.pressed.connect(func():
		prompt.text=ru if prompt.text==msg else msg
		toggle_ru.text="Удмурт" if prompt.text==ru else "Перевод")
	g.layout(g.btn(g.overlay,"Азьлань",leave,true),72,454,426,85,.5)
	g.layout(g.btn(g.overlay,"Альбом",g.notebook),120,555,330,68,.5)

func tick(dt):
	stroll(dt)
	for i in birds.size():
		var hen=birds[i]
		var t=g.elapsed*.64+i*2.15
		var point=Vector2(-138.3+1.55*sin(t),-82.6+i*1.35+.64*cos(t))
		hen.visible=g.pos.distance_squared_to(point)<900
		if hen.visible:
			hen.position=g.at(point,.6+.047*abs(sin(t*8.)))
			hen.rotation.y=atan2(-1.55*cos(t),.64*sin(t))
			hen.rotation.x=-.57*pow(maxf(0.,sin(t*3.)),5.)
	pin.visible=active
	skip.visible=active
	menu.visible=not active
	help_button.visible=not active
	g.bike_button.visible=not active
	if not active:return
	if g.stage!="play":return
	entry_time+=dt
	var distance=g.pos.distance_to(POINT)
	pin.position=g.at(POINT,2.+.24*sin(g.elapsed*3.))
	g.marker.visible=false
	for trail in g.trails:trail.visible=false
	for b in [g.local_task_button,g.use,g.log_button,g.run_button]:b.visible=false
	g.goal_help.visible=true
	g.title.text="Подойди к звезде во дворе" if g.translated_goal==g.progress else "Азбарысь кизилиез шедьты!"
	var rel=(POINT-g.pos).rotated(g.yaw)
	g.direction.text=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi((rel.angle()+PI/2)/(PI/4)),8)]+"   ★   "+str(ceili(distance))+" м"
	if distance<1.85:reward()

func stars():
	return g.completed_tasks.size()+int(earned)

func stickers():
	for i in 7:
		var x=-492+144*i
		var goal=[1,3,6,10,15,21,28][i]
		if stars()>=goal:
			g.layout(g.pic(g.overlay,["girl.png","paint/duck0.webp","paint/berries1.webp","paint/balls0.webp","paint/bird1.webp","paint/winter1.webp","logo.png"][i]),x,80,120,88,.5)
		else:
			g.layout(g.caption(g.overlay,"★ "+str(goal),22,Color("836347")),x,92,120,65,.5)

var stop=-1
const CALLS=["Подбери яблоко","Позови кота","Подбери мяч","Поздоровайся с девочкой","Найди лягушку"]
func next_stop():
	stop=-1
	if active or not welcomed or g.progress!=0 or g.target!="press" or g.manual_place or g.hunt.wanted!="":return
	for i in g.encounters.size():
		if not g.album.has(g.encounters[i][0]):
			stop=i
			return

func waypoint(bearing):
	var e=g.encounters[stop]
	g.title.text=CALLS[stop] if g.translated_goal==g.progress else e[2]
	var distance=g.pos.distance_to(e[1])
	g.direction.text="%s   ✦   %d / 5   ·   %d м"%[bearing,stop+1,ceili(distance)]
	if g.found==stop:g.direction.text="↓   ✦   %d / 5"%[stop+1]
	g.marker.visible=false

var quiet=false
var restore
func photo():
	quiet=not quiet
	g.hud.visible=not quiet
	restore.visible=quiet
	g.pad=Vector2.ZERO
	stick.reset()
	if expanded:toggle()

var neighbours=[]
func neighbours_build():
	for i in 2:
		var actor=g.Walker.new().build(i==0,[3,4,0,2,3] if i==0 else [0,4,2,4,4])
		var pivot=Node3D.new()
		g.add_child(pivot)
		pivot.add_child(actor)
		actor.scale=Vector3(1.06,1.15,1.06)
		actor.head.scale*=.91
		for side in [-1,1]:
			actor.oval(actor.head,Vector3(side*.17,.0,-.455),Vector3(.121,.101,.017),"644330")
			actor.oval(actor.head,Vector3(side*.17,.0,-.469),Vector3(.096,.08,.019),"f3d9b1")
			actor.oval(actor.head,Vector3(side*.17,.0,-.49),Vector3(.036,.044,.014),"433533")
		actor.line(actor.head,Vector3(-.06,.0,-.475),Vector3(.06,.0,-.475),.012,"644330")
		if i==1:
			actor.oval(actor.head,Vector3(0,-.142,-.452),Vector3(.155,.052,.04),"d7c6a9")
		else:
			actor.cloth(actor.torso,.767,.59,.395,.57,"874a62")
		var base=Vector2(-126,-72) if i==0 else Vector2(-105,-45)
		var walk=Vector2(1.2,2.4) if i==0 else Vector2(3.,.3)
		neighbours.append([pivot,actor,base,walk,0.])

func stroll(dt):
	for row in neighbours:
		var root=row[0]
		root.visible=g.pos.distance_squared_to(row[2])<36.*36.
		if not root.visible:continue
		var t=g.elapsed*.59
		var delta=row[3]*sin(t)
		var p=row[2]+delta
		var v=row[3]*cos(t)
		if g.pos.distance_to(p)<3.8:v=g.pos-p
		root.rotation.y=lerp_angle(root.rotation.y,atan2(-v.x,-v.y),1.-exp(-dt*5.))
		root.position=g.at(p,.64)
		row[4]+=dt*row[3].length()*.59*absf(cos(t))*2.4
		row[1].pose(dt,row[4],absf(cos(t))>.18,false)

func guidebook():
	g.modal("guidebook")
	var sky=g.pic(g.overlay,"Panorama.png")
	sky.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var page=preload("res://cover.gd").new()
	g.overlay.add_child(page)
	g.layout(page,-562,-316,1124,632,.5,.5)
	g.layout(g.pic(page,"logo.png"),55,93,305,95)
	g.layout(g.pic(page,"girl.png"),40,188,336,340)
	var title=g.layout(g.caption(page,"Добро пожаловать в Кизили-гурт!",30,Color("97442b")),175,33,774,69)
	title.add_theme_font_size_override("font_size",45)
	var lines=[
		"Это деревня из журнала «Кизили». Здесь можно играть и узнавать удмуртские слова.",
		"Выбери героя и найди звезду во дворе. Двигай кружок слева или нажимай стрелки на клавиатуре.",
		"Следи за подсказкой вверху. Ищи ✦ у домов и на тропинках. Нажми «Ужъёс», чтобы открыть задания.",
		"Нажми «Перевод» для подсказки." if g.guest else "В поле «Ним» можно вписать прозвище. Игра запомнит его и твои успехи здесь."
	]
	for i in lines.size():
		var label=g.layout(g.caption(page,lines[i],24,g.INK),395,[108,194,305,423][i],672,[82,109,115,72][i])
		label.add_theme_font_override("font",g.body_font)
		label.add_theme_font_size_override("font_size",27)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	g.layout(g.btn(page,"Выбрать героя",g.intro,true),400,522,491,75).add_theme_font_size_override("font_size",43)
