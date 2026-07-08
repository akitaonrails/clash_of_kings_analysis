local DeviceAccount_v2_View = class("DeviceAccount_v2_View",
	function()
		return PopupBaseView:create() 
	end
)
DeviceAccount_v2_View.__index = DeviceAccount_v2_View

function DeviceAccount_v2_View:create()
    local view = DeviceAccount_v2_View.new()
    Drequire("game.deviceAccount.DeviceAccount_v2_View_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function DeviceAccount_v2_View:initView()
	self:setTitleName(getLang("149500"))
	-- self:setContentSize()
	local size = self:getContentSize()
	-- dump("size width:"..size.width.." height:"..size.height)
	self:registerTouchFuncs()
	local isGreenServer = GlobalDataCtr.checkIsGreenServer()
	self.selectType = 1	
	self.ui.m_newGameNode:setVisible(false)	
	self.ui.m_tipsLabel:setString(getLang("9711913"))--9711913=当前服未查询到设备账号
	local listSize = self.ui.m_bottomNode:getContentSize()
	self.gmFlag = PlayerInfoController:getGmFlag()
	self.m_canGoToGreenFlag = GlobalData:call("shared"):getProperty("m_canGoToGreenFlag")
	--FIXME: 对gm1账号开放测试
	if self.gmFlag == 1 or self.m_canGoToGreenFlag or CCCommonUtilsForLua:isFunOpenByKey("old_version212_button") then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_normalBtn, getLang("9711914"))--9711914=正式服设备账号
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_greenBtn,getLang("9711915"))--9711915=怀旧服设备账号
		self.ui.m_normalBtn:setEnabled(not isGreenServer)	
		self.ui.m_greenBtn:setEnabled(isGreenServer)
		self.selectType = isGreenServer and 1 or 2
		self.ui.m_newGameNode:setVisible(true)
		self.ui.m_pTableView1:setViewSize(cc.size(listSize.width,listSize.height - 130))
		self.ui.m_pTableView1:setPositionY(130)
	else
		self.ui.m_toggleNode:setVisible(false)		
		self.ui.m_pTableView1:setViewSize(cc.size(listSize.width,listSize.height + 85))		
	end
	return true
end

function DeviceAccount_v2_View:onEnter()
	-- UIComponent:call("showPopupView", 1)
	CCCommonUtilsForLua:call("requestDeviceAccount")
	registerScriptObserver(self, self.getDataBack, "device_userlist")
end

function DeviceAccount_v2_View:onExit()
	unregisterScriptObserver(self, "device_userlist")
end

function DeviceAccount_v2_View:onTouchBegan(x, y)
	return true
end

function DeviceAccount_v2_View:onTouchMoved(x, y)
end

function DeviceAccount_v2_View:onTouchEnded(x, y)
end

function DeviceAccount_v2_View:getDataBack(ref)
	if not ref then
		return
	end

	local tbl = arrayToLuaTable(ref)
	-- dump(tbl, "hxq DeviceAccount_v2_View:getDataBack")
	if type(tbl) ~= "table" then
		return
	end
	self.m_data = tbl
	if self.gmFlag == 1 or self.m_canGoToGreenFlag or CCCommonUtilsForLua:isFunOpenByKey("old_version212_button") then
		self:refreshTable()
	else
		self.ui:setTableViewDataSource("m_pTableView1", tbl)		
	end
end


--@description:根据分类刷新列表 
--@param : nil
--@return: nil
function DeviceAccount_v2_View:refreshTable()
	local tblData = {}
	for k,v in pairs(self.m_data or {}) do
		local greenServer = atoi(v.greenServer)
		if self.selectType == 1 then
			if greenServer == 0 then
				table.insert( tblData, v )
			end
		else
			if greenServer == 1 then
				table.insert( tblData, v )
			end
		end
	end
	self.ui:setTableViewDataSource("m_pTableView1", tblData)	
	if #tblData == 0 and (self.gmFlag == 1 or self.m_canGoToGreenFlag or CCCommonUtilsForLua:isFunOpenByKey("old_version212_button")) then
		self.ui.m_tipsLabel:setVisible(true)
	else
		self.ui.m_tipsLabel:setVisible(false)
	end
end

--点击正式服
function DeviceAccount_v2_View:onClickNormalBtn()
	self.selectType = 1
	self:refreshTable() 
	self.ui.m_normalBtn:setEnabled(false)	
	self.ui.m_greenBtn:setEnabled(true)
end

--点击怀旧服
function DeviceAccount_v2_View:onClickGreenBtn()
	self.selectType = 2
	self:refreshTable()
	self.ui.m_normalBtn:setEnabled(true)	
	self.ui.m_greenBtn:setEnabled(false)
end

--@description:点击开始新游戏
--@param : nil
--@return: nil
function DeviceAccount_v2_View:onClickNewGame()	
	if not self:checkCanNewAccount() then
		return
	end
	self.SERCER_TYPE = 0
	local isAccountBind = GlobalDataCtr.isAccountBind()
	--已绑定
	if isAccountBind then				
		if not CCCommonUtilsForLua:isFunOpenByKey("select_new_kingdom") then
			self.SERCER_TYPE = 1
			--9711926=确认在怀旧服开始一个新的游戏数据？（当前游戏数据已绑定，可通过切换账号功能找回）
			--9711927=确认在正式服开始一个新的游戏数据？（当前游戏数据已绑定，可通过切换账号功能找回）
			local dialogId = self.selectType == 1 and "9711927" or "9711926"			
			local dia = YesNoDialog:call("show",getLang(dialogId),cc.CallFunc:create(function() self:onStartNewAccount() end))
			dia:call("showCancelButton")
			return
		else
			self:onStartNewAccount()
			return
		end
	else
		--未绑定且是正式玩家
		local startNewGameFlag = GlobalData:call("shared"):getProperty("startNewGameFlag")--未绑定账号不能开始新游戏开关，1不能，0能
		local gmFlag = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gmFlag")
		local payTotalDollar = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("payTotalDollar")--是否已付费
		 if CCCommonUtilsForLua:isFunOpenByKey("user_paid_level") then
			payTotalDollar = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("userPaidLevel")
		 end
		if (startNewGameFlag == 1 or payTotalDollar > 0) and gmFlag ~= 1 then			
			--跳转绑定界面
			local function confirm()
				self:call("closeSelf")
				local dict1 = CCDictionary:create()
				dict1:setObject(CCString:create("SetAccountNextView"), "name")
				dict1:setObject(CCString:create("1"), "type")
		 		LuaController:call("openPopViewInLua", dict1)
			end
			--关闭界面
			local function noFunCall()
				-- self:call("closeSelf")
			end
			--E100180=为了您的账户安全，您需要将当前账号绑定后才能开始新游戏。开始新游戏之后，您可通过切换账号功能找回当前账号
			local dia = YesNoDialog:call("show",getLang("E100180"),cc.CallFunc:create(confirm),0,false,cc.CallFunc:create(noFunCall))
			dia:call("showCancelButton")
			return
		else
			--gm号或者未绑定账号可以开始新游戏
			if not CCCommonUtilsForLua:isFunOpenByKey("select_new_kingdom") then
				self.SERCER_TYPE = 1
			end			
			local wardId = isIOS() and "113904" or "105265"
			local dia = YesNoDialog:call("show",getLang(wardId),cc.CallFunc:create(function()
				self:onStartNewAccount()
			end))
			dia:call("showCancelButton")
			return		
		end

	end	
end

--@description:是否满足开始新游戏 
--@param : nil
--@return: true:服务器状态满足
function DeviceAccount_v2_View:checkCanNewAccount()
	--战场
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if (serverType >= ServerType.SERVER_BATTLE_FIELD) then
		YesNoDialog:call("show", getLang("138064"))
		return false
	end
	--跨服
	if (CCCommonUtilsForLua:call("isKuaFuWangZhan")) then
		YesNoDialog:show(getLang("170048"))
		return false
	end	
	return true
end

--最后一次警告，通过了开始创建新号
function DeviceAccount_v2_View:onStartNewAccount()
	if self.selectType == 1 then		
		local function confirm()	
			GameController:call("getInstance"):call("showWaitInterface")		
			local cmd = Drequire("game.command.StartNewAccountCmd").create(self.SERCER_TYPE,0)
			cmd:send()
		end
		--9711909=是否确认前往正式服，创建新角色进行游戏？
		local dia = YesNoDialog:call("show",getLang("9711909"),cc.CallFunc:create(confirm))
		dia:call("showCancelButton")
	else		
		local function confirm()
			GameController:call("getInstance"):call("showWaitInterface")			
			local cmd = Drequire("game.command.StartNewAccountCmd").create(self.SERCER_TYPE,1)
			cmd:send()
		end
		--9711910=是否确认前往怀旧服，创建新角色进行游戏？
		local dia = YesNoDialog:call("show",getLang("9711910"),cc.CallFunc:create(confirm))
		dia:call("showCancelButton")		
	end	
end

return DeviceAccount_v2_View
