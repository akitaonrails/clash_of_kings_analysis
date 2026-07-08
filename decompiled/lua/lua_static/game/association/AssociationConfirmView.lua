-- 订阅相关确认
local AssociationConfirmView = class("AssociationConfirmView",
	function()
		return PopupBaseView:create()
	end
)

function AssociationConfirmView:create(params)
	local view = AssociationConfirmView.new()
	Drequire("game.association.AssociationConfirmView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function AssociationConfirmView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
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

	self.ancCtrl = require("game.association.AssociationNewController").getInstance()
	self:setView(params)
	
	return true
end

function AssociationConfirmView:setView(params)
	self.params = params
	self.ui.m_node1:setVisible(self.params.type == 1)  -- 输入绑定邮箱
	self.ui.m_node2:setVisible(self.params.type == 2)  -- 输入邮箱验证码
	self.ui.m_node3:setVisible(self.params.type == 3)  -- 输入绑定手机
    
	self.m_editBox1 = self.ancCtrl:initEditBox(self.ui.m_editNode1, 2)
	self.m_editBox2 = self.ancCtrl:initEditBox(self.ui.m_editNode2, 1)
	self.m_editBox3 = self.ancCtrl:initEditBox(self.ui.m_editNode3, 1)
	self.leftTime = 0
	self.phoneZone = ""
	self.mailCode = ""
end

function AssociationConfirmView:setChoosePhoneZone(dict)
	local tbl = dictToLuaTable(dict)
	self.phoneZone = tbl.ph or ""
	self.ui.m_lblDes4:setString(self.phoneZone)
end

function AssociationConfirmView:onEnter( )
	registerScriptObserver(self, self.onClickChooseTelBtn, "MsgHideChoosePhoneNode")
	registerScriptObserver(self, self.setChoosePhoneZone, "MsgChoosePhoneZoonCell")
	registerScriptObserver(self, self.startCd, "MsgAssociationSendCodeCommand")
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function AssociationConfirmView:onExit( )
	unregisterScriptObserver(self, "MsgHideChoosePhoneNode")
	unregisterScriptObserver(self, "MsgChoosePhoneZoonCell")
	unregisterScriptObserver(self, "MsgAssociationSendCodeCommand")
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function AssociationConfirmView:startCd(params)
	self:setView(self.tempParams)
	local tbl = dictToLuaTable(params)
	self.leftTime = tonumber(tbl.sendOutTime) or 30
	self.mailCode = tbl.code or ""
	self:updateTime(1)
end

function AssociationConfirmView:updateTime(t)
	if self.leftTime > 0 then
		self.ui.m_lblDes2_2:setString(self.leftTime)
	else
		self.ui.m_lblDes2_2:setString("")
	end
	self.leftTime = self.leftTime - 1
end

function AssociationConfirmView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AssociationConfirmView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AssociationConfirmView:onCloseButtonClick()
	self:call("closeSelf")
end

function AssociationConfirmView:onClickCancel1()
	self:call("closeSelf")
end

function AssociationConfirmView:onClickNext1()
	if self.m_editBox1 and self.m_editBox1:getText() ~= "" then
		local params = {email=self.m_editBox1:getText(), type=2}
		self.ancCtrl:requestSendCode(params)
		self.tempParams = params
	end
end

function AssociationConfirmView:onClickCancel2()
	self:call("closeSelf")
end

function AssociationConfirmView:onClickNext2()
	if self.m_editBox2 and self.m_editBox2:getText() ~= "" then
		if self.m_editBox2:getText() ~= self.mailCode and self.mailCode ~= "" then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201331"))
		else
			local function confirmFunc()
				self.ancCtrl:requestUnBindMail({code=self.m_editBox2:getText(), email=self.params.email})
				self:call("closeSelf")
			end
			local function cancelFunc()
				self:call("closeSelf")
			end
			local dia = YesNoDialog:show(getLang("9201358"), confirmFunc, nil, nil, cancelFunc)
			dia:call("showCancelButton")
		end
	end
end

function AssociationConfirmView:onClickNext3()
	if self.m_editBox3 and self.m_editBox3:getText() ~= "" then
		self.ancCtrl:requestBindPhone({phone=self.phoneZone .. self.m_editBox3:getText()})
		self:call("closeSelf")
	end
end

function AssociationConfirmView:onClickChooseTelBtn()
	self.ui.m_nodePhoneChoose:setVisible(not self.ui.m_nodePhoneChoose:isVisible())
	if self.ui.m_nodePhoneChoose:isVisible() == true then
		if self.ui.m_nodePhoneChoose:getChildByTag(20200611) == nil then
			local phNode = Drequire("game.association.AssociationChoosePhoneZoneNode"):create(cc.size(120,120))
			self.ui.m_nodePhoneChoose:addChild(phNode)
			phNode:setTag(20200611)
		end
	end
end

return AssociationConfirmView