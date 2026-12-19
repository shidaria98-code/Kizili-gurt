extends RefCounted
# Small ink illustrations. Each drawing uses its own 200-unit square.
const K="493937"
const W="fff8dd"
const R="d94732"
const O="ef8a32"
const Y="faca4d"
const G="729440"
const T="247568"
const B="438ca6"
const P="945884"
const N="2c4052"
const S="e6b07e"
const COLORS=[R,Y,B,G,P,T,O]
var ink=""
var width=200
var height=200

func path(d,c="none",edge=K,w=2):
	ink+='<path d="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[d,paint(c),paint(edge),w]

func paint(c):
	return "none" if c=="none" else "#"+c

func oval(x,y,rx,ry,c,edge="none",w=2,angle=0):
	ink+='<ellipse cx="%s" cy="%s" rx="%s" ry="%s" transform="rotate(%s %s %s)" fill="%s" stroke="%s" stroke-width="%s"/>'%[x,y,rx,ry,angle,x,y,paint(c),paint(edge),w]

func dot(x,y,r,c,edge="none",w=2):
	oval(x,y,r,r,c,edge,w)

func group(x,y,s=1,a=0):
	ink+='<g transform="translate(%s %s) rotate(%s) scale(%s)">'%[x,y,a,s]

func end():
	ink+='</g>'

func eye(x,y,r=5):
	dot(x,y,r,K)
	dot(x-r*.32,y-r*.38,r*.33,W)

func wash(c="f4dfaa"):
	oval(100,103,87,83,c,"none",0,9)
	oval(94,105,82,84,c)
	for j in 17:
		var a=j*2.39
		dot(100+90*cos(a),103+88*sin(a),1+j%3,c)

func leaf(x,y,s,a,c=G):
	group(x,y,s,a)
	path("M0 0 Q-25 -14 0 -41 Q22 -18 0 0",c,K,1.3)
	path("M0 1 L0 -31 M0 -10 L7 -19 M0 -17 L-6 -24","none","efd878",1.3)
	end()

func flower(x,y,s,c=W):
	group(x,y,s)
	for j in 6:
		oval(7*cos(j*PI/3),7*sin(j*PI/3),6,4,c,"none",1,j*60)
	dot(0,0,4,Y,K,1)
	end()

func star(i,shade=false,flag=false):
	var c=COLORS[i]
	var d=""
	if flag and i==3:
		d="M73 13 L100 39 127 13 127 73 187 73 161 100 187 127 127 127 127 187 100 161 73 187 73 127 13 127 39 100 13 73 73 73 Z"
		c="de342d"
	else:
		var count=[4,8,5,6,9,7][i] if not flag else [6,5,8,8,9][i]
		var inner=[25,55,39,45,38,27][i] if not flag else [49,38,24,0,54][i]
		for j in count*2:
			var a=j*PI/count-PI/2
			var rad=inner if j%2 else 88
			d+=("M" if j==0 else " L")+"%.2f %.2f"%[100+rad*cos(a),100+rad*sin(a)]
		d+="Z"
	path(d,N if shade else c,K,1.8)
	if shade or flag:return
	eye(89,96,4)
	eye(111,96,4)
	path("M92 106 Q100 118 108 106")
	for x in [82,118]:oval(x,104,5,3,"fc9980")

func button_art(i):
	var c=["b8bf3c",O,"74458b","729536","a05194","4fbed2",Y,"2c66ad",R][i]
	oval(103,112,74,73,"dec799")
	dot(100,99,75,c,K,3)
	dot(100,98,61,c,"ffe5ab",2)
	path("M44 70 Q60 32 102 32 M115 164 Q149 156 165 114","none",W,4)
	var four=i in [1,3,4,6]
	for j in (4 if four else 2):
		var a=PI*.25+j*(PI*.5 if four else PI)
		var x=100+22*cos(a)
		var y=98+22*sin(a)
		dot(x,y+2,10,W)
		dot(x,y,9,K)
		dot(x+1,y+2,5,"302b38")

func ball(i):
	oval(100,172,66,9,"e7d8b7")
	if i==3:
		group(100,101,1,-29)
		path("M-94 0 Q-7 -103 94 0 Q4 101 -94 0Z","9e4c30")
		path("M-57 -28Q-47 0 -57 28 M57 -28Q47 0 57 28 M-27 0H27","none",W,7)
		for j in 6:path("M%d -8v16"%(j*10-25),"none",W,4)
		end()
		return
	var radius=[73,63,38,0,76][i]
	var y=172-radius
	dot(100,y,radius,[W,"aed844","f8af42",W,Y][i],K,2.4)
	if i==0:
		for j in 5:
			group(100,99,1,72*j)
			path("M0 -23L0 -49 M-21 -69L0 -49L21 -69")
			path("M-18 -70Q0 -76 18 -70L0 -49Z",N)
			end()
		path("M100 75 L123 92L114 119H86L77 92Z",N)
	elif i==1:path("M41 88 Q121 100 83 169 M118 49Q88 124 162 122","none",W,6)
	elif i==4:
		path("M37 54 Q30 124 154 150 Q102 82 106 21 Q87 19 77 24 Q65 94 154 150 Q56 115 56 34Z",B,"none")
		path("M126 25 Q113 94 154 150 Q184 75 153 43","none",T,12)
	path("M%d %d q7 -14 20 -15"%[108-radius,y-8],"none",W,4)

func tree(i):
	if i==6:i=0
	oval(99,177,71,9,"cfcc7c")
	for j in 10:
		var a=j*TAU/10
		oval(100+43*cos(a),78+38*sin(a),28,32,["aab34d","96a44a","b7b550"][j%3])
	oval(100,80,54,51,"a5af48")
	for j in 26:
		oval(100+sin(j*3.79)*52,72+cos(j*1.52)*46,3,6,["829644","d9c95b","cad36b"][j%3],"none",1,j*45)
	group(100,175,1,[0,-7,11,0,0,0,0,4][i])
	path("M-20 1Q-6 -8 -9 -50 L-13 -100 L2 -116 L8 -57 Q7 -11 21 1Z","925032")
	path("M-4 -9L-4 -37 M3 -67L-1 -97","none","da9050",2)
	for j in [[0,2],[0],[1,2],[2],[0,1,3],[3],[0,2],[1,3]][i]:
		path(["M-5 -54 Q-34 -58 -40 -86","M0 -87Q32 -87 35 -117","M1 -67Q31 -61 42 -87","M-2 -83Q-22 -90 -21 -128"][j],"none",K,11)
		path(["M-5 -54 Q-34 -58 -40 -86","M0 -87Q32 -87 35 -117","M1 -67Q31 -61 42 -87","M-2 -83Q-22 -90 -21 -128"][j],"none","925032",8)
	end()
	flower(49,169,.68)
	leaf(144,178,.57,40)

func nest(i):
	path("M48 68L100 26 152 67V172H48Z",[Y,"90ad51","dd6c86"][i])
	path("M37 65L100 13 164 65 157 76 100 31 44 76Z",[O,T,R][i])
	path("M55 75V161 M144 113V162 M63 89v32 M66 139v17","none",W,2)
	dot(100,87,23,W)
	dot(100,87,19,K)
	oval(100,125,22,5,S,K)
	for j in 5:dot(75+j*12,154,3,W)

func birch():
	wash("bfdee0")
	path("M89 199L87 18H104L113 199",W)
	for j in 11:
		path("M%d %d h10"%[88+j/2,24+j*16],"none",K,3)
	for j in 3:
		group(37+45*(j%2),7+58*j,.42)
		nest(j)
		end()
	for j in 4:
		group(126+j%2*34,38+j*39,.8)
		oval(0,0,15,9,N,K,1,26)
		dot(-9,-7,7,N)
		dot(-11,-9,1.7,W)
		path("M-16 -9l-10 3 10 1 M9 0l17 11 -18 -3",K)
		end()
	leaf(141,183,.8,45)
	leaf(144,184,.8,-9)

func berry(i):
	wash("f0de9b")
	group(104,102,1,-10)
	for j in 5:leaf(2,-28,1.2,-85+40*j,[G,T,"9faf48"][j%3])
	path("M0 -58Q18 1 -18 53 M2 -30L28 21 M5 -12L-33 10","none",T,4)
	if i==0:
		for x in [-34,22]:
			for j in 5:
				for k in 5-j/2:
					dot(x+(k-2)*9+j*2,j*10+2,8,["ba254a","e64652","ea5a53"][(k+j)%3],"91223d",1)
					dot(x+(k-2)*9+j*2-2,j*10,2,"ffb6a2")
	elif i==2:
		path("M0 5C-64 -30 -48 60 0 77C45 56 65 -26 0 5Z","e64034")
		for j in 4:
			for k in 5-j:oval(-30+k*15+7*j,17+j*13,1.7,3,Y)
		for j in [-1,0,1]:leaf(0,-5,.66,j*52+180,T)
	elif i==3:
		for x in [-28,26]:
			oval(x,24,25,32,"a7bb42",T,2)
			path("M%d -6 q-22 26 0 60 q20 -33 0 -60"%x,"none","f6de71",2)
			dot(x,55,4,K)
	else:
		for j in (10 if i==1 else 6):
			var x=sin(j*2.42)*31
			var y=j*(7 if i==1 else 11)
			var r=11 if i==1 else 16
			dot(x,y,r,"413351" if i==1 else "753669",K,1.5)
			dot(x-4,y-5,3,"e4b7ce")
			if i==4:dot(x+4,y+11,3,K)
	end()

func duck(i):
	wash("d7dcaa")
	oval(96,166,81,12,"90b69b")
	for x in [81,116]:
		path("M%d 137 v23 l22 5 h-24"%x,"none",O,7)
	path("M150 91Q144 71 143 50L113 48L103 87 Q80 78 40 101L10 90Q23 144 77 145Q163 152 150 91Z","cf925e" if i else "d3b39a")
	path("M101 90 Q104 54 116 48H145L150 103Q127 113 101 90Z","966341" if i else "8a4734")
	path("M105 73L145 78","none",W,6)
	oval(130,50,27,26,"be8858" if i else T,K)
	path("M151 51L182 54 Q188 69 151 62Z",O)
	dot(162,56,1.5,K)
	dot(139,45,8,W)
	eye(140,46,5)
	path("M106 111Q91 75 29 107Q56 142 106 111Z","a0744d" if i else "eee2cc")
	path("M43 108Q66 126 86 110","none",B,8)
	for j in 5:oval(117+j*4,120-6*(j%2),1.6,3,K)
	path("M36 164 Q50 161 66 164 M134 171 q12 -4 23 0","none",W,2)

func snow(i):
	wash("acd5db")
	for j in 15:dot(100+77*sin(j*4.),94+61*cos(j*2.7),2+j%3,W)
	path("M70 128L30 106L21 82 M30 106L13 101 M135 130L159 110L178 110 M159 110L163 91","none",K,4)
	oval(99,144,55,43,"eaf4ef",N)
	for j in 3:dot(96,132+j*15,4,N)
	path("M65 104Q115 120 135 100L136 111Q120 129 62 116Z",T)
	path("M126 110L156 153L145 158L117 117",T)
	dot(99,76,37,W,N)
	for x in [86,111]:eye(x,68,4)
	oval(76,82,7,5,"f79e80")
	path("M103 76L146 84L103 86Z","a0dbe7" if i==2 else O)
	path("M85 91Q95 103 110 93")
	if i!=0:path("M67 89Q93 109 132 89Q123 123 99 128Q72 121 67 89Z",W)
	if i==1:
		oval(100,33,23,11,"948181",K)
		dot(119,28,12,"9d8787",K)
		dot(111,19,7,S,K)
		eye(121,26,2)
		path("M79 33Q51 38 55 18Q61 10 69 19")
	else:
		path("M59 56L66 21L119 14L131 47Z","c44337" if i==0 else "226cad")
		path("M68 29L120 22","none",W,2)

func bird(i,mask=false):
	var base=[W,"af8349",N,N,"eee6c7"][i]
	var accent=[R,"e4b45c",R,B,"afafb2"][i]
	wash(["f3bc75","b9d1c0","ddb0a0","e4cc7c","a8c9cb"][i])
	if not mask:
		path("M88 147V172l-17 4 M88 172l12 6 M116 147V172l14 3 M116 172l-10 6","none",K,3)
		oval(99,120,45,42,base,K)
		path("M120 111Q114 151 46 145L60 100Q76 86 120 111Z",accent)
		for j in 4:path("M%d %d q8 10 17 0"%[65+8*j,111+6*(j%2)],"none",W,2)
	if mask:group(-25,7,1.25)
	if i==1:path("M59 64L54 21 93 47H111L152 19 141 66","966139")
	if i==0:
		for j in 3:dot(79+19*j,34-5*(j%2),12,R,K)
		oval(107,99,10,14,R,K)
	if i==2:path("M73 56L45 22L103 37 123 64",R)
	oval(100,73,46,36,base,K)
	if i in [1,4]:
		for x in [79,121]:
			dot(x,72,21,W,accent,3)
			dot(x,72,11,Y,K)
			eye(x,73,7)
		path("M91 82L100 99 109 82Z",O)
		for j in 3:path("M%d 44l4 4 4 -4"%(83+13*j),"none",K,2)
	else:
		if i==2:path("M59 62Q85 86 129 63","none",W,9)
		if i==3:path("M63 51Q88 34 119 50","none",B,5)
		dot(116,66,11,W)
		eye(117,66)
		path(["M136 66L163 78 135 86Z","","M136 66L177 72 135 81Z","M136 64Q168 62 173 82L134 83Z",""][i],O if i==0 else K)
	if mask:end()

func sleeper(i):
	wash("d1dce0")
	path("M13 146Q17 35 103 38Q187 43 190 156Q107 194 13 146Z","674f43")
	path("M19 143Q80 125 181 143L164 164Q90 187 26 152Z","c3995a")
	if i==3:
		for j in 3:
			oval(99,135-j*15,67-j*10,19,["315550","47704b","4c7f54"][j],N)
			for k in 6:dot(68+12*k,132-j*15,3,Y)
		oval(82,91,36,21,T,K)
		path("M59 87q6 8 13 0 M79 87q6 8 13 0","none",W,3)
	else:
		var col=["a77a4b","787778","b4713e"][i]
		oval(114,113,61,44,col,K)
		if i==0:
			for j in 20:
				var a=j*.16
				group(104+54*cos(a),108-36*sin(a),1,-90-j*9)
				path("M-8 0L1 20L8 0","6c4a36",K,1)
				end()
		for x in [52,101]:
			dot(x,93,13,col,K)
			dot(x,93,7,S)
		oval(76,119,38,31,col,K)
		if i==1:path("M52 96L69 137L80 140L98 96","none",N,11)
		oval(74,135,21,13,W)
		for x in [53,84]:path("M%d 115q6 7 13 0"%x,"none",K,2.7)
		oval(74,129,7,4,K)
		oval(124,143,21,9,col,K)
	for j in 5:leaf(35+32*j,166,.62,50+j*16,[G,O,Y][j%3])

func frog(i):
	wash("b6d6c6")
	oval(99,154,80,23,"629e5c",T)
	if i==1:
		for j in 9:oval(100+38*cos(j*.7),122+14*sin(j*.7),12,40,W,"b87577",1,75*sin(j*.75))
		oval(100,112,23,14,Y,O)
		return
	path("M75 132L49 113Q34 138 61 158L40 160 M123 132L153 110L147 148L170 150","none",T,9)
	oval(98,110,33,39,"b6c957",K)
	if i==0:
		path("M65 97L37 74 31 39 M127 97L153 65 174 51","none",G,8)
		path("M72 111L45 132Q83 156 152 128L123 109Z",W)
		path("M79 36L71 13L93 27 101 8 109 29 128 15 118 38Z",Y)
	else:
		path("M45 95L136 87 143 129 49 137Z",R)
		for j in 8:path("M%d 94l4 37"%(63+j*8),"none",Y,4)
		for j in 4:path("M48 %dh13"%(102+j*8),"none",W,4)
	oval(97,64,46,27,"95bc4e",T)
	for x in [73,121]:
		dot(x,45,15,"9abc52",T)
		dot(x,44,11,W)
		eye(x,46)
	path("M71 68Q97 92 126 65","none",K,3)
	for x in [63,131]:dot(x,63,5,"ee9a63")

func garden():
	wash("e5dfae")
	for j in 3:
		oval(101,50+54*j,89,22,"94613e")
		for h in 12:dot(26+13*h,56+54*j,1.8,"c89860")
		var n=5 if j==2 else 3
		for k in n:
			group(100+(k-(n-1)*.5)*(33 if j==2 else 50),40+53*j,1,6*sin(k*7.))
			for a in [-36,0,38]:leaf(0,-2,.49,a)
			if j==0:
				path("M-12 0Q0 -7 12 0L-3 27Z",O)
				path("M-8 6h7 M-6 13h5")
			elif j==1:
				oval(0,7,13,12,"c93465",K,1.4)
				path("M0 19l3 6","none",W,2)
			else:
				dot(0,7,14,R,K,1.5)
				path("M-9 -2L-2 -3L1 -8L4 -2L10 0L2 1L0 6L-2 1Z",G,T,1)
			end()

func cat():
	wash("e4dbac")
	oval(94,172,80,10,"babe83")
	path("M47 98C13 111 33 46 12 50","none",K,14)
	path("M47 98C13 111 33 46 12 50","none",P,10)
	for x in [46,76,108,138]:
		group(x,109)
		path("M-8 0L-9 47Q-18 66 11 61L9 0Z","d98894")
		for y in [28,42]:path("M-7 %dh15"%y,"none","773957",5)
		end()
	oval(89,96,63,29,"d98894",K)
	for x in [55,71,87,103]:path("M%d 74q-5 17 2 28"%x,"none","8d486e",4)
	path("M109 65L111 30 134 49Q143 46 155 49L175 30 177 78Q177 115 143 114Q102 114 109 65Z","dc8790")
	for x in [128,158]:
		dot(x,75,12,Y,K)
		eye(x,75,6)
	path("M137 88h13l-7 6Z",K)
	path("M143 94q-6 8 -11 1 M143 94q5 8 10 1 M119 89l-24 -6 M120 94l-23 4 M164 90l25 -6 M165 94l22 4")

func fish():
	wash("d9dcb6")
	path("M43 40C-16 120 32 177 65 181H135C167 177 214 121 157 40Z","a3d8d6",T,3)
	oval(100,40,59,13,"d6f2e7",T)
	for j in 4:
		group([65,133,67,133][j],[77,78,133,132][j],.72)
		var c=[P,T,B,O][j]
		path("M16 0L43 -20L39 0L46 20Z",[R,T,B,O][j])
		if j==1:path("M31 11l22 19","none",T,3)
		oval(-5,0,32,19,c,K)
		if j==2:path("M-23 3L22 3","none",W,5)
		eye(-22,-4)
		end()
	for j in 5:leaf(74+j*14,172,.55,sin(j*2.7)*50,T)
	for x in [33,105,159]:dot(x,105,4,W)

func rebus(i):
	wash()
	match i:
		0:path("M61 112L110 70C94 37 135 12 146 48C184 41 184 90 145 85L85 139C98 168 48 186 48 154C16 149 31 107 61 112Z",W,K,3)
		1:
			for x in [69,91,121,139]:path("M%d 107v50"%x,"none",K,8)
			for j in 12:dot(105+45*cos(j*.53),92+26*sin(j*.53),24,"6f6a79",N)
			oval(53,99,26,34,K)
			oval(31,83,17,7,N,K,1,-22)
			dot(46,95,6,W)
			eye(46,94,4)
		2:path("M64 157L57 125Q26 88 38 81Q48 75 61 93L52 55Q50 36 66 43L80 78L79 32Q84 16 95 33L99 72L109 33Q124 25 124 43L117 85L137 60Q155 54 150 76L127 127L120 163Z",S)
		3:
			path("M37 145C190 180 19 98 133 63","none",N,21)
			path("M37 145C190 180 19 98 133 63","none",G,14)
			oval(132,61,24,16,T)
			dot(131,55,6,W)
			eye(131,55,3)
			path("M155 66l16 5 7 -3 M171 71l4 4","none",R,2)

func wheat():
	wash("c8dcca")
	for j in 3:
		group(100,176,.87,30*(j-1))
		path("M0 0V-153","none",K,3)
		for k in 6:
			for side in [-1,1]:
				oval(9*side,-77-k*13,6,15,Y,"a96629",1,side*33)
		leaf(0,-20,1.4,39)
		end()
	path("M31 166C35 107 166 107 168 166Q106 188 31 166Z","c97836")
	for x in [67,98,129]:path("M%d 137q-10 5 -10 19"%x,"none",Y,5)

func season(i):
	wash(["c5dfe6","d9e7a5","ffe0a2","e9bd7a"][i])
	if i==1:
		for j in 4:
			leaf(58+j*29,159,1.6,28)
			flower(58+j*29,91+sin(j*3.7)*18,1.45)
	elif i==2:
		dot(101,80,40,Y,O,2)
		for j in 12:
			group(101,80,1,j*30)
			path("M0 -46v-13","none",O,4)
			end()
		for j in 3:path("M28 %dq12 12 24 0t24 0t24 0t24 0t24 0t24 0"%(133+j*11),"none",B,4)
	else:
		for j in 4:dot(53+j*30,69-16*sin(j),23,"829cb0")
		for j in 9:
			if i==0:flower(50+j%3*49,101+int(j/3)*26,.75)
			else:path("M%d %dl-9 16"%[64+j%3*43,100+int(j/3)*22],"none",B,3)
		if i==3:leaf(64,163,1.3,53,R)

func mushroom():
	path("M86 89Q92 138 67 161Q99 183 130 158Q110 109 116 84Z",W,K,5)
	path("M18 96Q88 -58 182 96Q108 126 18 96Z","b84028",K,5)
	oval(75,58,18,6,"eea363","none",1,-24)

func render(kind,i):
	match kind:
		"flag":star(i,false,true)
		"shadow":star(i,true)
		"star":star(i)
		"buttons":button_art(i)
		"balls":ball(i)
		"twins":tree(i)
		"nests":nest(i)
		"birch":birch()
		"berries":berry(i)
		"duck":duck(i)
		"snow":snow(i)
		"bird":bird(i)
		"mask":bird(i,true)
		"winter":sleeper(i)
		"music":frog(i)
		"garden":garden()
		"catmath":cat()
		"fish":fish()
		"bread":wheat()
		"rebus":rebus(i)
		"snake":rebus(3)
		"seasons":season(i)
		"mushroom":mushroom()
		_:assert(false,kind)
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200" stroke-linecap="round" stroke-linejoin="round">'+ink+'</svg>'
	var im=Image.new()
	var result=im.load_svg_from_string(svg,2.)
	if result!=OK:push_error("Illustration: "+kind)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)
