extends Control
var finger=-1
var value=Vector2.ZERO

func reset():
	finger=-1
	value=Vector2.ZERO
	queue_redraw()

func handle(e):
	var touch=e is InputEventScreenTouch or e is InputEventScreenDrag
	if not touch and not e is InputEventMouse:return false
	if not touch and e.device==InputEvent.DEVICE_ID_EMULATION:return false
	var id=e.index if touch else -2
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:return false
	var delta=e.position-get_global_rect().get_center()
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if not e.pressed:
			if id!=finger:return false
			reset()
			return true
		if finger!=-1 or delta.length()>116.:return false
		finger=id
	if id!=finger:return false
	value=delta.normalized()*smoothstep(10.,79.,delta.length())
	queue_redraw()
	return true

func _draw():
	var c=size*.5
	draw_circle(c,109,Color("164637aa"))
	draw_arc(c,104,0,TAU,64,Color("ffefb9db"),4,true)
	for i in 4:
		var v=Vector2.UP.rotated(i*PI*.5)
		var a=c+v*87.
		draw_polyline(PackedVector2Array([a-v*11.+v.orthogonal()*11.,a,a-v*11.-v.orthogonal()*11.]),Color("fff6d8"),5,true)
	var p=c+value*65.
	draw_circle(p+Vector2(0,5),43,Color("14372daa"))
	draw_circle(p,41,Color("f7c457"))
	draw_arc(p,36,0,TAU,40,Color("fff4bf"),3,true)
