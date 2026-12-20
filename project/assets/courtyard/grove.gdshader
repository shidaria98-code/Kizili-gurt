shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D ink : source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 hero_position;
varying float tint;
varying float show_tree;
varying float north;
void vertex(){
    vec3 root=MODEL_MATRIX[3].xyz;
    vec3 to_camera=CAMERA_POSITION_WORLD-root;
    vec3 axis=normalize(vec3(to_camera.z,0.,-to_camera.x)+vec3(.00001,0.,0.));
    float phase=dot(root.xz,vec2(.51,.68));
    float h=length(MODEL_MATRIX[1].xyz);
    float sway=sin(phase+TIME*.84)*.012*pow(1.-UV.y,2.);
    vec3 world=root+axis*(VERTEX.x+sway)*length(MODEL_MATRIX[0].xyz)+vec3(0.,VERTEX.y*h,0.);
    VERTEX=(VIEW_MATRIX*vec4(world,1.)).xyz;
    MODELVIEW_MATRIX=mat4(1.);
    vec2 ray=CAMERA_POSITION_WORLD.xz-hero_position.xz;
    float along=dot(root.xz-hero_position.xz,ray)/max(length(ray),.01);
    float t=clamp(along/max(length(ray),.01),0.,1.);
    float d=distance(root.xz,hero_position.xz+t*ray);
    float clear_view=smoothstep(.50*h+1.6,.69*h+3.1,d);
    float near_lens=smoothstep(.56*h+2.,.84*h+3.,length(to_camera.xz));
    show_tree=near_lens*mix(1.,clear_view,smoothstep(-5.,.25,along));
    tint=.89+.09*cos(phase);
    north=smoothstep(-198.,-224.,root.z);
    if(sin(phase)<0.)UV.x=1.-UV.x;
}
void fragment(){
    vec4 leaf=texture(ink,UV+vec2(.0024*sin(UV.y*19.+TIME*.9+UV.x*5.)*(1.-UV.y),0.));
    float dither=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
    if(leaf.a<.5 || show_tree<dither)discard;
    ALPHA=1.;
    ALPHA_SCISSOR_THRESHOLD=.5;
    float haze=smoothstep(25.,156.,length(VERTEX));
    vec3 c=leaf.rgb*tint;
    c=mix(vec3(dot(c,vec3(.29,.56,.15))),c,.94)*vec3(.99,.98,.95);
    // снег лежит на верхних кромках ветвей, а не заливает всё дерево
    float up1=1.-texture(ink,UV+vec2(0.,-.018)).a;
    float up2=1.-texture(ink,UV+vec2(0.,-.04)).a;
    float up3=1.-texture(ink,UV+vec2(.008,-.07)).a;
    float cap=clamp(up1*.95+up2*.45+up3*.3,0.,1.);
    float clump=.75+.25*sin(UV.x*61.+UV.y*37.);
    vec3 snow_col=mix(vec3(.82,.88,.97),vec3(.98,.99,1.),clump);
    c=mix(c,vec3(dot(c,vec3(.3,.55,.15)))*vec3(.9,.95,1.05),north*.18);
    c=mix(c,snow_col,north*clamp(cap*1.15+.05*(1.-UV.y),0.,1.)*step(.2,leaf.a));
    ALBEDO=mix(c,vec3(.66,.70,.62),haze*.10);
}
