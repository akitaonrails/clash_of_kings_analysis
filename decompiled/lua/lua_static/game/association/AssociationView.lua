local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"
local MAX_CHAR_LEN  = 32

local PHONENUMBER = 1
local EMAILADDRESS = 2

local GETPHONECODE = 1
local CHECKCODE = 2
local SENDEMAILCODE = 3

local AssociationView = class("AssociationView",
	function()
		return PopupBaseView:create()  
	end
)
AssociationView.__index = AssociationView

local associationManager = require("game.association.AssociationManager") 

function AssociationView:create(_type, callback)
	local view = AssociationView.new()
	if (view:initView(_type, callback)) then
		return view
	end
end

function AssociationView:initView(_type, callback)
	if (self:init(true, 0)) then

		self:setHDPanelFlag(true)
		self.type = _type
		self.callback = callback
		self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()

		local ccbUri = "AssociationView.ccbi"
		local proxy = cc.CCBProxy:create()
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

	  	if self.ipadLike then 
	  		node:setPositionY(node:getPositionY() - 250)
	  		node:setAnchorPoint(ccp(0.5, 0.5))
	  		node:setScale(1.8) 
	  	end

	  	--if true then
		if (associationManager.isRewardShow()) then
			local cost = associationManager.getRewardCost(self.type)

			if (self.type == PHONENUMBER) then
				local limit = associationManager.getPhoneBindLimit()
				local rewardStr = getLang("114088") .. "\n\n" .. getLang("114089", tostring(limit))
				self.m_reward1Label:setString(rewardStr)
				self.m_rewardLabel:setString(getLang("114091", tostring(cost)))
			else
				local limit = associationManager.getMailBindLimit()
				local rewardStr = getLang("114066") .. "\n\n" .. getLang("114067", tostring(limit), tostring(limit))
				self.m_reward1Label:setString(rewardStr)
				self.m_rewardLabel:setString(getLang("114092", tostring(cost)))
			end
		else
			self.m_rewardLabel:setVisible(false)
			self.m_reward1Label:setVisible(false)
			self.m_middleNode1:setVisible(false)
			self.m_middleNode2:setVisible(false)
			self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() + 204)
			self.m_contentNode:setPositionY(self.m_contentNode:getPositionY() + 70)

			local bgSize = self.m_bg:getContentSize()
			self.m_bg:setContentSize(CCSizeMake(bgSize.width, bgSize.height - 204))
		end

		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("114052"))
		CCCommonUtilsForLua:setButtonTitle(self.m_getBtn, getLang("114045"))

		local editSize = self.m_editNode:getContentSize()
		self.m_editBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 20)
		self.m_editBox:call("setAddH", 5)
		self.m_editBox:call("setMaxChars", MAX_CHAR_LEN) 
		self.m_editBox:call("setLineNumber", 1)
		self.m_editBox:call("setFontColor", ccBLACK)	
		self.m_editBox:call("setSwallowsTouches", true)
		self.m_editBox:call("setMoveFlag", true)
		self.m_editBox:call("setcalCharLen", true)
		self.m_editBox:call("setOnlySingleLine", true)
		tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
		tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
		self.m_editNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

		local editSize = self.m_editCodeNode:getContentSize()
		self.m_editCodeBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 20)
		self.m_editCodeBox:call("setAddH", 5)
		self.m_editCodeBox:call("setMaxChars", MAX_CHAR_LEN) 
		self.m_editCodeBox:call("setLineNumber", 1)
		self.m_editCodeBox:call("setFontColor", ccBLACK)	
		self.m_editCodeBox:call("setSwallowsTouches", true)
		self.m_editCodeBox:call("setMoveFlag", true)
		self.m_editCodeBox:call("setcalCharLen", true)
		self.m_editCodeBox:call("setOnlySingleLine", true)
		self.m_editCodeBox:call("setPlaceHolder", getLang("114056"))
		tolua.cast(self.m_editCodeBox, "cc.Node"):setPosition(ccp(0, 0))
		tolua.cast(self.m_editCodeBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
		self.m_editCodeNode:addChild(tolua.cast(self.m_editCodeBox, "cc.Node"))

		local bindInfo = ""
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

		if (self.type == PHONENUMBER) then
			self.m_info1Label:setString(getLang("114043"))
			self.m_info2Label:setString(getLang("114044"))
			self.m_nameLabel:setString(getLang("114040"))
			self.m_descLabel:setString(getLang("114065"))
		
			tolua.cast(self.m_editBox, "InputFieldMultiLine"):call("setPlaceHolder", getLang("114055"))
			
			bindInfo = playerInfo:getProperty("associationPhone")
		elseif (self.type == EMAILADDRESS) then
			self.m_info1Label:setString(getLang("114050"))
			self.m_info2Label:setString(getLang("114044"))
			self.m_nameLabel:setString(getLang("114041"))
			self.m_descLabel:setString(getLang("114065"))

			tolua.cast(self.m_editBox, "InputFieldMultiLine"):call("setPlaceHolder", getLang("114057"))

			bindInfo = playerInfo:getProperty("associationEmail")
		end

		MyPrint("bindInfo", bindInfo)
		if (bindInfo ~= "") then self:showBindInfo(bindInfo) end

		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
			-- print("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

		return true
	end

	return false
end

function AssociationView:showBindInfo(bindInfo)
	local len = string.len(bindInfo)

	if (len > 6) then
		local starsNum = len - 6
		local t = {}
		for i = 1, starsNum do t[#t + 1] = "*" end
		local stars = table.concat(t, "")
		bindInfo = string.sub(bindInfo, 1, 3) .. stars .. string.sub(bindInfo, len - 2, len)
	else
		local t = {}
		for i = 1, len do t[#t + 1] = "*" end
		bindInfo = table.concat(t, "")
	end

	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	self.m_editCodeBox = tolua.cast(self.m_editCodeBox, "InputFieldMultiLine")

	self.m_editBox:call("setPlaceHolder", bindInfo)
	self.m_editBox:call("setEnabled", false)
	if self.m_editCodeBox then self.m_editCodeBox:call("setEnabled", false) end
	self.m_okBtn:setEnabled(false)
	self.m_getBtn:setEnabled(false)
end

function AssociationView:onEnter()
	self.open = true
	local function callback1(pObj) self:onInputFieldCloseEvent(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
end

function AssociationView:onExit()
	self.open = false
	CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
	if self.entry then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry) end
	if self.callback then self.callback() end
end

function AssociationView:onCleanup()
	--self = nil
end

function AssociationView:onTouchBegan(x, y)
	return true
end

function AssociationView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_bg, x, y)) then self:call("closeSelf") end
end

function AssociationView:onInputFieldCloseEvent(pObj)
	--local str = self.m_editBox:call("getText")
	--CCCommonUtilsForLua:call("flyHint", "", "", "AssociationView:onInputFieldCloseEvent" .. "	" .. str)
end

function AssociationView:update(dt)
	self.timer = self.timer - 1
	if (self.timer == 0) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
		self.m_getBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.m_getBtn, getLang("114045"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.m_getBtn, getLang("114048", tostring(self.timer)))	
	end
end

function AssociationView:onOkBtnClick()
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	self.m_editCodeBox = tolua.cast(self.m_editCodeBox, "InputFieldMultiLine")

	local str = self.m_editBox:call("getText")
	local ok = false
	if (self.type == PHONENUMBER) then
		ok = self:isRightNumber(str)
	elseif (self.type == EMAILADDRESS) then
		ok = self:isRightEmail(str)
	end

	local code = self.m_editCodeBox:call("getText")
	if (code == "") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("114060"))
		return
	end

	if (ok) then
	 	self.m_waitAssoInterface = GameController:call("showWaitInterface1", self.m_okBtn, 64, 0)

	 	local function errorCallback()
			if self.open then self:resetOkBtn() end
		end
	 	
	 	if (self.type == PHONENUMBER) then
	 		local function callback(params) 
	 			if self.open then self:onAssoRecieve(params) end
	 		end
	 		local cmd = require("game.command.AssociateCmd").create(CHECKCODE, str, code, nil, callback, PHONENUMBER, errorCallback)
			cmd:send()

		elseif (self.type == EMAILADDRESS) then
			local function callback(params) 
				if self.open then self:onAssoRecieve(params) end
			end
			local cmd = require("game.command.AssociateCmd").create(CHECKCODE, str, code, nil, callback, EMAILADDRESS, errorCallback)
			cmd:send()
		end
	else
	 	if (self.type == PHONENUMBER) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("114072"))
		elseif (self.type == EMAILADDRESS) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("114073"))
		end
	end

	self.m_editBox:call("closeIME")
	self.m_editCodeBox:call("closeIME")
end

function AssociationView:resetGetBtn()
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self.m_getBtn:setEnabled(true)
end

function AssociationView:resetOkBtn()
	if (self.m_waitAssoInterface) then
		self.m_waitAssoInterface:call("remove")
		self.m_waitAssoInterface = nil
	end
	self.m_okBtn:setEnabled(true)
end

function AssociationView:onAssoRecieve(params)
	MyPrint("AssociationView:onAssoRecieve", params)
	if (self == nil) then return end
	if (self.m_waitAssoInterface) then
		self.m_waitAssoInterface:call("remove")
		self.m_waitAssoInterface = nil
	end

	self:call("closeSelf")
end

function AssociationView:onGetBtnClick()
	MyPrint("AssociationView:onGetBtnClick")

	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	self.m_editCodeBox = tolua.cast(self.m_editCodeBox, "InputFieldMultiLine")

	local str = self.m_editBox:call("getText")
	local ok = false
	if (self.type == PHONENUMBER) then
		ok = self:isRightNumber(str)
	elseif (self.type == EMAILADDRESS) then
		ok = self:isRightEmail(str)
	end

	if (ok) then
		if (associationManager.isCodeOutdata(str) == false) then 
			self:showCodeCd(str)
			return
		end

		self.m_waitInterface = GameController:call("showWaitInterface1", self.m_getBtn, 64, 0)

		local function errorCallback()
			if self.open then self:resetGetBtn() end
		end

		if (self.type == PHONENUMBER) then
			local function callback() 
				if self.open then self:showCodeCd(str) end
			end
			local cmd = require("game.command.AssociateCmd").create(GETPHONECODE, str, nil, nil, callback, nil, errorCallback)
			cmd:send()
		elseif (self.type == EMAILADDRESS) then
			local function callback() 
				if self.open then self:showCodeCd(str) end
			end
			local cmd = require("game.command.AssociateCmd").create(SENDEMAILCODE, nil, nil, str, callback, nil, errorCallback)
			cmd:send()
		end
	else
		if (self.type == PHONENUMBER) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("114072"))
		elseif (self.type == EMAILADDRESS) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("114073"))
		end
	end

	self.m_editBox:call("closeIME")
	self.m_editCodeBox:call("closeIME")
end

function AssociationView:showCodeCd(str)
	if (self == nil) then return end
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	self.timer = associationManager.getAssociationMap(str) - math.floor(GlobalData:call("getTimeStamp"))
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	self.m_getBtn:setEnabled(false)
end

function AssociationView:isRightEmail(str)  
    if string.len(str or "") < 6 then return false end  
    local b,e = string.find(str or "", '@')  
    local bstr = ""  
    local estr = ""  
    if b then  
    	bstr = string.sub(str, 1, b - 1)  
    	estr = string.sub(str, e + 1, -1)  
    else  
    	return false  
    end  
  
    -- check the string before '@'  
    local p1, p2 = string.find(bstr, "[%w_.]+")  
    if (p1 ~= 1) or (p2 ~= string.len(bstr)) then return false end  
  
    -- check the string after '@'  
    if string.find(estr, "^[%.]+") then return false end  
    if string.find(estr, "%.[%.]+") then return false end  
    if string.find(estr, "@") then return false end  
    if string.find(estr, "[%.]+$") then return false end  
  
    local _, count = string.gsub(estr, "%.", "")  
    if (count < 1 ) or (count > 3) then  
    	return false  
    end  
  
    return true  
end   

function AssociationView:isRightNumber(str)
    return string.match(str, "%d+") == str
end

return AssociationView