--[[ 
    流亡者之塔--英灵殿
 ]]

 local ReviveDeadRankView = class("ReviveDeadRankView", function() return PopupBaseView:create() end)
 ReviveDeadRankView.__index = ReviveDeadRankView
 local ReviveController = require("game.revive2.ReviveController").getInstance()
 
 -- -------------------------------------------------------------
 function ReviveDeadRankView.create()
    local view = ReviveDeadRankView.new()
	Drequire("game.revive2.ReviveDeadRankView_ui"):create(view, 0)
    view:initView()
    return view
end

function ReviveDeadRankView:initView()
    local params = {
        name = "KcPubLeftPowerRank",
        id = "35366032",
        viewSize = self.ui.m_nodeContent:getContentSize(),
    }
    local rankView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(params)
    if rankView then
        self.ui.m_nodeContent:addChild(rankView)
    end
end

function ReviveDeadRankView:onEnter()
    self:setTitleName(getLang("52034843"))    --52034843=英灵殿
end

function ReviveDeadRankView:onExit()
end

return ReviveDeadRankView