local LuaFlyHint = class("LuaFlyHint", cc.Layer)

ccb["LuaFlyHint"] = LuaFlyHint or {}

--每秒50像素
local speed = 50 

function LuaFlyHint:create(data)
    if DynamicResourceController2:call("checkDynamicResource", "flyhint_face") then
        local hint = LuaFlyHint.new(data)
        CCLoadSprite:call("loadDynamicResourceByName", "flyhint_face")
        local ccbUI = hint:getCCBUI()
        ccbUI = ccbUI == "" and "CrownFlyHint_ui" or ccbUI
        Drequire("game.flyHint.FlyHintUI." .. ccbUI):create(hint, 0)
        hint:initHint()
        return hint
    end
end

function LuaFlyHint:ctor(data)
    self.data = data
    self.tip = data.tip
end

function LuaFlyHint:getCCBUI()
    if self.data and self.data.params and self.data.params.special then
        return CCCommonUtilsForLua:call("getPropByIdGroup", "special_effect_push", self.data.params.special, "ccb")
    else
        return ""
    end
end

function LuaFlyHint:initHint()
    self.v_animManager = ccb["LuaFlyHint"]["mAnimationManager"]
    setLowViewScale(self)
    local rollSize = self.ui.m_rollNode:getContentSize()
    self.scrollView = CCScrollView:create(rollSize)
    self.scrollView:setDirection(kCCScrollViewDirectionHorizontal)
    self.scrollView:setAnchorPoint(ccp(0, 0))
    self.scrollView:ignoreAnchorPointForPosition(false)
    self.ui.m_rollNode:addChild(self.scrollView, 100)

    self.label = cc.Label:createWithSystemFont(self.tip, "Helvetica", 24, cc.size(0, rollSize.height))
    self.label:setAnchorPoint(ccp(0, 0.5))
    self.label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self.label:ignoreAnchorPointForPosition(false)
    self.label:setPosition(rollSize.width, 0)
    self.scrollView:addChild(self.label)

    self.labelLength = self.label:getContentSize().width
    self.dst = ccp(-self.labelLength, 0)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_baseNode:setScale(2.4)
        self:setPositionY(self:getPositionY() - 400)
    end
end

function LuaFlyHint:flyHint()
    local moveTo = cc.MoveTo:create(self.labelLength / speed, self.dst)
    local function callback() self:disappear() end
    local func = cc.CallFunc:create(callback)
    local seq = cc.Sequence:create(moveTo, func)
    self.label:runAction(seq)
end

function LuaFlyHint:closeAndNotify()
    self:removeFromParent()
    CCSafeNotificationCenter:postNotification("FlyHintManager:next")
end

function LuaFlyHint:appear()
    local function flyhint() self:flyHint() end
    self.v_animManager:setAnimationCompletedCallback(flyhint)
    self.v_animManager:runAnimationsForSequenceNamed("appear")
end

function LuaFlyHint:disappear()
    local function closeAndNotify() self:closeAndNotify() end
    self.v_animManager:setAnimationCompletedCallback(closeAndNotify)
    self.v_animManager:runAnimationsForSequenceNamed("disappear")
end

function LuaFlyHint:onEnter()
    self:appear()
end

function LuaFlyHint:onExit()

end

return LuaFlyHint