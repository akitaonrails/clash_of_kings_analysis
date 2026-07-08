local Glory6StrengthenBlessInfoView = class("Glory6StrengthenBlessInfoView", function()
    return PopupBaseView:create()
end )

function Glory6StrengthenBlessInfoView:create(groupName)
    local view = Glory6StrengthenBlessInfoView.new()
    Drequire("game.Glory6.Glory6StrengthenBlessInfoView_ui"):create(view,0)
    if view:initView(groupName) then
        return view
    end
end

function Glory6StrengthenBlessInfoView:initView(groupName)
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)

    local xmlData = CCCommonUtilsForLua:getGroupByKey(groupName or "intensify_pray_type")
    local tblData = {}
    for k,v in pairs(xmlData) do
        table.insert( tblData, v )
    end
    self.ui:setTableViewDataSource("m_tableView",tblData)
    return true
end

function Glory6StrengthenBlessInfoView:onTouchBegan(x,y)
    self.onTouch = false
    if touchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
    end
    return true
end

function Glory6StrengthenBlessInfoView:onTouchMoved(x,y)
end

function Glory6StrengthenBlessInfoView:onTouchEnded(x,y)
    if not self.onTouch and not touchInside(self.ui.m_touchLayer,x,y) then
        self:closeView()
    end
end

function Glory6StrengthenBlessInfoView:closeView()
    self:call("closeSelf")
end

return Glory6StrengthenBlessInfoView
