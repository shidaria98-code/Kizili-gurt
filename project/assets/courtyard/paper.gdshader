shader_type canvas_item;
render_mode unshaded;
// Параметры вида. Меняйте здесь.
const float BLUR=.07;
const float INK_EDGE=.12;
const float SATURATION=1.12;
const float GRAIN=.022;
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
    // Чистая картинка: почти без размытия и тёплого налёта, лёгкий карандашный контур и зерно бумаги.
    c=mix(c,(a+b+d+e)*.25,BLUR);
    c=mix(c,vec3(.18,.115,.084),ink*INK_EDGE);
    float luma=dot(c,vec3(.299,.587,.114));
    c=mix(vec3(luma),c,SATURATION);
    c+=GRAIN*(paper-.5);
    COLOR=vec4(clamp(c,0.,1.),1.);
}
