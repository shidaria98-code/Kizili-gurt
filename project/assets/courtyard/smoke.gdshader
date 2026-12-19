shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float age = 0.;
void vertex(){
    MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
    VERTEX.xy*=1.6+age*3.1;
}
void fragment(){
    vec2 p=UV*2.-1.;
    p.x+=.12*sin(5.*p.y+TIME)+.05*sin(14.*p.y+TIME*1.6);
    p.y+=.05*cos(p.x*11.+TIME);
    ALBEDO=vec3(1.,.945,.84);
    ALPHA=(1.-smoothstep(.0,.93,length(p)))*.44*(1.-age)*smoothstep(0.,.09,age);
}
