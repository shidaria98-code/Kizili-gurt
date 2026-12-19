shader_type canvas_item;
render_mode unshaded;
uniform sampler2D canvas : hint_screen_texture, filter_linear, repeat_disable;
float tooth(vec2 p){
    vec3 n=fract(p.xyx*vec3(.1031,.103,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}
void fragment(){
    vec2 px=SCREEN_PIXEL_SIZE;
    vec2 uv=SCREEN_UV;
    vec3 c=texture(canvas,uv).rgb;
    vec3 a=texture(canvas,uv+vec2(px.x,0.)).rgb;
    vec3 b=texture(canvas,uv-vec2(px.x,0.)).rgb;
    vec3 d=texture(canvas,uv+vec2(0.,px.y)).rgb;
    vec3 e=texture(canvas,uv-vec2(0.,px.y)).rgb;
    float ink=smoothstep(.19,1.05,length(a-b)+length(d-e));
    float paper=tooth(floor(FRAGCOORD.xy))*.65+tooth(floor(FRAGCOORD.xy*.45))*.35;
    c=mix(c,(a+b+d+e)*.25,.25);
    c=mix(c,vec3(.18,.115,.084),ink*.19);
    c+=vec3(.017,.009,-.008)+.053*(paper-.5);
    COLOR=vec4(c,1.);
}
