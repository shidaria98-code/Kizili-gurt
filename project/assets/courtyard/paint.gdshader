shader_type spatial;
render_mode cull_disabled;
uniform sampler2D boards : source_color,repeat_enable;
uniform sampler2D tin : source_color,repeat_enable;
uniform bool timber=false;
uniform bool roof=false;
uniform float tone=0.;
uniform bool trim=false;
uniform vec4 stain : source_color=vec4(1.);
uniform sampler2D detail : source_color,hint_default_white;
uniform sampler2D shade_map : hint_default_black,filter_linear_mipmap,repeat_disable;
uniform vec2 axis;
uniform bool road = false;
uniform bool garden = false;
uniform bool house = false;
uniform vec3 hero_position;
varying vec3 wp;
varying float slope;
void vertex(){
    slope=abs(NORMAL.y);
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float seed(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float wash(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(seed(i),seed(i+vec2(1,0)),f.x),mix(seed(i+vec2(0,1)),seed(i+vec2(1)),f.x),f.y);
}
void fragment(){
    if(garden || timber || house || trim){
        vec3 ray=hero_position+vec3(0.,1.35,0.)-CAMERA_POSITION_WORLD;
        vec3 delta=wp-CAMERA_POSITION_WORLD;
        float z=dot(delta,ray)/max(length(ray),.01);
        float radius=length(cross(ray,delta))/max(length(ray),.01);
        float cone=smoothstep(1.05,2.5,radius)*smoothstep(3.2,6.6,length(delta));
        float fade=mix(cone,1.,smoothstep(length(ray)-3.,length(ray)-.7,z));
        if(fade<.999 && fade<=fract(dot(floor(FRAGCOORD.xy),vec2(.75488,.56984))))discard;
    }
    vec2 p=wp.xz+vec2(134.,95.);
    float weight=1.-smoothstep(17.,32.,length(p));
    vec3 base=road?vec3(.88,.66,.30):COLOR.rgb;
    if(trim){
        base=texture(detail,UV).rgb*stain.rgb;
    }
    if(garden || house){
        float gray=dot(base,vec3(.29,.55,.16));
        base=mix(base,vec3(gray),house?.0:.05);
        base=base*vec3(.98,.97,.94)+vec3(.016,.014,.012);
        vec2 st=vec2(wp.x+wp.z*.67,wp.y+wp.z*.43);
        float grain=wash(st*vec2(12.,23.))-.5;
        float brush=wash(st*vec2(2.4,6.6))-.5;
        base*=1.+grain*.16+brush*.20;
        if(house && COLOR.b>COLOR.r+.075){
            vec3 local=wp-MODEL_MATRIX[3].xyz;
            bool siding=abs(local.z)<4.56 && abs(local.x)<6.08;
            if(siding){
                vec2 wood_uv=vec2(local.x+local.z,local.y);
                vec3 timber_ink=texture(boards,wood_uv*vec2(.165,.23)).rgb;
                float line=fract((local.y+.008*sin(st.x*2.7))/.30);
                float bevel=.71+.29*smoothstep(.02,.31,line)-.13*smoothstep(.71,1.,line);
                base=(vec3(.16,.069,.032)+timber_ink*vec3(.64,.42,.27))*bevel*(1.+.17*brush+.12*grain);
            }else{
                base=mix(base,vec3(.42,.62,.66),.10);
            }
        }
        if(house && COLOR.r>COLOR.g*1.7){
            base*=vec3(1.23,1.04,.98)*(.91+.17*wash(st*vec2(12.,2.)));
        }
        if(garden && COLOR.r>COLOR.g*1.9){
            base=mix(base,vec3(.49,.19,.075),.41+.24*brush);
        }
        if(garden && COLOR.g>COLOR.r && COLOR.b<COLOR.r){
            base=mix(base,vec3(.20,.28,.10),.14);
        }
        if(garden && COLOR.g>COLOR.r && COLOR.b>COLOR.r && abs(p.y-10.6)<.42){
            base+=vec3(.018,.138,.117)*(.76+.36*wash(st*vec2(16.,1.)));
        }
    }
    if(timber){
        vec2 pl=vec2(wp.x+wp.z,-wp.y);
        vec3 wood=texture(boards,pl*vec2(.144,.23)).rgb;
        float value=dot(wood,vec3(.3,.55,.15));
        vec3 wood_stain=tone<.35?vec3(.59,.82,.76):vec3(.82,.66,.55);
        base=tone>.65?wood*.71+vec3(.068):value*wood_stain*1.21;
        if(roof && slope>.25){
            vec3 tile=texture(tin,wp.xz*vec2(.22,.15)).rgb;
            float shade=dot(tile,vec3(.38,.47,.15));
            base=tone<.65?tile*.72:shade*vec3(.39,.84,.93);

        }
    }else if(house){
        vec2 uv=vec2(wp.x+wp.z,wp.y);
        base=base*.96+vec3(.014,.014,.016);
        float warp=wash(uv*vec2(.72,4.))*.19;
        uv.y+=warp*.18+.016*sin(uv.x*2.7+wp.y);
        base*=.82+.19*wash(uv*vec2(1.7,19.))+.18*wash(uv*vec2(4.,62.));
    }else if(!garden && !trim){
        float blot=wash(p*.66);
        float stroke=wash(p*vec2(2.3,4.7));
        float fleck=wash(p*vec2(12.,20.));
        float f=.51*blot+.30*stroke+.19*fleck;
        float patch=wash(p*.086);
        vec3 meadow=mix(vec3(.19,.27,.11),vec3(.40,.47,.20),patch*.69+.31*f);
        meadow=mix(meadow,mix(vec3(.19,.26,.11),vec3(.38,.45,.20),f),weight*.72);
        meadow*=.75+.32*f+.17*stroke;
        base=meadow;
        if(road){
            float edge=abs(UV.x*2.-1.);
            float margin=edge+.48*(blot-.5)+.39*(stroke-.5)+.27*(fleck-.5);
            vec3 clay=mix(vec3(.29,.145,.075),vec3(.71,.51,.28),f)*(.95+.09*patch);
            clay+=vec3(.067,.051,.035)*smoothstep(.59,.83,stroke);
            base=mix(clay,meadow,max(smoothstep(.53,1.02,margin),smoothstep(.88,1.,edge)));
        }
        base*=.88+.12*smoothstep(.16,.67,patch);
        vec2 d=max(abs(p)-vec2(6.,4.5),vec2(0.));
        base*=.64+.36*smoothstep(0.,2.8,length(d));
        float snow=smoothstep(-194.,-212.,wp.z+(blot-.5)*22.+(stroke-.5)*8.);
        vec3 drift=mix(vec3(.74,.81,.91),vec3(.93,.95,.98),f)*(.93+.08*fleck);
        drift=mix(drift,vec3(.70,.77,.88),smoothstep(.25,.0,slope)*.5);
        if(road)drift=mix(drift,vec3(.76,.74,.72),.45*(1.-smoothstep(.0,1.,abs(UV.x*2.-1.))));
        float cover=snow*(.80+.20*smoothstep(-212.,-236.,wp.z));
        cover*=1.-.45*smoothstep(.62,.80,fleck*.55+blot*.45)*(1.-smoothstep(-212.,-245.,wp.z));
        base=mix(base,drift*vec3(.93,.95,.99),clamp(cover,0.,1.));
    }
    if(!house && !trim && !timber && slope>.55){
        vec2 uv=vec2(dot(wp.xz,vec2(-axis.y,axis.x)),dot(wp.xz,axis))/1024.+.5;
        uv+=.00013*vec2(sin(TIME*.84+wp.z),cos(TIME*.68+wp.x));
        float shade=textureLod(shade_map,uv,0.65).r;
        base*=mix(vec3(1.),vec3(.52,.58,.78),shade);
    }
    ALBEDO=base;
    ROUGHNESS=1.;
}
