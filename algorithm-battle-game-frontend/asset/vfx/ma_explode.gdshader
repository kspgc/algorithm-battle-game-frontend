shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 core_color : source_color = vec4(1.0, 0.97, 0.80, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.48, 0.18, 1.0);
uniform vec4 outer_color : source_color = vec4(0.72, 0.14, 0.31, 1.0);

void fragment() {
	vec2 centered = (UV - vec2(0.5)) * 2.0; // -1..1
	float dist = length(centered);
	float angle = atan(centered.y, centered.x);

	// 8 芒爆裂形狀（呼應 ma 角色圖示）
	float star_mod = 0.84 + 0.16 * cos(angle * 8.0);
	float star_mod_rot = 0.86 + 0.14 * cos(angle * 8.0 + 0.3927);

	// 快速擴張曲線
	float ease = 1.0 - pow(1.0 - progress, 3.0);
	float fade = 1.0 - smoothstep(0.45, 1.0, progress);

	// 1. 外層深紅爆裂星
	float outer_radius = ease * 0.98;
	float outer_mask = 1.0 - smoothstep(outer_radius * star_mod - 0.03, outer_radius * star_mod + 0.02, dist);

	// 2. 中層橘色爆裂星
	float mid_radius = ease * 0.72;
	float mid_mask = 1.0 - smoothstep(mid_radius * star_mod_rot - 0.03, mid_radius * star_mod_rot + 0.02, dist);

	// 3. 亮黃白核心閃光（前期最強，迅速縮小淡出）
	float core_radius = mix(0.18, 0.52, ease) * (1.0 - smoothstep(0.25, 0.75, progress));
	float core_mask = 1.0 - smoothstep(core_radius - 0.04, core_radius + 0.03, dist);

	// 4. 向外擴散的衝擊波圓環
	float ring_r = ease * 1.02;
	float ring_w = mix(0.09, 0.025, progress);
	float ring_mask = 1.0 - smoothstep(ring_w * 0.5, ring_w, abs(dist - ring_r));
	ring_mask *= (1.0 - smoothstep(0.2, 1.0, progress));

	// 層疊合成（保持簡約扁平、清晰邊界）
	vec3 col = outer_color.rgb;
	float alpha = outer_mask * 0.88 * fade;

	col = mix(col, mid_color.rgb, mid_mask);
	alpha = max(alpha, mid_mask * 0.95 * fade);

	col = mix(col, core_color.rgb, core_mask);
	alpha = max(alpha, core_mask * (1.0 - smoothstep(0.4, 0.85, progress)));

	col = mix(col, vec3(1.0, 0.92, 0.55), ring_mask * 0.9);
	alpha = max(alpha, ring_mask * 0.85);

	// 方形裁切邊界內柔和收尾
	alpha *= 1.0 - smoothstep(0.95, 1.0, max(abs(centered.x), abs(centered.y)));

	COLOR = vec4(col, clamp(alpha, 0.0, 1.0));
}
