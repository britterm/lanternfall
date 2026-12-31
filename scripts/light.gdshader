shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene: hint_screen_texture, filter_nearest, repeat_disable;
uniform vec4 lamps[32];
uniform int count;
uniform bool dark;
uniform float blaze;
uniform float flash;
uniform float red;
uniform vec2 lantern;
uniform float radius;
uniform vec4 twilight : source_color;

void fragment() {
	vec2 p=floor(UV*vec2(640.0,360.0));
	vec3 col=textureLod(scene, SCREEN_UV, 0.0).rgb;
	vec2 stretch=vec2(1.0,1.58);
	float hero=length((p-lantern)*stretch);
	float visible=1.0-smoothstep(radius*0.35,radius,hero);
	vec3 light=vec3(0.0);
	float lampglow=1.0-smoothstep(0.0,34.0,length(p-lantern));
	light+=vec3(1.,.52,.12)*(lampglow*lampglow*.53+visible*.075);
	for(int i=0;i<32;i++){
		if (i>=count) {break;}
		vec4 l=lamps[i];
		vec2 v=p-l.xy;
		float falloff=1.0-smoothstep(0.,l.z,length(v*vec2(1.,1.18)));
		float core=1.-smoothstep(0.,l.z*.4,length(v));
		vec3 tint=l.w<0.? vec3(.07,.89,.93):vec3(1.,.425,.075);
		light+=tint*(.27*falloff*falloff+core*core*.52)*abs(l.w);
		if(dark){
			visible=max(visible,1.-smoothstep(l.z*.61,l.z*1.75,length((v-vec2(0.,19.))*stretch)));
		}
	}
	float edge=smoothstep(.48,1.24,length((UV-.5)*vec2(1.9,1.88)));
	if (dark) {
		float vis=max(visible,blaze*.67);
		// Reflected light fades through the edge of the lantern pool.
		// Distant cells still fall into black and require wall torches.
		float rim=(1.-smoothstep(radius*.52,radius*1.34,hero))*(1.-vis);
		vec3 bounce=(.19+.49*twilight.rgb)*rim*col;
		col=mix(vec3(.019,.022,.067)+col*.019,col*(.45+vis*.60),vis)+bounce;
	}
	col=col+light*(.72+col*.67);
	col*=1.-edge*.72;
	col+=vec3(.94,.08,.015)*edge*max(red,blaze*.35);
	col=mix(col,vec3(1.,.79,.37),pow(flash,3.0));
	COLOR=vec4(col,1.0);
}
