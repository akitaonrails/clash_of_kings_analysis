local AncestralLevelUp = class("AncestralLevelUp", cc.Layer)

ccb["AncestralLevelUp"] = ccb["AncestralLevelUp"] or {}
function AncestralLevelUp:ctor(roman, data)
    self.roman = roman
    self.data = data

    Drequire("game.Battlefield.AncestralLevelUp_ui"):create(self, 0)
    
    self:initLevelUp()
end

function AncestralLevelUp:initLevelUp()
    local stringFormat = "Roman_%d.png"
    local path = string.format(stringFormat, self.roman)
    local sf = CCLoadSprite:call("loadResource", path)
    if sf then
        self.ui.m_romanSp:setSpriteFrame(sf)
    end

    self.ui:setTableViewDataSource("m_pTableView8", self.data)

    self.animationManager = ccb["AncestralLevelUp"]["mAnimationManager"]
    self.animationManager:runAnimationsForSequenceNamed("enterAni")

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("confirm"))  --110031=确定

    registerTouchHandler(self)

    return true
end

function AncestralLevelUp:onTouchBegan(x, y)
    self.touchType = 0
    
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    
    return true
end

function AncestralLevelUp:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_touchNode, x, y) then
        self:removeFromParent()
    end
end

function AncestralLevelUp:onOkBtnClick()
    self:removeFromParent()
end

return AncestralLevelUp


