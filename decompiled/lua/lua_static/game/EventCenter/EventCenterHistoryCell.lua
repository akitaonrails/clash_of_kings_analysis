--[[
    荣耀殿堂界面-Cell
    EventCenterHistoryCell
]]

local EventCenterHistoryCell = class("EventCenterHistoryCell", cc.Layer)

function EventCenterHistoryCell:create(data)
    local view = EventCenterHistoryCell.new()
    Drequire("game.EventCenter.EventCenterHistoryCell_ui"):create(view)
    if view:initView(data) then
        return view
    end
    return false
end

function EventCenterHistoryCell:initView(data)
    CCLoadSprite:call("loadDynamicResourceByName", "HighTech_face")
    -- review_icon review_name position relation type
    self.m_data = data
    self.m_season = atoi(self.m_data.review_name)
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_data.review_icon..".png"))
    self.ui.m_icon:setScale(0.8)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cellBtn, "S"..self.m_data.review_name)
    if self.m_data.name then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_cellBtn, getLang(self.m_data.name))
    end
    return true
end

function EventCenterHistoryCell:onEnter()

end

function EventCenterHistoryCell:onExit()

end

function EventCenterHistoryCell:onClickCellBtn()
    -- 根据类型打开冠军信息
    -- self.m_data.type self.m_season
    local view = Drequire("game.EventCenter.EventCenterChampionView"):create(self.m_data.type, self.m_season, self.m_data.title, self.m_data)
    PopupViewController:addPopupInView(view)
end

return EventCenterHistoryCell
