--[[
    荣耀殿堂界面-Cell
    EventCenterGloryCell
]]

local EventCenterGloryCell = class("EventCenterGloryCell", cc.Layer)

function EventCenterGloryCell:create()
    local view = EventCenterGloryCell.new()
    Drequire("game.EventCenter.EventCenterGloryCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function EventCenterGloryCell:initView()
    -- CCLoadSprite:call("loadDynamicResourceByName", "EventCenter_face")

    return true
end

function EventCenterGloryCell:onEnter()

end

function EventCenterGloryCell:onExit()

end

function EventCenterGloryCell:refreshCell(cellInfo, idx)
    self.cellData = cellInfo
    self.ui.m_name:setString(getLang(self.cellData.glory_name))
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", self.cellData.glory_icon..".png"))
end

function EventCenterGloryCell:onClickGlory()
    -- 根据类型打开历史记录界面
    -- self.cellData.type
    local view = Drequire("game.EventCenter.EventCenterHistoryView"):create(self.cellData.type, getLang(self.cellData.glory_name))
    PopupViewController:addPopupInView(view)
end

return EventCenterGloryCell
