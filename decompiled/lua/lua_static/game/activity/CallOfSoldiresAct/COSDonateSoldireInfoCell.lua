local COSDonateSoldireInfoCell = class("COSDonateSoldireInfoCell",function()
    return cc.Layer:create()
end)

function COSDonateSoldireInfoCell:create()
    local cell = COSDonateSoldireInfoCell.new()
    Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireInfoCell_ui"):create(cell)
    cell:initCell()
    return cell
end

function COSDonateSoldireInfoCell:initCell()

end

function COSDonateSoldireInfoCell:refreshCell(info,idx)
    self.isOpen = info.isOpen
    self.parent = info.parent
    self.armyList = info.armyList or {}
    self.isPlayer = info.player or 0
    self.index = idx    
    self.column,self.num = self:getSoldireColumnAndNum()
    local name = info.name
    self.ui.m_name:setString(name)
    self.ui.m_num:setString(CC_CMDITOAL(self.num))
    if self.isOpen then
        self.ui.m_arrowSpr:setRotation(90)
        self.ui.m_soldireInfoNode:setVisible(true)
        self:showArmys()    
    else
        self.ui.m_titleNode:setPositionY(0)
        self.ui.m_soldireInfoNode:setPositionY(0)
        self.ui.m_arrowSpr:setRotation(0)
        self.ui.m_soldireInfoNode:setVisible(false)
    end

    if self.isPlayer == 1 then
        self.ui.m_ownerSpr:setVisible(true)        
    else
        self.ui.m_ownerSpr:setVisible(false)        
    end    

end

function COSDonateSoldireInfoCell:getSoldireColumnAndNum()
    local column = 0
    local armyNum = 0
    local row = 2
    self.armyTbl = {}
    local total = #self.armyList
    for i=1,total,row do
        local armyCell = {}
        for j=i, i+row-1 do
            if j <= total then
                local army = self.armyList[j]
                armyNum = armyNum + (tonumber(army.free) or 0)
                table.insert( armyCell, army )
            end
        end
        table.insert( self.armyTbl, armyCell )    
    end
    column = #self.armyTbl
    -- dump(self.armyTbl,"hxq self.armyTbl is ")
    return column,armyNum
end

function COSDonateSoldireInfoCell:onClickInfo()
    if not self.isOpen then
        self.ui.m_arrowSpr:setRotation(90)
        self.isOpen = true        
    else
        self.ui.m_arrowSpr:setRotation(0)
        self.isOpen = false       
    end
    self.parent:showArmyList(self.index,self.isOpen,self.column)
end

function COSDonateSoldireInfoCell:showArmys()
    self.ui.m_soldireBG:setScaleY(self.column)
    local off_y = 120
    local curY = -120
    for index = 1,self.column do
        local info = self.armyTbl[index]
        if info then            
            local node = Drequire("game.activity.CallOfSoldiresAct.COSSoldireHeadCell"):create(info)
            node:setPositionY(curY)
            self.ui.m_armyListNode:addChild(node)
            curY = curY - off_y
        end
    end
    self.ui.m_titleNode:setPositionY(-curY-120)
    self.ui.m_soldireInfoNode:setPositionY(-curY-120)
end

return COSDonateSoldireInfoCell