--[[
    HeroChangeEquipSuitFilterCell
    装备筛选Cell
]]

local HeroChangeEquipSuitFilterCell = class("HeroChangeEquipSuitFilterCell", function()
    return cc.Layer:create()
end)


function HeroChangeEquipSuitFilterCell:create(idx)
    local view = HeroChangeEquipSuitFilterCell.new()
    Drequire("game.hero.NewUI_v2.HeroChangeEquipSuitFilterCell_ui"):create(view, 0)
    if view ~= nil and view:initView() then
        return view
    end
end

function HeroChangeEquipSuitFilterCell:initView()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    return true
end

function HeroChangeEquipSuitFilterCell:refreshCell(cellInfo , idx)
    self.m_suitFilter = cellInfo

    if not self.m_suitFilter then
        return
    end

    self.ui.m_suitSelectSprite:setVisible(self.m_suitFilter.selState)
    self.ui.m_suitLabel:setString(getLang(self.m_suitFilter.groupName))
end

function HeroChangeEquipSuitFilterCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    
    if self.m_suitFilter.parentNode and self.m_suitFilter.parentNode:isVisible() and touchInside(self.ui.m_touchNode, x, y) and touchInside(self.m_suitFilter.tableView, x, y) then
        return true
    end

    return false
end

function HeroChangeEquipSuitFilterCell:onTouchMoved(x, y)

end

function HeroChangeEquipSuitFilterCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_touchNode, x, y) then
        -- 点击区域
        self:onClickFilter()
    end
end

function HeroChangeEquipSuitFilterCell:onClickFilter()
    self.m_suitFilter.selState = not self.m_suitFilter.selState
    self.ui.m_suitSelectSprite:setVisible(self.m_suitFilter.selState)
    if self.m_suitFilter.callback then
        self.m_suitFilter.callback(self.m_suitFilter.bitIndex)
    end
end

return HeroChangeEquipSuitFilterCell