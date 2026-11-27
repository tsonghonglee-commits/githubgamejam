shader_type canvas_item;
render_mode unshaded;

varying float opacity;

void vertex() {
	opacity = COLOR.a;
}

float bayer_2x2(vec2 pixel) {
	vec2 bit = mod(pixel, 2.0);
	return mix(2.0 * bit.x, 3.0 - 2.0 * bit.x, bit.y);
}

void fragment() {
	vec2 resolution = vec2(320.0, 180.0);
	vec2 raster = UV * resolution;
	vec2 pixel = floor(raster);
	float row_band = floor(pixel.y / 12.0);
	float frame = floor(TIME * 12.0);
	float band_noise = fract(sin(row_band * 37.1 + frame * 11.7) * 3017.3);
	float jitter = step(0.79, band_noise) - step(band_noise, 0.10);
	vec2 sample_pixel = clamp(pixel + vec2(jitter, 0.0), vec2(0.0), resolution - 1.0);
	vec3 source = texture(TEXTURE, (sample_pixel + 0.5) / resolution).rgb;
	float gray = pow(dot(source, vec3(0.2126, 0.7152, 0.0722)), 0.83);
	float threshold = (4.0 * bayer_2x2(pixel) + bayer_2x2(floor(pixel / 2.0)) + 0.5) / 16.0;
	gray = floor(gray * 15.0 + threshold) / 15.0;
	vec2 from_center = UV * 2.0 - 1.0;
	gray *= 1.0 - min(0.34, 0.17 * dot(from_center, from_center));
	vec2 from_logo = (UV - vec2(0.5, 0.46)) * vec2(1.8, 1.25);
	gray *= mix(0.48, 0.64, smoothstep(0.05, 0.39, dot(from_logo, from_logo)));
	gray *= 1.0 - 0.10 * smoothstep(0.65, 0.96, fract(raster.y));
	COLOR = vec4(vec3(gray), opacity);
}
