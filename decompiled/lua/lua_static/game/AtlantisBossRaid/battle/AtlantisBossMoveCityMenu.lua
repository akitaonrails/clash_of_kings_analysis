

local AtlantisBossMoveCityMenu = class("AtlantisBossMoveCityMenu",cc.Layer)

--type 1迁城 2进攻
function AtlantisBossMoveCityMenu:create(map, type, x, y )
    local view = AtlantisBossMoveCityMenu.new()
    Drequire("game.RaidSystem.map.MapMenuBase_ui"):create(view, 0)
    if view:initView(map, type, x, y) then
        return view
    end
end

function AtlantisBossMoveCityMenu:initView(map, type, x, y)
    self:registerClick()

    self.cellx = x 
    self.celly = y
    self.map = map
    self.type = type
    if type == 1 then 
        self:setNameIcon(getLang("108535"), "icon_yidong")
    elseif type == 2 then 
        self:setNameIcon(getLang("52585064"), "icon_gongji") --52585064 =进攻
    end
    return true
end

function AtlantisBossMoveCityMenu:onClick()
    if self.type == 1 then 
        self.map:MoveCity(self.cellx, self.celly)
    elseif self.type == 2 then 
        self.map:March(self.cellx, self.celly)
    end
    self.map:clearUIEffectLayer()
end

function AtlantisBossMoveCityMenu:registerClick()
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

function AtlantisBossMoveCityMenu:setNameIcon(name, icon)
    local icon = CCLoadSprite:createSprite(icon .. ".png")
    icon:setScale(1.4)
    self.ui.m_icon:addChild( icon )
    self.ui.m_name:setString( name )
end


function AtlantisBossMoveCityMenu:onTouchBegan( x,y )
    if touchInside( self.ui.m_touchLayer, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false
end

function AtlantisBossMoveCityMenu:onTouchEnded(x,y)
    if not touchInside( self.ui.m_touchLayer, x, y) then
      return
    end
    local dis = 10
	if self.startTouchPt~=nil and cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

    self:onClick()
end

return AtlantisBossMoveCityMenu