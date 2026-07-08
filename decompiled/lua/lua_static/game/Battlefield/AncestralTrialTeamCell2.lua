local AncestralTrialTeamCell = class("AncestralTrialTeamCell", cc.TableViewCell)

function AncestralTrialTeamCell:create()
    local cell = AncestralTrialTeamCell.new()
    Drequire("game.Battlefield.AncestralTrialTeamCell2_ui"):create(cell, 0)
    return cell
end

function AncestralTrialTeamCell:refreshCell(info, idx)
    self.ui.m_nameText:setString(info.name)
    
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)
    self.ui.m_numText:setString("")

    local rank = atoi(info.rank)
    if rank == 1 then
        self.ui.m_numspr1:setVisible(true)
    elseif rank == 2 then
        self.ui.m_numspr2:setVisible(true)
    elseif rank == 3 then 
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setString(tostring(rank))
    end
end

return AncestralTrialTeamCell