--阵法单条属性详情界面
local TacticalDepPropInfoView = class("TacticalDepPropInfoView",function ( )
    return PopupBaseView:create()
end)

function TacticalDepPropInfoView:create(info)
    local view = TacticalDepPropInfoView.new()
    Drequire("game.TacticalDeploy.TacticalDepPropInfoView_ui"):create(view)
    if view:initView(info) then
        return view
    end
end

function TacticalDepPropInfoView:initView(info)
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
    self.info = info
    -- self.ui.m_picNode:removeAllChildren()
    self:setViewData()
    return true
end

function TacticalDepPropInfoView:setViewData()
    local name = self.info.name
    local effect_name = self.info.effect_name
    local effect_value = self.info.effect_value
    local description = self.info.description
    
    self.ui.m_titleLabel:setString(getLang(name))
    self.ui.m_labelTip1:setString(getLang(effect_name))
    self.ui.m_labelTip2:setString(getLang(description))
end

function TacticalDepPropInfoView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function TacticalDepPropInfoView:onTouchMoved(x,y)
    
end

function TacticalDepPropInfoView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end

function TacticalDepPropInfoView:onClickBack( )
    self:call("closeSelf")
end

return TacticalDepPropInfoView