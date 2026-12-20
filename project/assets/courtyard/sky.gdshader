shader_type sky;
float hash(vec2 p){
    vec3 n=fract(p.xyx*vec3(.1031,.103,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}
float paint(vec2 p){
    vec2 i=floor(p),u=fract(p);
    u=u*u*(3.-2.*u);
    return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
uniform vec3 sun_dir=vec3(0.,.6,.8);
uniform float night:hint_range(0.,1.)=0.;
uniform float dusk:hint_range(0.,1.)=0.;
void sky(){
    vec3 v=EYEDIR;
    vec2 uv=vec2(v.x+v.z*.63,v.y+.13*v.z);
    vec3 blue=mix(vec3(.96,.887,.735),vec3(.36,.61,.82),smoothstep(-.06,.32,v.y));
    float haze=paint(uv*vec2(4.,15.))*.54+paint(uv*vec2(10.,28.))*.28+paint(uv*vec2(31.,77.))*.18;
    float streak=paint(uv*vec2(90.,280.)+uv.y*26.);
    float ridge=.038+.06*paint(v.xz*4.)+.016*paint(v.xz*16.);
    float woods=.013+.042*paint(v.xz*7.)+.013*paint(v.xz*79.);
    COLOR=mix(blue,vec3(1.,.945,.84),smoothstep(.41,.78,haze+.07*streak)*.86)+.043*(streak-.5);
    COLOR=mix(COLOR,vec3(.57,.68,.71)+.05*streak,1.-smoothstep(ridge-.008,ridge+.003,v.y));
    COLOR=mix(COLOR,vec3(.38,.52,.49)+.13*haze,1.-smoothstep(woods-.008,woods+.004,v.y));
    // закатно-рассветная кромка, ночь, солнце и звёзды (время игрока)
    float toward=pow(max(dot(normalize(v),normalize(sun_dir)),0.),6.);
    COLOR=mix(COLOR,vec3(1.,.62,.42),dusk*(.15+.75*toward)*(1.-smoothstep(.1,.55,v.y)));
    COLOR=mix(COLOR,COLOR*vec3(.16,.2,.36)+vec3(.02,.03,.08),night);
    float d=dot(normalize(v),normalize(sun_dir));
    float disc=smoothstep(.9987,.9992,d);
    float halo=smoothstep(.985,.9995,d);
    vec3 sun_col=mix(vec3(1.,.93,.7),vec3(1.,.66,.4),dusk);
    COLOR=mix(COLOR,sun_col,halo*.28*(1.-night));
    COLOR=mix(COLOR,vec3(1.,.97,.85),disc*(1.-night));
    vec2 sp=floor(v.xz/(abs(v.y)+.25)*70.);
    float st=step(.985,hash(sp))*smoothstep(.15,.5,v.y);
    COLOR+=vec3(.9,.92,1.)*st*night;
    float moon=smoothstep(.9990,.9994,dot(normalize(v),normalize(vec3(-sun_dir.x,abs(sun_dir.y)+.35,-sun_dir.z))));
    COLOR=mix(COLOR,vec3(.93,.95,1.),moon*night);
}
