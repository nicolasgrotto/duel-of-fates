shader_type canvas_item;

uniform vec4 palette[8];
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color = vec4(1.0);
uniform bool clip_enabled = false;
uniform vec2 clip_point = vec2(0.0);
uniform vec2 clip_normal = vec2(0.0, 1.0);
uniform bool clip2_enabled = false;
uniform vec2 clip2_point = vec2(0.0);
uniform vec2 clip2_normal = vec2(0.0, 1.0);
uniform float charred : hint_range(0.0, 1.0) = 0.0;
uniform vec4 charred_color = vec4(0.16, 0.11, 0.09, 1.0);
uniform float xray : hint_range(0.0, 1.0) = 0.0;
uniform vec4 xray_color = vec4(0.07, 0.08, 0.12, 1.0);
uniform bool prosthetic = false;
uniform vec4 prosthetic_color = vec4(0.55, 0.58, 0.62, 1.0);
uniform vec4 ramp[24];
uniform int ramp_slots = 0;

vec3 slot_shade(int slot, float red, vec3 base) {
	if ((ramp_slots & (1 << slot)) == 0) {
		return base * red * 2.0;
	}
	vec4 low = ramp[slot * 3];
	vec4 middle = ramp[slot * 3 + 1];
	vec4 high = ramp[slot * 3 + 2];
	if (red <= low.a) {
		return low.rgb * (red / max(low.a, 0.001));
	}
	if (red <= middle.a) {
		return mix(low.rgb, middle.rgb, (red - low.a) / max(middle.a - low.a, 0.001));
	}
	if (red <= high.a) {
		return mix(middle.rgb, high.rgb, (red - middle.a) / max(high.a - middle.a, 0.001));
	}
	return high.rgb * (red / max(high.a, 0.001));
}

uniform int light_steps = 0;
uniform float skin_light_ceiling = 0.0;

varying vec4 modulate;
varying vec2 world_position;

void vertex() {
	modulate = COLOR;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	if (clip_enabled && dot(world_position - clip_point, clip_normal) < 0.0) {
		discard;
	}
	if (clip2_enabled && dot(world_position - clip2_point, clip2_normal) < 0.0) {
		discard;
	}
	vec4 data = texture(TEXTURE, UV);
	int slot = clamp(int(round(data.g * 7.0)), 0, 7);
	vec3 shaded = prosthetic && slot != 7 ? prosthetic_color.rgb * data.r * 2.0 : slot_shade(slot, data.r, palette[slot].rgb);
	vec3 color = shaded + palette[7].rgb * data.b;
	color = mix(color, charred_color.rgb * (0.6 + data.r * 0.8), charred);
	color = mix(color, xray_color.rgb, xray);
	color = mix(color, flash_color.rgb, flash);
	COLOR = vec4(color, data.a) * modulate;
}


void light() {
	float amount = LIGHT_ENERGY * max(0.0, dot(NORMAL, LIGHT_DIRECTION));
	int slot = clamp(int(round(texture(TEXTURE, UV).g * 7.0)), 0, 7);
	if (light_steps > 0) {
		amount = floor(amount * float(light_steps) + 0.5) / float(light_steps);
	}
	if (skin_light_ceiling > 0.0 && (slot == 3 || slot == 7)) {
		amount = min(amount, skin_light_ceiling);
	}
	LIGHT = vec4(LIGHT_COLOR.rgb * COLOR.rgb * amount, LIGHT_COLOR.a);
}
