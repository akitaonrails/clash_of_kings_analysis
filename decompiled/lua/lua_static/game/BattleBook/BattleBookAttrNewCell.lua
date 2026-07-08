--战技书 属性cell
local BattleBookAttrNewCell = class("BattleBookAttrNewCell", function () return CCTableViewCell:new() end)

function BattleBookAttrNewCell:create()
    local cell = BattleBookAttrNewCell.new()
    Drequire("game.BattleBook.BattleBookAttrNewCell_ui"):create(cell)
    return cell
end
function BattleBookAttrNewCell:refreshCell(info, idx)
    self.ui.m_cellBG1:setVisible(idx%2 == 0)
    self.ui.m_cellBG2:setVisible(idx%2 ~= 0)
    local type = info.type or 1
    if self["refreshType"..type] then
        self["refreshType"..type](self,info)
    end
end
function BattleBookAttrNewCell:refreshType1(info)
    self.ui.m_lb1:setString(info.dialog)
    self.ui.m_lb3:setString(info.value)
end
function BattleBookAttrNewCell:refreshType2(info)
    self.ui.m_lb1:setString(info.level)
    self.ui.m_lb2:setString(info.value)
    self.ui.m_lb3:setString(info.power)
    if info.isAdvanceSkill then
        self.ui.m_lbAdvance:setString(info.dialog)
    end
end

function BattleBookAttrNewCell:onEnter(  )
   
end
function BattleBookAttrNewCell:onExit(  )
  
end


return BattleBookAttrNewCell