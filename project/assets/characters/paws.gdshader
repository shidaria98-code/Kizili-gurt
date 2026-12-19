shader_type spatial;
render_mode unshaded,cull_disabled,depth_prepass_alpha;
uniform sampler2D picture : source_color,filter_linear_mipmap,repeat_disable;
uniform bool cat;
uniform bool mirror;
uniform float stride;
uniform float lift;
void vertex(){
	vec3 side=normalize(cross(vec3(0.,1.,0.),INV_VIEW_MATRIX[2].xyz));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(side,0.),vec4(0.,1.,0.,0.),vec4(cross(side,vec3(0.,1.,0.)),0.),MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=UV;
	if(mirror)p.x=1.-p.x;
	float foot=cat?.92:.68;
	float split=smoothstep(.43,.58,p.x)*2.-1.;
	float leg=smoothstep(cat?.66:.56,foot,p.y);
	float swing=split*stride;
	float up=max(0.,swing)*leg;
	float bob=(lift-abs(stride))*(cat?.024:.017);
	p.y+=mix(bob,up*(cat?.075:.039),leg);
	p.x+=leg*swing*(cat?.038:.021);
	if(cat){
		p.y+=smoothstep(.73,.98,p.x)*.04*stride;
	}else{
		p.x+=.027*stride*(foot-p.y);
	}
	vec4 ink=texture(picture,p);
	ALBEDO=ink.rgb*vec3(1.,.95,.88);
	ALPHA=ink.a;
}
