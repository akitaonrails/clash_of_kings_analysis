-- @Author:fenghaibin 
-- @Date: 2021-05-14
-- @Description: 周年庆礼包双倍活动 礼包页展示node

local LibaoMultipleNode = class("LibaoMultipleNode", function() return cc.Node:create() end)

function LibaoMultipleNode.create()
	local node = LibaoMultipleNode.new()
	node:initNode()
	return node
end

function LibaoMultipleNode:initNode()
    self:initParticle( )
    
    local sprIcon = CCLoadSprite:createSprite("icon_LibaoMultiple.png")
    sprIcon:setScale(0.75)
    self:addChild(sprIcon)

    local touchBtn = cc.ControlButton:create()
    touchBtn:setPreferredSize(cc.size(80, 80))
    self:addChild(touchBtn)
    touchBtn:setEnabled(true)
    local descNode = CommonItemDescNode:call("create", getLang('380100'), getLang('380111'), false)
    self:addChild(descNode)
    descNode:setPosition(ccp(-200, 50))
    descNode:setVisible(false)
    self.m_descNode = descNode
    self.m_touchNode = cc.Node:create()
    self.m_touchNode:setContentSize(cc.size(80, 80))
    self.m_touchNode:setAnchorPoint(ccp(0.5, 0.5))
    self:addChild(self.m_touchNode)

    local touchLayer = cc.Layer:create()
    local function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self:setVisible(false)
end

function LibaoMultipleNode:showAnim()
    self:setVisible(true)
end

function LibaoMultipleNode:hideAnim()
    self:setVisible(false)
end

function LibaoMultipleNode:onTouchBegan(x, y)
    self.touchMoved = true
    if touchInside(self.m_touchNode, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self:showInfo(true)
        return true
    end
    return false
end

function LibaoMultipleNode:onTouchMoved(x, y)
    if not self.touchMoved then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
            self.touchMoved = true
            self:showInfo(false)
        end
    end
end

function LibaoMultipleNode:onTouchEnded(x, y)
    self:showInfo(false)
end

function LibaoMultipleNode:showInfo( show )
    self.m_descNode:setVisible(show)
end

function LibaoMultipleNode:initParticle( )
    for i = 0, 1 do
        local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
        particle:setScale(2)
        particle:setAnchorPoint(ccp(0,0))
        self:addChild(particle)
        particle:setContentSize(cc.size(9999, 9999))
    end
end

return LibaoMultipleNode