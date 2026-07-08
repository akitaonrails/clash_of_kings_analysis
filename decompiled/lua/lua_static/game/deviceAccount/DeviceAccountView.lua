local DeviceAccountView = class("DeviceAccountView",
	function()
		return PopupBaseView:create() 
	end
)
DeviceAccountView.__index = DeviceAccountView

local DeviceAccountCell = class("DeviceAccountCell",
	function()
		return cc.Layer:create()
	end
)
DeviceAccountCell.__index = DeviceAccountCell

local manager = require("game.deviceAccount.DeviceAccountManager")

function DeviceAccountView:create()
	local view = DeviceAccountView.new()
	if view:initView() then return view end
end

function DeviceAccountView:initView()
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		local addHeight = self:getExtendHeight()
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		local bgBatch = CCCommonUtilsForLua:call("makeBatchBG", self, winSize, ccp(0, 0), 1)
		--bgBatch:setPositionY(-addHeight)

		CCLoadSprite:call("doResourceByCommonIndex", 512, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "DeviceAccountView.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent( event )
			if event == "enter" then
				self:onEnter()
		    elseif event == "exit" then
		    	self:onExit()
		    end
		end
		node:registerScriptHandler(onNodeEvent)

		self:addChild(node)
		self.m_titleTxt:setString(getLang("149500"))

		if CCCommonUtilsForLua:isIosAndroidPad() then 
			self.m_topNode:setScale(2.4)
			self.m_bottomNode:setScale(2.4) 
		end

		
		local function callback() self:showDeviceAccountInfo() end

		--请求数据
		local cmd = require("game.command.DeviceAccountInfoCmd").create(callback)
		cmd:send()

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		self.m_data = {}

		MyPrint("addHeight", addHeight)
		local oldSize = self.m_listNode:getContentSize()
		self.m_listNode:setContentSize(cc.size(oldSize.width, oldSize.height + addHeight))

		CCCommonUtilsForLua:setButtonTitle(self.m_btn, getLang("149502"))

		self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_listNode:addChild(self.m_tableView)

		return true
	end

	return false
end

function DeviceAccountView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_open = true
	self.m_tableView:reloadData()
end

function DeviceAccountView:onExit()
	-- body
	self.m_open = false
end

function DeviceAccountView:showDeviceAccountInfo()
	if self.m_open == false then return end
	self.m_data = manager.getDeviceAccountnfo()
	self.m_tableView:reloadData()
end

function DeviceAccountView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		--return 1531, 542
	end

	return 640, 150
end

function DeviceAccountView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = DeviceAccountCell:create(self.m_data[idx + 1], self)
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function DeviceAccountView:numberOfCellsInTableView(table)
	MyPrint("numberOfCellsInTableView", #self.m_data)
	return #self.m_data
end

function DeviceAccountView:onClickBtn()
	-- body
	MyPrint("onImportBtnClick")

	local function callback() self:showDeviceAccountInfo() end

	local lua_path = "game.deviceAccount.DeviceAccountImportView"
	package.loaded[lua_path] = nil
	local view = require("game.deviceAccount.DeviceAccountImportView"):create(callback)
	PopupViewController:addPopupView(view, false, false)
end

function DeviceAccountView:onTipBtnClick()
	FaqHelper:call("showSingleFAQ", "45261")
end

-----------------------DeviceAccountCell--------------------------

function DeviceAccountCell:create(data, view)
	local node = DeviceAccountCell.new()
	if node:initNode(data, view) then
		return node 
	end
end

function DeviceAccountCell:initNode(data, view)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "DeviceAccountCell.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		--self:setScale(2.4)
	end

	self:addChild(node)
	self:setData(data)

	self.m_view = view
	self.m_touchNode = view.m_listNode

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

	return true
end

function DeviceAccountCell:setData(data)
	self.m_data = data

	local userName = self.m_data.gameUserName
	local serverId = self.m_data.serverId
	local name = userName .. " (" .. getLang("110023", serverId) .. ")"
	self.m_nameTxt:setString(name)

	local userLevel = self.m_data.gameUserLevel
	self.m_numTxt:setString(getLang("102272", userLevel))

	CCCommonUtilsForLua:setButtonTitle(self.m_exportBtn, getLang("149501"))
	CCCommonUtilsForLua:setButtonTitle(self.m_hideBtn, getLang("108523"))

	--使用默认的 跨服取用户头像效率也太低
	local pic = "g044.png"
	local head = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(head, 88, false)
	self.m_icon:addChild(head)
end

function DeviceAccountCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if isTouchInside(self.m_exportBtn, x, y) then return false end
	if isTouchInside(self.m_hideBtn, x, y) then return false end
	if isTouchInside(self.m_touchNode, x, y) then return true end

	return false
end

function DeviceAccountCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 20) then
		return
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local uid = playerInfo:getProperty("uid")
	MyPrint("uid", uid)

	--如果是正在上的号返回
	if uid == self.m_data.gameUid then return end

	if isTouchInside(self.m_bgNode, x, y) then

		MyPrint("切换帐号")

		local overrideInfo = getLang("105296") .. "\n"
		overrideInfo = overrideInfo .. "          " .. getLang("108755") .. "  "
						.. self.m_data.serverId .. "\n"
		overrideInfo = overrideInfo .. "          " .. getLang("105297") .. "  "
						.. self.m_data.gameUserName .. "\n"
		overrideInfo = overrideInfo .. "          " .. getLang("105298") .. "  "
						.. self.m_data.gameUserLevel .. "\n"
		overrideInfo = overrideInfo .. getLang("105286") .. "\n"
		local function yes()
			local function yes1()
				
				manager.switchDeviceAccount(self.m_data)
			end
			YesNoDialog:show(getLang("105294"), yes1, 0, false)
		end
		YesNoDialog:show(overrideInfo, yes, 0, false)
	end
end

function DeviceAccountCell:onExportBtnClick()
	-- body
	MyPrint("onExportBtnClick")
	local lua_path = "game.deviceAccount.DeviceAccountExportView"
	package.loaded[lua_path] = nil
	local view = require("game.deviceAccount.DeviceAccountExportView"):create(self.m_data.gameUid)
	PopupViewController:addPopupView(view, false, false)
end

function DeviceAccountCell:onHideBtnClick()
	-- body
	MyPrint("onHideBtnClick")

	local function yes()
		local function callback() self.m_view:showDeviceAccountInfo() end

		--隐藏数据
		local cmd = require("game.command.DeviceAccountHideCmd").create(self.m_data.gameUid, callback)
		cmd:send()
	end

	YesNoDialog:show(getLang("149504"), yes, 0, false)
end

return DeviceAccountView