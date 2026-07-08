--[[
	MessageCenterButtonCell
	公告中心界面Cell
--]]

local MessageCenterButtonCell = class("MessageCenterButtonCell", cc.TableViewCell)

function MessageCenterButtonCell:create()
    local view = MessageCenterButtonCell.new()
    Drequire("game.MessageCenter.MessageCenterButtonCell_ui"):create(view, 0)
    if view:initCell() then
        return view
    end
end

function MessageCenterButtonCell:initCell()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(false)

    return true
end

function MessageCenterButtonCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_touchLayer, x, y) and touchInside(self.m_data.tableView, x, y) then
        return true
    end

    return false
end

function MessageCenterButtonCell:onTouchMoved(x, y)

end

function MessageCenterButtonCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end

    if touchInside(self.ui.m_touchLayer, x, y) then
        -- 点击区域
        self:onTabClicked()
    end
end

function MessageCenterButtonCell:refreshCell(cellInfo, idx)
    self.m_data = cellInfo

    if not self.m_data then
        return
    end

    self.ui.m_selSprite:setVisible(self.m_data.select)
    self.ui.m_unselSprite:setVisible(not self.m_data.select)
    self.ui.m_descLabel:setString(getLang(self.m_data.name))
end

function MessageCenterButtonCell:onTabClicked()
    if not self.m_data.select then
        self.m_data.select = true
        self.ui.m_selSprite:setVisible(self.m_data.select)
        self.ui.m_unselSprite:setVisible(not self.m_data.select)
        if self.m_data.callback then
            self.m_data.callback(self.m_data.type)
        end
    end
end

return MessageCenterButtonCell