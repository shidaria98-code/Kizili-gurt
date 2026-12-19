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
}
