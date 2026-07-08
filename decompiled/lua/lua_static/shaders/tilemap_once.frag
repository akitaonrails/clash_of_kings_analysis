#ifdef GL_ES
precision highp float;
#endif

#define PI 3.1415926
#define SQRT_TWO 1.4142135

varying vec4 v_fragmentColor;
varying vec2 v_texCoord;

uniform sampler2D u_texture;
uniform sampler2D map;
uniform vec2 size;
uniform vec2 used_uv;
uniform vec2 image_config;

mat3 translateM(vec2 translation)
{
	mat3 M = mat3(
	    vec3(1.0, 0.0, 0.0),
	    vec3(0.0, 1.0, 0.0),
	    vec3(translation.x, translation.y, 1.0)
	);
	return M;
}

mat3 scaleM(vec2 scale)
{
	mat3 M = mat3(
		vec3(scale.x, 0.0, 0.0),
		vec3(0.0, scale.y, 0.0),
		vec3(0.0, 0.0, 1.0)
	);
	return M;
}

mat3 rotateM(float rotation)
{
	float c = cos(rotation);
	float s = sin(rotation);
	mat3 M = mat3(
		vec3(c, s, 0.0),
		vec3(-s, c, 0.0),
		vec3(0.0, 0.0, 1.0));
	return M;
}

float get_index(float v) {
	return floor(v / 0.1);
}

float get_image_id(vec2 coord)
{
	vec4 map_data = texture2D(map, (coord + 0.5)/size);
	float w = get_index(map_data.a);
	float x = get_index(map_data.r);
	float y = get_index(map_data.g);
	float z = get_index(map_data.b);
	return w * 1000.0 + x * 100.0 + y * 10.0 + z;
}

vec4 mixColor(vec4 source, vec4 dest)
{
	float alpha = source.a + dest.a - source.a * dest.a;
	vec4 color = source * source.a * (1.0 - dest.a) + dest * dest.a;
	color /= mix(1.0, alpha, step(0.001, alpha));
	color.a = alpha;
	return color;
}

void main()
{
	mat3 trans = translateM(vec2(-size.x/2.0,size.x/2.0-0.5));
	mat3 rotate = rotateM(-PI/4.0);
	mat3 scale = scaleM(vec2(1.0/SQRT_TWO));
	mat3 combined = trans * rotate * scale;

	vec2 tile_size = used_uv / image_config;
	vec2 half_tile_size = 0.5 * tile_size;

	vec2 uv = v_texCoord;
	vec2 c = abs(uv - 0.5) * 2.0;
    float content = clamp(1.0 - pow(c.x + c.y, 2048.0), 0.0, 1.0);

	vec2 coord0 = floor(uv * size * 2.0);
	vec2 grid_coord = fract(uv * size * 2.0) * half_tile_size;
	vec2 coord1 = (combined * vec3(coord0, 1.0)).xy;
	float dir = mod((size.x + coord0.x + coord0.y), 2.0);

	vec2 map_coord_offset = vec2(0.5 * dir, 0.5 * (1.0-dir));

	vec2 map_coord0 = coord1 - map_coord_offset;
	vec2 map_coord1 = coord1 + map_coord_offset;

	float image_id0 = get_image_id(map_coord0);
	float image_id1 = get_image_id(map_coord1);

	float tile_row0 = floor((image_id0 - 1.0) / image_config.x);
	float tile_col0 = mod((image_id0 - 1.0), image_config.x);
	vec2 tile_offset0 = tile_size * vec2(tile_col0, tile_row0);
	tile_offset0 += half_tile_size * vec2(dir, 1.0);
	vec4 color0 = texture2D(u_texture, grid_coord + tile_offset0);
	color0 *= clamp(image_id0, 0.0, 1.0);

	float tile_row1 = floor((image_id1 - 1.0) / image_config.x);
	float tile_col1 = mod((image_id1 - 1.0), image_config.x);
	vec2 tile_offset1 = tile_size * vec2(tile_col1, tile_row1);
	tile_offset1 += half_tile_size * vec2(1.0 - dir, 0.0);
	vec4 color1 = texture2D(u_texture, grid_coord + tile_offset1);
	color1 *= clamp(image_id1, 0.0, 1.0);

	gl_FragColor = mixColor(color0, color1);
	gl_FragColor *= content;
}
