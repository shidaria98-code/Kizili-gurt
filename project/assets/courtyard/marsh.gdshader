shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec2 splash=vec2(9999.);
uniform float splash_power=0.;
uniform vec2 center=vec2(0.);
uniform float radius=14.;
varying vec2 p;
void vertex(){
    p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float grain(vec2 q){
    vec3 n=fract(q.xyx*vec3(.1031,.103,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}
float wash(vec2 q){
    vec2 i=floor(q),f=fract(q);
    f=f*f*(3.-2.*f);
    return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),mix(grain(i+vec2(0,1)),grain(i+1.),f.x),f.y);
}
void fragment(){
    float r=length(p-center)/radius;
    float t=TIME*.22;
    float pool=wash(p*.35+vec2(t*.4,-t*.25));
    float ripple=wash(p*vec2(1.4,2.6)+vec2(t*1.3,pool));
    // тёмная торфяная вода с зелёной ряской и бурой тиной
    vec3 water=mix(vec3(.13,.20,.15),vec3(.25,.31,.19),pool);
    float weed=smoothstep(.52,.74,wash(p*.9+vec2(-t*.15,t*.1)));
    water=mix(water,vec3(.42,.52,.20),weed*.75);
    water=mix(water,vec3(.35,.28,.14),smoothstep(.62,.9,wash(p*.5+7.))*.5);
    float sky=pow(1.-abs(dot(NORMAL,VIEW)),3.);
    water=mix(water,vec3(.55,.68,.68),sky*.22*(1.-weed));
    water+=vec3(.12,.12,.08)*pow(max(0.,sin(p.x*3.+p.y*4.3+TIME*1.1+ripple*5.)),14.)*(1.-weed);
    float d=distance(p,splash);
    water+=vec3(.2,.22,.18)*sin(d*9.-TIME*5.)*smoothstep(.1,.4,d)*(1.-smoothstep(.5,2.6,d))*splash_power;
    float alpha=1.-smoothstep(.82,1.,r);
    ALBEDO=water;
    ALPHA=alpha*.94;
}
