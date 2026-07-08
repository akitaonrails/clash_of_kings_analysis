--[[
    荣耀殿堂-赛季冠军界面-Cell
    EventCenterChampionCell
]]

local EventCenterChampionCell = class("EventCenterChampionCell", cc.Layer)

function EventCenterChampionCell:create()
    local view = EventCenterChampionCell.new()
    Drequire("game.EventCenter.EventCenterChampionCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function EventCenterChampionCell:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "EventCenter_face")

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
    return self
end

function EventCenterChampionCell:onEnter()

end

function EventCenterChampionCell:onExit()

end

function EventCenterChampionCell:refreshCell(cellInfo, idx)
    self.cellData = cellInfo
    local isOdd = idx%2 == 1
    self.ui.m_bg1:setVisible(isOdd)
    self.ui.m_bg2:setVisible(not isOdd)
    self.ui.m_name:setString(self.cellData.player.name)
end

function EventCenterChampionCell:onClickMember()
    -- 打开玩家信息界面
    if self.cellData.player.uid and self.cellData.player.uid ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        dict:setObject(CCString:create(self.cellData.player.uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    else
        -- 105716=这位领主不存在或者已改名，无法查看信息！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105716"))
    end
end

function EventCenterChampionCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_touchNode, x, y) and touchInside(self.cellData.tableView, x, y) then
        return true
    end

    return false
end

function EventCenterChampionCell:onTouchMoved(x, y)

end

function EventCenterChampionCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_touchNode, x, y) then
        -- 点击区域
        self:onClickMember()
    end
end

return EventCenterChampionCell
