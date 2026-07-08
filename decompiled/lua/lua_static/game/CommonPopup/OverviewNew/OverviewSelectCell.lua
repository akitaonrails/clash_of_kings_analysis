local OverviewSelectCell = class("OverviewSelectCell", function()
    return cc.TableViewCell:create()
end)

function OverviewSelectCell:create( )
    local cell = OverviewSelectCell.new()
    Drequire("game.CommonPopup.OverviewNew.OverviewSelectCell_ui"):create(cell)
    return cell
end

function OverviewSelectCell:setData(data, parent)
    self.data = data
    self.visible = data.tempVisible
    self.ui.m_title:setString(getLang(data.name))
    self.ui.m_iconNode:removeAllChildren()
    self.m_parent = parent
    if data.icon ~= "" then
        local icon = CCLoadSprite:call("createSprite", data.icon..".png")
        self.ui.m_iconNode:addChild(icon)   
    end
    self.ui.m_selectSpr:setVisible(data.tempVisible)        
end

function OverviewSelectCell:onClickSelect()
    self.visible = not self.visible
    self.m_parent:onSelectCellChange(self.data, self.visible)
end

return OverviewSelectCell