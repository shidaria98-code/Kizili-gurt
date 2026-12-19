shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec2 nest;
uniform bool river;
uniform bool crossing=false;
uniform vec2 splash=vec2(9999.);
uniform float splash_power=0.;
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
    float t=TIME*.34;
    float shore=length((p-vec2(240.,51.))/vec2(46.,53.));
    vec2 flow=mat2(vec2(.74,.67),vec2(-.67,.74))*p;
    if(river){
        flow=p;
        flow.x-=155.+11.*sin(p.y/39.);
        flow.y-=TIME*1.45;
    }
    float pool=wash(flow*.24+vec2(t*.3,t*.17));
    float radius=distance(p,nest);
    float rings=sin(radius*6.4-TIME*3.3)*smoothstep(.15,.55,radius)*(1.-smoothstep(.7,4.7,radius));
    float wave=sin(flow.y*2.7+flow.x*.43-TIME*1.65+pool*3.)+.45*sin(flow.x*1.7+flow.y*4.+TIME*1.28);
    float band=river?abs(flow.x)/6.:shore;
    float edge=smoothstep(.72,1.,band);
    float foot=distance(p,splash);
    float steps=sin(foot*9.-TIME*5.)*smoothstep(.1,.4,foot)*(1.-smoothstep(.5,2.8,foot))*splash_power;
    flow.y+=wave*.17+.11*rings+.1*steps;
    float glint=pow(max(0.,cos(flow.y*5.+flow.x*.65+wave+pool*5.)),12.);

    float ripples=wash(flow*vec2(1.32,3.2)+vec2(t,pool*.75));
    float brush=wash(flow*vec2(3.2,9.)-vec2(t*.48,0.));
    vec3 water=mix(vec3(.095,.29,.34),vec3(.35,.59,.65),pool*.55+.45*ripples);
    water=mix(water,vec3(.19,.35,.23),smoothstep(.85,1.,shore+pool*.06)*(1.-smoothstep(1.,1.1,shore)));
    if(shore>.92 && shore<1.04){
        float margin=smoothstep(.954,1.,shore+.032*(brush-.5)+.024*(pool-.5));
        water=mix(water,mix(vec3(.18,.235,.082),vec3(.39,.36,.15),pool),margin);
    }
    float sky=pow(1.-abs(dot(NORMAL,VIEW)),3.);
    water=mix(water,vec3(.53,.73,.81),.42*sky);
    water=mix(water,vec3(.35,.47,.29),edge*.32);
    water+=vec3(.24,.23,.17)*(glint*smoothstep(.38,.8,ripples)+.56*rings+.17*wave+.45*max(steps,0.));
    water+=vec3(.24,.23,.18)*smoothstep(.94,.99,band+.012*wave)*(1.-smoothstep(.99,1.,band))*brush;
    vec3 light=vec3(.94,.81,.49);
    if(crossing){
        float along=dot(p-vec2(195.,44.),normalize(vec2(83.,38.)));
        if(fract(along*.39)>.46 || brush<.36 || ripples<.44)discard;
        water=mix(water,light,.32);
    }
    ALBEDO=mix(water,vec3(.92,.89,.69),smoothstep(.7,.92,ripples*.58+brush*.42)*.48)+.043*(brush-.5);
}
