

local MapMenuBase = class("MapMenuBase", cc.Layer)

function MapMenuBase:create()
    local view = AtlantisBossRaidMainView.new()
    Drequire("game.RaidSystem.map.MapMenuBase_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function MapMenuBase:initView()
    self:registerClick()
    return true
end

function MapMenuBase:registerClick()
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(true)
end

function MapMenuBase:setNameIcon(name, icon)
    local icon = CCLoadSprite:createSprite(icon .. ".png")
    self.ui.m_icon:addChild( icon )
    self.ui.m_name:setString( name )
end

function MapMenuBase:onClick()

end

function MapMenuBase:onTouchBegan( x,y )
    if touchInside( self.ui.m_touchLayer, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false
end

function MapMenuBase:onTouchEnded(x,y)
    if not touchInside( self.ui.m_touchLayer, x, y) then
      return
    end
    local dis = 10
	if self.startTouchPt~=nil and cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

    self:onClick()
end
return MapMenuBase