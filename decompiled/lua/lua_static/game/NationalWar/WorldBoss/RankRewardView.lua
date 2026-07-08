local RankRewardView = class("RankRewardView", PopupBaseView)

function RankRewardView:create(pReward, aReward)
    local view = RankRewardView.new(pReward, aReward)
    Drequire("game.NationalWar.WorldBoss.RankRewardView_ui"):create(view, 1)
    if view:initView(switchIdx) then return view end
end

function RankRewardView:ctor(pReward, aReward)
    self.pReward = pReward or {}
    self.aReward = aReward or {}

    local reqReward = {}
    for _, data in ipairs(self.pReward) do
        table.insert(reqReward, data.rewardId)
    end
    GlobalData:call("requestMultiRewardData", reqReward)
end

function RankRewardView:initView()
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end

    self.ui.m_titleLabel:setString(getLang("623006"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_personalBtn, getLang("623007"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_allianceBtn, getLang("623008"))
    self:onClickPerson()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    return true
end

function RankRewardView:updateView()

end

function RankRewardView:onEnter()
    
end

function RankRewardView:onExit()
    
end

function RankRewardView:onClickPerson()
    self.ui.m_personalBtn:setEnabled(false)
    self.ui.m_allianceBtn:setEnabled(true)
    self.ui.m_text1:setString(getLang("623027"))
    self.ui.m_text2:setString(getLang("623028"))
    self._reloadOneMoreTime = false
    self.ui:setTableViewDataSource("m_listView", self.pReward)
end

function RankRewardView:onClickAlliance()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("106204"))
        return 
    end

    self.ui.m_personalBtn:setEnabled(true)
    self.ui.m_allianceBtn:setEnabled(false)
    self.ui.m_text1:setString(getLang("623009"))
    self.ui.m_text2:setString(getLang("623010"))
    self._reloadOneMoreTime = false
    self.ui:setTableViewDataSource("m_listView", self.aReward)
end

function RankRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function RankRewardView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

return RankRewardView