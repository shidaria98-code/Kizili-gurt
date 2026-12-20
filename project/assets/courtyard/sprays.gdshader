shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D paint : source_color,filter_linear_mipmap,repeat_disable;
uniform float wind;
varying float light;
varying float north;
uniform vec3 hero_position;
void vertex(){
	vec3 w=MODEL_MATRIX[3].xyz;
	{
		vec3 sight=hero_position-CAMERA_POSITION_WORLD;
		vec3 delta=w-CAMERA_POSITION_WORLD;
		float t=clamp(dot(delta,sight)/max(dot(sight,sight),.01),0.,1.);
		float radius=length(delta-sight*t);
		float limit=.57*length(MODEL_MATRIX[1].xyz);
		float cover=1.-smoothstep(.88,1.,t);
		VERTEX*=mix(1.,smoothstep(limit+.8,limit+2.6,radius),cover);
		VERTEX*=smoothstep(2.4,5.2,length(delta));
	}
	float phase=w.x*1.7+w.z*.6;
	float wave=sin(TIME*.95+phase)+.35*sin(TIME*1.9+phase*.6);
	float tip=wind<0.?UV.y:1.-UV.y;
	VERTEX.x+=wave*tip*tip*wind;
	light=.91+.06*sin(phase);
	north=smoothstep(-198.,-224.,w.z);
}
void fragment(){
	vec4 ink=texture(paint,UV);
	if(ink.a<.43 || length(VERTEX)<1.4) discard;
	vec3 c=mix(ink.rgb,vec3(dot(ink.rgb,vec3(.29,.56,.15))),.06)*vec3(.99,.98,.95)*light;
	ALBEDO=mix(c,vec3(.92,.95,1.),north*.7);
}
