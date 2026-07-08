local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 10

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"
local MSG_CHANGE_NAME_BACK = "changeNameBack"

local DLSCodeChangeName = class("DLSCodeChangeName",
	function()
		return PopupBaseView:create()
	end
)

DLSCodeChangeName.__index = DLSCodeChangeName

function DLSCodeChangeName:create(book)
	local view = DLSCodeChangeName.new()
	if view:initView(book) then
		return view
	end
end

function DLSCodeChangeName:initView(book)

	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)
	
		self.m_bookUuid = book.uuid
		local proxy = cc.CCBProxy:create()
		local ccbUri = "DLSCodeChangeName.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				--self:onCleanup()
			end
		end
	  	node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)
		self.m_Title:setString(getLang("52660807"))
		CCCommonUtilsForLua:setButtonTitle(self.m_useGoldBtn, getLang("105221"))
		
		local editSize = self.m_nameNode:getContentSize()

		local name = book.name == "" and getLang("52660801")..book.index or book.name
		--self.m_editBox = InputFieldMultiLine:call("create", editSize, "BG_danse04.png", 20)

		local editpic = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
		editpic:setContentSize(editSize)
		--editpic:setInsetBottom(0)
		--editpic:setInsetTop(0)
		--editpic:setInsetRight(0)
		--editpic:setInsetLeft(0)
		-- 输入框
		self.m_editBox = CCEditBox:create(editSize, editpic) -- 输入框尺寸，背景图片
		self.m_editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
		self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
		self.m_editBox:setFontColor(cc.c3b(182, 158,119))
		self.m_nameNode:addChild(self.m_editBox)
		self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
		self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
		self.m_editBox:setMaxLength(16)
		local function editCB1(strEventName,pSender)
			if tostring(pSender) == "began" then
				-- 光标进入，选中全部内容
			elseif tostring(pSender) == "ended" then
				-- 当编辑框失去焦点并且键盘消失的时候被调用
			elseif tostring(pSender) == "return" then
				-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
			elseif tostring(pSender) == "changed" then
				-- 输入内容改变时调用
				self:editBoxTextChanged(self.m_editBox:getText())
			end
		end
		self.m_editBox:registerScriptEditBoxHandler(editCB1)
		self.m_editBox:setText(name)
		self.m_msgLabel:setString(getLang("52660808"))
		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		--SBFCampCtrl.getInstance():reqCampName()
		return true
	end
	return false
end 
 
function DLSCodeChangeName:onEnter()
	-- local function callback1(param) self:onInputFieldCloseEvent(param) end
	-- local function callback2(param) self:resetBtnState(param) end
	-- local t = tolua.cast(self, "cc.Node")
	-- local handler1 = t:registerHandler(callback1)
	-- local handler2 = t:registerHandler(callback2)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_CHANGE_NAME_BACK)
	-- gNotifierCenter:listen("camp_custom_name", self.updateChangeNameStats, self)
	
end

function DLSCodeChangeName:onExit()
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
	-- CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CHANGE_NAME_BACK)
	-- gNotifierCenter:ignore("camp_custom_name", self.updateChangeNameStats, self)
end

function DLSCodeChangeName:onCleanup()
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkSchedule)
	self = nil
end

function DLSCodeChangeName:onTouchBegan(x, y)
	return true
end

function DLSCodeChangeName:onTouchEnded(x, y)	

	if (not isTouchInside(self.m_touchNode, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end


function DLSCodeChangeName:onClickBack(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function DLSCodeChangeName:onUseClick(pSender, event)

	local nickName = self.m_editBox:getText()

	if nickName ~= '' then
		
		self:onOKCostGold() 	
	else
		CCCommonUtilsForLua:call("flyText", getLang("52660808"))
	end
end

function DLSCodeChangeName:onOKCostGold()

    local nickName = self.m_editBox:getText()
	local cmd = DLSCodeController:getInstance():getCmdManager()
	cmd:reqChangeName(self.m_bookUuid,nickName)
	PopupViewController:call("removePopupView", self)
end


function DLSCodeChangeName:editBoxTextChanged(str)
	local isOk = true

	--local str = self.m_editBox:call("getText")
	local length = string.len(str)

	local isOk = true
	if (str ~= "" and string.sub(str, 1, 1) == "(") then
		isOk = false
		self.m_msgLabel:setString(getLang("113995"))
	end

	if (length == 0) then
		self.m_msgLabel:setString(getLang("52660808"))
		self.m_msgLabel:setColor(cc.c3b(133, 133, 133))
		isOk = false
	end
	self.m_useGoldBtn:setEnabled(isOk)
end

function DLSCodeChangeName:resetBtnState(pObj)
	self.m_useGoldBtn:setEnabled(false)
end


return DLSCodeChangeName