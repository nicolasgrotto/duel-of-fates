shader_type canvas_item;

#include "res://presentation/fighters/fighter_material.gdshaderinc"

uniform float skin_light_ceiling = 0.0;

void light() {
	vec3 lit = (LIGHT_IS_DIRECTIONAL ? LIGHT_COLOR.rgb : LIGHT_COLOR.rgb * LIGHT_ENERGY) * max(0.0, dot(NORMAL, LIGHT_DIRECTION));
	int slot = clamp(int(round(texture(TEXTURE, UV).g * 7.0)), 0, 7);
	float strength = max(lit.r, max(lit.g, lit.b));
	if (skin_light_ceiling > 0.0 && (slot == 3 || slot == 7) && strength > skin_light_ceiling) {
		lit *= skin_light_ceiling / strength;
	}
	LIGHT = vec4(lit * COLOR.rgb, LIGHT_COLOR.a);
}
