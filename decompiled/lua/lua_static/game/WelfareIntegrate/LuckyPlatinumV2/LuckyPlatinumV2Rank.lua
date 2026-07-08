-- @Author:fenghaibin 
-- @Date: 2021-07-30
-- @Description: 新白金币转盘 
-- 白金币幸运抽奖排行榜
local LuckyPlatinumV2Rank = class('LuckyPlatinumV2Rank', PopupBaseView)

function LuckyPlatinumV2Rank:create()
    local view = LuckyPlatinumV2Rank.new()
    Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumRank_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function LuckyPlatinumV2Rank:initView()
    self.rankView = nil
    self:initRankView()
    return true
end

function LuckyPlatinumV2Rank:initRankView()
    -- body
    local _name = 'NewCoinLuckySyncRank'
    local params = {
        name = _name,
        id = "52190619",
        viewSize = self.ui.m_nodeList:getContentSize(),
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self.ui.m_nodeList:addChild(rankView)
        self.rankView = rankView
    end
end

function LuckyPlatinumV2Rank:onClickFAQ()
    -- 说明
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("52190618") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return LuckyPlatinumV2Rank