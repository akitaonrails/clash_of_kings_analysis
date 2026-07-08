-- 亚特兰蒂斯boss 全副排行榜


local AtlantisBossRaidRankView = class("AtlantisBossRaidRankView", 
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidRankView:create(param)
    local view = AtlantisBossRaidRankView.new()
    Drequire("game.AtlantisBossRaid.rank.AtlantisBossRaidRankView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function AtlantisBossRaidRankView:initView(param)
    -- registerScriptObserver(self, self.updateView, "AtlantisBossRaid_UpdateRankData")
    -- require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance():getRankData()

    -- self.ui.m_name:setString( getLang("52585101") ) --52585101=联盟名称
    -- self.ui.m_level:setString( getLang("52585102")) --52585102=已通关层
    -- self.ui.m_time:setString( getLang("52585103")) --52585103=战斗时间

    -- local viewSize = self:getContentSize()
    -- viewSize = CCSize(viewSize.width, viewSize.height-100)
    -- self.ui.m_list:setViewSize(viewSize)
    self:setTitleName(getLang("683940"))
    
    local rankName = param.boss_rank_key   or  "KongLuoDungeon"
    local rankId = param.boss_rank_id or "35366085"
    self.ui.m_rankNode:removeAllChildren()
    local params = {
        name = rankName,
        id = rankId,
        viewSize = self.ui.m_rankNode:getContentSize(),
        hideTop3 = true,
        hideRefreshBtn = true,
        -- hideRefreshBtn = false,
        -- hideMore = false,
        reqParams = {
            type = rankName,
            selfId = PlayerInfoController:getAllianceId(),
            group = "group",
        }
    }
    local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
    local rankView = CommonRankRealTimeView:create(params)
    if rankView then
        self:addChild(rankView)
    end


    return true
end

function AtlantisBossRaidRankView:updateView()
    local data = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance().rankData
    self.ui:setTableViewDataSource("m_list", data.rank)
end

function AtlantisBossRaidRankView:onExit()
    unregisterScriptObserver(self, "AtlantisBossRaid_UpdateRankData")
end

return AtlantisBossRaidRankView