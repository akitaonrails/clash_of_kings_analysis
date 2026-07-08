#ifdef GL_ES
precision highp float;
#endif

varying vec4 v_fragmentColor;
varying vec2 v_texCoord;

uniform sampler2D u_texture;

uniform vec2 points[150];
uniform int color_index[150];
uniform int point_count;

uniform vec4 colors[32];
uniform float alpha;

uniform vec2 size;

uniform float exp;

#define PI 3.1415926
#define SQRT_TWO 1.4142135

float minkowski_distance(vec2 p1, vec2 p2, float e)
{
	vec2 delta = abs(p1 - p2);
	return pow(pow(delta.x, e) + pow(delta.y, e), 1.0/e);
}

vec2 rotate(vec2 coord, float angle)
{
    float _cos = cos(angle);
    float _sin = sin(angle);
    return vec2(coord.x * _cos - coord.y * _sin, coord.x * _sin + coord.y * _cos);
}

vec2 convertCoord(vec2 coord, vec2 _size)
{
    vec2 nuv = vec2(coord.x-0.5, coord.y);
    nuv = rotate(nuv, -PI/4.0)*SQRT_TWO*_size;
    nuv = floor(nuv);
    return nuv;
}

void main()
{
	vec2 uv = convertCoord(v_texCoord, size);
	int index = 0;
	float min_dis = 1000000000.0;
	for(int i = 0; i < point_count; ++ i) {
		float dis = minkowski_distance(uv, points[i], exp);
		if(dis < min_dis) {
			min_dis = dis;
			index = i;
		}
	}
    
    vec2 c2 = abs(v_texCoord - 0.5) * 2.0;
    float content = 1.0 - pow(c2.x + c2.y, 4096.0);

	gl_FragColor = colors[color_index[index]] * alpha * content / 255.0;
}