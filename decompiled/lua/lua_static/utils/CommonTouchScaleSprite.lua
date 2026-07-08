-- 通用点击缩放精灵
local CommonTouchScaleSprite = class("CommonTouchScaleSprite", cc.Node)

function CommonTouchScaleSprite:ctor(nodeSize, swallow)
    self.__touchLayer = cc.Layer:create()
    self:addChild(self.__touchLayer)
    self.__touchLayer:setContentSize(nodeSize)
    self.__touchLayer:setPosition(cc.p(0, 0))
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.__touchLayer:registerScriptTouchHandler(onTouch)
    self.__touchLayer:setTouchEnabled(true)
    self.__touchLayer:setSwallowsTouches(swallow or false)
end

function CommonTouchScaleSprite:create( spriteFrameName, defaultFrameName )
    local spr = utils.getSafeSprite(spriteFrameName, defaultFrameName)
    local view = CommonTouchScaleSprite.new(spr:getContentSize())
	if view:init(spr) then 
		return view
	end
	return false
end

function CommonTouchScaleSprite:init(spr)
    self.m_spr = spr
    self:addChild(spr)
    self:setContentSize(spr:getContentSize())  
    return true
end

function CommonTouchScaleSprite:onTouchBegan(x, y)
    if touchInside(self.m_spr, x, y) then
        self:setScale(1.2)
        return true
    end
    return true
end

function CommonTouchScaleSprite:onTouchMoved(x, y)

end

function CommonTouchScaleSprite:onTouchEnded(x, y)
    self:setScale(1)
end
return CommonTouchScaleSprite