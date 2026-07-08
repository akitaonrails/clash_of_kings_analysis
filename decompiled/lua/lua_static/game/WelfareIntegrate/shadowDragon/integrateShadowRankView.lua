local integrateShadowRankView = class("integrateShadowRankView", PopupBaseView)

function integrateShadowRankView:ctor(bossId, bossType)
    self.bossId = tostring(bossId)
    self.bossType = bossType or 16

    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
    self:initView()
end

function integrateShadowRankView:initView()
    self.ui.m_tipBtn:setVisible(false)

    local viewSize = self.ui.m_listNode:getContentSize()
    local params = {
        viewSize = viewSize,
        rankMgr = "game.WelfareIntegrate.shadowDragon.ShadowDragonRankController"
    }

    local rankId = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "rank")
    local view = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithMgr(rankId, self.bossType, params)
    view:hideSearchNode()
    self.ui.m_listNode:addChild(view)
end

function integrateShadowRankView:onEnter()
    UIComponent:call("showPopupView", 0)

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "name")
    self:setTitleName(getLang(name))
end

return integrateShadowRankView