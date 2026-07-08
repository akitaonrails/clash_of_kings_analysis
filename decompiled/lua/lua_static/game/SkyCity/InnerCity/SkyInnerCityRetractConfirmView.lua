
local SkyInnerCityRetractConfirmView = class("SkyInnerCityRetractConfirmView",
function()
    return PopupBaseView:create()
end
)

function SkyInnerCityRetractConfirmView:create(data, callback)
    local view = SkyInnerCityRetractConfirmView.new()
    Drequire("game.SkyCity.InnerCity.SkyInnerCityRetractConfirmView_ui"):create(view, 0)
	if view:initView(data, callback) == false then
		return nil
	end
  	return view
end

function SkyInnerCityRetractConfirmView:initView(data, callback)
    self.data = data

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("672498"))
    self.ui.m_title:setString(getLang("672594"))

    local name = CCCommonUtilsForLua:call("getPropByIdGroup","goods", self.data.config.decompose_item, "name")
    self.ui.m_des:setString(getLang("672595", getLang(name)))

    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.data.config.decompose_item,"icon")..".png"
    self.ui.m_icon:setDisplayFrame(CCLoadSprite:call('loadResource', iconName))
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_icon, 60, true)

    self.ui.m_num:setString(self.data.config.decompose)
    self.callback = callback

    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)
end

function SkyInnerCityRetractConfirmView:onBtnClick()
    self:call("closeSelf")
    if self.callback then 
        self.callback()
    end
end

function SkyInnerCityRetractConfirmView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function SkyInnerCityRetractConfirmView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

return SkyInnerCityRetractConfirmView