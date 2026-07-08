local FunMyTeamView = class("FunMyTeamView", Drequire("game.worldCraft.match.MyTeamView"))

function FunMyTeamView:create()
    return FunMyTeamView.new()
end

function FunMyTeamView:expireMember(uid)
    self.ctrl:expireMember(uid, true)
end

function FunMyTeamView:dismissHandler()
    PopupViewController:call("removeAllPopupView")

    local view = Drequire("game.worldCraft.fun.FunTeamListView"):create()
    PopupViewController:addPopupInView(view)
end

function FunMyTeamView:leaveTeamHandler()
    PopupViewController:call("removeAllPopupView")

    local view = Drequire("game.worldCraft.fun.FunTeamListView"):create()
    PopupViewController:addPopupInView(view)
end

function FunMyTeamView:reReqData()
    self.ctrl:reqMyTeam(true)
end

function FunMyTeamView:initRankNode()

end

function FunMyTeamView:onEnterFrame()
    self.ui.m_pLabelTTF65:setVisible(false)
    self.ui.m_timeLabel:setVisible(false)
    self.ui.m_titleTxt:setString(getLang("671071"))
end

function FunMyTeamView:onClickCheck()
    local view = Drequire("game.worldCraft.fun.FunCheckApplyView"):create()
    PopupViewController:addPopupView(view)
end

function FunMyTeamView:doDissMiss()
    self.ctrl:dismissTeam(true)
end

function FunMyTeamView:onClickLeave()
    self.ctrl:leaveTeam(true)
end

return FunMyTeamView