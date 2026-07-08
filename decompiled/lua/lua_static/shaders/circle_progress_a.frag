#ifdef GL_ES
precision highp float;
#endif

varying vec4 v_fragmentColor;
varying vec2 v_texCoord;
varying vec2 v_texCoord1;
varying vec4 v_bounds;

uniform sampler2D u_texture;
uniform sampler2D u_texture1;

#define PI 3.1415926

vec4 customTexture(vec2 coord)
{
    vec4 color = texture2D(u_texture, coord);
    vec4 alpha = texture2D(u_texture1, coord);
    return vec4(color.rgb, alpha.r);
}

void main()
{
    vec2 uv = (v_texCoord1 - 0.5) * 2.0;
	float angle = (atan(uv.y, uv.x) + PI) / (2.0 * PI);
    float content = step(angle, v_fragmentColor.r);
	gl_FragColor = customTexture(v_texCoord) * content;
}