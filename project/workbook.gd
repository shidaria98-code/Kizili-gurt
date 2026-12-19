extends Control
# Source rectangles use the reference page height as their coordinate system.
const ITEMS=[
	["talk",6,7,"Лыкты куное!","Вачевераськонэз «Ӟечбур!» кылысен кутскы."],
	["code",7,7,"Мар сиё ӵӧжъёс?","Кылъёсты тод но буш клеткаосы гожты."],
	["duck",7,7,"Айы ӵӧж но мумы ӵӧж","Тодмалод-а, кытын татын айы ӵӧж, нош кытын мумы?"],
	["flag",9,12,"Кизили","Кыӵе кизили Удмуртилэн кункышетын суредамын?"],
	["shadow",9,12,"Кинлэн вужерез?","Котькуд кизилилэсь вужерзэ шедьты."],
	["dots",9,13,"Лыдпусъёс","Лыдпусъёсты бӧрсьысь бӧрсе гожен герӟа. Кыӵе фигура пӧрмиз?"],
	["maze",9,13,"Губиос","Юртты Кизилилы вань губиосты кудые поныны."],
	["memo",10,14,"Калыкен узыр","Кыкен-кыкен карточкаосты усьты. Одӥг кадь суредъёсты шедьты."],
	["garden",6,6,"Катилэн бакчаез","Суредэз сак учкы но лыдпусэз бырйы."],
	["balls",6,2,"Ойдо тупен шудом!","Нош кыӵе пӧртэм тупъёс вань? Гожтэмъя тупез шедьты."],
	["masks",6,9,"Тылобурдоос","Маскаез учкы но солы укшась тылобурдоез шедьты."],
	["twins",6,9,"Одӥг кадь писпуос","Быгатод-а шедьтыны кык одӥг кадь писпуэз?"],
	["music",6,18,"Бакаос","Суредъёсты сак учкы но юанъёслы валэкты."],
	["catmath",8,3,"Лыдъяськись коӵыш","Юртты Вовиклы гожъёссэ лыдъяны."],
	["comic",9,9,"Нати, учкы, кинэ мон шедьти!","Суредъёсты бӧрсьысь бӧрсе интыя. Сюресысен кутскы."],
	["snow",10,12,"Тол шудонъёс","Гожтэмъя лымыпогез шедьты."],
	["berries",7,2,"Бакчаысь емышъёс","Емышлэсь нимзэ лыдӟы но суредзэ шедьты."],
	["bread",8,9,"Юртты Ванилы","Кызьы нянь пыжо? Ужъёсты бӧрсьысь бӧрсе интыя."],
	["seasons",9,14,"Чылкыт вера","Кылъёсты лыдӟы но арлэсь дырзэ бырйы."],
	["months",10,12,"Толэзьёс","Толэзьлэсь нимзэ лыдӟы но арлэсь дырзэ бырйы."],
	["riddles",10,18,"Кин со? Ма со?","Мадиськонэз лыдӟы но валэктонэз бырйы."],
	["rebus",1,18,"Редакцияысь ребусъёс","Суредъёсты учкы но кылэз шедьты."],
	["winter",2,2,"Кин толалтэ кӧлэ?","Лыдӟы но пӧйшурез шедьты."],
	["nests",3,17,"Шырчик умортоос","Кызьпуез учкы но шонер умортоез бырйы."],
	["snake",4,16,"Кыйлэн букваосыз","Котькуд куинетӥ буквазэ ӵушылы. Кыӵе кык буква кыле?"],
	["fish",5,5,"Стёпалэн аквариумез","Гожтэмъя чорыглэсь нимзэ бырйы."],
	["buttons",6,7,"Бирдыос","Буш клеткае бирдыез интыя. Буёлъёсыз мед луозы пӧртэмесь."],
	["boats",4,12,"Корабликъёс","Суредэз сак учкы но лыдъя."],
	["food",9,11,"Сиёнъёс","Суредэз учкы но лыдпусэз бырйы."],
	["feet",4,17,"Кинлэн пыдъёсыз?","Пыдъёсты шедьты."],
	["kittens",2,12,"Коӵышъёс","Коӵышез нимъя шедьты."],
	["dog",5,12,"Пуны","Кыӵе буёло? Буёлэз бырйы."],
	["sunflower",2,4,"Шундысяська","Кыӵе буёло? Буёлэз бырйы."],
	["bag",8,12,"Школае","Школае мар кулэ?"],
	["insects",6,13,"Бубылиос","Суредэз сак учкы но лыдъя."],
	["birch",5,13,"Кызьпу дорын","Кыӵе буёло? Буёлэз бырйы."],
	["fox",10,13,"Ӟичыос","Суредэз сак учкы но лыдъя."],
	["rain",7,3,"Зор","Кыӵе буёло? Буёлэз бырйы."],
	["colours",4,15,"Буялом!","Лыдъя но буёлэз бырйы."]
]
# Place keys follow world.json, encounter keys follow game.gd.
const AT={
	"bee":["berries"], "mill":["bread"], "home":["months"],
	"river":["boats","music"],
	"pond":["duck"],
	"bank":["code"],
	"forest":["winter","nests"],
	"obs":["dots"],
	"school":["flag"],
	"fair":["food"],
	"club":["memo"],
	"yard":["feet","talk"],
	"press":["rebus","snake"],
	"stepa":["fish"],
	"work":["buttons"],
	"sport":["balls"],
	"katya":["kittens"],
	"garden":["garden"],
	"farm":["dog","catmath"],
	"field":["sunflower"],
	"meadow":["masks"],
	"station":["bag"],
	"marsh":["insects"],
	"ravine":["riddles"],
	"host":["comic"],
	"tree":["birch"],
	"glade":["maze"],
	"ridge":["snow"],
	"south":["seasons"],
	"north":["fox"],
	"bridge":["rain"],
	"bend":["twins"],
	"west":["shadow"],
	"east":["colours"],
	"girl":["talk"], "frog":["music"], "cat":["catmath"], "ball":["balls"], "apple":["garden"]
}
const HOSTS={"pond":"Ӵӧж","bank":"Тютю","frog":"Гармонэн бака","cat":"Коӵыш","girl":"Нылаш","ball":"Туп","apple":"Улмо"}
var spot=""
var tab=0
const WORDS=["КИДЫС","ТУРЫН","НЯНЬ","ТЫСЬ"]
const DOTS=[[404,271],[492,271],[492,184],[535,227],[579,184],[579,271],[666,271],[622,315],[666,358],[579,358],[579,446],[535,402],[492,446],[492,358],[404,358],[448,315]]
const POINTS=[[145,760],[145,645],[310,645],[310,711],[405,711],[405,670],[367,670],[405,595],[450,711],[450,650],[503,650],[503,709],[553,709],[553,814],[553,863],[405,814],[405,863],[487,863],[487,920],[612,920],[610,810],[681,810],[605,708],[605,661],[554,661],[145,925],[196,925],[196,814],[252,814],[252,695],[199,695],[199,759],[311,925],[311,864],[311,758],[358,758],[483,758],[358,920],[431,920],[254,925],[255,864]]
const ROUTES=[[0,1,2,3,4,5,6],[5,7],[4,8,9,10,11,12,13,14],[13,15,16,17,18,19,20,21],[20,22,23,24],[0,25,26,27,28,29,30,31,0],[26,39,32,33,34,35,36],[35,37,38],[33,40]]
const FUNGI=[6,14,19,24,28,36,38,39]
var g
var panel
var entry=[]
var filtered=[]
var sheet
var step=0
var letters=""
var note
var body
var solved=false
var found=[]
var here=0

var links=[]
var map_nodes={}
var answer_buttons=[]

func place(node,x,y,w,h):
	if node is ColorRect:node.set_anchors_preset(Control.PRESET_TOP_LEFT)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node

const RUSSET=Color("983b28")
const TEAL=Color("1b574f")
var guide
var species=0
var guide_motion:Tween

# A broken pencil stroke around the live button bounds, including hover and resize.
func contour(node,box,colour,radius,width):
	var points=PackedVector2Array()
	var center=box.get_center()
	var half=box.size*.5-Vector2.ONE*radius
	for corner in 4:
		var angle=corner*PI*.5
		var pivot=center+Vector2.from_angle(angle+PI*.25).sign()*half
		for j in 9:
			var dir=Vector2.from_angle(angle+j*PI/16)
			var p=pivot+dir*radius
			if j==0 and points.size():
				var a=points[-1]
				var n=ceili(a.distance_to(p)/10.)
				for k in range(1,n):points.append(a.lerp(p,float(k)/n)+dir*sin(k*1.35+corner)*.85)
			points.append(p)
	points.append(points[0])
	node.draw_polyline(points,colour,width,true)

func edge(b,gold):
	var c=Color("b46523") if gold else Color("58887a")
	if b.is_hovered() and not b.disabled:c=RUSSET
	contour(b,Rect2(Vector2.ONE*2,b.size-Vector2.ONE*4),c,12,2.1)

func ornaments():
	if entry.is_empty():
		panel.draw_line(Vector2(230,88),Vector2(810,88),Color("cb8739"),2,true)
		return
	contour(panel,Rect2(-7,119,1054,455),Color("729687"),22,2.4)
	contour(panel,Rect2(-12,115,1064,463),Color("af813e88"),26,1.3)
	for x in [-10,1050]:
		for y in [121,571]:
			var p=Vector2(x,y)
			for i in 6:
				panel.draw_circle(p+Vector2.from_angle(i*PI/3)*8,5.3,Color("be5232"),true,-1,true)
			panel.draw_circle(p,5,Color("ffcc55"),true,-1,true)

func guide_back(halo):
	for r in range(82,60,-2):
		halo.draw_circle(Vector2(75,77),r,Color("fff7e447"),true,-1,true)
	halo.draw_colored_polygon(PackedVector2Array([Vector2(129,47),Vector2(168,37),Vector2(168,67)]),Color("fae6b0"))

func guide_bounce():
	if not is_instance_valid(guide):return
	if guide_motion:guide_motion.kill()
	guide.position.y=559
	guide_motion=guide.create_tween()
	guide_motion.tween_property(guide,"position:y",549.,.18).set_trans(Tween.TRANS_SINE)
	guide_motion.tween_property(guide,"position:y",559.,.29).set_trans(Tween.TRANS_SINE)

func guide_face(won):
	guide.texture_normal=g.tex("paint/guide%d.webp"%(species+(3 if won else 0)))
	guide_bounce()

func add_guide(id):
	species=1 if id in ["duck","code","fish","music","snake","dots","balls","buttons"] else (2 if id in ["nests","masks","talk","flag","shadow","months","rebus","comic","memo"] else 0)
	var halo=Control.new()
	halo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_child(halo)
	place(halo,-112,556,151,151)
	halo.draw.connect(guide_back.bind(halo))
	guide=TextureButton.new()
	guide.ignore_texture_size=true
	guide.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	guide.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	guide.focus_mode=Control.FOCUS_NONE
	panel.add_child(guide)
	place(guide,-112,559,151,151)
	guide.pressed.connect(translate_step)
	guide_face(false)

func label(parent,text,x,y,w,h,sz=22,col=Color("fff9e9")):
	var l=g.caption(parent,text,sz,RUSSET if col==g.GOLD else (TEAL if col==g.PAPER or col==Color("fff9e9") else col))
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return place(l,x,y,w,h)

func button(parent,text,cb,x,y,w,h,gold=false):
	var b=g.btn(parent,text,cb,gold)
	b.draw.connect(edge.bind(b,gold))
	for state in ["normal","disabled","hover","pressed"]:
		var st=b.get_theme_stylebox(state)
		st.shadow_color=Color("97663129")
		st.shadow_size=3
		st.shadow_offset=Vector2(0,3)
		if state=="normal" and not gold:st.bg_color=Color("fffdf5")
		if state=="disabled":st.bg_color=Color("dae6cf")
	return place(b,x,y,w,h)

const PaperArt=preload("res://paper_art.gd")
var art_cache={}
var paint=ShaderMaterial.new()
var cutout=ShaderMaterial.new()
var pigment=ShaderMaterial.new()
func picture(parent,kind,i,x,y,w,h):
	var key=kind+str(i)
	var painted=kind in ["winter","duck","music","berries","bread","snake","bird","snow","balls","catmath","veg","seasons","mushroom","rebus"]
	if key=="veg1":key="beet"
	if painted and key=="rebus3":key="snake0"
	if not art_cache.has(key):
		art_cache[key]=g.tex("paint/"+key+".webp") if painted else PaperArt.new().render(kind,i)
	var t=TextureRect.new()
	t.texture=art_cache[key]
	t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.material=cutout if kind=="mushroom" else (paint if painted else pigment)
	parent.add_child(t)
	return place(t,x,y,w,h)

func art_tile(kind,i,x,y,w,h,answer):
	var b=button(body,"",respond.bind(answer),x,y,w,h)
	picture(b,kind,i,5,5,w-10,h-10)
	answer_buttons.append(b)

func image(parent,region,x,y,w,h):
	var t=TextureRect.new()
	parent.add_child(t)
	var atlas=AtlasTexture.new()
	atlas.atlas=sheet
	var scale_factor=float(sheet.get_height())/region[4]
	atlas.region=Rect2(Vector2(region[0],region[1])*scale_factor,Vector2(region[2],region[3])*scale_factor)
	atlas.filter_clip=true
	t.texture=atlas
	t.material=g.print_material
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return place(t,x,y,w,h)

func clear(parent):
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func setup(game,issue,page,place_id=""):
	paint.shader=preload("res://assets/courtyard/card_paper.gdshader")
	cutout.shader=paint.shader
	cutout.set_shader_parameter("cutout",true)
	pigment.shader=preload("res://assets/courtyard/gouache.gdshader")
	spot=place_id
	g=game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var paper=g.pic(self,"paint/spread.webp")
	paper.stretch_mode=TextureRect.STRETCH_SCALE
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel=Control.new()
	panel.draw.connect(ornaments)
	add_child(panel)
	g.layout(panel,-520,-360,1040,720,.5,.5)
	for item in ITEMS:
		if not spot.is_empty():
			if item[0] in AT[spot]:filtered.append(item)
		elif issue==0 or on_page(item,issue,page):filtered.append(item)
	index()

static func on_page(item,issue,page):
	return item[1]==issue and (item[2]==page or (item[0]=="fish" and page==4) or (item[0]=="months" and page==18) or (item[0]=="memo" and page==15))

func go_back():
	if help_panel:
		hide_translation()
		return
	if entry.is_empty():g.close_tasks()
	else:index()

static func source(item):
	if item[0]=="fish":return "«Кизили», 2026  ·  № 5  ·  4–5-тӥ бамъёс"
	if item[0]=="months":return "«Кизили», 2026  ·  № 10  ·  12, 18-тӥ бамъёс"
	if item[0]=="memo":return "«Кизили», 2026  ·  № 10  ·  14–15-тӥ бамъёс"
	return "«Кизили», 2026  ·  № %d  ·  %d-тӥ бам"%[item[1],item[2]]

static func destination_for(host):
	return destination(AT[host][0])

static func destination(id):
	for key in AT:
		if key not in ["girl","frog","cat","ball","apple"] and id in AT[key]:return key
	return ""

func where_to_find(id):
	var hosts=[]
	for key in AT:
		if id in AT[key]:hosts.append(g.sites[key].name if key in g.sites else g.task_host(key))
	return "  ·  ".join(hosts)

func page_to(n):
	tab=n
	index()

func index():
	clear(panel)
	panel.queue_redraw()
	entry=[]
	sheet=null
	art_cache.clear()
	button(panel,"Берлань",go_back,14,22,135,54)
	label(panel,g.task_host(spot) if spot!="" else "«Кизили» журналлэн ужъёсыз",150,18,740,62,34,g.GOLD)
	var done=0
	var page_count=ceili(filtered.size()/8.)
	for item in filtered:
		if g.completed_tasks.has(item[0]):done+=1
	for i in mini(8,filtered.size()-tab*8):
		var item=filtered[i+tab*8]
		var x=18+510*(i%2)
		var y=114+130*int(i/2)
		var ok=g.completed_tasks.has(item[0])
		button(panel,("✓  " if ok else "✦  " if g.hidden_task(item[0]) else "")+item[3],open.bind(item),x,y,492,70,ok)
		if spot=="":
			label(panel,"➜  "+where_to_find(item[0]),x,y+68,492,30,18,g.GOLD)
		label(panel,source(item),x,y+95,492,28,17)
	if page_count>1:
		button(panel,"←  Берлань",page_to.bind(tab-1),18,635,196,57).disabled=tab==0
		button(panel,"Азьлань  →",page_to.bind(tab+1),826,635,196,57,true).disabled=tab+1>=page_count
		label(panel,"%d / %d"%( [tab+1,page_count] ),792,18,225,54,21,g.GOLD)
	if spot!="":
		var icon={"pond":"duck","bank":"little"}.get(spot,spot)
		if spot in HOSTS:place(g.pic(panel,icon+".png"),396,330,248,211)
		label(panel,"Ужез быдтӥд ке, та интые бертод.",60,550,920,50,21)
	if spot=="":
		label(panel,"Ужез бырйы. Сюресэз возьматом!",216,624,608,40,22,g.GOLD)
	label(panel,"Быдтэмын   %d / %d"%[done,filtered.size()],219,665,600,36,19,g.GOLD)

func open(item):
	if item not in filtered:return
	if spot=="" or not g.at_task(spot,item[0]):
		g.follow_task(destination(item[0]),item[0])
		return
	if g.hidden_task(item[0]):
		g.clue(item[0])
		return
	entry=item
	tab=int(filtered.find(item)/8)
	step=0
	if item[0] in LESSONS:
		sequence=range(LESSONS[item[0]][1].size())
		sequence.shuffle()
	letters=""
	found=[]
	here=0

	solved=false
	clear(panel)
	panel.queue_redraw()
	art_cache.clear()
	sheet=g.tex("pages/%d-%d.jpg"%[item[1],item[2]]) if item[0] in ["memo","comic"] else null
	button(panel,"Берлань",index,12,17,144,52)
	label(panel,item[3],158,9,574,61,31,g.GOLD)
	button(panel,"Перевод",translate_step,735,17,142,52,true)
	button(panel,"Выльысь",open.bind(item),886,17,142,52)
	label(panel,item[4],0,75,1040,44,24)
	body=Control.new()
	panel.add_child(body)
	place(body,0,124,1040,445)
	var strip=Panel.new()
	panel.add_child(strip)
	strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var wash=StyleBoxFlat.new()
	wash.bg_color=Color("f9e3a8df")
	wash.set_corner_radius_all(23)
	strip.add_theme_stylebox_override("panel",wash)
	place(strip,40,586,816,51)
	note=label(panel,"",48,583,800,55,22,g.GOLD)
	add_guide(item[0])
	label(panel,source(item),44,650,664,52,21)
	button(panel,"Журналын усьты",g.source_page.bind(item[1],item[2]),732,650,284,52)
	draw_step()

func draw_step():
	if step>0:guide_bounce()
	clear(body)
	answer_buttons=[]
	match entry[0]:
		"talk":talk()
		"code":code()
		"duck":duck()
		"shadow":shadow()
		"flag":flag()
		"dots":dots()
		"maze":maze()
		"memo":memo()
		_:village_task()

func finish(message):
	var first_time=not g.completed_tasks.has(entry[0])
	solved=true
	g.completed_tasks[entry[0]]=true
	if g.target==spot or g.hunt.wanted==entry[0]:g.manual_place=false
	g.save_game()
	note.text=("★ +1   " if first_time else "✓  ")+message
	for b in answer_buttons:b.disabled=true
	button(panel,"Берлань",g.close_tasks,867,577,163,51,true)
	guide_face(true)

var misses=0
var miss_key=""
# Считает подряд идущие ошибки на одном шаге. После второй помощник
# подпрыгивает: это намёк, что на него можно нажать и получить перевод.
func oops():
	var key=str(entry[0])+":"+str(step)
	if key!=miss_key:
		miss_key=key
		misses=0
	misses+=1
	if misses>=2 and is_instance_valid(guide):
		if guide_motion:guide_motion.kill()
		guide.position.y=559
		guide_motion=guide.create_tween().set_loops(3)
		guide_motion.tween_property(guide,"position:y",535.,.16).set_trans(Tween.TRANS_SINE)
		guide_motion.tween_property(guide,"position:y",559.,.24).set_trans(Tween.TRANS_SINE)

func pick(value,expected,b):
	if solved:return
	if value!=expected:
		note.text={"talk":"Кин валэктэ? Мукет кылъёсты бырйы.","shadow":"Кизилиез но вужерзэ сак учкы.","flag":"Горд кизилиез шедьты.","duck":"Тылобурдолэн йыраз учкы."}[entry[0]]
		oops()
		return
	b.modulate=Color("a7ecaf")
	step+=1
	match entry[0]:
		"flag":finish("Шонер! Горд кизили.")
		"talk":
			label(b,str(step),3,4,43,43,21,g.INK)
			if step==7:finish("Ӟеч лу! Адӟиськытозь!")
			else:
				b.disabled=true
				note.text="Шонер!   %d / 7"%step
		"duck":
			if step==2:finish("Шонер!")
			else:duck_question()
		"shadow":
			b.disabled=true
			if step==6:finish("Вань вужеръёсты шедьтӥд!")
			else:
				note.text="Шонер!   %d / 6"%step
				show_star()

func choice(art_index,x,y,w,h,val):
	var b=button(body,"",func():pass,x,y,w,h)
	answer_buttons.append(b)
	picture(b,entry[0],art_index,6,6,w-12,h-12)
	b.pressed.connect(func():
		if b.disabled or solved:return
		var expected=step
		if entry[0]=="shadow":expected=[2,0,1,3,5,4][step]
		if entry[0]=="flag":expected=3
		pick(val,expected,b))
	return b

func talk():
	var lines=["Ӟечбур!","Чырткем!","Мар кариськод?","Мон легоен шудӥсько. Лыкты куное, ӵош шудом.","Лыкто.","Адӟиськытозь!","Ӟеч лу!"]
	var order=[2,5,0,3,6,1,4]
	for j in order.size():
		var i=order[j]
		var b=button(body,lines[i],talk_pick.bind(i,j),24+505*(j%2),5+108*int(j/2),485,98)
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size",27)
		answer_buttons.append(b)
	note.text="«Ӟечбур!» — «Чырткем!»"

func talk_pick(i,j):
	if not answer_buttons[j].disabled:pick(i,step,answer_buttons[j])

const KEY_LETTERS="ДИКНРСТУЫЯЬ"
const SYMBOLS=["✳","◊","☾","☆","✦","✿","□","♡","○","♥","△"]
func symbol(parent,i,x,y,w,h,sz):
	var l=label(parent,SYMBOLS[i],x,y,w,h,sz,Color(PaperArt.COLORS[i%7]))
	l.add_theme_font_override("font",g.body_font)
	l.add_theme_font_size_override("font_size",sz)
func code():
	place(g.rect(body,g.PAPER),8,0,193,441)
	for j in KEY_LETTERS.length():
		label(body,KEY_LETTERS[j],10,j*40,86,40,23,g.INK)
		symbol(body,j,91,j*40,90,40,29)
	place(g.rect(body,g.PAPER),282,8,601,126)
	var word=WORDS[step]
	for j in word.length():
		symbol(body,KEY_LETTERS.find(word[j]),582-50*word.length()+100*j,20,100,98,61)
	label(body,"Кыл   %d / 4     "%(step+1)+letters+"_ ".repeat(WORDS[step].length()-letters.length()),210,149,790,64,28)
	var key=KEY_LETTERS
	for j in key.length():
		var b=button(body,key[j],type_letter.bind(key[j]),231+123*(j%6),238+94*int(j/6),106,76)
		answer_buttons.append(b)
	note.text="Паллян пала учкы но букваез шедьты."

func type_letter(ch):
	if solved:return
	if ch!=WORDS[step][letters.length()]:
		note.text="Пусэз выльысь учкы."
		oops()
		return
	letters+=ch
	if letters==WORDS[step]:
		if step==3:
			draw_step()
			finish("КИДЫС · ТУРЫН · НЯНЬ · ТЫСЬ")
			return
		step+=1
		letters=""
	draw_step()

func duck():
	choice(0,111,74,384,324,0)
	choice(1,545,74,384,324,1)
	duck_question()

func duck_question():
	note.text=["Кытын айы ӵӧж?","Нош кытын мумы ӵӧж?"][step]
	if step==1:
		for b in answer_buttons:b.modulate=Color.WHITE

func flag():
	for i in 5:choice(i,10+i*205,109,195,205,i)
	note.text="Вить кизили пӧлысь огзэ бырйы."

var star
func show_star():
	if is_instance_valid(star):star.queue_free()
	star=picture(body,"star",step,22,96,270,265)

func shadow():
	show_star()
	for j in 6:choice([1,2,0,3,5,4][j],333+j%3*228,17+213*int(j/3),205,192,j)
	note.text="Котькуд кизилилэн аслэз вужерез."

func circle(x,y,diameter,cb):
	var b=button(body,"",cb,x-diameter*.5,y-diameter*.5,diameter,diameter)
	b.custom_minimum_size=Vector2.ZERO
	b.size=Vector2.ONE*diameter
	for mode in ["normal","hover","pressed","disabled"]:
		var st=StyleBoxFlat.new()
		st.set_corner_radius_all(40)
		st.bg_color=Color("16645930") if mode=="normal" else Color("ffc74199")
		st.set_border_width_all(2)
		st.border_color=Color("216b6999")
		b.add_theme_stylebox_override(mode,st)
	return b

func dots():
	place(g.rect(body,g.PAPER),285,0,470,445)
	label(body,"◡",465,161,110,82,38,g.INK)
	var line=Line2D.new()
	body.add_child(line)
	line.default_color=Color("ca572b")
	line.width=4
	for i in DOTS.size():
		var p=Vector2(308,0)+Vector2(DOTS[i][0]-370,DOTS[i][1]-144)*1.25
		var b=circle(p.x,p.y,46,connect_dot.bind(i,line,p))
		b.text=str(i+1)
		b.add_theme_font_size_override("font_size",23)
		answer_buttons.append(b)
	note.text="1-ысен кутскы."

func connect_dot(i,line,p):
	if solved:return
	if i!=step:
		note.text="Шедьты — %d."%(step+1)
		return
	line.add_point(p)
	answer_buttons[i].disabled=true
	step+=1
	note.text="Азьлань — %d."%(step+1)
	if step==16:
		line.add_point(line.points[0])
		finish("Кизили пӧрмиз!")

func coord(i):
	return Vector2(POINTS[i][0]+133,POINTS[i][1]-536)

func maze():
	place(g.rect(body,Color("d8dfaa")),133,0,773,445)
	for width in [24,19]:
		for branch in ROUTES:
			var trail=Line2D.new()
			trail.width=width
			trail.default_color=Color("bd894a" if width==24 else "fff2c4")
			trail.begin_cap_mode=Line2D.LINE_CAP_ROUND
			trail.end_cap_mode=Line2D.LINE_CAP_ROUND
			trail.joint_mode=Line2D.LINE_JOINT_ROUND
			for i in branch:trail.add_point(coord(i))
			body.add_child(trail)
	for i in FUNGI:
		var p=coord(i)
		picture(body,"mushroom",0,p.x-23,p.y-25,46,48).name="Cap"+str(i)
	var goal=coord(21)
	label(body,"★",goal.x-26,goal.y-30,52,60,35,Color("c8631c"))
	for j in 6:picture(body,"twins",j,135+22*(j%2),j*68,80,81)
	refresh_maze()

func refresh_maze():
	for b in map_nodes.values():b.queue_free()
	map_nodes.clear()
	links.clear()
	for route in ROUTES:
		for i in range(1,route.size()):
			if route[i-1]==here:links.append(route[i])
			if route[i]==here:links.append(route[i-1])
	for i in links+[here]:
		var p=coord(i)
		var b=circle(p.x,p.y,48,walk.bind(i))
		map_nodes[i]=b
		b.text="●" if i==here else "○"
		b.add_theme_color_override("font_color",Color("c13b21") if i==here else g.INK)
		b.disabled=i==here
		b.add_theme_color_override("font_disabled_color",Color("ac3820"))
	note.text="Губиос   %d / %d     ·     Горд пус — тон."%[found.size(),FUNGI.size()]
	if here==21:
		if found.size()==FUNGI.size():finish("Вань губиос кудыын!")
		else:note.text="Кылем губиос — %d. Берлань берты."%(FUNGI.size()-found.size())

func walk(i):
	if solved or not links.has(i):return
	here=i
	if i in FUNGI and not found.has(i):
		found.append(i)
		var p=coord(i)
		body.get_node("Cap"+str(i)).hide()
		label(body,"✓",p.x-18,p.y-22,36,44,31,g.INK)
	refresh_maze()

var deck=[]
var first=-1
var missed=-1
func memo():
	var other=g.tex("pages/10-15.jpg")
	var crops=[[189,168,110,171,620],[189,365,110,171,620],[14,31,110,171,620],[14,224,110,171,620],[14,418,110,171,620],[248,182,171,110,620],[248,431,171,110,620]]
	var original=sheet
	deck=[0,1,2,3,4,5,6,0,1,2,3,4,5,6]
	deck.shuffle()
	first=-1
	missed=-1
	for i in deck.size():
		var k=deck[i]
		var b=button(body,"✦",flip.bind(i),6+i%7*148,12+int(i/7)*217,137,202)
		b.add_theme_font_size_override("font_size",38)
		sheet=other if k>=2 else original
		var art=image(b,crops[k],8,7,121,188)
		if k>=5:
			art.size=Vector2(188,121)
			art.position=Vector2(129,7)
			art.rotation=PI/2
		art.name="Art"
		art.visible=false
		answer_buttons.append(b)
	sheet=original
	note.text="Сизьым пар шедьты."

func flip(i):
	if solved or (i==first and missed==-1) or answer_buttons[i].disabled:return
	if missed!=-1:
		for j in [first,missed]:
			answer_buttons[j].get_node("Art").visible=false
			answer_buttons[j].text="✦"
		first=-1
		missed=-1
	var b=answer_buttons[i]
	b.text=""
	b.get_node("Art").visible=true
	if first==-1:
		first=i
		note.text="Кыкетӥ карточкаез усьты."
	elif deck[i]==deck[first]:
		b.disabled=true
		answer_buttons[first].disabled=true
		first=-1
		step+=1
		note.text="Шонер!   %d / 7"%step
		if step==7:finish("Вань сизьым парез шедьтӥд!")
	else:
		missed=i
		note.text="Суредъёс пӧртэмесь. Выльысь учкы."
		oops()

# Digital versions keep the source questions and answer keys.
const COUNT_QUESTIONS={
	"garden":[["Кӧня кешыр будэ убоын?",3],["Кӧня гордкушман мерттэм Кати?",3],["Кӧня помидорез вуэм нылашлэн?",5]],
	"catmath":[["Коӵышлэн кӧня пыдыз?",4],["Одӥг пыд вылын кӧня гож?",2],["Ньыль пыд вылын кӧня гож?",8]]
}
const SCENES={
	"balls":[
		[[206,308,48,47,660],[216,369,27,26,660],[224,418,13,14,660],[179,451,108,75,660],[102,549,186,109,660]],
		["Тӧдьы но сьӧд буёло футбол тупез шедьты.","Кыӵе туп дыня кадь?","Теннисэн шудон туп — гоно, яркыт вож буёло.","Ӝӧквыл теннис шудон туп пичи гинэ, буёлэз тӧдьы яке нап-ӵуж."],
		[0,3,1,2],"Вань тупъёсты шедьтӥд!"],
	"music":[
		[[429,16,207,198,890],[420,234,214,102,890],[264,339,164,141,890]],
		["Кин гармонэн шудэ?","Кин эктэ?","Ву вылын мар сяськая?"],
		[2,0,1],"Шонер!"],
	"snow":[
		[[225,73,170,135,620],[149,156,135,128,620],[329,144,104,144,620]],
		["Лымыпоглэн ӵужонэз вань, йыр вылаз шушы пуке.","Лымыпоглэн нырыз — йӧӟузыри, йыр вылаз ведраез лыз буёло.","Лымыпоглэн ӵужонэз ӧвӧл, йыр вылаз ведраез горд буёло."],
		[1,2,0],"Куинь лымыпогез но шедьтӥд!"]
}
const PANELS=[[37,73,163,321,620],[209,73,188,157,620],[210,231,187,166,620],[33,400,366,186,620]]
var sequence=[]
func tile(region,x,y,w,h,i):
	var b=button(body,"",respond.bind(i),x,y,w,h)
	image(b,region,5,5,w-10,h-10)
	answer_buttons.append(b)

# Questions, answers and the answer index for each question. Page coordinates use height 520.
const TIMES=["Тол","Тулыс","Гужем","Сӥзьыл"]
const Journal=preload("res://journal.gd")
const LESSONS={
	"boats":[["Кӧня кораблик?","Кӧня шунды?","Кӧня флаг?"],["1","2","3","4"],[2,0,2],[]],
	"food":[["Кытын мильым?","Кытын щи?","Кытын сюкасэн сиён?"],["1","2","3"],[1,0,2],[]],
	"feet":[["Пунылэн","Ӵӧжлэн","Кечлэн","Куреглэн"],["1","2","3","4"],[2,1,0,3],[]],
	"kittens":[["Мурка","Шустрик","Тобик"],["1","2","3"],[2,0,1],[]],
	"dog":[["Пунылэн пельыз","Пунылэн ошейникез","Медаль"],["Сьӧд","Вож","Ӵуж","Горд"],[0,1,2],[]],
	"sunflower":[["Сяська","Куар"],["Сьӧд","Вож","Ӵуж","Горд"],[2,1],[]],
	"bag":[["Марен гожто?","Марен тупат гож нюло?","Марен бумагаез кырӟало?","Мар лыдӟо?"],["Ручка","Линейка","Ножницы","Книга"],[0,1,2,3],[]],
	"insects":[["Кӧня бубыли?","Кӧня стрекоза?","Ваньмыз кӧня суред?"],["1","2","6","8"],[1,0,3],[]],
	"birch":[["Кызьпулэн кышез","Йыр вылаз","Турын"],["Тӧдьы","Вож","Горд","Лыз"],[0,2,1],[]],
	"fox":[["Ваньмыз кӧня ӟичы?","Кӧня ӟичы кыз дорын?","Кӧня кузьым?"],["1","2","3","4"],[2,1,0],[]],
	"rain":[["Сапегъёс","Штан","Турын"],["Лыз","Вож","Тӧдьы","Горд"],[3,0,1],[]],
	"colours":[["Шунды   6 − 4","12 − 5","4 + 2"],["Вож","Ӵуж","Лыз","Горд"],[1,0,2],[]],

	"fish":[["Кузьдалаез 5 сантиметр, быжыз яркыт.","Айыослэн быж плавниксы меч кадь йылсо.","Яркыт буёло пичи чорыг, мугорыз 4 сантиметр гинэ.","Кузьдалаез 20 сантиметр, быжыз виштыё."],["Гуппи","Меченосец","Неон","Зарни чорыг"],[0,1,2,3],[60,140,301,360,520]],
	"winter":[["Кар лэсьтэ лӥялъёс улэ.","Гузэ туж чылкыт возе. Шуныт кариське ке, карысьтыз пота.","Сӥзьыл трос сиське, кӧй люка.","Трос кузя люкасько, кӧс жуг-жаг, силё улэ интыясько."],[[74,235,91,64,520],[224,214,119,82,520],[52,366,199,119,520],[153,131,84,53,520]],[0,1,2,3],[]],
	"nests":[["Кыӵе уморто тужгес но вылӥын?","Нош тужгес но улӥын?","Кыӵе уморто шоряз?"],[[43,64,33,45,520],[73,116,40,44,520],[50,162,36,43,520]],[0,2,1],[9,40,207,200,520]],
	"rebus":[["ЛЫ + З","В + ЫЖ","КИ + Н","Т + УЖ"],["КИН","ТУЖ","ЛЫЗ","ВЫЖ"],[2,3,0,1],[]],
	"berries":[["Эмезь","Льӧм","Боры","Гоносутэр","Сутэр"],[[142,141,72,70,520],[142,210,72,70,520],[142,280,72,69,520],[142,350,72,70,520],[142,421,72,71,520]],[0,1,2,3,4],[]],
	"bread":[["Нырысь мар каро?","Собере мар каро?","Собере мар каро?","Собере мар каро?","Бӧрын мар каро?"],["Тулыс бусыез гыро","Чабей кизё","Гужем пумын арало","Пызь изо","Пызьлэсь нянь пыжо"],[0,1,2,3,4],[32,234,290,189,520]],
	"seasons":[["Усе тӧдьы лымы.","Лымы улысь сяська потэ.","Пыласько ини эшъёс.","Кыдыра ни кезьыт зор."],TIMES,[0,1,2,3],[115,69,137,438,520]],
	"months":[["Инвожо","Толшор","Куарусён","Южтолэзь","Коньывуон","Тулыспал","Гудырикошкон","Куартолэзь","Толсур","Оштолэзь","Шуркынмон","Пӧсьтолэзь"],TIMES,[2,0,3,1,3,0,2,1,0,1,3,2],[]],
	"riddles":[["Толалтэ со туж кезьыт, кӧшкемыт вузэ, нош гужем шуныт, небыт омыреныз веша.","Тӧдьы бубылиос вылӥысь усё, музъемез тӧдьы шобретэн шобырто.","Та пӧйшур гужем емышъёс сие, толалтэ гуын изе.","Толалтэ шыпыт кылле, нош гужем куараен бызе.","Толалтэ со тӧдьы, нош гужем пурысь."],["Тӧл","Лымы","Гондыр","Шур","Лудкеч"],[0,1,2,3,4],[30,181,83,117,520]]
}
func lesson():
	var id=entry[0]
	var data=LESSONS[id]
	var count=data[1].size()
	var art=id in ["rebus","nests","fish","bread","seasons","riddles"]
	var left=332 if art else 24
	if id in Journal.CLIPS:
		left=430
		var pic=TextureRect.new()
		body.add_child(pic)
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var file="quest"+id+".webp"
		if not art_cache.has(id):
			art_cache[id]=g.tex(file) if FileAccess.file_exists("res://data/"+file) else ImageTexture.create_from_image(Journal.clip(id))
		pic.texture=art_cache[id]
		place(pic,8,7,405,430)
		# Numbers stay beside their drawings even when the answer buttons shuffle.
		if id in ["food","feet"]:
			var anchors=[81,202,323] if id=="food" else [92,154,234,319]
			for i in anchors.size():label(body,str(i+1),anchors[i]-18,286,52,48,31,g.GOLD)
		elif id=="kittens":
			for i in 3:label(body,str(i+1),1,51+141*i,47,50,31,g.GOLD)
		elif id=="colours":
			for i in 4:
				var key=["7","2","6","4"][i]
				label(body,key,442+137*i,347,106,65,41,[Color("518429"),Color("c89c00"),Color("176699"),Color("b63223")][i])
	elif art:
		var scene={"nests":"birch","riddles":"snow"}.get(id,id)
		picture(body,scene,step if id in ["rebus","seasons"] else 0,12,14,301,412)
	var prompt=label(body,data[0][step],left,0,1020-left,144,24 if id in ["riddles","fish","winter"] else 32)
	prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if id=="winter":
		for j in count:art_tile(id,sequence[j],14+255*j,152,242,242,sequence[j])
	elif id=="nests":
		for j in count:art_tile(id,sequence[j],333+229*j,156,217,248,sequence[j])
	elif id=="berries":
		for j in count:art_tile(id,sequence[j],16+j*203,163,190,224,sequence[j])
	else:
		var w=int((1020-left)/2)
		for j in count:
			var i=sequence[j]
			var b=button(body,data[1][i],respond.bind(i),left+(j%2)*w,150+int(j/2)*94,w-12,80)
			b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			b.disabled=id=="bread" and i<step
			if b.disabled:b.text="✓  "+b.text
			answer_buttons.append(b)
	note.text="%d / %d"%[step+1,data[2].size()]

# Three small rows from the magazine colour puzzle, one gap per row.
const ROWS=[[0,2,8],[1,6,4],[7,3,5]]
const GAPS=[1,2,0]
const TRIOS=["ӞАФ","ЗЕЖ","ГОЧ","СКЦ","ЕБХ","УРЩ","ДЫЮ","ЗЛЪ","ЫАЮ","ДЯЖ","МИЬ","ЙЫФ","РЫЩ","ЗЛХ"]
const SAYING="Ӟазег оске бурдызлы, адями — йырызлы."

func puzzle(id):
	sequence=[0,1,2]
	sequence.shuffle()
	if id=="snake":
		picture(body,"snake",0,16,8,378,268)
		var trio=TRIOS[step]
		label(body,trio[0]+"   "+trio[1]+"   "+trio[2],404,0,600,154,56,g.GOLD)
		var options=[trio.left(2),trio.right(2),trio[0]+trio[2]]
		for j in 3:
			var i=sequence[j]
			answer_buttons.append(button(body,options[i],respond.bind(i),402+j*205,176,187,115))
		label(body,letters,10,322,1020,91,32,g.GOLD)
		note.text="%d / %d"%[step+1,TRIOS.size()]
	else:
		var row=ROWS[step]
		for j in 3:
			if j==GAPS[step]:label(body,"?",239+j*190,12,174,162,66,g.GOLD)
			else:picture(body,"buttons",row[j],239+j*190,12,174,162)
		for j in 3:
			var i=sequence[j]
			art_tile("buttons",row[i],239+j*190,243,174,173,i)
		note.text="%d / 3"%(step+1)

func village_task():
	var id=entry[0]
	if id in ["snake","buttons"]:puzzle(id)
	elif id in LESSONS:
		lesson()
	elif id in COUNT_QUESTIONS:
		if id=="garden":
			var page=ColorRect.new()
			page.color=Color("fff9ef")
			page.mouse_filter=Control.MOUSE_FILTER_IGNORE
			body.add_child(page)
			place(page,7,6,546,434)
			for row in 3:
				var count=COUNT_QUESTIONS[id][row][1]
				var pitch=530.0/count
				for col in count:
					picture(page,"veg",row,8+pitch*col,4+row*142,pitch,139)
		else:picture(body,id,0,7,6,546,434)
		for j in 9:
			answer_buttons.append(button(body,str(j+1),respond.bind(j+1),589+144*(j%3),51+122*int(j/3),123,96))
		note.text=COUNT_QUESTIONS[id][step][0]
		note.add_theme_font_override("font",g.body_font)
		note.add_theme_font_size_override("font_size",29)
		for choice in answer_buttons:
			choice.add_theme_font_size_override("font_size",49)
	elif id in SCENES:
		var slices=SCENES[id][0]
		var w=int(1000/slices.size())
		for j in slices.size():art_tile(id,j,24+j*w,68,w-12,304,j)
		note.text=SCENES[id][1][step]
	elif id=="masks":
		picture(body,"mask",[1,3,4,0,2][step],405,0,230,177)
		for j in 5:art_tile("bird",j,15+j*204,201,194,228,j)
		note.text="Маска   %d / 5"%(step+1)
	elif id=="twins":
		for j in 8:art_tile("twins",j,38+244*(j%4),5+222*int(j/4),227,209,j)
		note.text="Нырысетӥ писпуэз бырйы."
	elif id=="comic":
		sequence=[2,0,3,1]
		for j in 4:tile(PANELS[sequence[j]],12+256*j,17,245,404,j)
		note.text="Нырысь мар луиз?"

func respond(i):
	if solved:return
	var id=entry[0]
	if id in ["snake","buttons"]:
		if i!=(0 if id=="snake" else GAPS[step]):
			note.text="Выльысь учкы."
			oops()
			return
		if id=="snake":letters+=TRIOS[step].left(2)
		step+=1
		if id=="snake" and step==TRIOS.size():
			clear(body)
			label(body,SAYING,0,122,1040,165,36,g.GOLD)
			finish("Шонер!")
		elif id=="buttons" and step==3:
			clear(body)
			for r in 3:
				for c in 3:picture(body,"buttons",ROWS[r][c],308+145*c,4+145*r,133,133)
			finish("Шонер!")
		else:draw_step()
		return
	if id in LESSONS:
		var answers=LESSONS[id][2]
		if i!=answers[step]:
			note.text="Выльысь учкы.   %d / %d"%[step+1,answers.size()]
			oops()
			return
		step+=1
		if step==answers.size():finish("Шонер!")
		else:draw_step()
		return
	if id=="twins":
		if i in found:return
		found.append(i)
		answer_buttons[i].modulate=Color("f9d174")
		if found.size()==1:
			note.text="Табере сыӵе ик писпуэз шедьты."
		elif 0 in found and 6 in found:
			finish("Шонер! Кык одӥг кадь писпу!")
		else:
			for j in found:answer_buttons[j].modulate=Color.WHITE
			found.clear()
			note.text="Писпуос пӧртэмесь. Выльысь учкы."
			oops()
		return
	if id=="comic":
		if sequence[i]!=step:
			note.text="Кытчы пуны бызе? Сак учкы."
			oops()
			return
		answer_buttons[i].disabled=true
		label(answer_buttons[i],str(step+1),0,344,245,54,25,g.INK)
		step+=1
		if step==4:finish("Пуны бакаез шедьтӥз! Вера, кызьы со луиз.")
		else:note.text="Мукет суредэз бырйы.   %d / 4"%step
		return
	var expected
	var total
	var message
	if id in COUNT_QUESTIONS:
		expected=COUNT_QUESTIONS[id][step][1]
		total=3
		message="Ваньзэ лыдъяд!" if id=="garden" else "Котькуд пыд вылын кык гож. Ваньмыз тямыс!"
	elif id=="masks":
		expected=[1,3,4,0,2][step]
		# Use the order of the printed key on page 18.
		total=5
		message="Вань тылобурдоосты шедьтӥд!"
	else:
		expected=SCENES[id][2][step]
		total=SCENES[id][1].size()
		message=SCENES[id][3]
	if i!=expected:
		note.text="Выльысь учкы.  "+(COUNT_QUESTIONS[id][step][0] if id in COUNT_QUESTIONS else "Синъёссэ сак учкы." if id=="masks" else SCENES[id][1][step])
		oops()
		return
	step+=1
	if step==total:finish(message)
	else:draw_step()

const RU={
	"boats":["Сосчитай, что видишь у реки.","Сколько бумажных корабликов на воде?","Сколько солнц на небе?","Сколько флажков на корабликах?"],
	"food":["Найди блюдо на прилавке. Считай слева направо.","Где стопка блинов?","Где кастрюля щей?","Где миска с окрошкой?"],
	"feet":["Чьи ноги видны под забором? Считай пары слева направо.","Найди лапы собаки.","Найди лапки утки.","Найди копытца козы.","Найди лапки курицы."],
	"kittens":["Узнай кошек по рассказам детей. Считай рисунки сверху вниз.","На каком рисунке Мурка?","На каком рисунке Шустрик?","На каком рисунке Тобик?"],
	"dog":["Рассмотри портрет собаки у фермы.","Какого цвета ухо собаки?","Какого цвета ошейник?","Какого цвета медальон?"],
	"sunflower":["Присмотрись к подсолнуху в поле.","Какого цвета лепестки?","Какого цвета лист?"],
	"bag":["Помоги собраться в школу перед поездкой.","Чем пишут?","Чем проводят прямую линию?","Чем режут бумагу?","Что читают?"],
	"insects":["Понаблюдай за насекомыми у болота.","Сколько бабочек на странице?","Сколько стрекоз?","Сколько всего насекомых?"],
	"birch":["Найди дятла на старой берёзе.","Какой основной цвет у бересты?","Какого цвета шапочка у дятла?","Какого цвета трава?"],
	"fox":["Рассмотри, кто встречает лису на другом конце дорожки.","Сколько лис на всей странице?","Сколько лис у ёлки?","Сколько подарков на санках?"],
	"rain":["После дождя на мосту вспомни цвета с рисунка.","Какого цвета сапоги?","Какого цвета штанишки?","Какого цвета трава?"],
	"colours":["Раскрась утро по ключу внизу страницы. Вычисли ответ и выбери его цвет.","Солнце. Какой цвет соответствует разности 6 и 4?","Шапка. Какой цвет соответствует разности 12 и 5?","Куртка. Какой цвет соответствует сумме 4 и 2?"],

	"rebus":["Соедини части слева направо и выбери получившееся слово.","К слову «кость» добавь З.","Поставь В перед словом «овца».","К слову «рука» добавь Н.","Поставь Т перед словом «уж»."],
	"winter":["Кто спит зимой? Выбери рисунок по описанию.","Строит домик под листьями.","Содержит нору в чистоте. В оттепель выходит наружу.","Осенью много ест и накапливает жир.","Собираются вместе под сухими ветками и хворостом."],
	"nests":["Посмотри на берёзу. Выбери скворечник.","Какой выше всех?","Какой ниже всех?","Какой посередине?"],
	"snake":["Убери каждую третью букву и собери пословицу.","Читай тройку слева направо. Нажми на две оставшиеся буквы в том же порядке."],
	"fish":["Кто живёт в аквариуме Стёпы? Выбери рыбку по описанию.","Длина 5 см, яркий хвост.","У самцов хвостовой плавник заострён как меч.","Маленькая яркая рыбка длиной всего 4 см.","Длина 20 см, раздвоенный хвост. Зарни чорыг — золотая рыбка."],
	"buttons":["Заполни ряд пуговиц.","Выбери снизу пуговицу, которой нет в верхнем ряду. Смотри на цвет и дырочки."],
	"berries":["Найди ягоду по её названию.","Малина","Черёмуха","Клубника","Крыжовник","Смородина"],
	"bread":["Помоги Ване. Выбери по порядку, как из зерна получается хлеб.","Что делают весной первым делом?","Что делают на вспаханном поле?","Что делают в конце лета?","Как из зерна получить муку?","Что делают из муки?"],
	"seasons":["К какому времени года подходит строчка? Тол — зима, тулыс — весна, гужем — лето, сӥзьыл — осень.","Падает белый снег.","Из-под снега появляется цветок.","Друзья уже купаются.","Уже стучит холодный дождь."],
	"months":["Выбери время года. Тол — зима, тулыс — весна, гужем — лето, сӥзьыл — осень.","Июнь","Январь","Сентябрь","Март","Октябрь","Февраль","Август","Май","Декабрь","Апрель","Ноябрь","Июль"],
	"riddles":["Отгадай загадку. Тӧл — ветер, лымы — снег, гондыр — медведь, шур — река, лудкеч — заяц.","Зимой обжигает холодом, летом обдувает тёплым воздухом.","Белые бабочки слетают сверху и укрывают землю белым одеялом.","Летом этот зверь ест ягоды, зимой спит в берлоге.","Зимой тихо лежит, летом с шумом бежит.","Зимой белый, летом серый."],
	"talk":["Приходи в гости! Расставь реплики по порядку. Начни с «Ӟечбур!».",
		"Ӟечбур! — Привет!    Чырткем! — И тебе привет!\nМар кариськод? — Что делаешь?\nМон легоен шудӥсько. — Я играю в лего.\nЛыкты куное, ӵош шудом. — Приходи в гости, поиграем вместе.\nЛыкто. — Приду.    Адӟиськытозь! — До свидания!\nӞеч лу! — Пока!"],
	"code":["Что едят утки? Разгадай слова и заполни пустые клетки.","Сверяй знаки с ключом слева и выбирай удмуртские буквы."],
	"duck":["Найди папу и маму утёнка.","Где папа?","А где мама?"],
	"flag":["Какая звезда изображена на флаге Удмуртии?","Выбери одну звезду из пяти."],
	"shadow":["Чья это тень?","Подбери каждой звезде её тень. Сравни форму лучей."],
	"dots":["Соедини точки по порядку. Какая фигура получится?","Нажми на число %d."],
	"maze":["Помоги Кизили собрать все грибы в корзинку.","Красная метка показывает, где ты. Выбирай соседние точки на тропинке."],
	"memo":["Найди семь пар одинаковых картинок.","Открывай по две карточки и запоминай, где какая картинка."],
	"garden":["Огород Кати. Рассмотри рисунок и выбери число.","Сколько морковок растёт на грядке?","Посчитай свёклу на грядке Кати.","Сколько помидоров у девочки созрело?"],
	"balls":["Найди мяч по описанию.","Найди чёрно-белый футбольный мяч.","Какой мяч похож на дыню?","Теннисный мяч пушистый и ярко-зелёный.","Мяч для настольного тенниса совсем маленький, белый или оранжевый."],
	"masks":["Птицы","Рассмотри маску и найди птицу, на которую она похожа."],
	"twins":["Найди два одинаковых дерева.","Выбери одно дерево, а потом найди точно такое же."],
	"music":["Лягушки. Рассмотри рисунки и выбери ответ.","Кто играет на гармошке?","Кто танцует?","Что цветёт на воде?"],
	"catmath":["Помоги коту Вовику сосчитать полоски.","Сколько у кота лап?","Сколько полосок на одной лапе?","Сколько полосок на четырёх лапах?"],
	"comic":["Смотри, кого я нашёл!","Расставь картинки по порядку. Начни с дороги. Куда бежит собака?"],
	"snow":["Найди снеговика по описанию.","У него есть борода, а на голове сидит мышка.","Вместо носа у него сосулька, на голове синее ведро.","У него нет бороды, а на голове красное ведро."]
}
var help_panel:ColorRect
func hide_translation():
	help_panel.hide()
	help_panel.queue_free()
	help_panel=null

func translate_step():
	if help_panel:return
	var lines=RU[entry[0]]
	var message=lines[mini(step+1,lines.size()-1)]
	if entry[0]=="dots":message=message%(step+1)
	if solved:message="Гусь надеется на крылья, а человек — на голову." if entry[0]=="snake" else "Задание выполнено!"
	help_panel=ColorRect.new()
	help_panel.color=Color("fff6e2")
	help_panel.draw.connect(contour.bind(help_panel,Rect2(10,12,1020,696),TEAL,30,2.4))
	panel.add_child(help_panel)
	place(help_panel,0,0,1040,720)
	guide.move_to_front()
	label(help_panel,entry[3],10,35,1020,68,31,g.GOLD)
	var description=label(help_panel,lines[0],60,112,920,115,27)
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var detail=label(help_panel,message,60,225,920,295,23)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for text_line in [description,detail]:
		text_line.add_theme_font_override("font",g.body_font)
		text_line.add_theme_font_size_override("font_size",31)
	button(help_panel,"Вернуться к заданию",hide_translation,340,535,360,61,true)
	label(help_panel,source(entry),0,650,1040,52,21)
