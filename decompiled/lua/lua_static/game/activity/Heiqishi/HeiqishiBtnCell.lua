
--黑骑士按钮
local HeiqishiBtnCell = class('HeiqishiBtnCell', cc.TableViewCell)

function HeiqishiBtnCell:create()
    local cell = HeiqishiBtnCell.new()
    Drequire("game.activity.Heiqishi.HeiqishiBtnCell_ui"):create(cell, 0)
    return cell
end
function HeiqishiBtnCell:refreshCell(info, idx)
    local name = info.name and getLang(info.name) or ""
    self.ui.m_lbTitle:setString(name)
    self:setSelect(info.isSelect)
end

function HeiqishiBtnCell:setSelect(is)
   self.ui.m_sprSelect:setVisible(is)
end


function HeiqishiBtnCell:onEnter()
    
end

function HeiqishiBtnCell:onExit()
  
end

return HeiqishiBtnCell