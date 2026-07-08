--[[ 
    争霸玩家排行榜界面
    2020.6.22   Awen
 ]]
local DominationPlayerRankView = class("DominationPlayerRankView", function() return PopupBaseView:create() end)
DominationPlayerRankView.__index =  DominationPlayerRankView

function DominationPlayerRankView:create(param)
    local view = DominationPlayerRankView.new()
    Drequire("game.rank.DominationPlayerRankView_ui"):create(view, 0)
    view:initView(param)
    return view
end

function DominationPlayerRankView:initView(param)
    self.param = param

    local params = {
        type = param.info.type,
        viewType = param.info.rank_type == "group" and 2 or 1,
        viewSize = self.ui.m_nodeContent:getContentSize(),
        pageSize = 100,
        country = param.info.country,
        selfId = param.info.selfId,
        protocol = "nrank.secondaryInfo"
    }
    local view = Drequire("game.CommonPopup.commonRank.CommonRankView"):create(params)
    self.ui.m_nodeContent:addChild(view)
end

function DominationPlayerRankView:onEnter()
    self:setTitleName(self.param.title)
end

function DominationPlayerRankView:onExit()
end

return DominationPlayerRankView