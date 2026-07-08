local VoidBattlefieldDetailRankView = class("VoidBattlefieldDetailRankView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldDetailRankView.__index = VoidBattlefieldDetailRankView

local cellHeight = 92

function VoidBattlefieldDetailRankView:create(type,title)
	local view = VoidBattlefieldDetailRankView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
	Drequire("game.VoidBattlefield.VoidBattlefieldDetailRankView_ui"):create(view, 0)
	if view:initView(type,title) then
		return view
	end
end

function VoidBattlefieldDetailRankView:initView(type,title)
	self.m_type = type
	self.m_pageIndex = 0

	self:setTitleName(title)
	self.ui.m_tNameLabel:setString(getLang("108101")) -- 108101=领主
	self.ui.m_tPowerLabel:setString(getLang("4514084")) -- 221123=虚空积分
	self.ui.m_tServerLabel:setString(getLang("102139")) -- 102139=奖励

	if self.m_type == 1 then
		self.ui.m_tNameLabel:setString(getLang("102161")) -- 102161=联盟
		self.ui.m_tipsLabel:setString(getLang("221125")) -- 221125=每小时刷新一次
	elseif self.m_type == 2 then
		self.ui.m_tipsLabel:setString(getLang("221125")) -- 221124=每日刷新一次
	else 
		self.ui.m_tipsLabel:setString(getLang("221125")) -- 221124=每日刷新一次
	end

	self.m_leftTime = 0
	self:updateUI()

	self.m_curMaxRank = 0 -- 当前最大的排名
	self.m_isSearching = false -- 是否在查找排名
	self.m_searchingRank = 0 -- 要查找的排名

	self:getRankData()

	return true
end

function VoidBattlefieldDetailRankView:getRankData()
	GameController:call("getInstance"):call("showWaitInterface")
	local cmd = Drequire("game.command.VoidBattlefieldRankCmd"):create(self.m_type, self.m_pageIndex)
	cmd:sendAndRelease()
end

function VoidBattlefieldDetailRankView:rankDataSuccess(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "VoidBattlefieldDetailRankView:rankDataSuccess")
	
	self.m_leftTime = 0
	if tbl.endTime then
		local leftTime = (tbl.endTime / 1000) - LuaController:call("getWorldTime")
		if leftTime > 0 then
			self.m_leftTime = leftTime
		end
	end
	self:updateUI()

	self.maxLocalRank = tbl.maxLocalRank
	local rankMap = {}
	if tbl.rank then
		rankMap = tbl.rank
	elseif self.m_pageIndex == 0 then
		LuaController:flyHint("", "", getLang("138130")) -- 138130=暂无记录
	end

	-- 计算我的排名
	local myRankMap = nil
	self.myRank = 0

	local myRankIndex = 0
	if tbl.myRank then
		myRankMap = tbl.myRank
		self.myRank = tonumber(myRankMap.rank)
		for i, v in ipairs(rankMap) do
			if v.uid == myRankMap.uid then
				myRankIndex = i
				break
			end
		end
	end

	if self.m_pageIndex == 0 then
		-- 初始化界面
		if not myRankMap or (1 <= myRankIndex and myRankIndex <= 3) then
			self:initTableViewByOwner(true)

		else
			self:initTableViewByOwner(false)

			local myRankNode = Drequire("game.VoidBattlefield.VoidBattlefieldDetailRankCell"):create()
			self.ui.m_myRankNode:addChild(myRankNode)
			myRankMap.callback = function(x) self:onRewardButtonClick(tonumber(x)) end
			myRankMap.dataType = 0 -- 排名数据
			myRankMap.showSearch = true
			myRankMap.searchCallback = function(x) self:searchRankInfo(tonumber(x)) end
			myRankNode:refreshCell(myRankMap)
		end

		-- 前三名初始化
		local len = 3
		if #rankMap < 3 then
			len = #rankMap
		end

		for i = 1, 3 do
			self.ui["m_nameLabel" .. i]:setString("")
			self.ui["m_powerLabel" .. i]:setString("")
			self.ui["m_serverLabel" .. i]:setString("")
		end

		
		self._frontData = {}
		for i = 1, len do
			table.insert(self._frontData, rankMap[i])
			local isAlliance = false
			-- 玩家是否隐藏名字
			if rankMap[i].hideKing == "1" then
				self.ui["m_nameLabel" .. i]:setString(getLang("140473")) -- 140473=领主ID已隐藏
			else
				local str = rankMap[i].name
				if rankMap[i].allianceShortName and rankMap[i].allianceShortName ~= "" then
					str = "(" .. rankMap[i].allianceShortName .. ") " .. str
					isAlliance = true
				end
				self.ui["m_nameLabel" .. i]:setString(str)
			end

			self.ui["m_powerLabel" .. i]:setString(CC_CMDITOA(rankMap[i].score))

			local str = nil
			if rankMap[i].hideKing == "1" then  -- 玩家是否隐藏联盟

			else
				str = getLang("138027") .. ": " -- 138027=王国
				if rankMap[i].serverId and rankMap[i].serverId ~= "" then
					str = str .. rankMap[i].serverId
				end
			end

			if str then
				self.ui["m_serverLabel" .. i]:setString(str)
			end

			self.ui["m_headNode" .. i]:removeAllChildren()

			local pic = rankMap[i].pic
			if not pic or pic == "0" or pic == "" then
				if isAlliance then
					pic = "Allance_flay.png"
				else
					pic = "g044.png"
				end
			else
				pic = pic .. ".png"
			end

			local head = CCLoadSprite:call("createSprite", pic)
			head:setScale(0.5)
			self.ui["m_headNode" .. i]:addChild(head)
		end

		for i = 1, len do
			table.remove(rankMap, 1)
		end
	else
		table.remove(rankMap, myRankIndex)
	end

	self.m_rankMap = self.m_rankMap or {}
	local flag = 1
	if #self.m_rankMap >= 1 then
		table.remove(self.m_rankMap, #self.m_rankMap)
		flag = 0
	end

	if #rankMap > 0 then
		-- 为 cell 添加查看奖品的回调
		for i = 1, #rankMap do
			rankMap[i].callback = function(x) self:onRewardButtonClick(tonumber(x)) end
			rankMap[i].dataType = 0 -- 排名数据
			self.m_rankMap[#self.m_rankMap + 1] = rankMap[i]
		end
		self.m_rankMap[#self.m_rankMap + 1] = {dataType = 1, getMoreRank = function()
			self:getRankData()
		end} -- 获取更多
	else
		self.m_rankMap[#self.m_rankMap + 1] = {dataType = 2} -- 没有更多数据
		if self.m_isSearching then
			self.m_searchingRank = self.m_curMaxRank
		end
	end

	local offset = self.ui.m_listTableView:getContentOffset()
	self.ui:setTableViewDataSource("m_listTableView", self.m_rankMap)
	offset.y = offset.y - cellHeight * (#rankMap + flag)
	self.ui.m_listTableView:setContentOffset(offset)

	-- 增加页数
	self.m_pageIndex = self.m_pageIndex + 1

	self.m_curMaxRank = #self.m_rankMap + 3 - 1
	if self.m_isSearching then
		if self.m_searchingRank <= self.m_curMaxRank then
			GameController:call("getInstance"):call("removeWaitInterface")
			self.m_isSearching = false
			self:jumpToSearchingRank(self.m_searchingRank)
		else
			self:getRankData()
		end
	else
		GameController:call("getInstance"):call("removeWaitInterface")
	end
end

function VoidBattlefieldDetailRankView:rankDataFail(params)
	if self.m_isSearching then
		self.m_isSearching = false
		self:jumpToSearchingRank(self.m_curMaxRank)
	end
end

function VoidBattlefieldDetailRankView:onEnter()
	self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestingRewardIdTab and #self.m_requestingRewardIdTab > 0 then
			for i = 1, #self.m_requestingRewardIdTab do
				if rewardId == self.m_requestingRewardIdTab[i] then
					table.remove(self.m_requestingRewardIdTab, i)
					break
				end
			end
			if #self.m_requestingRewardIdTab == 0 then
				GameController:call("removeWaitInterface")
				self:getRewardDataAndOpenView()
			end
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	registerScriptObserver(self, self.rankDataSuccess, 'VoidBattlefieldRankCmd_DATA_SUCCESS')
	registerScriptObserver(self, self.rankDataFail, 'VoidBattlefieldRankCmd_DATA_FAIL')
end

function VoidBattlefieldDetailRankView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	unregisterScriptObserver(self, 'VoidBattlefieldRankCmd_DATA_SUCCESS')
	unregisterScriptObserver(self, 'VoidBattlefieldRankCmd_DATA_FAIL')
end

function VoidBattlefieldDetailRankView:initTableViewByOwner(flag)
	local listSize = self.ui.m_listNode:getContentSize()
	if flag then
		listSize.height = listSize.height + cellHeight
	end
	self.ui.m_listTableView:setContentSize(listSize)
	Drequire("Editor.TableViewSmoker"):createView(self.ui, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldDetailRankCell", 1, 10, "VoidBattlefieldDetailRankCell")
end

function VoidBattlefieldDetailRankView:onEnterFrame(dt)
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self:updateUI()
	end
end

function VoidBattlefieldDetailRankView:updateUI()
	if self.m_leftTime > 0 then
		self.ui.m_timeLabel:setString(getLang("182043", CC_SECTOA(self.m_leftTime)))	--182043={0}后发放奖励
	else
		self.ui.m_timeLabel:setString("")
	end
end

function VoidBattlefieldDetailRankView:onClickPicBtn1(pSender, event)
	self:picClick(1)
end

function VoidBattlefieldDetailRankView:onClickPicBtn2(pSender, event)
	self:picClick(2)
end

function VoidBattlefieldDetailRankView:onClickPicBtn3(pSender, event)
	self:picClick(3)
end

function VoidBattlefieldDetailRankView:picClick(idx)
	if self._frontData and self._frontData[idx] and self.m_type ~= 1 then
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("GeneralsPopupView"), "name")
		dict:setObject(CCString:create(self._frontData[idx].uid), "uid")
		LuaController:call("openPopViewInLua", dict)
	end
end

function VoidBattlefieldDetailRankView:onRewardButton1Click(pSender, event)
	self:onRewardButtonClick(1)
end

function VoidBattlefieldDetailRankView:onRewardButton2Click(pSender, event)
	self:onRewardButtonClick(2)
end

function VoidBattlefieldDetailRankView:onRewardButton3Click(pSender, event)
	self:onRewardButtonClick(3)
end

function VoidBattlefieldDetailRankView:onRewardButtonClick(idx)
	self.m_idx = idx
	self:getRewardDataWithCheck()
end

-- 解析奖励
function VoidBattlefieldDetailRankView:parseRewardId()
	if not self.m_rewardIdTab then
		self.m_rewardIdTab = {}
		local equipRewardId = ""
		if self.m_type == 1 then
			equipRewardId = "9005002"
		elseif self.m_type == 2 then
			equipRewardId = "9005001"
		else 
			equipRewardId = "9005003"
		end
		local reward = CCCommonUtilsForLua:call("getPropByIdGroup", "vacant_battlefield_rank", equipRewardId, "reward")
		local rwdTab = string.split(reward, "|")
		for i = 1, #rwdTab do
			local rwdItem = string.split(rwdTab[i], ";")
			if #rwdItem >= 2 then
				local rwdIdx = string.split(rwdItem[1], "-")
				if #rwdIdx >= 2 then
					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
				elseif #rwdIdx >= 1 then
					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
				end
			end
		end
	end
end

-- 检查奖励数据
function VoidBattlefieldDetailRankView:checkRewardData()
	self:parseRewardId()

	self.m_requestingRewardIdTab = {}
	for i = 1, #self.m_rewardIdTab do
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then
			self.m_requestingRewardIdTab[#self.m_requestingRewardIdTab + 1] = self.m_rewardIdTab[i].rewardId
		end
	end
end

-- 获取奖励数据（没有时向服务器请求）
function VoidBattlefieldDetailRankView:getRewardDataWithCheck()
	self:checkRewardData()

	if #self.m_requestingRewardIdTab == 0 then
		self:getRewardDataAndOpenView()
	else
		GameController:call("getInstance"):call("showWaitInterface")
		for i = 1, #self.m_requestingRewardIdTab do
			GlobalData:call("requestRewardData", self.m_requestingRewardIdTab[i])
		end
	end
end

-- 获取奖励数据并打开奖励界面
function VoidBattlefieldDetailRankView:getRewardDataAndOpenView()
	local myRank = self.myRank or 0
	local idx = self.m_idx or 1
	local found = false
	local index = 0
	local rewardTab = {}
	if myRank > 0 then
		for i = 1, #(self.m_rewardIdTab or {}) do
			local left = self.m_rewardIdTab[i].left
			local right = self.m_rewardIdTab[i].right
			if left <= myRank and myRank <= right then
				if idx == myRank then
					found = true
					index = #rewardTab
				end

				local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. myRank .. ")"
				rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
				local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
				local rwdData = arrayToLuaTable(rwd)
				for _, v in pairs(rwdData) do
					rewardTab[#rewardTab + 1] = v
				end
				break
			end
		end
	end
	for i = 1, #(self.m_rewardIdTab or {}) do
		local left = self.m_rewardIdTab[i].left
		local right = self.m_rewardIdTab[i].right
		if not found then
			if left <= idx and idx <= right then
				found = true
				index = #rewardTab
			end
		end

		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end
	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index)
	PopupViewController:call("addPopupView", view)
end

function VoidBattlefieldDetailRankView:onSearchButtonClick(pSender, event)
	function callback(index)
		self:searchRankInfo(tonumber(index))
	end
	local view = Drequire("game.CommonPopup.CommonInputView"):create(getLang("221129"), callback)
	PopupViewController:call("addPopupView", view)
end

function VoidBattlefieldDetailRankView:searchRankInfo(idx)
	local maxRank = 5000
	if self.maxLocalRank then
		maxRank = tonumber(self.maxLocalRank) or 5000
	end
	if idx <= 3 then
		idx = 3 + 1
	elseif idx > maxRank then
		idx = maxRank
	end
	if idx <= self.m_curMaxRank then
		self:jumpToSearchingRank(idx)
	else
		self.m_isSearching = true
		self.m_searchingRank = idx
		self:getRankData()
	end
end

function VoidBattlefieldDetailRankView:jumpToSearchingRank(idx)
	local minOffsetY = self.ui.m_listNode:getContentSize().height - self.ui.m_listTableView:getContentSize().height
	local maxOffsetY = 0
	local offsetY = minOffsetY + (idx - 3 - 1) * cellHeight
	if offsetY < minOffsetY then
		offsetY = minOffsetY
	elseif offsetY > maxOffsetY then
		offsetY = maxOffsetY
	end
	self.ui.m_listTableView:setContentOffset(cc.p(0, offsetY))
end

return VoidBattlefieldDetailRankView