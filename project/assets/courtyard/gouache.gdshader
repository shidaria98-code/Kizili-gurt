shader_type canvas_item;
float noise(vec2 p){
	return fract(52.982 * fract(dot(p,vec2(.06711,.005837))));
}
void fragment(){
	vec2 p=UV/TEXTURE_PIXEL_SIZE;
	float fibre=noise(floor(p));
	vec2 drift=vec2(sin(p.y*.32)+sin(p.x*.62),cos(p.x*.22)+sin(p.y*.36));
	vec4 pigment=texture(TEXTURE,UV+TEXTURE_PIXEL_SIZE*(drift*.48+(fibre-.5)*.8));
	float wash=.035*sin(p.x*.046+p.y*.037)+.024*cos(p.y*.153+sin(p.x*.054)*2.);
	pigment.rgb=clamp(pigment.rgb*(1.+wash)+.105*(fibre-.5)+vec3(.024,.012,.0),0.,1.);
	COLOR=vec4(pigment.rgb,pigment.a);
}
