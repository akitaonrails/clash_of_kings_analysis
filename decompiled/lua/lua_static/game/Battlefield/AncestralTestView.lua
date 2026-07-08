local AncestralTestView = class("AncestralTestView", cc.Layer)

function AncestralTestView:ctor()
    self:initLayer()
end

function AncestralTestView:initLayer()
    local size = cc.size(640, 852)
    self:setContentSize(size)
    
    self.ui = {}
    self.ui.m_root = cc.Node:create()
    self:addChild(self.ui.m_root)
    self.ui.m_root:setContentSize(size)


    local function reqAlApply()
        BattlefieldController.getInstance():reqAncestralTestApply()
    end

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "BTN_lvanniu.png"))
    btn:setPreferredSize(cc.size(210, 56))
    btn:addHandleOfControlEvent(reqAlApply, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    btn:setPosition(size.width / 2 - 168, size.height / 2)
    CCCommonUtilsForLua:setButtonTitle(btn, getLang("3200010"))
    self:addChild(btn)

    local function reqAlEnter()
        BattlefieldController.getInstance():reqAncestralTestEnter()
    end

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "BTN_huanganniu.png"))
    btn:setPreferredSize(cc.size(210, 56))
    btn:addHandleOfControlEvent(reqAlEnter, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    btn:setPosition(size.width / 2 + 168, size.height / 2)
    CCCommonUtilsForLua:setButtonTitle(btn, getLang("140013"))
    self:addChild(btn)
end

return AncestralTestView