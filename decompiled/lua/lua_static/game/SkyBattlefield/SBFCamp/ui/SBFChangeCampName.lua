local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"
local MSG_CHANGE_NAME_BACK = "changeNameBack"

local SBFChangeCampName = class("SBFChangeCampName",
	function()
		return PopupBaseView:create()
	end
)

SBFChangeCampName.__index = SBFChangeCampName

function SBFChangeCampName:create(params)
	local view = SBFChangeCampName.new()
	if view:initView(params) then
		return view
	end
end

function SBFChangeCampName:initView(params)

	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)
		self.m_isInGuide = isInGuide or false
		self.m_guideKey = ""
		self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()

		local proxy = cc.CCBProxy:create()
		local ccbUri = "SBFChangeCampName.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
			end
		end
	  	node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		CCCommonUtilsForLua:setButtonTitle(self.m_useGoldBtn, getLang("105221"))

		local editSize = self.m_nameNode:getContentSize()

		if (self.ipadLike) then
			self.m_editBox = InputFieldMultiLine:call("create", editSize, "BG_danse04.png", 80)
		else
			self.m_editBox = InputFieldMultiLine:call("create", editSize, "BG_danse04.png", 20)
		end
	
		self.nameMaxLen = MAX_NAME_CHAR
		self.m_editBox:call("setAddH", 5)
		self.m_editBox:call("setMaxChars", self.nameMaxLen)
		self.m_editBox:call("setLineNumber", 1)
		self.m_editBox:call("setFontColor", cc.c3b(184, 172, 132))	
		self.m_editBox:call("setSwallowsTouches", true)
		self.m_editBox:call("setMoveFlag", true)
		self.m_editBox:call("setcalCharLen", true)
		self.m_editBox:call("setOnlySingleLine", true)
		self.m_editBox:call("setPlaceHolder", getLang("52661182"))		

		self.m_Title:setString(getLang("52661084"))
		self.m_msgLabel:setString(getLang("52661147"))
		self.m_useGoldBtn:setEnabled(false)
		tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
		tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
		self.m_nameNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))
		self.m_isExist = false
		self.m_lastName = ""
        
	
		
		local function chechNameFun() self:chechNameFun() end
		self.checkSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(chechNameFun, 0, false)
		self:chechNameFun(0.0)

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

		self.goldNums = SBFCampCtrl.getInstance().m_campDetail.renameCost
		self.m_goldNum:setString("x"..self.goldNums)

		--SBFCampCtrl.getInstance():reqCampName()
		return true
	end
	return false
end

function SBFChangeCampName:updateChangeNameStats(tbl)
	self.chNameState = tbl.name ~="" and  AuditType.Auditing or   AuditType.AuditOver
	self.chName =  tbl.name
    
	if self.chNameState == AuditType.Auditing then
		self.m_editBox:call("setPlaceHolder", getLang("9711175"))
		self.m_editBox:call("setEnabled",false)
		self.m_useGoldBtn:setEnabled(false)
	else
		self.m_msgLabel:setString(getLang("52661147"))
		self.m_useGoldBtn:setEnabled(true)
	end

end 
 
function SBFChangeCampName:onEnter()
	local function callback1(param) self:onInputFieldCloseEvent(param) end
	local function callback2(param) self:resetBtnState(param) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	local handler2 = t:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_CHANGE_NAME_BACK)
	gNotifierCenter:listen("camp_custom_name", self.updateChangeNameStats, self)
	
end

function SBFChangeCampName:onExit()


    CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CHANGE_NAME_BACK)
	gNotifierCenter:ignore("camp_custom_name", self.updateChangeNameStats, self)
end

function SBFChangeCampName:onCleanup()
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkSchedule)
	self = nil
end

function SBFChangeCampName:onTouchBegan(x, y)
	return true
end

function SBFChangeCampName:onTouchEnded(x, y)	

	if (not isTouchInside(self.m_touchNode, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end


function SBFChangeCampName:onClickBack(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function SBFChangeCampName:onUseClick(pSender, event)

	if self.chNameState == AuditType.Auditing then
	--	167059
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("167059"))
		return 
	end 
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	
	local nickName = self.m_editBox:call("getText")
	local tmpTest = string.find(nickName, "\\")
	if tmpTest ~= nil then
		CCCommonUtilsForLua:call("flyText", getLang("102556"))
		return
	end

	if (string.len(nickName) < 3) then
		CCCommonUtilsForLua:call("flyText", getLang("105223"))
	else
		local gold = self.goldNums
		local function callback() self:onOKCostGold() end
		local callfunc = cc.CallFunc:create(callback)
		YesNoDialog:call("show", getLang("105219", tostring(gold)), callfunc)
		
	end
	self.m_editBox:call("closeIME")
end

function SBFChangeCampName:onOKCostGold()
	local price = tonumber(self.goldNums)
	local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
	if (price > gold) then
		YesNoDialog:call("gotoPayTips")
		return
	end

	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
    local nickName = self.m_editBox:call("getText")
	self:showChangingName()
	SBFCampCtrl.getInstance():reqCampChangeNameCmd(0,nickName)

end

function SBFChangeCampName:showChangingName()
	--点击改名后，界面变为"审核中"状态
	self.m_useGoldBtn:setEnabled(false)
	self.m_editBox:call("setPlaceHolder", getLang("9711175"))
	self.m_editBox:call("setEnabled",false)

	self.m_msgLabel:setString("")
end

function SBFChangeCampName:onInputFieldCloseEvent(params)
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	
	local str = self.m_editBox:call("getText")
	local length = string.len(str)

	local isOk = true
	if (str ~= "" and string.sub(str, 1, 1) == "(") then
		isOk = false
		self.m_msgLabel:setString(getLang("113995"))
	elseif (length < MIN_NAME_CHAR) then
		isOk = false
		self.m_msgLabel:setString(getLang("105223"))

		if (str == "") then
			self.m_editBox:call("setPlaceHolder", getLang("52661182"))
		end
	elseif (length > self.nameMaxLen) then
		isOk = false
		self.m_msgLabel:setString(getLang("113988"))
	elseif (self.m_isExist) then
		isOk = false
		self.m_msgLabel:setString(getLang("105251"))
	end

	self.m_useGoldBtn:setEnabled(isOk)
	

	if (isOk) then
		self.m_msgLabel:setString(getLang("52661147"))
		self.m_msgLabel:setColor(cc.c3b(133, 133, 133))
	else 
		self.m_msgLabel:setColor(cc.c3b(255, 0, 0))
	end

	if (length == 0) then
		self.m_msgLabel:setString(getLang("52661147"))
		self.m_msgLabel:setColor(cc.c3b(133, 133, 133))
	
	end
end

function SBFChangeCampName:resetBtnState(pObj)
	self.m_useGoldBtn:setEnabled(false)
end

function SBFChangeCampName:chechNameFun(dt)
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	
	local str = self.m_editBox:call("getText")
	local length = string.len(str)
	local lastNum = self.nameMaxLen - length
	if (lastNum < 0) then lastNum = 0 end
	if (length == MAX_NAME_CHAR) then
		self.m_msgLabel:setString(getLang("106058"))
		self.m_msgLabel:setColor(cc.c3b(133, 133, 133))
	end

	if (self.m_lastName == str) then return end

	local correct, errIndex = luaCorrectUtfBytesName(str)
	MyPrint("luaCorrectUtfBytesName", correct, errIndex)
	if (not correct) then
		MyPrint("correctUtfBytes", str, errIndex)
		self.m_editBox:call("setText", "")
		self.m_msgLabel:setString(getLang("52661147"))
		self.m_msgLabel:setColor(cc.c3b(133, 133, 133))
		self.m_msgLabel:setVisible(true)
		return
	end

	self.m_lastName = str

	local nickName = self.m_editBox:call("getText")
	local function callback(param) self:checkSuccess(param) end

	local cmd = require("game.command.CheckNickNameCmd").create(nickName, callback)
	cmd:send()
end

function SBFChangeCampName:checkSuccess(dict)
	MyPrint("SBFChangeCampName:checkSuccess")
	local exist = dict:valueForKey("exist"):intValue()
	local length = dict:valueForKey("length"):intValue()
	local lastNum = MAX_NAME_CHAR - length
	if (lastNum < 0) then lastNum = 0 end

	self.m_msgLabel:setString(getLang("52661147"))
	self.m_msgLabel:setColor(cc.c3b(133,133,133))
	self.m_msgLabel:setVisible(true)

	self.nameMaxLen = lastNum + string.len(self.m_editBox:call("getText")) 

	local ok = (exist ~= -1 and length >= MIN_NAME_CHAR and length <= MAX_NAME_CHAR)
	self.m_isExist = false
	if (ok) then

	elseif (exist == -1) then
		self.m_isExist = true
	end
	self:onInputFieldCloseEvent()
end


return SBFChangeCampName