local ChangeServer2025InfoView = class("ChangeServer2025InfoView", function( )
	return PopupBaseView:create()
end)
local ServerList2025Cell = class("ServerList2025Cell", function()
    return CCTableViewCell:new()
end)
local ServerCellNumOneLine = 3
local ServerList2025CellSize = CCSize(640, 100)
local itemDataId = 211094
function ChangeServer2025InfoView:create()
	local view = ChangeServer2025InfoView.new()
	Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InfoView_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ChangeServer2025InfoView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "ChangeServer2025_face")
	self:setHDPanelFlag(true)
	self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
	self.m_isKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID and true or false

	self.m_isInit = true
	self.isVipTransfer = false
	self.kingdomMap = {}
	self.serverItemMap = {}
	self.serverRankMap = {}
	self.tableViewArr = {}
	self.chooseServerId = 1
	self.chooseServerData = {}

	local winSize = cc.Director:getInstance():getIFWinSize()
	local dh = 0
	local preHeight = self.ui.m_buildBG:getContentSize().height
	self:changeBGHeight(self.ui.m_buildBG)
	dh = self.ui.m_buildBG:getContentSize().height - preHeight
	local newSize = CCSize(self.ui.m_infoList:getContentSize().width, self.ui.m_infoList:getContentSize().height + dh)
	self.ui.m_infoList:setContentSize(newSize)

	local positionY = self.ui.m_ruleList2:getPositionY()
	local desHeight = 50
	local infoListSize = self.ui.m_ruleList2:getContentSize()
	infoListSize.height = infoListSize.height + dh - desHeight
	
	self.ui.m_ruleList2:setContentSize(infoListSize)
	
	self.ui.m_contryListTitle:setString(getLang("360151"))
	self.ui.m_contryListTitle2:setString(getLang("360152"))
	self.ui.m_itemNeed:setString(getLang("153555"))
	
	self.ui.m_iconNode:removeAllChildren(true)
	CCCommonUtilsForLua:createGoodsIcon(itemDataId, self.ui.m_iconNode, CCSize(100, 100))
	self.ui.m_iconNode:removeChildByTag(GOODS_BG_TAG)

	self.newVersionSwitch = CCCommonUtilsForLua:isFunOpenByKey("transfer_enroll")
	self:initGoldItem()
	
	self:initDialogNode()
	self.ctrl:reqData()
    return true
end

function ChangeServer2025InfoView:getTransferData(param)
	local data = dictToLuaTable(param)

	self.data = {}
	self.data.cd = tonumber(data.cd)
	self.data.limit = tonumber(data.limit)
	self.data.times = tonumber(data.times)
	self.data.hotItemId = tostring(data.hotItemId)
	self.v_endTime = self.ctrl.m_phaseEndTime / 1000
	self.serverListData = {{},{}}
	self.isActivityOpen = false
	local ActStartTime = data.nextStartTime
	self.ActEndTime = data.endTime
	if nil == ActStartTime and nil ~= self.ActEndTime then
		self.isActivityOpen = true
		self.endTime = tonumber(self.ActEndTime)
	else
		self.isActivityOpen = false
		self.nextStTime = tonumber(ActStartTime)
	end
	self.ui.m_searchBtn:setVisible(true)

	local tmpServers = {{}, {}}
	for k, v in ipairs(data.servers) do
		v.applyServer = atoi(data.applyServer)
		if v.isHot == "1" then
			table.insert(tmpServers[1], v)
		else
			table.insert(tmpServers[2], v)
		end
	end
	self:resortServer(tmpServers[1])
	self:resortServer(tmpServers[2])

	self.kingdomMap = {{}, {}}
	for k=1, 2 do
		for index, data in ipairs(tmpServers[k] or {}) do
			self.kingdomMap[k][data.id] = index
		end
	end

	for k=1, 2 do
		local key = 1
		-- 此处的-1-2-3需要跟ServerCellNumOneLine值关联
		while tmpServers[k][key*ServerCellNumOneLine-2] do
			self.serverListData[k][#self.serverListData[k] + 1] = {
				tmpServers[k][key*ServerCellNumOneLine-2],
				tmpServers[k][key*ServerCellNumOneLine-1],
				tmpServers[k][key*ServerCellNumOneLine],
			}
			key = key + 1
		end
	end

	--默认是第一个服的道具消费数量
	if data.servers[1] then
		self.data.state = atoi(data.servers[1].state)
		self.ctrl:reqServerItemNum(atoi(data.servers[1].id))
	end

	if #tmpServers[1] == 0 then
		self.ui.m_tipsLabel:setString(getLang("301180"))
	else
		self.ui.m_tipsLabel:setString("")
	end

	if #tmpServers[2] == 0 then
		self.ui.m_tipsLabel2:setString(getLang("301180"))
	else
		self.ui.m_tipsLabel2:setString("")
	end

	self.m_isInit = false

	self:initServerListContent()
	self:updateButtonNode()
	self:updateHotItemInfo()
end

-- 创建转服列表
function ChangeServer2025InfoView:initServerListContent()
	self:createTableView(self.serverListData[1], self.ui.m_ruleList, 1) -- 热门区
	self:createTableView(self.serverListData[2], self.ui.m_ruleList2, 2) -- 普通区
end

function ChangeServer2025InfoView:createTableView(serverListData, parent, hotType)
	if table.isNilOrEmpty(serverListData) then
		return
	end
	local viewSize = parent:getContentSize()
	local function createFunc(index)
        local item = ServerList2025Cell.new()
        return item:create({
            viewSize = viewSize,
            itemData = serverListData[index+1],
            idx = index+1,
			myApplyId = self.ctrl.applyServer,
            callBack = function(tblIndex, btnIndex) self:selectServerId(tblIndex, btnIndex, hotType) end
        })
    end

	local function refreshFunc(cell, index)
        cell:refresh({
        	itemData = serverListData[index+1],
        	idx = index+1,
			myApplyId = self.ctrl.applyServer,
        	})
    end

	self.tableViewArr[hotType] = require("game.utility.TableViewExt").new({
        size        = viewSize,
        direction   = kCCScrollViewDirectionVertical,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellNum     = #serverListData,
        cellSize    = ServerList2025CellSize,
    })
    parent:addChild(self.tableViewArr[hotType])

    local cell = self.tableViewArr[hotType]:cellAtIndex(0)
    cell:onClickCell(1)

    local maxHeight = #serverListData * ServerList2025CellSize.height
    if maxHeight < viewSize.height then
    	self.tableViewArr[hotType]:setTouchEnabled(false)
    end
    self.tableViewArr[hotType]:setBounceable(false)
end

-- 刷新服务器列表状态
function ChangeServer2025InfoView:refreshServerListData()
	if self.tableViewArr[1] then
		self.tableViewArr[1]:reloadData()
	end
	if self.tableViewArr[2] then
		self.tableViewArr[2]:reloadData()
	end
end

-- 服务器列表排序
function ChangeServer2025InfoView:resortServer(servers)
	if self.newVersionSwitch then
		if self.ctrl.applyServer ~= 0 and self.ctrl.applyState == 2 then
			local rmIndex = -1
			for index, server in ipairs(servers or {}) do
				if self.ctrl.m_phase == CHANGE_SREVER_PHASE.TRANSFER then
					if self.ctrl.m_isTop100 and self.ctrl.m_vipTransferOpen then
						servers[index].assign = true
					else
						servers[index].assign = false
					end
				end

				if atoi(server.id) == self.ctrl.applyServer then
					rmIndex = index
					if  self.ctrl.m_phase == CHANGE_SREVER_PHASE.TRANSFER then
						servers[index].assign = true
					end
				end
			end

			if rmIndex > 0 then
				local applyServer = table.remove(servers, rmIndex)
				table.insert(servers, 1, applyServer)
			end
		end
	end
end

-- 更新底部按钮状态
function ChangeServer2025InfoView:updateButtonNode()
	if self.newVersionSwitch then
		-- 按钮显示
		self.ui.m_applyBtnNode:setVisible(false)
		self.ui.m_finalRankBtn:setVisible(false)
		self.ui.m_confirmBtn1:setVisible(false)
		self.ui.m_confirmBtn1:setEnabled(false)
		self.ui.m_confirmBtn2:setVisible(false)
		self.ui.m_applyBtn:setEnabled(false)
		self:updateItemPosition(self.hotType)
		if self.ctrl.m_phase == CHANGE_SREVER_PHASE.PREPARE then
			self.ui.m_confirmBtn2:setVisible(true)
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.SIGNUP then
			self.ui.m_applyBtnNode:setVisible(true)
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.SHOW then
			self.ui.m_finalRankBtn:setVisible(true)
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.TRANSFER then
			self.ui.m_confirmBtn2:setVisible(true)
			self.ui.m_confirmBtn1:setVisible(self.ctrl.m_isTop100 and self.ctrl.m_vipTransferOpen)
		elseif  self.ctrl.m_phase == CHANGE_SREVER_PHASE.INVITE then
			self.ui.m_confirmBtn2:setVisible(true)
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.RECOVERY then
			self.ui.m_confirmBtn2:setVisible(true)
			self.ui.m_confirmBtn1:setVisible(self.ctrl.m_isTop100 and self.ctrl.m_vipTransferOpen)
		end
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_rankBtn, getLang("173325"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_finalRankBtn, getLang("173335"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn1, getLang("383046"))
		self:update()
	end
end

function ChangeServer2025InfoView:initDialogNode()
	self.ui.m_dialogNode:removeAllChildren()

	self.scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_dialogNode:getContentSize()
    self.scrollView:setViewSize(self.viewSize)
    self.scrollView:setPosition(cc.p(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(1)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(self.scrollView)

    self.msgLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(self.viewSize.width,0)) 
    self.msgLabel:setColor(cc.c3b(132, 233, 170))
	self.msgLabel:setAnchorPoint(cc.p(0, 0))
	self.msgLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    self.scrollView:addChild(self.msgLabel)
end

function ChangeServer2025InfoView:adaptMsg()
    local msgHeight = self.msgLabel:getContentSize().height
    if msgHeight <= self.viewSize.height then
        self.scrollView:setTouchEnabled(false)
    else
        self.scrollView:setTouchEnabled(true)
    end
    self.scrollView:setContentSize(CCSize(self.viewSize.width, msgHeight))
    self.scrollView:setContentOffset(ccp(0, self.viewSize.height - msgHeight))
end


function ChangeServer2025InfoView:initGoldItem()
	self.libaoItemId, goldItem = LiBaoController.getInstance():getGoldExchangeItemIdByShowType(3)
	if self.libaoItemId ~= "" and goldItem.bought then
		self.libaoItemId = ""
	end

	if self.libaoItemId ~= "" then
		local item = LiBaoController.getInstance():getGoldExchangeItemById(self.libaoItemId)
		if item then
			local dollar = item.dollar
			local product_id = item.product_id
			
			local label = LuaController:call("getDollarString", dollar, product_id)
			self.ui.m_btnCost:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCost, label)
		else
			self.ui.m_btnCost:setEnabled(false)
			self:update()
		end
	end
end

function ChangeServer2025InfoView:getServerItem(param)
	local tbl = dictToLuaTable(param)
	if tbl and tbl.cost then
		self.serverItemMap[tostring(tbl.infoDic.serverId)] = atoi(tbl.cost)
		self.serverRankMap[tostring(tbl.infoDic.serverId)] = atoi(tbl.myRank)
		self.data.cost = atoi(tbl.cost)
		self:updateItemData()
	end
end
-- 点击选择服务器
function ChangeServer2025InfoView:selectServerId(tblIndex, btnIndex, hotType)
	--置灰之前选中的
	self:setBtnHight(false)

	self.serverListTblIndex = tblIndex 
	self.serverListBtnIndex = btnIndex
	self.hotType = hotType
	
	--高亮现在选的
	self:setBtnHight(true)

	self.data.state = atoi(self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].state)
	self.data.hotItemNum = atoi(self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].hotItemNum)
	local serverId = self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].id
	if self.serverItemMap[tostring(serverId)] then
		self.data.cost = atoi(self.serverItemMap[tostring(serverId)])
		self:updateItemData()
	else
		self.ctrl:reqServerItemNum(serverId)
	end
	self.chooseServerData = self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex]
	self.chooseServerId = serverId
	self:updateHotItemInfo()
	self:updateButtonNode()
end
-- 设置选择Cell高亮
function ChangeServer2025InfoView:setBtnHight(hight)
	if self.serverListTblIndex 
	and self.serverListBtnIndex 
	and self.hotType then
		local cell = self.tableViewArr[self.hotType]:cellAtIndex(self.serverListTblIndex-1)
		if cell then
			cell:setBtnHight(self.serverListBtnIndex, hight)
		end
	end
end

-- 设置top100并且报名状态的按钮状态
function ChangeServer2025InfoView:steVipButtonState(serverId)
	if self.ctrl.m_isTop100 and self.ctrl.m_vipTransferOpen and self.ctrl.applyServer > 0 then
		-- top100并且报名的特殊状态
		if serverId == tostring(self.ctrl.applyServer) then
			self.ui.m_confirmBtn1:setEnabled(true)
			self.ui.m_confirmBtn2:setEnabled(true)
		else
			self.ui.m_confirmBtn1:setEnabled(true)
			self.ui.m_confirmBtn2:setEnabled(false)
		end
	else
		self.ui.m_confirmBtn2:setEnabled(true)
	end
end

-- 设置补飞阶段top100并且被邀请按钮状态
function ChangeServer2025InfoView:steRecoveryButtonState()
	if self.ctrl.m_isTop100 and self.ctrl.m_vipTransferOpen and self.chooseServerData then
		-- top100并且被邀请
		if self.chooseServerData.beCurInvited == "1" then
			self.ui.m_confirmBtn1:setEnabled(true)
			self.ui.m_confirmBtn2:setEnabled(true)
		else
			self.ui.m_confirmBtn1:setEnabled(true)
			self.ui.m_confirmBtn2:setEnabled(false)
		end
	else
		self.ui.m_confirmBtn2:setEnabled(true)
	end
end

function ChangeServer2025InfoView:update(dt)
	if self.m_isInit then return end
	self:updateItemData()
	if self.libaoItemId == "" then
		self._dayEndTime = GlobalData:comFunc("shared",0):getProperty("tomorrow_time")
		local curTime = GlobalData:call("getTimeStamp")
		if self._dayEndTime < curTime then
			self._dayEndTime = self._dayEndTime + 86400
		end

		local txt = format_time(self._dayEndTime - curTime)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCost, txt)
		self.ui.m_btnCost:setEnabled(false)
	else
		self.ui.m_btnCost:setEnabled(true)
	end

	if self.newVersionSwitch then
		local now = GlobalData:call("getTimeStamp")
		self.ui.m_confirmBtn2:setEnabled(false)
		self.ui.m_applyBtnTxt:setString(getLang("173338"))
		self.ui.m_applyBtnTxt:setPositionY(36)
		if self.ctrl.applyState == 0 then
			self.ui.m_applyBtnTxt:setString(getLang("173338"))
			self.ui.m_applyBtnTimeTxt:setString("")
			if self.ctrl.applyCd > now then
				local remian = self.ctrl.applyCd - now
				self.ui.m_applyBtnTimeTxt:setString(format_time(remian))
				self.ui.m_applyBtnTxt:setPositionY(50)
				self.ui.m_applyBtnTimeTxt:setPositionY(25)
			else
				self.ui.m_applyBtnTxt:setPositionY(36)
			end
		elseif self.ctrl.applyState == 1 then
			self.ui.m_applyBtnTxt:setString(getLang("173339"))
			self.ui.m_applyBtnTimeTxt:setString("")
			self.ui.m_applyBtnTxt:setPositionY(36)
		elseif self.ctrl.applyState == 2 then
			self.ui.m_confirmBtn2:setEnabled(true)
			self.ui.m_searchBtn:setVisible(false)
			self.ui.m_applyBtnTimeTxt:setString("")
		elseif self.ctrl.applyState == 3 then
			self.ui.m_applyBtnTimeTxt:setString("")
			self.ui.m_finalRankBtn:setEnabled(false)
			-- self.ui.m_confirmBtn2:setPositionY(58)
			self.ui.m_confirmBtn2:setEnabled(true)
		elseif self.ctrl.applyState == 4 or self.ctrl.applyState == 5 then
			self.ui.m_confirmBtn2:setEnabled(false)
			self.ui.m_finalRankBtn:setEnabled(false)
		end

		if self.ctrl.applyServer ~= 0 then
			local serverStr = "\n" .. getLang("173348", self.ctrl.applyServer)
			local limitStr = "\n" .. getLang("173349", self.ctrl.applyLimit)
			self.msgLabel:setString(serverStr .. "\n" .. limitStr)
		else
			self.msgLabel:setString(getLang("173324"))
		end
		self:adaptMsg()

		local remain = self.v_endTime - now + 3
		if remain <= 0 then 
			PopupViewController:call("goBackPopupView")
			YesNoDialogExp(getLang("107527"), getLang("52661161"), nil, {oneBtnOK = true})
			return
		end
		if self.ctrl.m_phase == CHANGE_SREVER_PHASE.SIGNUP then
			self.ui.m_itemNeed:setString(getLang("173321", format_time(remain)))
			self.ui.m_rankBtn:setEnabled(true)	
			self.ui.m_applyBtn:setEnabled(true)
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.SHOW then
			self.ui.m_itemNeed:setString(getLang("173322", format_time(remain)))
			self.ui.m_rankBtn:setEnabled(false)
			self.ui.m_applyBtn:setEnabled(false)
			if self.ctrl.applyState == 3 then
				self.ui.m_finalRankBtn:setEnabled(true) -- 无需报名玩家，查看报名排行榜
			end
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.TRANSFER then
			self.ui.m_itemNeed:setString(getLang("173323", format_time(remain)))
			self.ui.m_confirmBtn1:setEnabled(true)
			if self.ctrl.applyState == 0 or self.ctrl.applyState == 1 or self.ctrl.applyState == 4 or self.ctrl.applyState == 5 then
				self.ui.m_confirmBtn2:setEnabled(false)
			else
				self:steVipButtonState(self.chooseServerId)
			end
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.INVITE then
			self.ui.m_itemNeed:setString(getLang("383044", format_time(remain)))
			self.ui.m_confirmBtn2:setEnabled(true)
		elseif self.ctrl.m_phase == CHANGE_SREVER_PHASE.RECOVERY then
			self.ui.m_itemNeed:setString(getLang("383044", format_time(remain)))
			self.ui.m_confirmBtn1:setEnabled(true)
			-- self.ui.m_confirmBtn2:setEnabled(true)
			self:steRecoveryButtonState()
		else
			self.ui.m_confirmBtn2:setEnabled(false)
		end
	end
end

-- 更新常用道具
function ChangeServer2025InfoView:updateItemData()
	self.isInCdTime = false
	local function showTime()
		if self.isActivityOpen then
			if not self.newVersionSwitch then
				self.ui.m_confirmBtn2:setEnabled(true)
			end
		else
			self.ui.m_confirmBtn2:setEnabled(false)
		end
	end
	if self.data.times > 0 then
		local offsetTime = self.data.cd - GlobalData:call("getTimeStamp")
		--在转服cd时间内 > 转服活动开启结束时间
		if offsetTime > 0 then
			self.isInCdTime = true
			self.ui.m_confirmBtn2:setEnabled(false)
		else
			self.data.times = 0
			self.data.limit = 0
			showTime()
		end
	else
		showTime()
	end

	local itemInfo = ToolController:call("getToolInfoByIdForLua", itemDataId)
	self.curItemNum = itemInfo:comFunc("getCNT", 0):getValue()
	self.m_itemUuid = itemInfo:comFunc("getUuid", 0):getCString()
	if self.data.cost == nil then self.data.cost = 0 end
	if self.ui.m_itemNode:isVisible() then
		self.ui.m_itemNum:setString(self.curItemNum.."/"..self.data.cost)
		if self.curItemNum < self.data.cost then
			self.ui.m_itemNum:setColor(cc.c3b(255, 0, 0))
		else
			self.ui.m_itemNum:setColor(cc.c3b(255, 254, 25))
		end
	end
end
-- 更新热门道具
function ChangeServer2025InfoView:updateHotItemInfo()
	self.ui.m_iconNode2:removeAllChildren(true)
	CCCommonUtilsForLua:createGoodsIcon(self.data.hotItemId, self.ui.m_iconNode2, CCSize(100, 100))
	self.ui.m_iconNode2:removeChildByTag(GOODS_BG_TAG)

	local itemInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.data.hotItemId))
	local curItemNum = itemInfo:comFunc("getCNT", 0):getValue()
	self.ui.m_itemNum2:setString(curItemNum.."/"..atoi(self.data.hotItemNum))
	if curItemNum < atoi(self.data.hotItemNum) then
		self.ui.m_itemNum2:setColor(cc.c3b(255, 0, 0))
	else
		self.ui.m_itemNum2:setColor(cc.c3b(255, 254, 25))
	end
end
-- 更新道具显示位置
function ChangeServer2025InfoView:updateItemPosition(hotType)
	if hotType == 1 then
		self.ui.m_itemNode2:setVisible(true)
		self.ui.m_itemNode:setPositionX(320-75)
		self.ui.m_itemNode2:setPositionX(320+75)
	else
		self.ui.m_itemNode:setPositionX(320)
		self.ui.m_itemNode2:setVisible(false)
	end
end

function ChangeServer2025InfoView:searchServerBack(param)
	if param then
		local kingdom = param:getCString()
		local tmpIndex = nil
		local hotType = 0
		for k=1, 2 do
			if self.kingdomMap[k][kingdom] then
				tmpIndex = self.kingdomMap[k][kingdom]
				hotType = k
				-- return
			end
		end
		
		if tmpIndex then
			local index = tmpIndex
			Dprint("kingdomMap index", index)
			local row = math.ceil(index / ServerCellNumOneLine)
			local cow = index % 3
			if cow == 0 then cow = 3 end
			
			local minOffset = self.tableViewArr[hotType]:minContainerOffset()
			self.tableViewArr[hotType]:setContentOffset(ccp(minOffset.x, minOffset.y + (row - 1) * ServerList2025CellSize.height))
			self:selectServerId(row, cow, hotType)
		else
			LuaController:call("flyHint", "", "", getLang("153507"))
		end
	end
end

function ChangeServer2025InfoView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	self:setTitleName(getLang("383012"))
	registerScriptObserver(self, self.getTransferData, "GET_CHANGESERVER2025_DATA_BACK")
	registerScriptObserver(self, self.getServerItem, "GET_CHANGESERVER2025_SERVERITEM_BACK")
	registerScriptObserver(self, self.refreshServerListData, "GET_CHANGESERVER2025_APPLY_BACK")
	registerScriptObserver(self, self.refreshServerListData, "GET_CHANGESERVER2025_APPLYCANCEL_BACK")
	registerScriptObserver(self, self.searchServerBack, "ChangeServerView:search")
end

function ChangeServer2025InfoView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_DATA_BACK")
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_SERVERITEM_BACK")
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_APPLY_BACK")
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_APPLYCANCEL_BACK")
	unregisterScriptObserver(self, "ChangeServerView:search")
end


function ChangeServer2025InfoView:onSearchBtnClick()
	local view = Drequire("game.CommonPopup.ChangeServer.ChangeServerSearchView"):create()
	PopupViewController:addPopupView(view)
end

function ChangeServer2025InfoView:onApplyTipClick()
	local textId = "173347"
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(textId))
	PopupViewController:addPopupView(view)
end

function ChangeServer2025InfoView:onCostTipsBtnClick()
	-- local mySercverRank = 99999
	-- if self.serverRankMap[self.chooseServerId] then
	-- 	mySercverRank = self.serverRankMap[self.chooseServerId]
	-- end
	-- local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostDetailView"):create(mySercverRank)
	-- PopupViewController:addPopupView(view)

	-- 新消耗规则预览界面
	local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostRuleView"):create()
	PopupViewController:addPopupView(view)
end

function ChangeServer2025InfoView:onAddItemBtnClick()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create(itemDataId)
	PopupViewController:addPopupView(view)
end

function ChangeServer2025InfoView:onAddItemBtn2Click()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create(self.data.hotItemId)
	PopupViewController:addPopupView(view)
end

function ChangeServer2025InfoView:onClickCondition()
	if isCrossServerNow() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
	else
		local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
		Dprint("selfServerId", selfServerId)
		local param = {}
		param.confirm = true
		param.serverId = selfServerId
		param.targetServerName = ""
		param.isVipTransfer = true

		local view = Drequire("game.CommonPopup.ChangeServer.ChangeServerConditions"):create(param)
		PopupViewController:addPopupView(view)
	end
end

function ChangeServer2025InfoView:onClickLimit()
	if isCrossServerNow() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
	else
		local areaView = Drequire("game.CommonPopup.ChangeServer.ChangeServerLimitView").new()
    	PopupViewController:addPopupView(areaView)
	end
end
-- 王国排行榜
function ChangeServer2025InfoView:onClickKingRank()
	local areaView = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025KingdomRankView"):create()
    PopupViewController:addPopupInView(areaView)
end

function ChangeServer2025InfoView:onCostClick()
	LuaController:call("callPayment", self.libaoItemId)
end

function ChangeServer2025InfoView:onCostClick2()
	LuaController:call("callPayment", self.libaoItemId)
end

function ChangeServer2025InfoView:onClickRank()
	local serverId = self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].id
	local myPower = self.ctrl.power
	local view = Drequire("game.CommonPopup.ChangeServer.ApplyRankView"):create(serverId,myPower)
	PopupViewController:addPopupInView(view)
end

-- 展示阶段,查看报名排行信息
function ChangeServer2025InfoView:onClickFinal()
	if self.ctrl.applyServer == 0 then
		if self.ctrl.applyState == 3 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("383071")) -- 无需报名
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("383070")) -- 没有报名
		end
		return
	end
	local myPower = self.ctrl.power
	local view = Drequire("game.CommonPopup.ChangeServer.ApplyRankView"):create(self.ctrl.applyServer,myPower)
	PopupViewController:addPopupInView(view)
end

function ChangeServer2025InfoView:onClickApply()
	if self.ctrl.m_phase == CHANGE_SREVER_PHASE.SIGNUP then
		local now = GlobalData:call("getTimeStamp")
		local serverId = self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].id
		
		if self.ctrl.applyState == 0 then
			local applyCd = self.ctrl.applyCd
			if now < applyCd then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("173337"))
				return
			end

			local confirm = function() 
				self.ctrl:reqApply(serverId)
				self.canCancelTime = now + 20
			end

			if not table.isNilOrEmpty(self.ctrl.enrollInfo) then
				local itemName = CCCommonUtilsForLua:call("getNameById", self.ctrl.enrollInfo.itemId)
				local tips = getLang("360153", itemName .. "x" .. self.ctrl.enrollInfo.itemNum)
				YesNoDialogExp(getLang("107527"), tips, confirm, {oneBtnOK = false})
			else
				confirm()
			end

		elseif self.ctrl.applyState == 1 then
			if self.canCancelTime then
				if now < self.canCancelTime then
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("173344"))
					return
				end
			end

			local confirm = function() self.ctrl:reqApplyCancel() end
			YesNoDialogExp(getLang("107527"), getLang("173336"), confirm, {oneBtnOK = true})
		elseif self.ctrl.applyState == 2 or 
		self.ctrl.applyState == 3 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("173328"))
		end
	end
end

-- top100玩家特权转移
function ChangeServer2025InfoView:onVipConfirmClick()
	-- local itemName = CCCommonUtilsForLua:call("getNameById", self.ctrl.enrollInfo.itemId)
	local tips = getLang("383048")
	local confirm = function()
		self.isVipTransfer = true
		self:onConfirmClick2() 
	end
	YesNoDialogExp(getLang("107527"), tips, confirm, {oneBtnOK = false})
end

function ChangeServer2025InfoView:onConfirmClick2()
	if not self.serverListTblIndex or not self.serverListBtnIndex then
		return
	end
	if self.ctrl.m_phase == CHANGE_SREVER_PHASE.RECOVERY and self.m_isKing then
		-- 补飞阶段 国王不可补飞
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52585154"))
		return
	end
	local param = {}
	param.cost = self.data.cost
	param.cdCondition = self.isInCdTime
	local serverId = self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].id
	local serverName = self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].name
	self.data.hotItemNum = atoi(self.serverListData[self.hotType][self.serverListTblIndex][self.serverListBtnIndex].hotItemNum)
	param.serverId = serverId
	param.targetServerName = serverName
	if self.hotType == 1 then
		param.hotItemId = self.data.hotItemId
		param.hotItemNum = self.data.hotItemNum
	end
	param.isVipTransfer = self.isVipTransfer
	self.isVipTransfer = false -- 重置状态
	local view = Drequire("game.CommonPopup.ChangeServer.ChangeServerConditions"):create(param)
	PopupViewController:addPopupView(view)

end

-------------------------------------------- ServerList2025Cell Start --------------------------------------------

function ServerList2025Cell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ChangeServer2025Cell.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("ActivityBankView loadccb error")
		return false
	end
	self:setContentSize(ServerList2025CellSize)
	self:addChild(nodeccb)
	nodeccb:setPosition(cc.p(ServerList2025CellSize.width*0.5, ServerList2025CellSize.height*0.5))

	self.callBack = param.callBack

	local touchLayer = cc.Layer:create()
	touchLayer:setContentSize(cc.size(640,90))
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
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

	for i = 1, 3 do
		self["m_hightNode"..i]:setVisible(false)
		self["m_parNode"..i]:setVisible(false)
		local tabPars = {
            'LordSuitY_2'
        }
        for t,v in ipairs(tabPars) do
            local par = ParticleController:call("createParticle", v)
            self["m_parNode" .. i]:addChild(par)
        end
	end

	self:refresh(param)
    return self
end

function ServerList2025Cell:refresh(param)
	self.itemData = param.itemData   --领取状态
	self.idx = param.idx
	self.myApplyId = param.myApplyId or 0 -- 我的最新申请服务器id
	
	for i = 1, 3 do
		local serverInfo = self.itemData[i]
		if serverInfo then
			-- 刷新报名和取消报名显示状态
			if (serverInfo.applyServer == 0 and self.myApplyId > 0) or (serverInfo.applyServer > 0 and self.myApplyId == 0) then
				serverInfo.applyServer = self.myApplyId
			end

			self["m_head"..i]:setVisible(true)
			self["m_serverName"..i]:setString(serverInfo.name)--.." #" .. serverInfo.id
			
			self["m_hightNode"..i]:setVisible(false)
			self["m_parNode"..i]:setVisible(false)
			self["m_serverName"..i]:setColor(cc.c3b(255,220,152))
			self["m_serverId"..i]:setColor(cc.c3b(255,220,152))
			if nil ~= serverInfo.state then
				if tonumber(serverInfo.state) == 1 then
					self["m_serverId"..i]:setString(getLang("153591"))
					self["m_serverId"..i]:setColor(cc.c3b(255,255,255))
				elseif tonumber(serverInfo.state) == 2 then
					self["m_serverId"..i]:setString(getLang("153592"))
					self["m_serverId"..i]:setColor(cc.c3b(0,255,0))
				elseif tonumber(serverInfo.state) == 3 then
					self["m_serverId"..i]:setString(getLang("153593"))
					self["m_serverId"..i]:setColor(cc.c3b(255,47,22))
				else
					self["m_serverName"..i]:setString(serverInfo.name)
					self["m_serverId"..i]:setString("#"..serverInfo.id)
				end

				if serverInfo.applyServer > 0 and serverInfo.applyServer == atoi(serverInfo.id) then
					self["m_serverName"..i]:setColor(cc.c3b(255,0,0))
					self["m_serverId"..i]:setColor(cc.c3b(255,0,0))
					self["m_serverId"..i]:setString(getLang("623903"))
				end
			end

			if serverInfo.assign ~= nil then
				if serverInfo.assign == false then
					self["m_serverId"..i]:setColor(cc.c3b(147, 147, 147))
					self["m_serverName"..i]:setColor(cc.c3b(147, 147, 147))
				end
			end
		else
			self["m_head"..i]:setVisible(false)
		end
	end
end

function ServerList2025Cell:onTouchBegan(x,y)
	local index
	for index = 1, 3, 1 do
		if isTouchInside(self["m_cellSprite"..index],x,y) then
			self.touchIndex = index
			return true
		end
	end
	return false
	
end

function ServerList2025Cell:onTouchEnded(x,y)
	if self.touchIndex then
		if self["m_cellSprite"..self.touchIndex]:isVisible(true) and isTouchInside(self["m_cellSprite"..self.touchIndex],x,y) then
			self:onClickCell(self.touchIndex)
		end	
	end
end

function ServerList2025Cell:onClickCell(index)
	local serverInfo = self.itemData[index]
	if serverInfo then
		if serverInfo.assign ~= nil and serverInfo.assign == false then return end
		-- 自身点亮
		self:setBtnHight(index, true)
		-- 告知tableview点亮了哪个
		self.callBack(self.idx, index)
	end
end

function ServerList2025Cell:setBtnHight(index, hightLight)
	local spr = self["m_cellSprite"..index]
	if spr then
		self["m_hightNode"..index]:setVisible(hightLight)
		self["m_parNode"..index]:setVisible(hightLight)
	end
end

-------------------------------------------- ServerList2025Cell End --------------------------------------------

return ChangeServer2025InfoView
