

local SkyCityScienceAllInfoView = class("SkyCityScienceAllInfoView",
function()
    return PopupBaseView:create()
end
)

function SkyCityScienceAllInfoView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_science_face")
    local view = SkyCityScienceAllInfoView.new()
    Drequire("game.SkyCity.Science.SkyCityScienceAllInfoView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityScienceAllInfoView:initView()
    self.ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()
    self.ui.m_title:setString(getLang("52679934"))

    self.ui.m_name:setString(getLang("52630141"))
    self.ui.m_value:setString(getLang("5600168"))

    local data = self.ctl:getAllInfo()
    self.ui:setTableViewDataSource("m_list", data)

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
    return true
end

function SkyCityScienceAllInfoView:onCloseClick()
    self:call("closeSelf")
end

function SkyCityScienceAllInfoView:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function SkyCityScienceAllInfoView:onTouchMoved( x,y )
    
end
function SkyCityScienceAllInfoView:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end

return SkyCityScienceAllInfoView