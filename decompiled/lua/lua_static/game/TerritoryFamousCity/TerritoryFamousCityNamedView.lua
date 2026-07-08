local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"
local MSG_CHANGE_NAME_BACK = "changeNameBack"

local TerritoryFamousCityNamedView = class("TerritoryFamousCityNamedView",
	function()
		return PopupBaseView:create()
	end
)

local TFCtl = require("game.TerritoryFamousCity.TerritoryFamousCityCtl").getInstance()

TerritoryFamousCityNamedView.__index = TerritoryFamousCityNamedView

function TerritoryFamousCityNamedView:create(params)
	local view = TerritoryFamousCityNamedView.new()
	if view:initView(params) then
		return view
	end
end

function TerritoryFamousCityNamedView:initView(params)

	self.pointId = params.pointId
	if (self:init(true, 0)) then
		CCLoadSprite:call("doResourceByCommonIndex", 502, true)

		self:setHDPanelFlag(true)
		self.m_isInGuide = isInGuide or false
		self.m_guideKey = ""
		self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()

		local proxy = cc.CCBProxy:create()
		local ccbUri = "ChangeNickName_lua.ccbi"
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

		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("105221"))

		local editSize = self.m_nameNode:getContentSize()

		if (self.ipadLike) then
			self.m_editBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 80)
		else
			self.m_editBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 30)
		end
	
		self.nameMaxLen = MAX_NAME_CHAR
		self.m_editBox:call("setAddH", 5)
		self.m_editBox:call("setMaxChars", self.nameMaxLen)
		self.m_editBox:call("setLineNumber", 1)
		self.m_editBox:call("setFontColor", ccBLACK)	
		self.m_editBox:call("setSwallowsTouches", true)
		self.m_editBox:call("setMoveFlag", true)
		self.m_editBox:call("setcalCharLen", true)
		self.m_editBox:call("setOnlySingleLine", true)
		self.m_editBox:call("setPlaceHolder", getLang("52660666"))		

		self.m_nameLabel:setString(getLang("52660665"))
		
		self.m_okBtn:setEnabled(false)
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

		return true
	end
	return false
end

function TerritoryFamousCityNamedView:updateChangeNameStats(tbl)
	self.chNameState = tbl.name =="" and  AuditType.AuditOver or   AuditType.Auditing
	self.chName =  tbl.name
    
	if self.chNameState == AuditType.Auditing then
		self.m_editBox:call("setPlaceHolder", getLang("9711175"))
		self.m_editBox:call("setEnabled",false)
		self.m_okBtn:setEnabled(false)
	else
		self.m_msgLabel:setString(getLang("52660667"))
		self.m_okBtn:setEnabled(true)
	end

	self:updateFreeTimes(tbl)
end 
function TerritoryFamousCityNamedView:updateFreeTimes(tbl)
	self.freeMax = tonumber(TFCtl:getDataConfig("k10") == "" and 3 or TFCtl:getDataConfig("k10"))  
	self.goldNums = tonumber(TFCtl:getDataConfig("k11") == "" and 200 or TFCtl:getDataConfig("k11"))
	self.nowFreeTimes = tonumber(tbl.count)

	if self.nowFreeTimes < self.freeMax then
		self.m_btnText:setVisible(false)
		self.m_goldNum:setVisible(false)
		self.m_goldIcon:setVisible(false)
	else
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, "")
		self.m_btnText:setString(getLang("101263"))
		self.m_goldNum:setString(tostring(self.goldNums))
	end
end 
function TerritoryFamousCityNamedView:onEnter()
	local function callback1(param) self:onInputFieldCloseEvent(param) end
	local function callback2(param) self:resetBtnState(param) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	local handler2 = t:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_CHANGE_NAME_BACK)
	gNotifierCenter:listen("famouscity_custom_name", self.updateChangeNameStats, self)
	TFCtl:reqFamousCityName()
end

function TerritoryFamousCityNamedView:onExit()


    CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CHANGE_NAME_BACK)
	gNotifierCenter:ignore("famouscity_custom_name", self.updateChangeNameStats, self)
end

function TerritoryFamousCityNamedView:onCleanup()
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkSchedule)
	self = nil
end

function TerritoryFamousCityNamedView:onTouchBegan(x, y)
	return true
end

function TerritoryFamousCityNamedView:onTouchEnded(x, y)
	if (self.m_guideKey == "ChangName_1" and self.m_bg and isTouchInside(self.m_bg, x, y)) then
		self.m_guideKey = ""
		CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("ChangName_1"))
		tolua.cast(self.m_editBox, "cc.Layer"):setTouchEnabled(true)
		return
	end

	if (not isTouchInside(self.m_bg, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function TerritoryFamousCityNamedView:onOkBtnClick(pSender, event)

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
		if self.nowFreeTimes >= self.freeMax then
			local gold = self.goldNums
			local function callback() self:onOKCostGold() end
			local callfunc = cc.CallFunc:create(callback)
			YesNoDialog:call("show", getLang("105219", tostring(gold)), callfunc)
		else
			local nickName = self.m_editBox:call("getText")
			self.m_okBtn:setEnabled(false)
			self:showChangingName()
		    TFCtl:reqFamousCityChangeName(self.pointId,nickName)
		end
	end
	self.m_editBox:call("closeIME")
end

function TerritoryFamousCityNamedView:onOKCostGold()
	local price =tonumber(self.goldNums)
	local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
	if (price > gold) then
		YesNoDialog:call("gotoPayTips")
		return
	end

	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
    local nickName = self.m_editBox:call("getText")
	self:showChangingName()
	TFCtl:reqFamousCityChangeName(self.pointId,nickName)

end

function TerritoryFamousCityNamedView:showChangingName()
	--点击改名后，界面变为"审核中"状态
	self.m_okBtn:setEnabled(false)
	self.m_editBox:call("setPlaceHolder", getLang("9711175"))
	self.m_editBox:call("setEnabled",false)
	self.m_nameOkNode:setVisible(false)
	self.m_msgLabel:setString("")
end

function TerritoryFamousCityNamedView:onInputFieldCloseEvent(params)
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
			self.m_editBox:call("setPlaceHolder", getLang("52660666"))
		end
	elseif (length > self.nameMaxLen) then
		isOk = false
		self.m_msgLabel:setString(getLang("113988"))
	elseif (self.m_isExist) then
		isOk = false
		self.m_msgLabel:setString(getLang("105251"))
	end

	self.m_okBtn:setEnabled(isOk)
	self.m_nameOkNode:setVisible(true)
	self.m_nameOkNode:getChildByTag(0):setVisible(not isOk)
	self.m_nameOkNode:getChildByTag(1):setVisible(isOk)

	if (isOk) then
		self.m_msgLabel:setString(getLang("52660667"))
		self.m_msgLabel:setColor(cc.c3b(96, 49, 0))
	else 
		self.m_msgLabel:setColor(cc.c3b(255, 0, 0))
	end

	if (length == 0) then
		self.m_msgLabel:setString(getLang("52660667"))
		self.m_msgLabel:setColor(cc.c3b(96, 49, 0))
		self.m_nameOkNode:setVisible(false)
	end
end

function TerritoryFamousCityNamedView:resetBtnState(pObj)
	self.m_okBtn:setEnabled(false)
end

function TerritoryFamousCityNamedView:chechNameFun(dt)
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	
	local str = self.m_editBox:call("getText")
	local length = string.len(str)
	local lastNum = self.nameMaxLen - length
	if (lastNum < 0) then lastNum = 0 end
	if (length == MAX_NAME_CHAR) then
		self.m_msgLabel:setString(getLang("106058"))
		self.m_msgLabel:setColor(cc.c3b(96, 49, 0))
	end

	if (self.m_lastName == str) then return end

	local correct, errIndex = luaCorrectUtfBytesName(str)
	MyPrint("luaCorrectUtfBytesName", correct, errIndex)
	if (not correct) then
		MyPrint("correctUtfBytes", str, errIndex)
		self.m_editBox:call("setText", "")
		self.m_msgLabel:setString(getLang("52660667"))
		self.m_msgLabel:setColor(cc.c3b(96, 49, 0))
		self.m_msgLabel:setVisible(true)
		return
	end

	self.m_lastName = str

	local nickName = self.m_editBox:call("getText")
	local function callback(param) self:checkSuccess(param) end

	local cmd = require("game.command.CheckNickNameCmd").create(nickName, callback)
	cmd:send()
end

function TerritoryFamousCityNamedView:checkSuccess(dict)
	MyPrint("TerritoryFamousCityNamedView:checkSuccess")
	local exist = dict:valueForKey("exist"):intValue()
	local length = dict:valueForKey("length"):intValue()
	local lastNum = MAX_NAME_CHAR - length
	if (lastNum < 0) then lastNum = 0 end

	self.m_msgLabel:setString(getLang("52660667"))
	self.m_msgLabel:setColor(cc.c3b(96,49,0))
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

function TerritoryFamousCityNamedView:getGuideNode( key )
	if (key == "ChangName_1" and self.m_bg) then
		self.m_guideKey = key
		tolua.cast(self.m_editBox, "cc.Layer"):setTouchEnabled(false)
		return self.m_bg
	end
end

return TerritoryFamousCityNamedView