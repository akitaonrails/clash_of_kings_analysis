
-- 金币转盘排行榜
local NewServerRotateRank = class('NewServerRotateRank', PopupBaseView)

function NewServerRotateRank:create()
    local view = NewServerRotateRank.new()
    Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumRank_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
end

function NewServerRotateRank:initView()
    self.control =  require("game.activity.NewServerRotate.NewServerRotateCtr"):getInstance()
    self.rankView = nil
    self:setTitleName(getLang("140476"))
    self:initRankView()
    return true
end

function NewServerRotateRank:initRankView()
    local rankId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.control.m_actId, "para2")
    -- body
    local params = {
        name = "NewServerCoinWheelSyncRank",
        id = rankId,
        viewSize = self.ui.m_nodeList:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self.ui.m_nodeList:addChild(rankView)
        self.rankView = rankView
    end
end

function NewServerRotateRank:onClickFAQ()
    -- 说明
    local params = {}
    params.title = getLang("102271")
    local txtId = self.control.isGreenServer and '6200050' or '52095561'
    params.info = getLang(txtId) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return NewServerRotateRank