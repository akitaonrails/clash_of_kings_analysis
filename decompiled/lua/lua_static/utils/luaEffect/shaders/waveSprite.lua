
local WaveVert =[[
#ifdef GL_ES
precision highp float;
#endif
attribute vec4 a_position;
attribute vec2 a_texCoord;
attribute vec4 a_color;

uniform mat4 u_MVPMatrix;
uniform float u_Time;

#ifdef GL_ES
uniform highp vec2 uniformT;
#else
uniform vec2 uniformT;
#endif

#ifdef GL_ES
varying lowp vec4 v_fragmentColor;
varying mediump vec2 v_texCoord;
varying highp float v_time;
#else
varying vec4 v_fragmentColor;
varying vec2 v_texCoord;
varying float v_time;
#endif
 
void main()
{
    v_time = fract(0.1 * u_Time);
    gl_Position = u_MVPMatrix * (a_position + vec4(-(a_texCoord.x - uniformT.x) * 20.0, -(a_texCoord.x - uniformT.x) * 30.0 - (a_texCoord.x - uniformT.x) * (a_texCoord.y - uniformT.y) * 400.0, 0.0, 0.0));
    v_fragmentColor = a_color;
    v_texCoord = a_texCoord;
}
]]
local WaveFrag = [[
#ifdef GL_ES
precision highp float;
#endif
 
varying vec4 v_fragmentColor;
varying vec2 v_texCoord;

uniform sampler2D u_texture;

#ifdef GL_ES
varying highp float v_time;
uniform highp float sinWidth;
uniform highp float sinHeight;
uniform highp vec2 uniformT;
#else
varying float v_time;
uniform float sinWidth;
uniform float sinHeight;
uniform vec2 uniformT;
#endif

void main()
{
    vec2 pos;
    float time = v_time * 50.0;
    time = mod(time, 360.0);
    pos.x = v_texCoord.x;
    float s = cos(sinWidth *(v_texCoord.x) - time);
    pos.y = v_texCoord.y + s * sinHeight * (v_texCoord.x - uniformT.x) * 20.0;
    gl_FragColor =  v_fragmentColor * texture2D(u_texture, pos);
}
]]
local WaveFragETC = [[
#ifdef GL_ES
 precision mediump float;
#endif
 
 varying vec4 v_fragmentColor;
 varying vec2 v_texCoord;
 varying highp float v_time;

 uniform sampler2D u_texture;
 uniform sampler2D u_texture1;
 

 uniform highp float sinWidth;
 uniform highp float sinHeight;
 uniform highp vec2 uniformT;

 void main()
{
    vec2 pos;
    float time = v_time * 100.0;
    time = mod(time, 360.0);
    pos.x = v_texCoord.x;
    float s = cos(sinWidth *(v_texCoord.x) - time);
    pos.y = v_texCoord.y + s * sinHeight * (v_texCoord.x - uniformT.x) * 10.0;
    vec4 color = texture2D(u_texture, pos);
    color.a = texture2D(u_texture1, pos).r;
    gl_FragColor =  v_fragmentColor * color;
}]]
 
local waveSprite = class("waveSprite", cc.Sprite)
function waveSprite:create( sf )
	local spr =  waveSprite.new()
    spr:initWithSpriteFrame(sf)
    spr:setShader(sf)
	return spr
end
function waveSprite:setShader(sf)
	local spf = sf
    local rectInPixels =  spf:getRectInPixels()
    local contentSizeInPixels = spf:getTexture():getContentSizeInPixels()
	local scaleX = rectInPixels.width / contentSizeInPixels.width
    local scaleY = rectInPixels.height / contentSizeInPixels.height
    local sinWidth = 7.0 / scaleX
    local sinHeight = scaleY * 0.12
    local r = self:getTextureRect()
    r.y = r.y - r.height * 0.1
    r.height = r.height * 1.2
    self:setTextureRect(r)
    if isAndroid() then
        if spf:getTexture():IsHasAlpha()  then
            self:updateShaders(WaveVert, WaveFragETC, "WaveVert", "WaveFragETC")
        else 
            self:updateShaders(WaveVert, WaveFrag, "WaveVert", "WaveFrag")
        end
    else
        self:updateShaders(WaveVert, WaveFrag, "WaveVert", "WaveFrag")
    end
    local  programState = self:getProgramState()
    local quad = self:getQuad()
    
    local ut = ccp(quad.tl.texCoords.u,quad.tl.texCoords.v)
    local sinWidthLocation = programState:getUniformLocation("sinWidth")
    local sinHeightLocation = programState:getUniformLocation("sinHeight")
    local uniformTLocation = programState:getUniformLocation("uniformT")
    programState:setUniformFloat(sinWidthLocation, sinWidth)
    programState:setUniformFloat(sinHeightLocation,sinHeight)
    programState:setUniformVec2(uniformTLocation, ut)
        
    self._time = programState:getUniformLocation("u_Time")
    scheduleUpdate(self,self.update)
end
function waveSprite:update(dt)
    if self:getParent() then
        local p = ccp(self:getPosition())
        local p2 = self:getParent():convertToWorldSpace(p)
        local director = cc.Director:getInstance()
        local size =  director:getIFWinSize()
        
        if p2.x < -200 or p2.x > size.width + 200 or p2.y < -100 or p2.y > size.height + 100 then
            
        else
            local time = director:getTotalFrames() * director:getAnimationInterval()
            local programState =  self:getProgramState()
            programState:setUniformFloat(self._time, time)
            
        end
    end
end
-- function waveSprite:draw (renderer, transform,  flags) 
-- 	-- body
-- 	if self:getParent() then
--         local p = ccp(self:getPosition())
--         local p2 = self:getParent():convertToWorldSpace(p)
--         local director = cc.Director:getInstance()
--         local size =  director:getIFWinSize()
        
--         if p2.x < -200 or p2.x > size.width + 200 or p2.y < -100 or p2.y > size.height + 100 then
            
--         else
--             local time = director:getTotalFrames() * director:getAnimationInterval()
--             local programState =  self:getProgramState()
--             programState:setUniformFloat(self._time, time)
--             self:draw(renderer,transform,flags)
--         end
--     end
-- end

return waveSprite
