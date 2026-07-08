--[[ 
    争霸排行榜界面
    2020.6.22   Awen
 ]]
local DominationRankView = class("DominationRankView", function() return PopupBaseView:create() end)
DominationRankView.__index =  DominationRankView

function DominationRankView:create(param)
    local view = DominationRankView.new()
    Drequire("game.rank.DominationRankView_ui"):create(view, 0)
    view:initView(param)
    return view
end

function DominationRankView:initView(param)
    -- dump(param, "DominationRankView:initView", 10)
    CCLoadSprite:call("doResourceByCommonIndex", 208, true)
    self.param = param

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local regCountry = playerInfo:call("getRegCountry")
    local params = {
        type = "real_country_power",
        group = param.type,
        page = 0,
        pageSize = 100,
        selfId = regCountry,
    }

    self.controller = require("game.CommonPopup.commonRank.CommonRankController")
    self.controller:reqData(params)
end

function DominationRankView:refreshView()
    local data = self.controller:getRankDataByGroup(self.param.type)
    -- dump(data, "DominationRankView:refreshView", 10)

    if table.isNilOrEmpty(data) == false then
        if data.selfrank then
            local rankIndex = atoi(data.selfrank.rank)
            if rankIndex == -1 then
                self.ui.m_labelDesc:setString(getLang("150290"))  --150290=未上榜
            else
                self.ui.m_labelDesc:setString(string.format("%s%d", getLang("5800001"), rankIndex))
            end
        end
        if data.rank then
            table.sort(data.rank, function (a, b)
                return atoi(a.rank) < atoi(b.rank)
            end)
            for _,v in ipairs(data.rank or {}) do
                v.rank_type = data.rank_type
                v.type = data.infoDic.type
                v.selfId = data.infoDic.selfId
            end
            self.ui:setTableViewDataSource("m_tableView", data.rank)
        end
    end
end

function DominationRankView:onEnter()
    self:setTitleName(self.param.title)
    registerScriptObserver(self, self.refreshView, "msg.CommonRankView.getLocalPlayerRank")
end

function DominationRankView:onExit()
    unregisterScriptObserver(self, "msg.CommonRankView.getLocalPlayerRank")
end

return DominationRankView