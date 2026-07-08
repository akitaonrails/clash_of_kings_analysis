-- 新海域个人积分排行
local SW_PersonalRankView = class('SW_PersonalRankView', PopupBaseView)

function SW_PersonalRankView:create(params)
    local view = SW_PersonalRankView.new()
    Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumRank_ui"):create(view, 1)
    if view:initView(params) then
        return view
    end
end

function SW_PersonalRankView:initView(params)
    self.rankView = nil
    self:initRankView(params)
    return true
end

function SW_PersonalRankView:initRankView(params)
    self.ui.m_btnFaq:setVisible(false)
    self.ui.m_labelTitle:setString(getLang(params.title))
    params.viewSize = self.ui.m_nodeList:getContentSize()
    local CommonRankRealTimeView = Drequire("game.seaWar.SW_RankView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self.ui.m_nodeList:addChild(rankView)
        self.rankView = rankView
    end
end

return SW_PersonalRankView