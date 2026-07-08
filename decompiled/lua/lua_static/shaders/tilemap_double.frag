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
	float id = w * 1000.0 + x * 100.0 + y * 10.0 + z;
	if(id < 0.5) {
		return 0.0;
	}
	float row = floor((id - 1.0)/image_config.x) * 2.0 + 1.0;
	float col = floor(mod((id - 1.0), image_config.x)) * 2.0;
	id = row * image_config.x * 2.0 + col + 1.0;
	return id;
}

vec2 calcOffset(float image_id, vec2 single_tile_size, vec2 _image_config)
{
	float tile_row = floor((image_id - 1.0)/_image_config.x);
	float tile_col = mod((image_id - 1.0), _image_config.x);
	vec2 offset = single_tile_size * vec2(tile_col, tile_row);
	return offset;
}

vec4 mixColor(vec4 source, vec4 dest)
{
	float alpha = source.a + dest.a - source.a * dest.a;
	vec4 color = source * source.a * (1.0 - dest.a) + dest * dest.a;
	color /= mix(1.0, alpha, step(0.001, alpha));
	color.a = alpha;
	return color;
}

vec4 getUpperColor(float image_id, vec2 grid_coord, vec2 tile_size, float dir)
{
	vec2 tile_offset = calcOffset(image_id, tile_size, image_config * 2.0);
	tile_offset += 0.5 * tile_size * vec2(dir, 1.0);
	vec4 color = texture2D(u_texture, grid_coord + tile_offset);
	color *= clamp(image_id, 0.0, 1.0);

	return color;
}

vec4 getLowerColor(float image_id, vec2 grid_coord, vec2 tile_size, float dir)
{
	vec2 tile_offset = calcOffset(image_id, tile_size, image_config * 2.0);
	tile_offset += 0.5 * tile_size * vec2(1.0 - dir, 0.0);
	vec4 color = texture2D(u_texture, grid_coord + tile_offset);
	color *= clamp(image_id, 0.0, 1.0);

	return color;
}

void main()
{
	mat3 trans = translateM(vec2(-size.x/2.0,size.x/2.0-0.5));
	mat3 rotate = rotateM(-PI/4.0);
	mat3 scale = scaleM(vec2(1.0/SQRT_TWO));
	mat3 combined = trans * rotate * scale;

	vec2 double_image_config = image_config * 2.0;
	vec2 tile_size = used_uv / double_image_config;
	vec2 half_tile_size = 0.5 * tile_size;

	vec2 uv = v_texCoord;
	vec2 c = abs(uv - 0.5) * 2.0;
    float content = clamp(1.0 - pow(c.x + c.y, 2048.0), 0.0, 1.0);

    vec2 grid_coord = fract(uv * size * 2.0);
    grid_coord -= 0.5;
    grid_coord *= vec2(1.0, 0.988);
    grid_coord += 0.5;
    grid_coord *= half_tile_size;

	vec2 coord00 = floor(uv * size * 2.0);
	vec2 coord01 = coord00 + vec2(-2.0, 0.0); // left
	vec2 coord02 = coord00 + vec2(0.0, 2.0); // bottom
	vec2 coord03 = coord00 + vec2(-2.0, 2.0); // bottom left

	vec2 coord10 = (combined * vec3(coord00, 1.0)).xy;
	vec2 coord11 = (combined * vec3(coord01, 1.0)).xy;
	vec2 coord12 = (combined * vec3(coord02, 1.0)).xy;
	vec2 coord13 = (combined * vec3(coord03, 1.0)).xy;
    float dir = mod((size.x + coord00.x + coord00.y), 2.0);

	vec2 map_coord_offset = vec2(0.5 * dir, 0.5 * (1.0-dir));

	// self
	vec2 map_coord00 = coord10 - map_coord_offset;
	vec2 map_coord01 = coord10 + map_coord_offset;
	float self_image_id0 = get_image_id(map_coord00);
	float self_image_id1 = get_image_id(map_coord01);
	vec4 color00 = getUpperColor(self_image_id0, grid_coord, tile_size, dir);
	vec4 color01 = getLowerColor(self_image_id1, grid_coord, tile_size, dir);

	// left
	vec2 map_coord10 = coord11 - map_coord_offset;
	vec2 map_coord11 = coord11 + map_coord_offset;
	float left_image_id0 = get_image_id(map_coord10);
	float left_image_id1 = get_image_id(map_coord11);
	left_image_id0 += step(0.5, left_image_id0);
	left_image_id1 += step(0.5, left_image_id1);
	vec4 color10 = getUpperColor(left_image_id0, grid_coord, tile_size, dir);
	vec4 color11 = getLowerColor(left_image_id1, grid_coord, tile_size, dir);

	vec4 c00 = mixColor(color10, color00);
	vec4 c01 = mixColor(color11, color01);
	vec4 c02 = mixColor(c00, c01);

	// bottom
	vec2 map_coord20 = coord12 - map_coord_offset;
	vec2 map_coord21 = coord12 + map_coord_offset;
	float bottom_image_id0 = get_image_id(map_coord20);
	float bottom_image_id1 = get_image_id(map_coord21);
	bottom_image_id0 -= double_image_config.x * step(0.5, bottom_image_id0);
	bottom_image_id1 -= double_image_config.x * step(0.5, bottom_image_id1);
	vec4 color20 = getUpperColor(bottom_image_id0, grid_coord, tile_size, dir);
	vec4 color21 = getLowerColor(bottom_image_id1, grid_coord, tile_size, dir);

	// bottom left
	vec2 map_coord30 = coord13 - map_coord_offset;
	vec2 map_coord31 = coord13 + map_coord_offset;
	float bottom_left_image_id0 = get_image_id(map_coord30);
	float bottom_left_image_id1 = get_image_id(map_coord31);
	bottom_left_image_id0 -= (double_image_config.x - 1.0) * step(0.5, bottom_left_image_id0);
	bottom_left_image_id1 -= (double_image_config.x - 1.0) * step(0.5, bottom_left_image_id1);
	vec4 color30 = getUpperColor(bottom_left_image_id0, grid_coord, tile_size, dir);
	vec4 color31 = getLowerColor(bottom_left_image_id1, grid_coord, tile_size, dir);

	vec4 c10 = mixColor(color30, color20);
	vec4 c11 = mixColor(color31, color21);
	vec4 c12 = mixColor(c10, c11);

	gl_FragColor = mixColor(c02, c12);
	gl_FragColor *= content;
}