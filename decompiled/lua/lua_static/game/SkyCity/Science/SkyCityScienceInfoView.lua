

local SkyCityScienceInfoView = class("SkyCityScienceInfoView",
function()
    return PopupBaseView:create()
end
)

function SkyCityScienceInfoView:create(scienceId, curLevel)
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_science_face")
    local view = SkyCityScienceInfoView.new()
    Drequire("game.SkyCity.Science.SkyCityScienceInfoView_ui"):create(view, 0)
	if view:initView(scienceId, curLevel) == false then
		return nil
	end
  	return view
end

function SkyCityScienceInfoView:initView(scienceId, curLevel)
    self.ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()

    local config = self.ctl:getScienceConfigById(scienceId)
    local names = string.split(config.name,"|")
    local name = getLang(names[1], getLang(names[2]))
    self.ui.m_title:setString(name)
    self.ui.m_des:setString(getLang("52679935", name))

    self.ui.m_name:setString(getLang("52630018"))
    self.ui.m_value:setString(getLang("5600168"))

    local data = self.ctl:getAllLevelConfigWithId(scienceId, curLevel)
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

function SkyCityScienceInfoView:onCloseClick()
    self:call("closeSelf")
end

function SkyCityScienceInfoView:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function SkyCityScienceInfoView:onTouchMoved( x,y )
    
end
function SkyCityScienceInfoView:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end
return SkyCityScienceInfoView