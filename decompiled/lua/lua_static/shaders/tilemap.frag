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
uniform vec2 adjust;
uniform float adjust2;

vec2 rotate(vec2 coord, float angle)
{
    float _cos = cos(angle);
    float _sin = sin(angle);
    return vec2(coord.x * _cos - coord.y * _sin, coord.x * _sin + coord.y * _cos);
}

float get_index(float v) {
	return floor(v / 0.1);
}

float get_image_id(vec2 coord, sampler2D _map)
{
	vec4 map_data = texture2D(_map, coord);
	float w = get_index(map_data.a);
	float x = get_index(map_data.r);
	float y = get_index(map_data.g);
	float z = get_index(map_data.b);
	return w * 1000.0 + x * 100.0 + y * 10.0 + z;
}

float compare(float a, float b, float threshold)
{
    return step(b - threshold, a) * step(a, b + threshold);
}

void main()
{
    vec2 uv = v_texCoord;
    vec2 c0 = uv - 0.5;
	c0 *= adjust2;
	c0.y += 0.5;
	c0 = rotate(c0, -PI / 4.0);
	c0 *= SQRT_TWO;
	c0 *= size;
	vec2 c1 = floor(c0) + 0.5;
	c1 /= size;
	
	c0 = fract(c0);
	c0 -= 0.5;
	c0 *= 0.98;
	c0 /= SQRT_TWO;
	c0 = rotate(c0, 1.0 * PI / 4.0);
	c0 *= adjust.x;
	c0 += 0.5;
	
	vec2 tile_size = vec2(used_uv.x / image_config.x, used_uv.y / image_config.y);
	c0 *= tile_size;
	c0.y *= (1.0 - adjust.y);
	c0.y += adjust.y * tile_size.y;
	
	float image_id = get_image_id(c1, map)-1.0;
	float tile_col = mod(image_id + 0.5, image_config.x) - 0.5;
    float tile_row = floor((image_id + 0.5) / image_config.x);

    vec2 offset = vec2(tile_col, tile_row) * tile_size;
	
	vec2 c2 = abs(uv - 0.5) * 2.0 * adjust2;
    float content = 1.0 - pow(c2.x + c2.y, 4096.0);

    gl_FragColor = texture2D(u_texture, c0 + offset) * step(0.0, image_id) * content;
}
