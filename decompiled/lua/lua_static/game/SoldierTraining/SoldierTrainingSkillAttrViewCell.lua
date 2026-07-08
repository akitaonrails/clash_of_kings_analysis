local SoldierTrainingSkillAttrViewCell = class("SoldierTrainingSkillAttrViewCell", function () return CCTableViewCell:new() end)

function SoldierTrainingSkillAttrViewCell:create()
    local cell = SoldierTrainingSkillAttrViewCell.new()
    Drequire("game.SoldierTraining.SoldierTrainingSkillAttrViewCell_ui"):create(cell)
    return cell
end

function SoldierTrainingSkillAttrViewCell:refreshCell(info, idx)
    self.ui.m_cellBG1:setVisible(idx%2 == 0)
    self.ui.m_cellBG2:setVisible(idx%2 ~= 0)
    self:refreshType(info)
end

function SoldierTrainingSkillAttrViewCell:refreshType(info)
    self.ui.m_lb1:setString(info.index)
    self.ui.m_lb2:setString(info.value)
    self.ui.m_lb3:setString(info.power)
end

function SoldierTrainingSkillAttrViewCell:onEnter(  )
   
end
function SoldierTrainingSkillAttrViewCell:onExit(  )
  
end


return SoldierTrainingSkillAttrViewCell