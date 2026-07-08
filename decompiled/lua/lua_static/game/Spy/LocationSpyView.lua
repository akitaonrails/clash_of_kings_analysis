LocationSpyView = class("LocationSpyView", function() return PopupBaseView:call("create") end)
LocationSpyView.__index = LocationSpyView

function LocationSpyView:create( Tbl )
	MyPrint("LocationSpyView:create")
	local ret = LocationSpyView.new()
    Drequire("game.Spy.LocationSpyView_ui"):create(ret, 1)
    if ret:initView(Tbl) == false then
        return nil
    end
    return ret
end

function LocationSpyView:initView( Tbl )
	if nil == Tbl then
		return
	end
	self.m_info = Tbl
	self.ui.m_nameLabel:setString(getLang("9440153"))--9440153=侦查成功
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("106228"))--106228=前往
	self.ui.m_pLabel1:setString(getLang("9440154", self.m_info.name))--9440154=领主名称：\n{0}
	
	-- MyPrint("self.m_info.location",self.m_info.location)
	if nil == self.m_info.location then
		MyPrint("No Location")
		return
	end
	
	self.point = WorldController:call("getPointByIndex", tonumber(self.m_info.location))
	
	self.ui.m_pLabel2:setString(getLang("9440155", tostring(self.point.x), tostring(self.point.y)))--9440155=坐标：\nX{0}，Y{1}
	

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	return true
end

function LocationSpyView:onEnter(  )

end

function LocationSpyView:onExit(  )
end

function LocationSpyView:onTouchBegan(x, y)
	if (not isTouchInside(self.ui.m_bg, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
	return true
end

function LocationSpyView:onOkBtnClick()
	if SceneController:call("getCurrentSceneId") == 11 then
        WorldMapView:call("gotoTilePoint", self.point)
    else
        local posIndex = WorldController:call("getIndexByPoint", self.point)
        SceneController:call("gotoScene", 11, false, true, tonumber(posIndex))
    end
    PopupViewController:call("forceClearAll", true)
end
return LocationSpyView