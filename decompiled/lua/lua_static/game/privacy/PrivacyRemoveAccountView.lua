local PrivacyRemoveAccountView = class("PrivacyRemoveAccountView", PopupBaseView)

function PrivacyRemoveAccountView:create()
    local view = PrivacyRemoveAccountView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"PrivacyRemoveAccountView.ccbi", 0,nil,true,{
		"onClickClose", "onRemoveClick", "onCancelClick"}
	)
    view:initView()
    return view
end

function PrivacyRemoveAccountView:initView()
	-- LuaCmdController.getInstance().data = {}
	registerTouchHandler(self)
end

function PrivacyRemoveAccountView:setTipsInfo()
	local height = 0
	if isIOS() and self.m_info.isSubscription == "1" then
		self.ui.m_subUrl:setVisible(true)
		self.iosTipUrl = "https://apple.co/2Th4vqI"
		self.ui.m_subUrl:setString(self.iosTipUrl)
		local line = cc.LayerColor:create(cc.c4b(53, 101, 218, 255))
		local urlSize = self.ui.m_subUrl:getContentSize()
		line:setContentSize(cc.size(urlSize.width+4, 1))
		self.ui.m_subUrl:addChild(line)
		height = height + 25
		self.ui.m_urlTouchNode:setContentSize(cc.size(urlSize.width + 10, 30))

		self.ui.m_subTips:setVisible(true)
		self.ui.m_subTips:setString(getLang("52247504"))
		self.ui.m_subTips:setPosition(cc.p(320, height))
		local size = self.ui.m_subTips:getContentSize()
		height = height + size.height + 5
	else
		self.ui.m_subTips:setVisible(false)
		self.ui.m_subUrl:setVisible(false)
	end
	self.ui.m_removeAccountTip:setString(getLang("52247505"))
	self.ui.m_removeAccountTip:setPosition(cc.p(320, height))
	local size = self.ui.m_removeAccountTip:getContentSize()
	height = height + size.height + 5

	if self.m_info.isSubmitDeleteApplication == "0" then
		self.ui.m_infoTips:setVisible(true)
		self.ui.m_infoTips:setString(getLang("52247483"))
		self.ui.m_infoTips:setPosition(cc.p(320, height))
		local size = self.ui.m_infoTips:getContentSize()
		height = height + size.height + 10
		self.ui.m_tipLblNode:setPositionY(self:getContentSize().height - height - 115)

		local tipsSize = self.ui.m_infoTips:getContentSize()
		local listSize = self.ui.m_listContainer:getContentSize()
		local newSize = cc.size(listSize.width, listSize.height - height)
		self.ui.m_listContainer:setContentSize(newSize)

		self:refreshViewInputView()
	else
		self.ui.m_infoTips:setVisible(false)
		self.ui.m_tipLblNode:setPositionY(self:getContentSize().height - height - 115)
		self:refreshTipsView()
	end
end

function PrivacyRemoveAccountView:onEnter()
	self:setTitleName(getLang("52247482"))
	self:getDataInfo()
end

function PrivacyRemoveAccountView:onExit()
	-- dump("PrivacyRemoveAccountView:onExit")
end

function PrivacyRemoveAccountView:getDataInfo()
	utils.requestServer('deleteUser.data', 
		nil, 
		nil, function ( tbl )
			if self.onGetDataBack then
				self:onGetDataBack(tbl)
			end
		end )
end

function PrivacyRemoveAccountView:onGetDataBack(tbl)
	-- dump(tbl, "PrivacyRemoveAccountView:onGetDataBack is:")

	self.m_info = {}
	self.m_info.isSubmitDeleteApplication = tbl.isSubmitDeleteApplication
	self.m_info.bindAppleId = tbl.bindAppleId
	self.m_info.isSubscription = tbl.isSubscription
	self.m_info.status = tonumber(tbl.status or 0)
	self.m_info.remarks = tbl.remarks
	self.m_info.continuedTime = tonumber(tbl.continuedTime)
	self.m_info.endTime = tonumber(tbl.endTime or 0) / 1000

	self:setTipsInfo()
	if tbl.isSubmitDeleteApplication == "0" then
		self:refreshViewInputView()
	else
		self:refreshTipsView()
	end
end

function PrivacyRemoveAccountView:refreshTipsView()
	self.ui.m_tipNode:setVisible(true)
	self.ui.m_listContainer:setVisible(false)
	self.ui.m_listContainer:removeAllChildren()
	local state = self.m_info.status
	self.ui.m_stateRemainder:stopAllActions()
	self.ui.m_btnCancel:setVisible(true)
	-- state = 2
	if state == 0 then
		-- 审核中
		self.ui.m_stateLbl:setString(getLang("52247494"))
		self.ui.m_stateTip:setString(getLang("52247497"))
		self.ui.m_stateLbl:setColor(cc.c3b(240, 236, 9))

		self.ui.m_stateRemainder:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, getLang("52247498"))
		utils.attachCDForLabel( self.ui.m_stateRemainder, self.m_info.endTime,nil,nil,nil,'182078' )
	elseif state == 1 then
		-- 审核失败
		self.ui.m_stateLbl:setString(getLang("52247496"))
		self.ui.m_stateLbl:setColor(cc.c3b(255, 0, 0))
		self.ui.m_stateTip:setString(getLang(self.m_info.remarks))
		self.ui.m_stateRemainder:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, getLang("114049"))
	elseif state == 2 then
		local curTime = getTimeStamp()    
		self.ui.m_stateLbl:setString(getLang("52247495") )
		self.ui.m_stateLbl:setColor(cc.c3b(48, 228, 28))
    	if curTime < self.m_info.endTime then
			-- 冷静期中
			self.ui.m_stateTip:setString(getLang("52247497"))
			-- self.ui.m_stateLbl:setColor(cc.c3b(48, 228, 28))
			self.ui.m_stateRemainder:setVisible(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, getLang("52247498"))
			utils.attachCDForLabel( self.ui.m_stateRemainder, self.m_info.endTime,nil,nil,nil,'182078' )
		else
			-- 删号中
			self.ui.m_stateTip:setString(getLang("52247503"))
			self.ui.m_stateRemainder:setVisible(false)
			self.ui.m_btnCancel:setVisible(false)
		end
	end
end


function PrivacyRemoveAccountView:refreshViewInputView()
	self.ui.m_tipNode:setVisible(false)
	self.ui.m_listContainer:setVisible(true)
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listContainer:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
	scrollView:setContentOffset(CCPoint(0,-300))
	scrollView:setSwallowsTouches(false)
    self.ui.m_listContainer:addChild(scrollView)
    self.m_scrollView = scrollView

    local  proxy = cc.CCBProxy:create()
	local nodeccb = CCBReaderLoad("PrivacyRemoveAccountContent.ccbi", proxy, self.ui)
	local nodeccbSize = nodeccb:getContentSize()
	-- dump(nodeccb, "nodeccb size is:")
	-- nodeccb:setPositionY(800)
	scrollView:setContentSize(nodeccbSize)
	scrollView:addChild(nodeccb)
	if nodeccbSize.height > viewSize.height then
		scrollView:setContentOffset(cc.p(0, viewSize.height - nodeccbSize.height))
	else
		scrollView:setContentOffset(cc.p(0, viewSize.height - nodeccbSize.height))
		scrollView:setTouchEnabled(fasle)
	end

	self.ui.m_redalert1:setString("*")
	self.ui.m_redalert2:setString("*")
	self.ui.m_redalert3:setString("*")
	self.ui.m_redalert4:setString("*")

	self.ui.m_nameTitle:setString(getLang("105046"))
	self.ui.m_serverTitle:setString(getLang("105047"))
	self.ui.m_pointTitle:setString(getLang("108534"))
	self.ui.m_regTimeTitle:setString(getLang("52247484"))
	self.ui.m_regAreaTitle:setString(getLang("52247485"))
	self.ui.m_loginTimeTitle:setString(getLang("52247486"))
	self.ui.m_loginAreaTitle:setString(getLang("52247487"))
	self.ui.m_chargeTimeTitle1:setString(getLang("52247488"))
	self.ui.m_chargeOrderTitle1:setString(getLang("52247489"))
	self.ui.m_chargeTimeTitle2:setString(getLang("52247490"))
	self.ui.m_chargeOrderTitle2:setString(getLang("52247491"))
	self.ui.m_chargeTimeTitle3:setString(getLang("52247492"))
	self.ui.m_chargeOrderTitle3:setString(getLang("52247493"))

	local function editCBWithBox (strEventName,pSender, _editBox)
        if tostring(pSender) == "return" then
			for _key, _edit in pairs(self.inputTbl) do
				if _editBox == _edit then
					local text = _edit:getText()
					dump(text, _key.." text is:")
					self.m_tblInfo[_key] = text
					break
				end
			end
        end
    end

	local function createInputMode(baseNode)
		local _editSize = baseNode:getContentSize()
		local editpic = CCLoadSprite:call("createScale9Sprite", "world_title_3.png")
		local editBox = CCEditBox:create(_editSize, editpic)
		editBox:setFontColor(cc.c3b(255, 255, 255))
		editBox:setPlaceholderFontColor(cc.c3b(200, 200, 200))
		editBox:setMaxLength(400)
		editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
		editBox:setPosition(ccp(_editSize.width/2, _editSize.height/2))
		baseNode:addChild(editBox)
		local function _editCB(strEventName, pSender)
			editCBWithBox(strEventName, pSender, editBox)
		end
		editBox:registerScriptEditBoxHandler(_editCB)
		return editBox
	end
	self.inputTbl = {
		-- regTime = "",		 --注册日期
		-- regCountry = "",		 -- 注册国家
		-- lastLoginTime = "",		 -- 账号的最后登录日期
		-- loginArea = "",		 --常用登陆地（1-2个）
		-- orderInfoId1 = "",		 --充值订单1的订单号
		-- orderInfoTime1 = "",		 --充值订单1的充值时间
		-- orderInfoId2 = "",		 --充值订单2的订单号
		-- orderInfoTime2 = "",		 --充值订单2的充值时间
		-- orderInfoId3 = "",		 --充值订单3的订单号
		-- orderInfoTime3 = "",		 --充值订单3的充值时间
	}
	local timeEg = "2022-06-01"
	-- 注册时间。
	local regTimeInput = createInputMode(self.ui.m_regTimeNode)
	regTimeInput:setPlaceHolder(timeEg)
	self.inputTbl.regTime = regTimeInput

	local areaEg = "US-"..getLang("US")
	-- 注册地
	local regAreaInput = createInputMode(self.ui.m_regAreaNode)
	regAreaInput:setPlaceHolder(areaEg)
	self.inputTbl.regCountry = regAreaInput
	-- 账号的最后登录日期
	local lastLoginTime = createInputMode(self.ui.m_loginTimeNode)
	lastLoginTime:setPlaceHolder(timeEg)
	self.inputTbl.lastLoginTime = lastLoginTime
	-- 常用登陆地（1-2个）
	local loginArea = createInputMode(self.ui.m_loginAreaNode)
	loginArea:setPlaceHolder(areaEg)
	self.inputTbl.loginArea = loginArea

	-- 充值订单1的订单号和时间
	local orderInfoId1 = createInputMode(self.ui.m_chargeOrderNode1)
	orderInfoId1:setPlaceHolder("")
	self.inputTbl.orderInfoId1 = orderInfoId1
	local orderInfoTime1 = createInputMode(self.ui.m_chargeTimeNode1)
	orderInfoTime1:setPlaceHolder(timeEg)
	self.inputTbl.orderInfoTime1 = orderInfoTime1

	-- 充值订单2的订单号和时间
	local orderInfoId2 = createInputMode(self.ui.m_chargeOrderNode2)
	orderInfoId2:setPlaceHolder("")
	self.inputTbl.orderInfoId2 = orderInfoId2
	local orderInfoTime2 = createInputMode(self.ui.m_chargeTimeNode2)
	orderInfoTime2:setPlaceHolder(timeEg)
	self.inputTbl.orderInfoTime2 = orderInfoTime2

	-- 充值订单3的订单号和时间
	local orderInfoId3 = createInputMode(self.ui.m_chargeOrderNode3)
	orderInfoId3:setPlaceHolder("")
	self.inputTbl.orderInfoId3 = orderInfoId3
	local orderInfoTime3 = createInputMode(self.ui.m_chargeTimeNode3)
	orderInfoTime3:setPlaceHolder(timeEg)
	self.inputTbl.orderInfoTime3 = orderInfoTime3

	local playerInfo = GlobalData:call("getPlayerInfo")
	local userName = playerInfo:getProperty("name")
	self.ui.m_nameTxt:setString(userName)
	local serverId = tostring(playerInfo:getProperty("selfServerId"))
	self.ui.m_serverTxt:setString(serverId)
	local point = WorldController:call("getInstance"):getProperty("selfPoint")
	local PointStr = getLang("113104", tostring(point.x), tostring(point.y))
	self.ui.m_pointTxt:setString(PointStr)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCommit, getLang("101274"))

	local tblInfo = {
		uId = "",		 --角色uid
		uName = "",		 --角色名
		serverId = "",		 --王国
		point = "",		 --坐标
		regTime = "",		 --注册日期
		regCountry = "",		 -- 注册国家
		lastLoginTime = "",		 -- 账号的最后登录日期
		loginArea = "",		 --常用登陆地（1-2个）
		orderInfoId1 = "",		 --充值订单1的订单号
		orderInfoTime1 = "",		 --充值订单1的充值时间
		orderInfoId2 = "",		 --充值订单2的订单号
		orderInfoTime2 = "",		 --充值订单2的充值时间
		orderInfoId3 = "",		 --充值订单3的订单号
		orderInfoTime3 = "",		 --充值订单3的充值时间
	}

	tblInfo.uId = GlobalDataCtr.getUuid()
	tblInfo.uName = userName
	tblInfo.serverId = serverId
	tblInfo.point = PointStr
	self.m_tblInfo = tblInfo
	-- local json = require("CommonLib.dkjson")
	-- local attachmentId = json.encode(tblInfo)
	-- dump("attachmentId is: "..tostring(attachmentId))
end


function PrivacyRemoveAccountView:onTouchBegan( x, y )
	if self.ui.m_subUrl:isVisible() and touchInside(self.ui.m_urlTouchNode, x, y) then
		self.touchType = 1
		return true
	end
	self.touchType = nil
end

function PrivacyRemoveAccountView:onTouchEnded( x, y )
	if self.touchType == 1 and touchInside(self.ui.m_urlTouchNode, x, y) then
		local url = self.iosTipUrl
		GameController:call("goTurntoUrl", url)
	end
end

function PrivacyRemoveAccountView:removeAccount()
	local json = require("CommonLib.dkjson")
	local _content = json.encode(self.m_tblInfo)

	utils.requestServer('deleteUser.submit', 
		{{"content",CCString:create(_content)}},
		nil, function ( tbl )
				GlobalData:call("shared"):setProperty("isSubmitDeleteApplication", true)
				self:getDataInfo()
		end )
end

function PrivacyRemoveAccountView:onRemoveClick()
	if self.m_tblInfo.regTime == "" 
		or self.m_tblInfo.regCountry == "" 
		or self.m_tblInfo.lastLoginTime == "" 
		or self.m_tblInfo.loginArea == "" 
		then
			LuaController:flyHint("", "", getLang("52247508"))
			return
	end

	local function confirm() self:removeAccount() end
    YesNoDialog:call("showYesNoFun", getLang("52247507"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function PrivacyRemoveAccountView:onCancelClick()
	local beExit = true
	utils.requestServer('deleteUser.revoke', 
		nil,
		nil, function ( tbl )
				GlobalData:call("shared"):setProperty("isSubmitDeleteApplication", false)
				-- if beExit == false then
				-- 	self:getDataInfo()
				-- end
		end )

	if beExit then
		PopupViewController:call("goBackPopupView")	-- body
	end
end


return PrivacyRemoveAccountView

