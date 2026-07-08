-- @Author: yanwei
-- @Date: 2021-07-16 18:35:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-16 18:35:09
-- 特殊建筑状态的基类
local NCSpeBuildState = class('NCSpeBuildState', cc.Node)

function NCSpeBuildState:ctor(buildingKey, funBuild)
    CCBLoadFile('NCFunBuildState', self)
    self:initBuildState(buildingKey, funBuild)
end

function NCSpeBuildState:initBuildState(buildingKey, funBuild)
    self.m_buildingKey = buildingKey
    self.m_funbuild = funBuild
    
    registerNodeEventHandler(self)

    self.m_helpNode:setVisible(false)
    self.m_upNode:setVisible(false)
    self.m_bubbleNode:setVisible(false)
    self.m_msgNode:setVisible(false)
    self.m_bar2:setVisible(false)

    self:initBubble()
    self:onCheckBubble()
end

function NCSpeBuildState:onEnterFrame(dt)
    -- do nothing
end

function NCSpeBuildState:addBubbleAnimation(node)
    -- 气泡动画
    node:stopAllActions()
    local buildSize = self.m_funbuild:getMainSize()
    node:setPositionY(buildSize.height/3*2)
    local mb1 = cc.MoveBy:create(0.8, CCPointMake(0, 30))
    local seq = cc.Sequence:create(mb1, mb1:reverse())
    node:runAction(cc.RepeatForever:create(seq));
end

function NCSpeBuildState:playNodeShakeState(node)
    -- 晃动动画
    node:stopAllActions()
    node:setRotation(0)
    local rt0 = cc.RotateTo:create(0.01, 0)
    local rt1 = cc.RotateBy:create(0.1, 15)
    local rt2 = cc.RotateBy:create(0.1, -30)
    local rt3 = cc.RotateBy:create(0.1, 22)
    local rt4 = cc.RotateBy:create(0.1, -14)
    local rt5 = cc.RotateBy:create(0.1, 7)
    local dt = cc.DelayTime:create(2)
    local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt)
    node:runAction(cc.RepeatForever:create(seq))
    node:setVisible(true)
end

function NCSpeBuildState:isCanClick()
    -- 直接点击
    return false
end

function NCSpeBuildState:onClickState()
    -- 直接点击自己的回调
end

function NCSpeBuildState:initBubble()
    dump("override me if necessary")
end

function NCSpeBuildState:onCheckBubble()
    dump("override me if necessary")
end

function NCSpeBuildState:onBubbleBtnClick()
    dump("override me if necessary")
end

--子类注册消息监听气泡
function NCSpeBuildState:onEnter()
    dump("override me if necessary")
end

function NCSpeBuildState:onExit()
    dump("override me if necessary")
end

return NCSpeBuildState