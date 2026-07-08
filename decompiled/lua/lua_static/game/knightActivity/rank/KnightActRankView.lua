local KnightActRankView = class("KnightActRankView",cc.Layer)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local cellHeight = 92
local playerListPageSize = 30
local serverListPageSize = 20

--1-本服 2-全服 3-服务器全服
function KnightActRankView:ctor(viewSize,type)
    Drequire("game.knightActivity.rank.KnightActRankView_ui"):create(self,0,viewSize)
    if type == nil then type = 1 end
    self.m_type = type
    self:initView()
end

function KnightActRankView:initView()
	self:initButtonState()
	CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	CCLoadSprite:call("loadDynamicResourceByName", KnightActConstData.dynamicRes.honour)
    self.m_pageIndex = 0
    self.m_pageSize = playerListPageSize
	self.controller = require("game.knightActivity.rank.KnightActRankController"):getInstance()

	self.m_endAt = nil
	self:updateUI()

	self.m_curMaxRank = 0 -- 当前最大的排名
	self.m_isSearching = false -- 是否在查找排名
	self.m_searchingRank = 0 -- 要查找的排名
	self:reqData()
	self._contentOffset = nil
	self:initTableView()
	self:initKnightLevelData()	
	return true
end

--请求界面信息
function KnightActRankView:reqData()
	self._contentOffset = self.ui.m_listTableView:getContentOffset()
	self.controller:reqRankData(self.m_type,self.m_pageIndex,self.m_pageSize)
end

function KnightActRankView:onEnter()
	self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry =
		tonumber(
		self:getScheduler():scheduleScriptFunc(
			function(dt)
				self:onEnterFrame(dt)
			end,
			1,
			false
		)
	)
	registerScriptObserver(self, self.getPlayerRankData, KnightActConstData.NOTIFI.getRankData)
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
end

function KnightActRankView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	self:getScheduler():unscheduleScriptEntry(self.entry)
	unregisterScriptObserver(self, KnightActConstData.NOTIFI.getRankData)
end

function KnightActRankView:initButtonState( )
	self.typeButton = {
		{button = self.ui.m_localBtn, text = "682218", type = 1},
		{button = self.ui.m_allPlayerBtn, text = "682219", type = 2},
		{button = self.ui.m_serverBtn, text = "682220", type = 3}
	}
	for k,v in pairs(self.typeButton) do
		CCCommonUtilsForLua:setButtonTitle(v.button, getLang(v.text))
		v.button:setEnabled(self.m_type ~= v.type)
	end	
end

function KnightActRankView:onClickLocalPlayerBtn()
	self.m_type = 1
	self.m_pageIndex = 0
	self.m_pageSize = playerListPageSize
	self.m_rankMap = {}
	for k,v in pairs(self.typeButton) do		
		v.button:setEnabled(self.m_type ~= v.type)
	end
	self:reqData()
	self:initTableView()
	self._contentOffset = nil
end

function KnightActRankView:onClickAllPlayerBtn()
	self.m_type = 2
	self.m_pageIndex = 0
	self.m_pageSize = playerListPageSize
	self.m_rankMap = {}
	for k,v in pairs(self.typeButton) do		
		v.button:setEnabled(self.m_type ~= v.type)
	end
	self:reqData()
	self:initTableView()
	self._contentOffset = nil
end

function KnightActRankView:onClickServerBtn()
	self.m_type = 3
	self.m_pageIndex = 0
	self.m_pageSize = serverListPageSize
	self.m_rankMap = {}
	for k,v in pairs(self.typeButton) do		
		v.button:setEnabled(self.m_type ~= v.type)
	end
	self:reqData()
	self:initTableView()
	self._contentOffset = nil
end

function KnightActRankView:closeSelf()
	self:removeFromParent()
end

function KnightActRankView:getPlayerRankData()
	local rankPage, selfRank, totalSize = self.controller:getRankDataByGroup(self.m_type)
	self.myRank = selfRank
	-- dump(rankPage, "hxq KnightActRankView:rankDataSuccess", 10)
	self.m_endAt = self.controller.calcEndTime
	self:updateUI()

	if #rankPage == 0 then
		LuaController:flyHint("", "", getLang("138130")) -- 138130=暂无记录
	end
	-- self.m_pageIndex = math.floor(atoi(rankPage[#rankPage].index) / self.m_pageSize)

	self.m_rankMap = self.m_rankMap or {}

	if #self.m_rankMap >= 1 then
		table.remove(self.m_rankMap, #self.m_rankMap)
	end
	
	local list = {}
	if self.m_pageIndex == 0 then
		-- 初始化界面
		local top3List = {rankPage[1], rankPage[2], rankPage[3]}
		local top3Data = self:createTop3CellData(top3List)		
		table.insert(list, top3Data)
				
		local titleCellData = self:createTitleCellData()
		table.insert(list, titleCellData)
	end
	if #rankPage > 0 then
		-- 为 cell 添加查看奖品的回调
		local start = 1
		if self.m_pageIndex == 0 then
			start = 4
		end
		for i = start, #rankPage do
			local cellData = {
				type = 1,
				parent = self,
				data = rankPage[i]
			}
			cellData.dataType = 0 -- 排名数据
			table.insert(list, cellData)
		end
	end
	

	if #rankPage <= 0 or atoi(rankPage[#rankPage].index) >= totalSize -1 then
		local cellData = {
			type = 2,
			data = {
				dataType = 2
			},
		}
		table.insert(list, cellData)
	else
		local cellData = {
			type = 2,
			data = {
				dataType = 1,
				getMoreRank = function()
					self:reqData()
				end
			}, -- 获取更多
		}
		table.insert(list, cellData)
	end

	for _, v in ipairs(list) do
		table.insert(self.m_rankMap, v)
	end
	self.cellDataList = self.m_rankMap	
	self.ui:setTableViewDataSource("m_listTableView", self.m_rankMap)
	if self._contentOffset ~= nil then
		self.ui.m_listTableView:setContentOffset(self._contentOffset)		
	end	
	-- 增加页数
	self.m_pageIndex = self.m_pageIndex + 1
end

function KnightActRankView:createTop3CellData(tbl)	
	local path = "game.knightActivity.rank.KnightActRankTop3Node"
	local top3Data = {
		type = 4,
		parent = self,
		data = {
			rankList = tbl,
			luaFile = path,
			showInfoView = function()
				self:onClickShowInfoView()
			end
		},
	}
	return top3Data
end

function KnightActRankView:initTableView()
	local listSize = self.ui.m_listNode:getContentSize()
	self.ui.m_listTableView:setContentSize(listSize)
	local cell_path = "game.knightActivity.rank.KnightActRankPlayerCell"
	local cell_ccbi = "KnightActRankPlayerCell"
	if self.m_type == 3 then
		cell_path = "game.knightActivity.rank.KnightActRankKingdomCell"
		cell_ccbi = "KnightActRankKingdomCell"
	end
	Drequire("Editor.TableViewSmoker"):createView(self.ui,"m_listTableView",cell_path,1,10,cell_ccbi)

	self.cellDataList = {
		self:createTop3CellData(),
		self:createTitleCellData()
	}
	self.ui:setTableViewDataSource("m_listTableView", self.cellDataList)
end

function KnightActRankView:cellSizeForTable(tv, idx)
	if not self.cellDataList then
		return 0, 0
	end
	local data = self.cellDataList[idx + 1]
	if data then
		if data.type == 1 then
			return 574, 92
		elseif data.type == 2 then
			return 574, 92
		elseif data.type == 3 then
			return 576, 80
		else
			return 576, 420
		end
	else
		return 0, 0
	end
end

function KnightActRankView:onEnterFrame(dt)
	self:updateUI()
end

function KnightActRankView:updateUI()
	if self.m_endAt and self.m_endAt > 0 then
		local leftTime = self.m_endAt - getTimeStamp()
		if leftTime > 0 then
			self.ui.m_timeLabel:setString(getLang("682221", CC_SECTOA(leftTime)))
		else			
			self.ui.m_timeLabel:setString(getLang("682222")) --考核结算中…
		end
	else
		self.ui.m_timeLabel:setString("")
	end
end

function KnightActRankView:createTitleCellData(  )
	--682227=领主 682228=骑士等级 682229=上期荣誉
	--682233=王国 682234=总数 682235=总积分 682236=上期通过
	local titleStr = self.m_type == 3 and "682233;682234;682235;682236" or "682227;682228;682229"
	local titleInfo = string.split(titleStr, ";")
	local dialogId1 = titleInfo[1]
	local dialogId2 = titleInfo[2]
	local dialogId3 = titleInfo[3]
	local dialogId4 = titleInfo[4] or "682236"
	local titleCellData = {
		type = 3,
		parent = self,
		data = {
			name = getLang(dialogId1),
			power = getLang(dialogId2),
			server = getLang(dialogId3),
			number = getLang(dialogId4)	
		},
	}
	return titleCellData
end

function KnightActRankView:onClickShowInfoView()
	--王国骑士排行积分规则展示
	local function showKnightScoreView()
		-- dump("hxq showKnightScoreView... ")
		local view = Drequire("game.knightActivity.rank.knightActRankScoreView").new(self.m_rewardIdTab)
		if view then
			PopupViewController:call("addPopupView", view)
		end
	end
	--每日奖励
	local function showDailyRewardView()
		self:checkRewardData()

		if #self.m_requestingRewardIdTab == 0 then
			self:getRewardDataAndOpenView()
		else
			GameController:call("getInstance"):call("showWaitInterface")
			GlobalData:call("requestMultiRewardData", self.m_requestingRewardIdTab)
		end
		
	end

	if self.m_type == 3 then
		showKnightScoreView()
	else
		showDailyRewardView()
	end
end

function KnightActRankView:initKnightLevelData()
	self.m_rewardIdTab = {}
	local level_xml = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.level)
	for k,v in pairs(level_xml or {}) do
		local index = tonumber(v.knight_level)*1000 + tonumber(v.knight_sub_level)
        table.insert(self.m_rewardIdTab,{id=v.id, index=index,rewardId=v.daily_reward, rank_score=v.rank_score, name = v.name, level = v.knight_level, subLevel = v.knight_sub_level})
	end
	table.sort(self.m_rewardIdTab,function(a,b)
		return a.index < b.index
	end)
end

function KnightActRankView:checkRewardData()
	self.m_requestingRewardIdTab = {}
	for i = 1, #self.m_rewardIdTab do
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then
			self.m_requestingRewardIdTab[#self.m_requestingRewardIdTab + 1] = self.m_rewardIdTab[i].rewardId
		end
	end
end

function KnightActRankView:getRewardDataAndOpenView()
	local rewardTab = {}
	--展示奖励界面
	for i = 1, #(self.m_rewardIdTab or {}) do
		local titleStr = getLang(self.m_rewardIdTab[i].name).."+"..self.m_rewardIdTab[i].subLevel
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end

	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, 0, getLang("682225"), getLang("682226"))
	PopupViewController:call("addPopupView", view)
end

return KnightActRankView
