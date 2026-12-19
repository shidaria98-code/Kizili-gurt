shader_type canvas_item;
// Preserve the silhouette and the atlas crop, including fine lines in puzzles.
void fragment(){
	vec2 p=floor(UV/ TEXTURE_PIXEL_SIZE);
	float grain=fract(52.982*fract(dot(p,vec2(.06711,.005837))))-.5;
	float tone=dot(COLOR.rgb,vec3(.299,.587,.114));
	vec3 ink=mix(vec3(tone),COLOR.rgb,.94);
	COLOR.rgb=clamp(ink*vec3(.96,.935,.89)+vec3(.04,.04,.044)+grain*.031,0.,1.);
}
