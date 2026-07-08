-- @Author:fenghaibin 
-- @Date: 2021-09-23
-- @Description: 新上礼包提示 礼包页展示node

local NewLibaoReminderNode = class("NewLibaoReminderNode", function() return cc.Node:create() end)

function NewLibaoReminderNode.create()
	local node = NewLibaoReminderNode.new()
	node:initNode()
	return node
end

function NewLibaoReminderNode:initNode()
    self:initParticle( )
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local sprIcon = CCLoadSprite:createSprite("icon_NewLibaoReminder.png")
    sprIcon:setScale(0.75)
    self:addChild(sprIcon)
    
    local touchBtn = cc.ControlButton:create()
    touchBtn:setPreferredSize(cc.size(80, 80))
    touchBtn:addHandleOfControlEvent(function(pSender)
        if utils.delayClickBtn( pSender, 0.5 ) then
            return
        end
		require('game.LiBao.NewLibaoReminder.NewLibaoReminderMgr'):getInstance():reqFreeReward()
	end, CCControlEventTouchUpInside)
    self:addChild(touchBtn)
    touchBtn:setEnabled(true)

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
end

function NewLibaoReminderNode:onTouchBegan(x, y)
    self.touchMoved = true
    if touchInside(self.m_touchNode, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        return true
    end
    return false
end

function NewLibaoReminderNode:onTouchMoved(x, y)
    if not self.touchMoved then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
            self.touchMoved = true
        end
    end
end

function NewLibaoReminderNode:onTouchEnded(x, y)
end

function NewLibaoReminderNode:initParticle( )
    for i = 0, 1 do
        local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
        particle:setScale(2)
        particle:setAnchorPoint(ccp(0,0))
        self:addChild(particle)
        particle:setContentSize(cc.size(9999, 9999))
    end
end

return NewLibaoReminderNode