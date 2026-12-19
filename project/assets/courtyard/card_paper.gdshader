shader_type canvas_item;
uniform bool cutout=false;
void fragment(){
	vec4 ink=texture(TEXTURE,UV);
	vec2 edge=min(UV,1.0-UV);
	float d=min(edge.x,edge.y);
	float paper=smoothstep(.72,.96,min(ink.r,min(ink.g,ink.b)));
	float corner=length(max(vec2(.065)-edge,vec2(0.)));
	float alpha=1.-smoothstep(.059,.065,corner);
	if(cutout){
		alpha=(1.-paper)*smoothstep(.0,.06,d);
	}
	COLOR=vec4(ink.rgb,ink.a*alpha);
}
