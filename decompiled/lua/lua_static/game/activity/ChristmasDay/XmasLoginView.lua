local XmasLoginView = class("XmasLoginView", 
    function()
        return PopupBaseView:create()            
    end
)

function XmasLoginView:create()
	MyPrint("XmasLoginView:create")
    local view = XmasLoginView.new()
    Drequire("game.activity.ChristmasDay.XmasLoginView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function XmasLoginView:initView(  )

	self.m_clickCount = 0
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	CCLoadSprite:call("loadDynamicResourceByName", "ChristmasDay_face")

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
	self.ui.m_nameLabel:setString(getLang("168536"))
	self.ui.m_msgLabel:setString(getLang("4249945"))

end



function XmasLoginView:onEnter()
end

function XmasLoginView:onExit(  )
end

function XmasLoginView:onTouchBegan( x,y )
	if self.m_clickCount >= 2 then 
		local view = Drequire("game.activity.ChristmasDay.ChristmasDayMainView"):create("30437604")
		PopupViewController:addPopupView(view)
		self:call("closeSelf")
	elseif self.m_clickCount == 0 then 
		local fadeout = cc.FadeOut:create(0.4)
		local function callback()
			self.ui.m_msgLabel:setString(getLang("4249946"))
		end
		local callfunc = cc.CallFunc:create(callback)
	    local fadein = cc.FadeIn:create(0.4)
	    local seq = cc.Sequence:create(fadeout,callfunc, fadein)
	    self.ui.m_msgLabel:runAction(seq)
		-- self.ui.m_msgLabel:setString(getLang("4249946"))
		self.m_clickCount = 1
	elseif self.m_clickCount == 1 then 
		local fadeout = cc.FadeOut:create(0.4)
		local function callback()
			self.ui.m_msgLabel:setString(getLang("4249947"))
		end
		local callfunc = cc.CallFunc:create(callback)
	    local fadein = cc.FadeIn:create(0.4)
	    local seq = cc.Sequence:create(fadeout,callfunc, fadein)
	    self.ui.m_msgLabel:runAction(seq)
		self.m_clickCount = 2
	end
	return true
end
function XmasLoginView:onTouchMoved( x,y )
	
end

function XmasLoginView:onTouchEnded( x,y )

end

return XmasLoginView