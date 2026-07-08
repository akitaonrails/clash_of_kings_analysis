local RankCell = class("RankCell", cc.TableViewCell)

function RankCell:create(idx)
    local cell = RankCell.new()
    Drequire("game.NationalWar.WorldBoss.RankCell_ui"):create(cell, 0)
    return cell
end

function RankCell:refreshCell(info, idx)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)
    self.ui.m_numText:setString("")

    local rank = idx + 1
    if rank == 1 then
        self.ui.m_numspr1:setVisible(true)
    elseif rank == 2 then
        self.ui.m_numspr2:setVisible(true)
    elseif rank == 3 then 
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setString(tostring(rank))
    end

    self.ui.m_text1:setString(info.name or "")
    self.ui.m_text2:setString(CC_CMDITOA(info.point or 0))
end

function RankCell:onEnter()

end

function RankCell:onExit()

end

return RankCell