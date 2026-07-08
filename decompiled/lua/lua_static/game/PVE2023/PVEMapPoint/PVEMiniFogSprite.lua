
local WaveVert = [[
 attribute vec4 a_position;
 attribute vec2 a_texCoord;
 attribute vec4 a_color;

 varying vec4 v_fragmentColor;
 varying vec2 v_texCoord;
 varying vec2 v_texCoordPos;
 uniform mat4 u_MVPMatrix;
 void main()
 {
     gl_Position = u_MVPMatrix * a_position ;
     v_fragmentColor = a_color;
     v_texCoord = a_texCoord;
     v_texCoordPos=a_position.xy;
 }
]]
local WaveFrag = [[
 #ifdef GL_ES
 precision mediump float;
 #endif

 varying vec4 v_fragmentColor;
 varying vec2 v_texCoord;
 varying vec2 v_texCoordPos;
 uniform vec3 texCoordCenter_distance;
 uniform sampler2D u_texture;

 void main()
 {
    //float d = distance(v_texCoordPos,texCoordCenter_distance.xy );
    float dx = abs(v_texCoordPos.x - texCoordCenter_distance.x);
    float dy = abs(v_texCoordPos.y - texCoordCenter_distance.y);
    gl_FragColor =  v_fragmentColor * texture2D(u_texture, v_texCoord);
    //gl_FragColor.a = d<texCoordCenter_distance.z?0.5:gl_FragColor.a;
    gl_FragColor.a = (dx<texCoordCenter_distance.z && dy< texCoordCenter_distance.z)?0.5:gl_FragColor.a;
 }
]]
local WaveFragETC = [[
 #ifdef GL_ES
 precision mediump float;
 #endif

 varying vec4 v_fragmentColor;
 varying vec2 v_texCoord;
 varying vec2 v_texCoordPos;

 uniform vec3 texCoordCenter_distance;
 uniform sampler2D u_texture;
 uniform sampler2D u_texture1;
 void main()
 {
     vec4 color = texture2D(u_texture, v_texCoord);
     float d = distance(v_texCoordPos,texCoordCenter_distance.xy );
     if(d<texCoordCenter_distance.z)
         color.a=0.5;
     else
         color.a = texture2D(u_texture1, v_texCoord).r;
     gl_FragColor =  v_fragmentColor * color;
 }
]]
local PVEMiniFogSprite = class("PVEMiniFogSprite", cc.Sprite)
function PVEMiniFogSprite:create( sf ,r)
    if not sf then
        return
    end
    local spr =  PVEMiniFogSprite.new()
    spr:initWithSpriteFrame(sf)
    spr:setShader(sf,r)
   
	return spr
end
function PVEMiniFogSprite:setShader(sf,r)
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
	self.r = r or 30
    if isAndroid() then
        if sf:getTexture():IsHasAlpha()  then
            self:updateShaders(WaveVert, WaveFragETC, "PVEMiniFogSprite::WaveVert", "PVEMiniFogSprite::WaveFragETC")
        else 
            self:updateShaders(WaveVert, WaveFrag, "PVEMiniFogSprite::WaveVert", "PVEMiniFogSprite::WaveFrag")
        end
    else
        self:updateShaders(WaveVert, WaveFrag, "PVEMiniFogSprite::WaveVert", "PVEMiniFogSprite::WaveFrag")
    end
    local  programState = self:getProgramState()
    self._texCoordCenter_distance = programState:getUniformLocation("texCoordCenter_distance")
        
    self:setBlendFunc(cc.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA))
   
   
    scheduleUpdate(self,self.update)
    -- local function func()
    --     self:update()
    -- end
    -- self:runAction(cc.Sequence:create(cc.DelayTime:create(2.0), cc.CallFunc:create(func)))
end

function PVEMiniFogSprite:update (dt) 
	-- body
    if self:getParent() then
        local p = ccp(self:getPosition())
        local p2 = self:getParent():convertToWorldSpace(p)
        local v3 = cc.vec3(p2.x,p2.y,self.r)   
        local programState =  self:getProgramState()
        programState:setUniformVec3(self._texCoordCenter_distance,v3);
        
    end
end
function PVEMiniFogSprite:onEnter()
end
function PVEMiniFogSprite:onExit()
    unscheduleUpdate(self)
end

return PVEMiniFogSprite
