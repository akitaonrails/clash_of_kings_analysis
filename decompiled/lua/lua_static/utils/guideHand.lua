-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-03 10:57:09

--[[
    描述:指引手指类
    @param1:hideTime 显示动画后多长时间隐藏
]]

local guideHand = class("guideHand",cc.Node)
utils.guideHand = guideHand

function guideHand.create(hideTime)

    local ret = guideHand.new()
    ret:initWithParam(hideTime)
    return ret
end

function guideHand:initWithParam(hideTime)
    self.m_hideTime = hideTime or 2
    self.m_flyActTag = 11
    self.m_flyArrow = CCLoadSprite:call("createSprite", "UI_hand.png")
    self.m_flyArrow:setRotation(160)
    self.m_oriPosition = cc.p(-30, -50)
    self.m_flyArrow:setPosition(self.m_oriPosition)
    self.m_flyArrow:setVisible(true)
    self:addChild(self.m_flyArrow)

    self:setShow(false)
end

function guideHand:getHandAct(  )
    local moveBy = cc.MoveBy:create(0.5, ccp(20, 30))
    local moveRBy = cc.MoveBy:create(0.5, ccp(-20, -30))
    local fadeAction = cc.Sequence:create(moveBy, moveRBy)
    local fadeForever = cc.RepeatForever:create(fadeAction)
    fadeForever:setTag(self.m_flyActTag)
    return fadeForever
end

function guideHand:tryCleanAct(  )
    if self.m_flyArrow and self.m_flyArrow:getActionByTag(self.m_flyActTag) then
        self.m_flyArrow:stopActionByTag(self.m_flyActTag)
    end
    self.m_flyArrow:setPosition(self.m_oriPosition)
    self:stopAllActions()
end

function guideHand:setShow( isShow,hideTime )
    self:tryCleanAct()

    self:setVisible(isShow)

    if isShow then
        local act = self:getHandAct()
        self.m_flyArrow:runAction(act)

        self.m_hideTime = hideTime or self.m_hideTime
        self:runAction(utils.getDelayAction(self.m_hideTime,function (  )
            self:setShow(false)
        end))
    end
end

return guideHand