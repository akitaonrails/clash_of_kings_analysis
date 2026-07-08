local PVERoleFightInfoView = class("PVERoleFightInfoView", function()
        return PopupBaseView:create()
    end
)
PVERoleFightInfoView.__index = PVERoleFightInfoView

function PVERoleFightInfoView:create(params)
    local view = PVERoleFightInfoView.new()
    Drequire("game.PVE2023.PVERole.PVERoleFightInfoView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function PVERoleFightInfoView:initView(params)
    local function TouchEvent(eventType, x, y)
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
    self:call("setModelLayerDisplay", false)

    self.ui:setTableViewDataSource("m_listTableView", params)
    return true
end

function PVERoleFightInfoView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function PVERoleFightInfoView:onTouchMoved(x, y)
end

function PVERoleFightInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

function PVERoleFightInfoView:onEnter()
    
end

function PVERoleFightInfoView:onExit()
   
end

function PVERoleFightInfoView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return PVERoleFightInfoView
