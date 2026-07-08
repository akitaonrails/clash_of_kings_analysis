local SNKLoginView = class("SNKLoginView", 
    function()
        return PopupBaseView:create()            
    end
)

function SNKLoginView:create()
	MyPrint("SNKLoginView:create")
    local view = SNKLoginView.new()
    Drequire("game.activity.SNKMetalSlug.SNKLoginView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SNKLoginView:initView(  )
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local regCountry = playerInfo:call("getRegCountry")
	self.m_type = "notchina"
	if regCountry == "CN" or regCountry == "cn" then
		self.m_type = "china"
	end
	self.m_clickCount = 0
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	CCLoadSprite:call("loadDynamicResourceByName", "SNKUi_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SNKMetalSlug_face")
	if self.m_type == "china" then 
		local sf = CCLoadSprite:call("getSF", "guide_archer.png")
		self.ui.m_pic:setSpriteFrame(sf)
		self.ui.m_pic:setPositionY(-20)
	elseif self.m_type == "notchina" then 
		local sf = CCLoadSprite:call("getSF", "BG_SNK_duihua.png")
		self.ui.m_pic:setSpriteFrame(sf)
	end
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	if self.m_type == "china" then 
		self.ui.m_nameLabel:setString(getLang("168536"))
		self.ui.m_msgLabel:setString(getLang("4249801"))
	elseif self.m_type == "notchina" then 
		self.ui.m_nameLabel:setString(getLang("4249857"))
		self.ui.m_msgLabel:setString(getLang("4249798"))
	end
end



function SNKLoginView:onEnter()
end

function SNKLoginView:onExit(  )
end

function SNKLoginView:onTouchBegan( x,y )
	if self.m_clickCount >= 2 then 
		self:call("closeSelf")
	elseif self.m_clickCount == 0 then 
		if self.m_type == "china" then 
			self.ui.m_msgLabel:setString(getLang("4249802"))
		elseif self.m_type == "notchina" then 
			self.ui.m_msgLabel:setString(getLang("4249799"))
		end
		self.m_clickCount = 1
	elseif self.m_clickCount == 1 then 
		if self.m_type == "china" then 
			self.ui.m_msgLabel:setString(getLang("4249803"))
		elseif self.m_type == "notchina" then 
			self.ui.m_msgLabel:setString(getLang("4249800"))
		end
		self.m_clickCount = 2
	end
	return true
end
function SNKLoginView:onTouchMoved( x,y )
	
end

function SNKLoginView:onTouchEnded( x,y )

end

return SNKLoginView