shader_type spatial;
render_mode cull_disabled;
uniform bool locks;
uniform bool fabric;
uniform vec4 pigment : source_color;
uniform float wet=0.;
uniform float ground=0.;
varying vec3 local;
varying float wy;
void vertex(){local=VERTEX;wy=(MODEL_MATRIX*vec4(VERTEX,1.)).y;}
float noise_at(vec2 p){
    vec3 n=fract(p.xyx*vec3(.1031,.103,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}
void fragment(){
    vec2 p=local.xy+local.z*vec2(.34,.18);
    float rim=1.-abs(dot(NORMAL,VIEW));
    float tooth=noise_at(floor(p*96.));
    float t=(p.y+.53*p.x)*104.+sin(p.x*10.)+.65*tooth;
    // Гуашевая пятнистость: цвет слегка «дышит», как мазок кистью.
    float wash=sin(p.x*9.+2.*sin(p.y*7.))*sin(p.y*8.+2.*sin(p.x*5.));
    float stroke=sin(t)*clamp(1.-fwidth(t)*.32,0.,1.);
    vec3 col=pigment.rgb;
    col*=1.+.10*(tooth-.5)+.12*stroke+.055*wash;
    col=mix(col,vec3(.19,.085,.075),smoothstep(.50,.93,rim)*.42);
    if(locks){
        // Follow the crown around the sides instead of slicing across the profile.
        float angle=atan(local.x+.0001,-local.z);
        float flow=angle+.41*local.y+.16*sin(4.*local.y+2.*angle);
        float strand=flow*43.+1.18*sin(flow*13.)+.74*sin(flow*7.+local.y*9.)+.24*tooth;
        float detail=1.-smoothstep(.65,3.3,fwidth(strand));
        float taper=1.-smoothstep(.29,.49,abs(local.y));
        float light=smoothstep(.32,.99,sin(strand))*(.53+.47*sin(7.*local.y+flow*4.));
        col*=1.+taper*detail*(.105*sin(strand)+.065*sin(2.*strand));
        col+=vec3(.104,.059,.023)*taper*detail*light;
        col+=vec3(.018,.011,.005)*smoothstep(.23,.94,sin(flow*9.+local.y))*taper;
    }else if(fabric){
        vec2 weave=vec2(p.x+.14*p.y,p.y-.16*p.x)*214.+.42*tooth;
        vec2 thread=sin(weave)*(1.-smoothstep(vec2(.6),vec2(3.),fwidth(weave)));
        float dye=sin(23.*p.y+sin(11.*p.x))*sin(19.*p.x+.35*tooth);
        col*=1.+.052*(thread.x+thread.y)+.042*dye;
        col+=vec3(.04,.029,.017)*max(0.,thread.y)*tooth;
    }
    float soak=wet*(1.-smoothstep(ground+.25+.75*wet,ground+.45+.75*wet,wy));
    col=mix(col,col*vec3(.52,.58,.70),soak);
    ALBEDO=col;
    ROUGHNESS=mix(1.,.3,soak);
}
