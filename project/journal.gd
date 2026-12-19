extends RefCounted
# Normalized page regions, shared by the desktop reader and web exporter.
const CLIPS={
	"boats":[4,12,Rect2(0,0.32,0.66,0.68)],
	"food":[9,11,Rect2(0,0.06,1,0.13)],
	"feet":[4,17,Rect2(0,0.69,1,0.23)],
	"kittens":[2,12,Rect2(0,0.12,1,0.86)],
	"dog":[5,12,Rect2(0,0.26,0.68,0.74)],
	"sunflower":[2,4,Rect2(0.065,0.718,0.39,0.245)],
	"bag":[8,12,Rect2(0.045,0.14,0.91,0.39)],
	"insects":[6,13,Rect2(0,0,1,1)],
	"birch":[5,13,Rect2(0.66,0.08,0.34,0.58)],
	"fox":[10,13,Rect2(0,0,1,1)],
	"rain":[7,3,Rect2(0,0.34,1,0.66)],
	"colours":[4,15,Rect2(0,0,1,1)],
}

static func clip(id):
	var info=CLIPS[id]
	var page=Image.load_from_file("res://data/pages/%d-%d.jpg"%[info[0],info[1]])
	var size=Vector2(page.get_size())
	var box=info[2]
	var im=page.get_region(Rect2i(box.position*size,box.size*size))
	var scale=minf(1.,800./maxi(im.get_width(),im.get_height()))
	if scale<1:im.resize(roundi(im.get_width()*scale),roundi(im.get_height()*scale),Image.INTERPOLATE_LANCZOS)
	return im
