local TreasureFamLevelPopupView = class("TreasureFamLevelPopupView", function() return PopupBaseView:call("create") end)
TreasureFamLevelPopupView.__index = TreasureFamLevelPopupView


local TreasureFamChangePageCmd = class("TreasureFamChangePageCmd", LuaCommandBase)
function TreasureFamChangePageCmd.create(page)
    MyPrint("TreasureFamChangePageCmd.create", page)
    local ret = TreasureFamChangePageCmd.new()
    ret:initWithName("get.treasureFam.mineArea.info")
    ret:putParam("page", CCInteger:create(page))
    return ret
end

function TreasureFamChangePageCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamChangePageCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    return true
end
------------------------------

function TreasureFamLevelPopupView:create(info)
	local view = TreasureFamLevelPopupView.new()
	Drequire("game.TreasureFam.TreasureFamLevelPopupView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function TreasureFamLevelPopupView:initView( info )
	local editSize = self.ui.m_inputNode:getContentSize()
    local editpic1 = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_TextBox.png")
    editpic1:setContentSize(editSize)
    editpic1:setInsetBottom(1)
    editpic1:setInsetTop(1)
    editpic1:setInsetRight(1)
    editpic1:setInsetLeft(1)
    -- 输入框
    self.m_editBox1 = CCEditBox:create(editSize, editpic1)  --输入框尺寸，背景图片
    self.m_editBox1:setPosition(cc.p(editSize.width/2, editSize.height/2))
    self.m_editBox1:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox1:setFontColor(cc.c3b(0, 0, 0))
    self.ui.m_inputNode:addChild(self.m_editBox1)
    self.m_editBox1:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox1:setInputMode(cc.EDITBOX_INPUT_MODE_PHONENUMBER) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    -- self.m_editBox1:setInputFlag(0)
    self.m_editBox1:setMaxLength(6)
    local function editCB1 (strEventName,pSender)
    	if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            --self:editBoxReturn(self.m_serverEditBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged1(self.m_editBox1:getText())     
        end
    end
    self.m_editBox1:registerScriptEditBoxHandler(editCB1)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
	if eventType == "began" then
		return self:onTouchBegan(x, y) 
	else  
		return self:onTouchEnded(x, y)  
	end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self:refreshView()
end

function TreasureFamLevelPopupView:refreshView()
	
end

function TreasureFamLevelPopupView:editBoxTextChanged1( text )
	local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    self.m_editBox1:setText(temp)
end

function TreasureFamLevelPopupView:onTouchBegan( x,y )
	return true
end

function TreasureFamLevelPopupView:onTouchEnded( x,y )
	-- if not isTouchInside(self.ui.m_touchNode, x ,y) then
	-- 	self:call("closeSelf")
	-- end

end


function TreasureFamLevelPopupView:onEnter(  )
end

function TreasureFamLevelPopupView:onExit(  )
end

function TreasureFamLevelPopupView:onGoButtonClick(  )
	local inputLevel = tonumber(self.m_editBox1:getText())
	local cmd = TreasureFamChangePageCmd.create(inputLevel-1)
	cmd:send()
    self:call("closeSelf")
end

function TreasureFamLevelPopupView:onCloseButtonClick(  )
	self:call("closeSelf")
end

return TreasureFamLevelPopupView
