local QueenWorldCupTeamMemberInfoCell =
    class(
    "QueenWorldCupTeamMemberInfoCell",
    function()
        return cc.Layer:create()
    end
)

QueenWorldCupTeamMemberInfoCell.__index = QueenWorldCupTeamMemberInfoCell

function QueenWorldCupTeamMemberInfoCell:create(idx)
    local ret = QueenWorldCupTeamMemberInfoCell.new()
    require("game.NationalWar.QueenWorldCupTeamMemberInfoCell_ui"):create(ret)
    return ret
end

function QueenWorldCupTeamMemberInfoCell:refreshCell(info, idx)
    self.ui.m_lblNum:setString(tostring(idx + 1))
    self.ui.m_lblKingId:setString(tostring(info.sid))
    self.ui.m_lblNickName:setString(tostring(info.name))
    self.ui.m_lblPower:setString(tostring(info.power))
    self.ui.m_leaderNode:setVisible(info.leader and info.leader == 1)
end

function QueenWorldCupTeamMemberInfoCell:onEnterFrame()

end

function QueenWorldCupTeamMemberInfoCell:onEnter()
    
end

function QueenWorldCupTeamMemberInfoCell:onExit()
    
end

return QueenWorldCupTeamMemberInfoCell
