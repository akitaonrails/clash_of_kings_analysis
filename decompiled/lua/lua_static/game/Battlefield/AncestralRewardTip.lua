local AncestralRewardTip = class("AncestralRewardTip", cc.Layer)

local RewardType = 
{
    Soilder = 1,
    Item = 2,
    Buff = 3,
    Bullet = 4,
    Health = 5,
    plunder = 6, --被掠夺
}

function AncestralRewardTip:ctor()
    local bg = CCLoadSprite:call("createScale9Sprite", "shengdianBoard_03.png")
    bg:setPosition(194, 45)
    bg:setPreferredSize(cc.size(300, 90))
    self:addChild(bg)

    local ibg = CCLoadSprite:call("createSprite", "new_iconBg.png")
    ibg:setPosition(46, 44)
    self:addChild(ibg)

    self.itemNode = cc.Node:create()
    self.itemNode:setPosition(46, 44)
    self:addChild(self.itemNode)

    self.labelTitle = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0, 0))   
    self.labelTitle:setColor(cc.c3b(236, 220, 170))
    self.labelTitle:setAnchorPoint(ccp(0, 0.5))
    self.labelTitle:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.labelTitle:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self.labelTitle:setPosition(100, 72)
    self:addChild(self.labelTitle)

    self.labelDesc = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(198, 55))   
    self.labelDesc:setColor(cc.c3b(236, 220, 170))
    self.labelDesc:setAnchorPoint(ccp(0, 1))
    self.labelDesc:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.labelDesc:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    self.labelDesc:setPosition(100, 55)
    self:addChild(self.labelDesc)

    registerNodeEventHandler(self)
end

function AncestralRewardTip:show(rType, data, flyCb)
    self.flyCb = flyCb

    if rType == RewardType.Soilder then
        self.labelTitle:setString(getLang("52098347"))
    elseif rType == RewardType.Item then
        self.labelTitle:setString(getLang("52098348"))
    elseif rType == RewardType.Buff then
        self.labelTitle:setString(getLang("52098349"))
    elseif rType == RewardType.Bullet then
        self.labelTitle:setString(getLang("52098350"))
    elseif rType == RewardType.Health then
        self.labelTitle:setString(getLang("52098360"))
    elseif rType == RewardType.plunder then
        self.labelTitle:setString(getLang("52098405"))
    end

    local icon = CCLoadSprite:call("createSprite", data.icon)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 94)
    self.itemNode:removeAllChildren()
    self.itemNode:addChild(icon)

    self.labelDesc:setString(data.desc)
    
    self:setVisible(true)
    self:setPosition(0, 0)

    self.v_offsetX = 320
    local function finish() self:finish() end
    local delay = cc.DelayTime:create(2.5)
    local func = cc.CallFunc:create(finish)
    self:runAction(
        cc.Sequence:create(
            cc.EaseSineIn:create(cc.MoveBy:create(0.5, cc.p(-self.v_offsetX, 0))), delay, func
        )
    )

    self.working = true
end

function AncestralRewardTip:onEnter() 
    registerScriptObserver(self, self.finish, "AncestralRewardTip:finish")
end

function AncestralRewardTip:onExit()
    unregisterScriptObserver(self, "AncestralRewardTip:finish")
end

function AncestralRewardTip:finish()
    if not self.working then return end

    if self.flyCb then 
        local wp = self.itemNode:convertToWorldSpace(cc.p(0, 0))
        self.flyCb(wp) 
    end

    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end

    self:setPosition(-self.v_offsetX, 0)
    self:stopAllActions()

    local moveBy = cc.MoveBy:create(0.5, cc.p(0, 90))
    local fadeOut  = cc.FadeOut:create(0.5) 
    local spawn = cc.Spawn:create(moveBy, fadeOut)
    
    local function callback() 
        self.working = false
        self:setVisible(false) 
    end
    local func = cc.CallFunc:create(callback)

    self:runAction(
        cc.Sequence:create(
            spawn, func)
        )
end

return AncestralRewardTip
 