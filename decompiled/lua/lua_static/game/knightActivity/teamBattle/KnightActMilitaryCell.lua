local itemCellH1 = 50

local KnightActMilitaryCell = class("KnightActMilitaryCell", function()
    return cc.Layer:create()
end)

function KnightActMilitaryCell:ctor(real_idx, cellInfo, parent_view)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActMilitaryCell.ccbi",0,nil,true,{})
    self:setData(real_idx, cellInfo, parent_view)
end

function KnightActMilitaryCell:setData(idx, cellInfo, parent_view)
    self.m_idx = idx
    self.m_cellInfo = cellInfo
    self.m_view = parent_view
    local text = getLang(self.m_cellInfo.name)..":"..self.m_cellInfo.value
    self.ui.m_nameTxt:setString(text)
    local change = self.m_cellInfo.change
    local pos_x = self.ui.m_nameTxt:getContentSize().width + 30
    local delta_str = ""
    if change > 0 then
        delta_str = string.format("+%.1f%%", change)
        self.ui.m_deltaSprite:setVisible(true)
        self.ui.m_deltaSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "new_crown_up.png"))
        self.ui.m_changeTxt:setColor(cc.c3b(0, 255, 0))
    elseif change < 0 then
        delta_str = string.format("%.1f%%", change)
        self.ui.m_deltaSprite:setVisible(true)
        self.ui.m_deltaSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "new_crown_down.png"))
        self.ui.m_changeTxt:setColor(cc.c3b(255, 0, 0))
    else
        delta_str = "+0%"
        self.ui.m_deltaSprite:setVisible(false)
        self.ui.m_changeTxt:setColor(cc.c3b(255, 255, 255))
    end
    self.ui.m_changeTxt:setString(delta_str)
    self.ui.m_changeTxt:setPositionX(pos_x)
    local offset = self.ui.m_changeTxt:getContentSize().width + 10
    self.ui.m_deltaSprite:setPositionX(pos_x + offset)
end


return KnightActMilitaryCell