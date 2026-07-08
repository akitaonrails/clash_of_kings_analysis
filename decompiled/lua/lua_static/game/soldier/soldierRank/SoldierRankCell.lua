local SoldierRankCell = class("SoldierRankCell",function ()
    return CCTableViewCell:new()
end)

local SoldierRankPointCell = Drequire("game.soldier.soldierRank.SoldierRankPointCell")

function SoldierRankCell:create()
    local cell = SoldierRankCell.new()
    Drequire("game.soldier.soldierRank.SoldierRankCell_ui"):create(cell)
    return cell
end

function SoldierRankCell:refreshCell(info,idx)
    -- dump(info,"hxq info is ")
    self.isOpen = info.isOpen
    self.cellData = info.data
    self.parent = info.parent
    self.index = idx + 1
    self.ui.m_pointCellNode:setVisible(self.isOpen)
    local rotation = self.isOpen and 90 or 0
    self.ui.m_sprArrow:setRotation(rotation)
    if self.isOpen then
        self:addPointCell()
    else 
        self.ui.m_titleNode:setPositionY(43.0 )
        self.ui.m_pointCellNode:setPositionY(-48.0)
    end
    local titleDialog = self.cellData[1].type_name
    self.ui.m_lableName:setString(tostring(self.index)..". "..getLang(titleDialog))
    self.ui.m_labelBuff:setString(CC_CMDITOA(info.score))
end

function SoldierRankCell:addPointCell()
    local cellNum = #self.cellData
    local pos_y = 0
    self.ui.m_pointCellNode:removeAllChildren()
    for index = 1, cellNum do
        local node = SoldierRankPointCell:create(self.cellData[index])       
        node:setPositionY(pos_y)
        pos_y = pos_y - 53
        self.ui.m_pointCellNode:addChild(node)
    end
    self.ui.m_titleNode:setPositionY(43.0 - pos_y)
    self.ui.m_pointCellNode:setPositionY(-48.0 - pos_y)
end

function SoldierRankCell:onClickShow()
	self.parent:onClickShow(self.index)
end

return SoldierRankCell
