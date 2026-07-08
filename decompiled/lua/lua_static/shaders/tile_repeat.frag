#ifdef GL_ES
precision highp float;
#endif

varying vec2 v_texCoord;
uniform sampler2D u_texture;
uniform float ratio;
uniform float repeat_times;

void main()
{
    vec2 uv = v_texCoord;
    uv.y /= ratio;
    uv *= repeat_times;
    uv = fract(uv);
    gl_FragColor = texture2D(u_texture, uv);
}