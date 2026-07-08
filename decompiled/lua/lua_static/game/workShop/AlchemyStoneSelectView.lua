local AlchemyStoneSelectView = class("AlchemyStoneSelectView",cc.Layer)
function AlchemyStoneSelectView:create(tblData,releaseCount,speToolId)
    local view = AlchemyStoneSelectView.new()
    Drequire("game.workShop.AlchemyStoneSelectView_ui"):create(view)
    if view:initView(tblData,releaseCount,speToolId) then
        return view
    end
end

function AlchemyStoneSelectView:initView(tblData,releaseCount,speToolId)
    self.releaseCount = releaseCount
    self.speToolId = speToolId
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.ui.m_listTableView._saveOriginOffset = true
    for k,v in pairs(tblData) do
        v.releaseCount = releaseCount
        v.speToolId = speToolId
    end
    self.tblData = tblData
    self.ui:setTableViewDataSource("m_listTableView",self.tblData)
    return true
end

function AlchemyStoneSelectView:onTouchBegan(x,y)
    self.onTouch = false
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
    end
    return true
end

function AlchemyStoneSelectView:onTouchMoved(x,y)
end

function AlchemyStoneSelectView:onTouchEnded(x,y)
    if not self.onTouch and not isTouchInside(self.ui.m_touchLayer,x,y) then
        self:closeSelf()
    end
end
function AlchemyStoneSelectView:closeSelf()
    self:removeFromParent()
end
return AlchemyStoneSelectView