attribute vec4 a_position;
attribute vec2 a_texCoord;
attribute vec2 a_texCoord1;
attribute vec4 a_color;
attribute vec4 a_bounds;

uniform mat4 u_MVPMatrix;

#ifdef GL_ES
    varying lowp vec4 v_fragmentColor;
    varying mediump vec2 v_texCoord;
    varying mediump vec2 v_texCoord1;
    varying mediump vec4 v_bounds;
#else
    varying vec4 v_fragmentColor;
    varying vec2 v_texCoord;
    varying vec2 v_texCoord1;
    varying vec4 v_bounds;
#endif

void main()
{
    gl_Position = u_MVPMatrix * a_position;
    v_fragmentColor = a_color;
    v_texCoord = a_texCoord;
    v_texCoord1 = a_texCoord1;
    v_bounds = a_bounds;
}
