local AncestralMonsterIntro = class("AncestralMonsterIntro", PopupBaseView)

function AncestralMonsterIntro:ctor()
    Drequire("game.Battlefield.AncestralMonsterIntro_ui"):create(self, 1)
    self:initView()
end

function AncestralMonsterIntro:initView()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_monster")
    local showData = {}
    for k, v in ipairs4ScatteredT(xmlData) do
        table.insert(showData, v)
    end

    self.ui:setTableViewDataSource("m_listView", showData)
    self.ui.m_listView:setTouchEnabled(false)

    registerTouchHandler(self)
    self:call("setModelLayerDisplay", true)
end

function AncestralMonsterIntro:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end
end

function AncestralMonsterIntro:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

return AncestralMonsterIntro