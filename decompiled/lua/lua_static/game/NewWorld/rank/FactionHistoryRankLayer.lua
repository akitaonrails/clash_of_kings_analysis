local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local baseView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
-- local baseView = cc.Layer
local FactionHistoryRankLayer = class('FactionHistoryRankLayer', baseView)

local REFRESH_LIMIT_TIME = 5
local REFRESH_LIMIT_TIME_TAIL = 5 * 60
local cellHeight = 92
function FactionHistoryRankLayer:create(params)
    local view = FactionHistoryRankLayer.new()
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(view,"CommonRankRealTimeView.ccbi", 0, viewSize, true,
        {'onSwitchBtnClick', 'onAnonymousClick', 'onRefreshButtonClick', 'onSearchButtonClick'})
    view.ctl = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr").getInstance()
	if view:initView(params) then 
    	return view 
    end
end

function FactionHistoryRankLayer:onCleanup()
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
	self.ctl.m_refreshPageDataEvent:remove(self.parsePageData,self)
end



function FactionHistoryRankLayer:initView(params)
	dump("FactionHistoryRankLayer:initView ")
	CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	self.m_switchSprTbl = {'rank_switch_icon.png', 'rank_trophy_icon.png'}
	local configTbl = {}
	local firstShowConfig = Drequire("game.CommonPopup.commonRank.CommonRankConfig"):create(params.id, params.name)
	table.insert(configTbl, firstShowConfig)
	self.m_configTbl = configTbl
	self.m_curConfigIdx = 1
	self.config = configTbl[self.m_curConfigIdx]
    
	self.groupId = params.groupId
    
	 self.m_rewardIdTab = {}
	-- self.FactionRankRewardTbl = {}
	self.m_requestingRewardIdTab = {}
	self.config.allianceType = 3
	self.rankCellNode = self.config:getRankCellNode()
	-- self.ui.m_serchNode:setVisible(true)
	self.m_pageIndex = 0
	self.m_curMaxRank = 0 -- 当前最大的排名
	self.m_isSearching = false -- 是否在查找排名
	self.m_searchingRank = 0 -- 要查找的排名
	self.pageSize = 0
	self.showSearch = true
	self.showMaxNum = true
	self.hideTop3 = params.hideTop3 or false 		-- 不显示top3模式
	self.hideRefreshBtn = params.hideRefreshBtn		-- 不显示刷新按钮
	self.hideMore = params.hideMore
	self.requestInfoCmd = params.requestInfoCmd

	self.ui.m_anonymousNode:setVisible(false)
	local titleTxtId = self.config:getRankTitleDialog()
	self.ui.m_titleLabel:setString(getLang(titleTxtId))
	self.ui.m_anonymousNode:setVisible(false)
	self.ui.m_refreshNode:setVisible(false)
	self.ui.m_swithNode:setVisible(false)

	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl.m_refreshPageDataEvent:add(self.parsePageData,self)
	self:initTableView()
	self:initParticle( )

	local reqParams = {}
	reqParams.requestInfoCmd = "clashKingdom.server.rank.history"
	reqParams.eventName = "m_refreshHistoryViewEvent"

	reqParams.groupId = tonumber(params.groupId)   --轮次
	reqParams.turn = tonumber(params.turn)  

	self.ctl:reqRankInfoWithParam(reqParams)

	self.ui.m_refreshBtn:setVisible(false)
    self.ui.m_refreshRankTxt:setVisible(false)
    self.ui.m_anonymousOpenLabel:setVisible(false)
	self.ui.m_searchTxt:setVisible(false)

    self:RewardRequest(tonumber(params.groupId),tonumber(params.turn))

	return true
end

-- function FactionHistoryRankLayer:initParticle( )
--     self.ui.m_particle:removeAllChildren()
--     local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
--     local plistPath = rootPath.."skinparticle/"
--     local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
--     for k,v in pairs(particles) do
--         local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
--         if particle then 
--             self.ui.m_particle:addChild(particle)
--         end
--     end
-- end

function  FactionHistoryRankLayer:updateHistoryRankViwe(groupId,turnId)
    

	self.m_pageIndex = 0
	self.m_curMaxRank = 0 -- 当前最大的排名
	
	local reqParams = {}
	reqParams.requestInfoCmd = "clashKingdom.server.rank.history"
	reqParams.eventName = "m_refreshHistoryViewEvent"

	reqParams.groupId = tonumber(groupId)   --轮次
	reqParams.turn = tonumber(turnId)  
	self.groupId = groupId
	self.ctl:reqRankInfoWithParam(reqParams)
	self:RewardRequest(tonumber(groupId),tonumber(turnId))

end 
function FactionHistoryRankLayer:refreshView()
	if self.m_configTbl and #self.m_configTbl > 1 then
		self.ui.m_swithNode:setVisible(true)
		local titleTxtId = self.config:getRankTitleDialog()
		self.ui.m_titleLabel:setString(getLang(titleTxtId))
		local switchTxtId = self.config:getSwitchTextDialog()
		self.ui.m_switchTxt:setString(getLang(switchTxtId))
		local sf = CCLoadSprite:call("getSF", self.m_switchSprTbl[self.m_curConfigIdx])
		if sf then
			self.ui.m_sprSwitchRank:setSpriteFrame(sf)
		end		
	end
	if not table.isNilOrEmpty( self.m_cellDataList ) then
		local innerContainer = self.ui.m_tableNode:getChildren()[1]
		local prevePosY = innerContainer:getPositionY()
        self:setTableViewDataSource("m_tableNode", self.m_cellDataList)
		if not self.m_hadInit then
			self.m_hadInit = true
			if self.hideRefreshBtn ~= true then
				self.ui.m_refreshNode:setVisible(true)
			end
		else
		--	innerContainer:setPositionY( prevePosY )
		--	self.ui.m_tableNode:scrollViewDidScroll(self.ui.m_tableNode)
		end
	else

		if  self.m_cellDataList then 
			self:setTableViewDataSource("m_tableNode", self.m_cellDataList)
		end 

	end
end

function FactionHistoryRankLayer:RewardRequest(group,turn)

	--CCInteger:create(value)
	utils.requestServer('clashKingdom.server.rank.reward.group', 
	{{"groupId",CCInteger:create(group)},{"turn",CCInteger:create(turn)}}, nil, function ( tbl )
		  self.rewardData = tbl.rewardStr
		  self.finishSend = tbl.finishSend
		  self:getRewardList()
	end ,nil)
end

function FactionHistoryRankLayer:onDataBack(tbl)
	dump(tbl, "FactionHistoryRankLayer:onDataBack(tbl) tbl is:")
	if table.isNilOrEmpty(tbl) or table.isNilOrEmpty(tbl.serverRanking) then
		LuaController:flyHint("", "", getLang("138130")) -- 138130=暂无记录
		GameController:call("removeWaitInterface")
		self.m_cellDataList = {} 
		self:refreshView()
		return
	end
	for k, v in pairs(tbl.serverRanking) do
		v.name = getLang("671946")..v.faction
	end
	self.pageSize = 1
	self.totalPageNum = 1
	self.maxShowNum = #tbl.serverRanking
	self.myRank = tonumber(tbl.selfRanking)
	self.m_isShowName = false
	self.m_cellDataList = {}
	-- self:refreshAnonymousView()
	self:parsePageData(tbl.serverRanking)

	self:refreshView()
end

function FactionHistoryRankLayer:parsePageData(rankPage)
	local cellDataList = {}
	self.m_curMaxRank = self.m_curMaxRank or 1
	local maxRankUpdate = false
	if rankPage and #rankPage > 0 then
		table.sort( rankPage, function(a, b)
			return atoi(a.rank) < atoi(b.rank)
		end)
		local _rank = tonumber(rankPage[#rankPage].rank)
		if _rank > self.m_curMaxRank then
			self.m_curMaxRank = _rank
			maxRankUpdate = true
		end
	end
	-- rankPage头部处理
	if self.m_pageIndex == 0 then
		if self.hideTop3 == false then
			local top3List = {rankPage[1], rankPage[2], rankPage[3]}
			local top3Data = self:createTop3CellData(top3List)
			table.insert(cellDataList, top3Data)
		end
		local titleCellData = self:createTitleCellData()
		table.insert(cellDataList, titleCellData)
		-- 计算我的排名
		if self.hideTop3 == false and self.m_selfrank and next(self.m_selfrank) then
			local myRankNum = atoi(self.m_selfrank.rank)
			if self.m_selfrank.score then
				local myCellData = {
					type = 1,
					parent = self,
					data = self.m_selfrank,
					config = self.config
				}
				myCellData.callback = function(x)
					self:onRewardButtonClick(tonumber(x))
				end
				myCellData.dataType = 0 -- 排名数据
				myCellData.showSearch = self.showSearch
				myCellData.searchCallback = function(x)
					self:searchRankInfo(tonumber(x))
				end
				myCellData.parent = self
				myCellData.isSelf = true
				myCellData.maxShowNum = self.maxShowNum
				table.insert(cellDataList, myCellData)
			end
		end
	end

	-- rankPage数据处理
	if #rankPage > 0 then
		local start = 1
		if self.hideTop3 == false then
			if self.m_pageIndex == 0 then
				start = 4
			end
		end
		for i = start, #rankPage do
			local cellData = {
				type = 1,
				parent = self,
				data = rankPage[i],
				config = self.config
			}
			-- 为 cell 添加查看奖品的回调
			cellData.callback = function(x)
				self:onRewardButtonClick(tonumber(x))
			end
			cellData.dataType = 0 -- 排名数据
			if i == 1 then
				cellData.checkPageDataUpdate = function(x)
					self:onCheckPageDataUpdate(tonumber(x))
				end
			end
			table.insert(cellDataList, cellData)
		end
	end

	-- rankPage尾部处理
	self.m_cellDataList = self.m_cellDataList or {}
	if maxRankUpdate or self.m_isSearching then
		if #self.m_cellDataList >= 1 then
			table.remove(self.m_cellDataList, #self.m_cellDataList)
		end
		if self.hideMore ~= true and self.m_pageIndex + 1 < self.totalPageNum then
			local cellData = {
				type = 2,
				data = {
					dataType = 1,
					getMoreRank = function()
						self.m_pageIndex = self.m_pageIndex + 1
						self.m_refreshMore = true
						self.reqPreIndexData = true
						self:reqData()
					end
				}, -- 获取更多
				config = self.config
			}
			table.insert(cellDataList, cellData)
		else
			if self.m_isSearching then
				self.m_searchingRank = self.m_curMaxRank
			end
			local cellData = {
				type = 2,
				data = {
					dataType = 2
				},
				config = self.config
			}
			table.insert(cellDataList, cellData)
		end
	end
	-- 数据更新
	if not table.isNilOrEmpty(cellDataList) then
		for k,v in ipairs(cellDataList) do
			local idx = self.m_pageIndex * self.pageSize + k
			self.m_cellDataList[idx] = v
		end
	end

end

function FactionHistoryRankLayer:reqData()
	GameController:call("showWaitInterface")
	local params = self.config:getReqParams(self.m_pageIndex)
	self.ctl:requestPageInfo(params)
end

function FactionHistoryRankLayer:onCheckPageDataUpdate(idx)
	if self.m_refreshMore then
		return
	end
	local cellIdx = idx+1
	local cellData = self.m_cellDataList[cellIdx]
	if table.isNilOrEmpty(cellData) then
		return
	end
	if self.m_lastUpdateIdx ~= cellIdx then
		local pageIdx = math.floor(cellIdx/self.pageSize)
		local timeCount = getTimeStamp() - math.floor(atoi(cellData.data.updateTime) / 1000)
		self.m_lastUpdateIdx = cellIdx
		if (pageIdx < 5 and timeCount > REFRESH_LIMIT_TIME)
		or (pageIdx > 4 and timeCount > REFRESH_LIMIT_TIME_TAIL) then
			self.m_pageIndex = pageIdx
			-- self.reqPreIndexData = true
			-- self:reqData()
		end
	end
end

function FactionHistoryRankLayer:jumpToSearchingRank(idx)
	local minOffsetY = self.ui.m_contentNode:getContentSize().height - self.ui.m_tableNode:getContentSize().height
	local maxOffsetY = self.ui.m_contentNode:getContentSize().height
	local offsetY = minOffsetY + (idx - 4 - 1) * cellHeight
	if offsetY < minOffsetY then
		offsetY = minOffsetY
	elseif offsetY > maxOffsetY then
		offsetY = maxOffsetY
	end
	self.ui.m_tableNode:setContentOffset(cc.p(0, offsetY))
end

function FactionHistoryRankLayer:onEnter()
	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then
			rewardId = ref:getCString()
		end
		if self.m_requestingRewardIdTab[self.groupId] and #self.m_requestingRewardIdTab[self.groupId] > 0 then
			for i = 1, #self.m_requestingRewardIdTab[self.groupId] do
				if rewardId == self.m_requestingRewardIdTab[self.groupId][i] then
					table.remove(self.m_requestingRewardIdTab[self.groupId], i)
					break
				end
			end
			if #self.m_requestingRewardIdTab[self.groupId] == 0 then
				GameController:call("removeWaitInterface")
				self:getRewardDataAndOpenView()
			end
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function FactionHistoryRankLayer:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FactionHistoryRankLayer:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionHistoryRankLayer:hasReward()
    if string.isNilOrEmpty(self.config:getRewardTbl()) == false 
    or string.isNilOrEmpty(self.config:getRewardId()) == false then
		return true
	end
	return false
end

function FactionHistoryRankLayer:onRewardButtonClick(idx)
	if self:hasReward() and (self.FactionRankRewardTbl and #self.FactionRankRewardTbl > 0) then
		-- 打点需求
		local rankName = self.config:getRankName() or ""
		local groupName = self.config:getRankGroupType() or ""

		self.m_idx = idx
		self:getRewardDataWithCheck()
	end
end

function FactionHistoryRankLayer:getRewardList()

	if (not self.rewardData) or  self.rewardData == ""  then
		-- body
		return 
	end
	self.FactionRankRewardTbl = {}

	local _array = string.split(self.rewardData,"#")

	for  key, v in pairs(_array) do 
       
		local _array1 =  string.split(v,",")

		local  _tittle = string.split(_array1[1],";")


        local index = #self.FactionRankRewardTbl + 1

		self.FactionRankRewardTbl[index] = {}

		self.FactionRankRewardTbl[index].Tittle = _tittle[1]
		-- _tittle[1]

		local rewardStr = "0-0;".._tittle[2].."|".._array1[2]

		self.FactionRankRewardTbl[index].Reward = rewardStr
	end

end 
function FactionHistoryRankLayer:parseRewardId()  
	if not self.m_rewardIdTab[self.groupId] then
		self.m_rewardIdTab[self.groupId] = {}
		
		local xmlName = self.config:getRewardTbl()
		local rewardId = self.config:getRewardId()
     
		 for k,v in pairs(self.FactionRankRewardTbl) do
			-- body
			 local data = v
			 local rwdIdx = string.split(data.Tittle, "-")

			if #rwdIdx >= 2 then
				self.m_rewardIdTab[self.groupId][#self.m_rewardIdTab[self.groupId] + 1] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId =  data.Reward}
			elseif #rwdIdx >= 1 then
				self.m_rewardIdTab[self.groupId][#self.m_rewardIdTab[self.groupId] + 1] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = data.Reward}
			end
		 end
	end
end

function FactionHistoryRankLayer:getRewardTable(rewardString)

	local rewardtbl = string.split(rewardString,"|")
    local  rewardIdtbl = {}
	for k,v in pairs(rewardtbl) do 
		local _data = string.split(v,";")
		if _data and _data[2] and _data[2] ~= "" then
			-- body
			rewardIdtbl[_data[2]] = _data[2] --剔除相同的奖励id
		end
	end 
	return rewardIdtbl
end
-- 检查奖励数据
function FactionHistoryRankLayer:checkRewardData()
    self:parseRewardId()
	if not self.m_requestingRewardIdTab[self.groupId] then 
		
		self.m_requestingRewardIdTab[self.groupId] = {}

		local tmpTbl = {}
		local   rewardIdTab  = self:getRewardIdTab()
		for i = 1, #rewardIdTab do
			
			local  _rewardtbl  = self:getRewardTable(rewardIdTab[i].rewardId)
			for k,v in pairs(_rewardtbl) do
				local rwd = GlobalData:call("getCachedRewardData",v)
				local rwdData = arrayToLuaTable(rwd)
				if #rwdData == 0 then
					tmpTbl[k] = v --再次剔除相同id
				end
			end 

		end
		

		for k,v in pairs(tmpTbl) do 
			self.m_requestingRewardIdTab[self.groupId][#self.m_requestingRewardIdTab[self.groupId] + 1] = v
		end 
	end 
end

-- 获取奖励数据（没有时向服务器请求）
function FactionHistoryRankLayer:getRewardDataWithCheck()

	self:checkRewardData()
	if #self.m_requestingRewardIdTab[self.groupId] == 0 then
		self:getRewardDataAndOpenView()
	else
		GameController:call("showWaitInterface")
		GlobalData:call("shared"):call("requestMultiRewardData", self.m_requestingRewardIdTab[self.groupId])
	end
end

function FactionHistoryRankLayer:getRewardIdTab()
	return self.m_rewardIdTab[self.groupId]
end 
-- 获取奖励数据并打开奖励界面
function FactionHistoryRankLayer:getRewardDataAndOpenView()
	local myRank = self.myRank or 0

	local idx = self.m_idx or 1
	local found = false
	local index = 0
	local rewardTab = {}

	local  rewardIdTab = self:getRewardIdTab()
	if myRank > 0 then
		for i = 1, #(rewardIdTab or {}) do
			local left = rewardIdTab[i].left
			local right = rewardIdTab[i].right
			if left <= myRank and myRank <= right then
				if idx == myRank then
					found = true
					index = #rewardTab
				end
				local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. myRank .. ")"
				rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}

				local   rewardTbl = string.split(rewardIdTab[i].rewardId,"|")
				for _, v in pairs(rewardTbl) do
					rewardTab[#rewardTab + 1] = v
				end
				break
			end
		end
	end
	for i = 1, #(rewardIdTab or {}) do
		local left = rewardIdTab[i].left
		local right = rewardIdTab[i].right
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

	    local   rewardTbl = string.split(rewardIdTab[i].rewardId,"|")
	    for _, v in pairs(rewardTbl) do
			rewardTab[#rewardTab + 1] = v
		end
	end

	local titleName = getLang(self.config:getRewardTitle())
      
	local tipsDes =   getLang("221122") 
      if self.finishSend then
		-- body
		tipsDes =   tonumber(self.finishSend)   == 0 and getLang("52248080") or getLang("52248081")
	  end

	self:showRewardView(rewardTab, index, titleName, tipsDes)
end

function FactionHistoryRankLayer:showRewardView(rewardTab, index, titleName, tipsDes)

    
	local view = Drequire("game.NewWorld.rank.FactionRankRewardView"):create(rewardTab, index, titleName, tipsDes)
	PopupViewController:call("addPopupView", view)
end


return FactionHistoryRankLayer