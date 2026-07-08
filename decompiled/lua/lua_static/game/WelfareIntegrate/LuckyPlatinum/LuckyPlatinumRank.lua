-- @Author: yanwei
-- @Date: 2021-01-15 14:58:34
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-15 14:58:34
-- 白金币幸运抽奖排行榜
local LuckyPlatinumRank = class('LuckyPlatinumRank', PopupBaseView)

function LuckyPlatinumRank:create()
    local view = LuckyPlatinumRank.new()
    Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumRank_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function LuckyPlatinumRank:initView()
    self.control = require('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController'):getInstance()
    self.rankView = nil
    self:initRankView()
    return true
end

function LuckyPlatinumRank:initRankView()
    -- body
    local _name = 'CoinLuckyWheel'
    if self.control.isGreenServer then
        _name = 'CoinLuckyWheelExt'
    end
    local params = {
        name = _name,
        id = "35366036",
        viewSize = self.ui.m_nodeList:getContentSize(),
    }
    local rank_ids = luaXmlController:getPropByIdGroup("activity_panel", self.control.activityId, "rank_ids")
    if not string.isNilOrEmpty(rank_ids) then
        local rankIdTbl = string.split(rank_ids, '|')
        if not string.isNilOrEmpty(rankIdTbl[1]) then
            params.id = rankIdTbl[1]
        end
        if not string.isNilOrEmpty(rankIdTbl[2]) then
            params.secondShowId = rankIdTbl[2]
        end
    end
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self.ui.m_nodeList:addChild(rankView)
        self.rankView = rankView
    end
end

function LuckyPlatinumRank:onClickFAQ()
    -- 说明
    local params = {}
    params.title = getLang("102271")
    local txtId = self.control.isGreenServer and '6200050' or '52095561'
    params.info = getLang(txtId) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return LuckyPlatinumRank