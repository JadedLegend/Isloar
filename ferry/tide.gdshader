shader_type spatial;
render_mode unshaded;
void fragment(){
    vec2 p = (INV_VIEW_MATRIX * vec4(VERTEX,1.)).xz;
    float wave = sin(12.*p.y+sin(3.*p.x+TIME)+TIME)*0.5 + sin(p.y*31.-TIME*1.7+p.x*1.2)*0.35;
    vec3 base = mix(vec3(.036,.139,.20),vec3(.14,.34,.39),wave*.45+.5);
    float ribbon = abs(abs(p.x + wave*.83)-2.05);
    base += vec3(.07,.6,.51)*exp(-3.*ribbon)*smoothstep(-.65,.5,wave);
    base += vec3(.82,.38,.12)*exp(-1.2*abs(abs(p.x+wave*1.8)-6.4))*smoothstep(-.4,.5,wave);
    ALBEDO = base;
}
