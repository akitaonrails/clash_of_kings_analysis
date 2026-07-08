-- 联盟锦标赛奖励view
local ConferenceTournamentRewardView = class("ConferenceTournamentRewardView", PopupBaseView)

function ConferenceTournamentRewardView:create()
    local view = ConferenceTournamentRewardView.new()
    Drequire("game.ConferenceTournament.ConferenceTournamentRewardView_ui"):create(view, 0)
    view:initView()
    return view
end

function ConferenceTournamentRewardView:initView()
    self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
    self.ui.m_titleTxt:setString(getLang("3200031"))
    local text = IFHyperlinkText:call("create",getLang("52248400", self.ctCtrl.rewardRatio .. "%"),cc.size(560,0),true,false)
	text:setAnchorPoint(cc.p(0.5, 0.5))
	self.ui.m_nodeDes:addChild(text)

    local viewSize = self.ui.m_rewardNode:getContentSize()
    self.rankRewardNode = Drequire("game.ConferenceTournament.ConferenceTournamentRewardNode"):create(viewSize)
    self.ui.m_rewardNode:addChild(self.rankRewardNode)
end

function ConferenceTournamentRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function ConferenceTournamentRewardView:onExit()

end

return ConferenceTournamentRewardView