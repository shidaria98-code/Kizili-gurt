extends Control
# Torn edge and rowan sprigs framing the magazine masthead.
func sprig(origin,s):
	var wood=Color("80503c")
	var palette=[Color("b65332"),Color("dc773a"),Color("b5a239"),Color("798d45")]
	var at=origin
	for i in 8:
		var end=origin+Vector2(s*(10*i+i*i*.49),-7*i+.62*i*i)
		draw_line(at,end,wood,2.1,true)
		at=end
		if i<2:continue
		for side in [-1,1]:
			var d=Vector2(s*13,side*(15+i*.9)).rotated(-s*.23)
			var n=d.orthogonal()*.22
			draw_colored_polygon(PackedVector2Array([at,at+d*.43+n,at+d*.78+n*.68,at+d,at+d*.46-n]),palette[(i+side)%4])
			draw_line(at,at+.78*d,wood,.75,true)
	for j in 9:
		var berry=origin+Vector2(s*(8+(j%3)*10),5+int(j/3)*8+sin(j)*3)
		draw_circle(berry,5.6,Color("be422b"))
		draw_circle(berry-Vector2(1.4,1.8),1.6,Color("ffb474"))

func _draw():
	var paper=PackedVector2Array()
	var rng=RandomNumberGenerator.new()
	rng.seed=64
	for j in 4:
		var a=[Vector2(0,0),Vector2(size.x,0),size,Vector2(0,size.y)]
		for i in 75:
			paper.append(a[j].lerp(a[(j+1)%4],i/75.)+Vector2(rng.randf_range(-2.,2.),rng.randf_range(-2.,2.)))
	draw_set_transform(Vector2(6,9))
	draw_colored_polygon(paper,Color("34221655"))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(paper,Color("fff3d4"))
	for i in 5500:
		draw_circle(Vector2(rng.randf()*size.x,rng.randf()*size.y),rng.randf_range(.3,1.45),Color("8b551010"))
	draw_rect(Rect2(Vector2(11,11),size-Vector2(22,22)),Color("d4a762"),false,1.4)
	sprig(Vector2(11,56),1)
	sprig(Vector2(size.x-11,56),-1)
	for i in 2:
		var x=44+i*(size.x-88)
		for j in 4:
			var d=Vector2(0,13).rotated(j*PI/4)
			draw_line(Vector2(x,126)-d,Vector2(x,126)+d,Color("bd4b36"),3,true)
