local TeamMemberView = class("TeamMemberView", Drequire("game.worldCraft.match.MyTeamView"))


function TeamMemberView:reReqData()
    self.ctrl:reqTeamMember(self.teamUid, true)
end

function TeamMemberView:initRankNode()
    self.ui.m_tipBtn:setVisible(false)
    self.ui.m_text1:setString(getLang("45000848"))

    self.ui.m_dimissBtn:setVisible(false)
    self.ui.m_checkApplyBtn:setVisible(false)
    self.ui.m_leaveBtn:setVisible(false)
end

function TeamMemberView:refreshView(param)
    self.super.refreshView(self, param)

    self.ui.m_dimissBtn:setVisible(false)
    self.ui.m_checkApplyBtn:setVisible(false)
    self.ui.m_leaveBtn:setVisible(false)
end

function TeamMemberView:onEnterFrame()
    
end

return TeamMemberView