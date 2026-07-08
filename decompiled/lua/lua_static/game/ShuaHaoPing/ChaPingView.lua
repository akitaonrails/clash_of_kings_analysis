local ChaPingView = class("ChaPingView", 
    function()
        return PopupBaseView:create()            
    end
)

function ChaPingView:create()
	MyPrint("ChaPingView:create")
    local view = ChaPingView.new()
    Drequire("game.ShuaHaoPing.ChaPingView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ChaPingView:initView(  )
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")

	local editSize = self.ui.m_nameNode:getContentSize()
	self.m_editBox = InputFieldMultiLine:call("create", editSize, "BG_tanchukuang02.png", 18)


	self.nameMaxLen = 2500
	-- self.m_editBox:call("setAddH", 100)
	self.m_editBox:call("setMaxChars", self.nameMaxLen)
	self.m_editBox:call("setLineNumber", 4)
	self.m_editBox:call("setFontColor", cc.c3b(247,233,195))	
	self.m_editBox:call("setAddH", 0)
	-- self.m_editBox:call("setFontColor", ccBLACK)	
	self.m_editBox:call("setSwallowsTouches", true)
	self.m_editBox:call("setMoveFlag", true)
	
	self.m_editBox:call("setcalCharLen", true)
	self.m_editBox:call("setOnlySingleLine", false)
	-- self.m_editBox:call("setPlaceHolder", getLang("180231"))
	self.m_editBox:call("setPlaceHolder", getLang("180231"))
	tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
	tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
	self.ui.m_nameNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))




	-- self.nameMaxLen = 2500
	-- self.m_editBox:call("setAddH", 100)
	-- self.m_editBox:call("setMaxChars", self.nameMaxLen)
	-- self.m_editBox:call("setLineNumber", 10)
	-- self.m_editBox:call("setFontColor", ccBLACK)	
	-- self.m_editBox:call("setSwallowsTouches", true)
	-- self.m_editBox:call("setMoveFlag", true)
	-- self.m_editBox:call("setcalCharLen", true)
	-- self.m_editBox:call("setOnlySingleLine", false)
	-- self.m_editBox:call("setPlaceHolder", getLang("180231"))
	-- tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
	-- tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
	-- self.ui.m_nameNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)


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
end

function ChaPingView:onOkBtnClick(  )
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	local comment = self.m_editBox:call("getText")
	local cmd = Drequire("game.ShuaHaoPing.ShuaHaoPingCmd").create(comment, 1)
	cmd:send()
end

function ChaPingView:onClickCloseBtn(  )
	local cmd = Drequire("game.ShuaHaoPing.ShuaHaoPingCmd").create("", 2)
	cmd:send()
	self:call("closeSelf")
end

function ChaPingView:commentDataBack( data )
	self:call("closeSelf")
end

function ChaPingView:onEnter()
	CCCommonUtilsForLua:call("setHardExitEnabled" , false)
	registerScriptObserver(self, self.commentDataBack, "COMMENT_FINISH")
end

function ChaPingView:onExit(  )
	CCCommonUtilsForLua:call("setHardExitEnabled" , true)
	unregisterScriptObserver(self, "COMMENT_FINISH")
end

function ChaPingView:onTouchBegan( x,y )
	return true
end
function ChaPingView:onTouchMoved( x,y )
	
end

function ChaPingView:onTouchEnded( x,y )

end

return ChaPingView