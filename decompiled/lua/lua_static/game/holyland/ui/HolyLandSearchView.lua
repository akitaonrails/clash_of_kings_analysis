HolyLandSearchView = class("HolyLandSearchView", cc.Node)

function HolyLandSearchView:create(nodeId, callback)
    local view = HolyLandSearchView.new(nodeId, callback)
    Drequire("game.holyland.ui.HolyLandSearchView_ui"):create(view, 0)
    return view
end

function HolyLandSearchView:ctor(nodeId, callback)
    self.nodeId = nodeId
    self.callback = callback

    local function onNodeEvent(event)
		if event == "enter" then
			CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face1")
            self:initView()
	    elseif event == "exit" then
			-- CCLoadSprite:call("releaseDynamicResourceByName", "HolyLand_face1")
	    end
	end

	self:registerScriptHandler(onNodeEvent)
end

function HolyLandSearchView:initView()

    self.ui.m_pLabelTTF35:setString(getLang("53107878"))
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)


	local function touchHandle( eventType, x, y )
		if type(x) ~= "number" then return end
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_pTouchSwallowLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_pTouchSwallowLayer:setTouchEnabled(true)
	self.ui.m_pTouchSwallowLayer:setSwallowsTouches(true)

   self:createEditBox()
end

function HolyLandSearchView:onGoToClick()
    if self.callback then
        local node = tonumber(self.m_editBox:getText())
        self.callback(node)
    end
end

function HolyLandSearchView:createEditBox()
    local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox:setPlaceHolder('1')
	
   
    self.m_editBox:setPlaceHolder(self.nodeId)
    self.m_editBox:setText(tostring(self.nodeId));
  
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
			-- sender:selectedAll() --光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用			
			if self.m_editBox:getText() ~= nil then
				local num = tonumber(self.m_editBox:getText())
				--self:changeTitle(num)
			end
		elseif tostring(pSender) == "changed" then
			if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
				self.m_editBox:setText(self.m_editLastTime)
			end
			self.m_editLastTime = self.m_editBox:getText()
			-- 输入内容改变时调用		
			if tonumber(self.m_editBox:getText()) ~= nil then
				local num = tonumber(self.m_editBox:getText())
				--self:changeTitle(num)
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.ui.m_editNode:addChild(self.m_editBox)
end

function HolyLandSearchView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        return true
    end
    return false
end

function HolyLandSearchView:onTouchMoved(x, y)
end

function HolyLandSearchView:onTouchEnded(x, y)
    if self.callback then
		self.callback(nil)
	end
end

return HolyLandSearchView
