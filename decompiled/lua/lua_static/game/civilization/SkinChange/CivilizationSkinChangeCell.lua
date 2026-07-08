-- 文明皮肤切换cell
local CivilizationSkinChangeCell = class("CivilizationSkinChangeCell",function()
    return cc.Layer:create()
end)

function CivilizationSkinChangeCell:create()
    local cell = CivilizationSkinChangeCell.new()
    Drequire("game.civilization.SkinChange.CivilizationSkinChangeCell_ui"):create(cell)
    cell:initCell()
    return cell
end

function CivilizationSkinChangeCell:initCell()

end

function CivilizationSkinChangeCell:refreshCell(info,idx)
    self.itemList = info.itemList or {}
    self.index = idx    
    self.column = #self.itemList
    self.ui.m_lblTitle:setString(info.titleName) 
    self:showItems()
end

function CivilizationSkinChangeCell:showItems()
    self.ui.m_cellInfoBG:setScaleY(self.column)
    local off_y = 120
    local curY = -120
    for index = 1,self.column do
        local info = self.itemList[index]
        if info then            
            local node = Drequire("game.civilization.SkinChange.CivilizationSkinItemCell"):create(info)
            node:setPositionY(curY)
            self.ui.m_skinListNode:addChild(node)
            curY = curY - off_y
        end
    end
    self.ui.m_titleNode:setPositionY(-curY-120)
    self.ui.m_cellInfoNode:setPositionY(-curY-120)
end

return CivilizationSkinChangeCell