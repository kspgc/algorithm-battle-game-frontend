shader_type canvas_item;

uniform float shimmer_strength : hint_range(0.0, 1.0) = 0.45;
uniform float sparkle_strength : hint_range(0.0, 1.0) = 0.85;
uniform float shimmer_speed : float = 2.6;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

// 簡易 4 芒星閃爍遮罩
float star_sparkle(vec2 uv, vec2 center, float size, float phase) {
	vec2 d = (uv - center) / size;
	float twinkle = 0.5 + 0.5 * sin(TIME * 9.0 + phase);
	float arms = max(
		exp(-abs(d.x) * 14.0 - abs(d.y) * 2.2),
		exp(-abs(d.y) * 14.0 - abs(d.x) * 2.2)
	);
	float core = exp(-dot(d, d) * 10.0);
	return (arms * 0.7 + core) * twinkle;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 col = tex.rgb;

	// 斜向柔和星光掃過槍刃
	float sweep_pos = fract(TIME * shimmer_speed * 0.35) * 1.6 - 0.3;
	float sweep = exp(-pow((UV.x * 0.65 + UV.y * 0.75) - sweep_pos, 2.0) * 90.0);
	col = mix(col, vec3(1.0, 0.94, 1.0), sweep * shimmer_strength * tex.a);

	// 十字交點與槍尖周圍的細微星光
	float s1 = star_sparkle(UV, vec2(0.50, 0.47), 0.10, 0.0);
	float s2 = star_sparkle(UV, vec2(0.50, 0.18), 0.07, 2.1);
	float s3 = star_sparkle(UV, vec2(0.24, 0.50), 0.06, 4.0);
	float s4 = star_sparkle(UV, vec2(0.76, 0.50), 0.06, 5.2);
	float spark = (s1 + s2 + s3 + s4) * sparkle_strength;

	// 本體內加亮，外圍透明處保留一點點星芒
	vec3 spark_col = vec3(1.0, 0.90, 1.0);
	col += spark_col * spark * (0.45 * tex.a + 0.55);
	float out_alpha = max(tex.a, clamp(spark * 0.75, 0.0, 1.0));

	COLOR = vec4(col, out_alpha) * COLOR;
}
