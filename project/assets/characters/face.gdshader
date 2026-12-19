shader_type spatial;
render_mode specular_disabled;
uniform vec4 brow : source_color;
uniform bool girl;
uniform bool friend_face;
uniform float blink;
uniform float smile;
uniform float gaze;
uniform float interest;
uniform vec3 character;
uniform vec4 iris : source_color;
uniform vec3 features=vec3(0.);
varying vec3 local;
float dab(vec2 v){
	return exp(-dot(v,v));
}
void vertex(){
	vec2 p=VERTEX.xy;
	float front=1.-smoothstep(-.32,.0,VERTEX.z);
	// The Blender meshes supply the resting anatomy. Only expressions move here.
	float cheek=dab((vec2(abs(p.x),p.y)-vec2(.213,-.102))/vec2(.123,.092));
	float corner=dab((vec2(abs(p.x),p.y)-vec2(.114,-.218))/vec2(.064,.052));
	VERTEX.y+=front*smile*(.016*cheek+.017*corner);
	VERTEX.z+=front*smile*(.013*corner-.009*cheek);
	local=VERTEX;
}
float grain(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z)-.5;
}
float patch(vec2 p,vec2 size,float aa){
	float d=(length(p/size)-1.)*min(size.x,size.y);
	return 1.-smoothstep(-aa,aa,d);
}
void fragment(){
	vec2 p=local.xy+vec2(0.,.019);
	float aa=max(.0025,.54*length(fwidth(p)));
	float speck=grain(floor(p*215.));
	vec2 pool=p*17.;
	vec2 cell=floor(pool);
	vec2 w=smoothstep(vec2(0.),vec2(1.),fract(pool));
	float wash=mix(mix(grain(cell),grain(cell+vec2(1.,0.)),w.x),
		mix(grain(cell+vec2(0.,1.)),grain(cell+1.),w.x),w.y);
	float rim=1.-abs(dot(NORMAL,VIEW));
	vec3 skin=mix(vec3(1.,.77,.57),vec3(.90,.49,.318),smoothstep(.15,.55,length(p)));
	skin+=.031*speck+.065*wash;
	skin*=.962+.048*smoothstep(-.32,.11,p.y)-.046*p.x;
	vec3 normal_world=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float clay=dot(normal_world,normalize(vec3(.41,.78,.27)));
	skin*=.96+.05*smoothstep(-.58,.81,clay);
	vec3 ink=vec3(.092,.044,.032);
	if(local.z<-.28){
		vec2 q=vec2(abs(p.x),p.y);
		float blush=length((q-vec2(.232,-.102+.018*smile))/vec2(.171,.109));
		skin=mix(skin,vec3(.94,.196,.146),(.17+.07*character.x+.1*speck+.095*wash)*(1.-smoothstep(.07,1.26,blush+.1*wash)));
		skin=mix(skin,vec3(.69,.343,.285),.12*smoothstep(.22,.48,-p.y)+.11*dab((q-vec2(.055,-.034))/vec2(.029,.083)));
		skin+=vec3(.054,.06,.044)*dab((q-vec2(.18,-.07))/vec2(.088,.036));
		for(int j=0;j<6;j++){
			float k=float(j);
			if(k>3.5+character.y*5.)continue;
			vec2 f=vec2(.104+.042*k,-.079+.014*sin(k*4.+sign(p.x)+character.x*6.));
			skin=mix(skin,vec3(.42,.113,.046),patch(q-f,vec2(.005),aa)*.42);
		}
		// Broken warm contour beneath the nose and a fleck of light along its ridge.
		skin=mix(skin,vec3(.80,.40,.27),.16*dab((p-vec2(.024,-.078))/vec2(.052,.055)));
		vec2 tip=q-vec2(.026+.009*character.x,-.111+.014*character.z);
		tip.y-=5.8*tip.x*tip.x;
		skin=mix(skin,vec3(.50,.22,.14),.14*patch(tip,vec2(.017,.005),aa));
		skin+=vec3(.094,.117,.086)*dab((p-vec2(-.013,-.072))/vec2(.022,.016));
		vec2 b=q-vec2(.155+features.y,.112+features.z);
		b.y+=(2.8+character.y*3.2)*b.x*b.x+(.12*character.z+.37*character.y)*b.x-.027*max(0.,sign(p.x)*gaze)-.015*smile-.018*interest;
		skin=mix(skin,brow.rgb,patch(b,vec2(.084,.011-.005*character.y),aa));
		vec2 e=q-vec2((friend_face?.147:(girl?.151:.157))+features.y,.009);
		e.y-=(.055+.16*character.y)*e.x;
		skin=mix(skin,vec3(.70,.42,.32),.20*dab((e-vec2(.018,.04))/vec2(.083,.046)));
		float lid=.006-2.25*e.x*e.x;
		float h=mix(friend_face?.032:(girl?.035:.031),.004,blink)*(1.-.14*smile)*(1.+.2*character.y);
		e.y-=blink*lid;
		float open=1.-blink;
		skin=mix(skin,vec3(.93,.86,.78),patch(e,vec2(.071,h*.95),aa)*open);
		vec2 pupil=e+vec2(.007+.021*sign(p.x)*gaze,-.009*abs(gaze)*open);
		skin=mix(skin,ink,patch(pupil,vec2(.031,h),aa)*open);
		skin=mix(skin,iris.rgb,patch(pupil+vec2(0.,.012),vec2(.03,.026),aa)*open);
		skin=mix(skin,ink,patch(pupil-vec2(0.,.007),vec2(.019,.024),aa)*open);
		vec2 arc=vec2(e.x,e.y-open*(h-5.1*e.x*e.x));
		vec2 crease=arc-vec2(0.,.021+.008*character.y);
		skin=mix(skin,vec3(.55,.32,.24),.12*open*patch(crease,vec2(.073,.005),aa));
		vec2 lash=vec2(e.x,e.y+open*(.035-4.1*e.x*e.x));
		skin=mix(skin,vec3(.40,.22,.16),.30*open*patch(lash,vec2(.072,.005),aa));
		skin=mix(skin,vec3(.22,.12,.09),.55*patch(arc,vec2(girl?.074:.071,.0045),aa));
		skin=mix(skin,vec3(1.,.99,.89),patch(pupil+vec2(.013*sign(p.x),-.021),vec2(.008,.009),aa)*open);
		float u=p.x/((friend_face?.101:.115)+.029*smile+.029*character.x);
		float edge=max(0.,1.-u*u);
		float depth=.002+.031*smile;
		float lip=p.y+.206+(.007+.025*smile)*edge+(.27*character.z)*p.x;
		skin=mix(skin,vec3(.71,.32,.195),.24*dab((p-vec2(.0,-.268))/vec2(.076,.021)));
		float bow=.009*dab((q-vec2(.028,p.y))/vec2(.022,1.));
		skin=mix(skin,vec3(.62,.30,.26),.40*patch(vec2(u*.135,lip-depth*edge-bow),vec2(.127,.012),aa));
		skin=mix(skin,vec3(.82,.42,.35),.45*patch(vec2(u*.135,lip+depth*edge+.013),vec2(.101,.016),aa));
		skin+=vec3(.073,.082,.061)*dab(vec2((p.x+.013)/.041,(lip+depth+.012)/.006));
		float mouth=patch(vec2(u*.135,lip),vec2(.134,.006+depth*edge),aa);
		skin=mix(skin,vec3(.179,.038,.033),mouth);
		skin=mix(skin,vec3(.87,.285,.22),mouth*patch(vec2(p.x,lip+depth*.7),vec2(.064,depth*.44),aa));
		skin=mix(skin,vec3(1.,.916,.78),mouth*patch(vec2(p.x,lip-depth*.45),vec2(.087,depth*.31),aa));
	}
	ALBEDO=mix(skin,vec3(.55,.30,.22),.10*smoothstep(.55,.96,rim));
	ROUGHNESS=.85;
}
