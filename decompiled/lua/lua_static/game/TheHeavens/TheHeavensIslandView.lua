-- 天空之境-岛屿列表/怪列表
local TheHeavensIslandView = class("TheHeavensIslandView", function( )
	return PopupBaseView:create()
end)

function TheHeavensIslandView:create(infoType,fightTotalPower)
	local view = TheHeavensIslandView.new()
	Drequire("game.TheHeavens.TheHeavensIslandView_ui"):create(view, 0)
	if view:initView(infoType,fightTotalPower) then return view end
end

function TheHeavensIslandView:initView(infoType,fightTotalPower)
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIslandIcon_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensMonsterIcon_face")
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.infoType = infoType
	self.fightTotalPower = fightTotalPower
	local exploreInfo = self.thCtrl:getInfo()
	self.curIslandId = exploreInfo.landId
	self.exploreLv = atoi(exploreInfo.exploreLv)
	self:initData()
	self:createTableView()
	local titleStr = self.infoType == 1 and getLang("52027181") or getLang("52691126")
	self.ui.m_titleLabel:setString(titleStr)

	return true
end

function TheHeavensIslandView:onCloseButtonClick()
	self:call("closeSelf")
end

function TheHeavensIslandView:gridAtIndex(tab, idx)
	if (idx >= #self.m_data) then 
		return 
	end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]
	if not cell then
		cell = Drequire("game.TheHeavens.TheHeavensIslandCell"):create()
	end
	data.showType = self.infoType
	cell:refreshCell(data, idx, data.showType, self.fightTotalPower) 
	return cell
end

function TheHeavensIslandView:numberOfCellsInTableView(tab)
	return #self.m_data
end

function TheHeavensIslandView:numberOfGridsInCell(tab)
	return 1
end

function TheHeavensIslandView:gridSizeForTable(tab, idx)
	if idx ~= nil then
		local data = self.m_data[idx + 1]
		if data and table.isNilOrEmpty(data.rewardTbl) then 
			return 540, 165
		end
		if data and self.infoType == 1 and not string.isNilOrEmpty(data.cost_item) then 
			return 540, 435
		end
	end
	return 540, 305
end

function TheHeavensIslandView:createTableView()
	self.ui.m_nodeTableView:removeAllChildren()
	local listSize = self.ui.m_nodeTableView:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_nodeTableView:addChild(self.m_tableView)

	self.m_tableView:reloadData()
end

local MAX_RATE = 1000000 --服务器用特殊款
function TheHeavensIslandView:initData()
	self.m_data = {}
	if self.infoType == 1 then
		local landData = {}
		local landList,refreshCfg,totalRate = self:getCurLevelIsLands()
		for i, value in ipairs(landList or {}) do
			local monsterData = {}
			local islandId = value.id
			local islandData = self.thCtrl:getLandCfgById(islandId)
			islandData.rewardTbl = self:getDropRewards(islandData)
			local rate = (tonumber(value.rate) / totalRate) * MAX_RATE
			islandData.rate = rate
			table.insert(landData, #landData+1, islandData)
		end
		self.m_data = landData
	else
		local islandData = self.thCtrl:getLandCfgById(self.curIslandId)
		self.m_data = self:getMonstersByIsland(islandData)
	end
end

-- 获取岛屿的掉落奖励
function TheHeavensIslandView:getDropRewards(islandData)
	if string.isNilOrEmpty(islandData) or string.isNilOrEmpty(islandData.item) then return {} end
	local m_rewards = {}
	local tempItemTbl = string.split(islandData.item, ";") 
	for index, _itemid in ipairs(tempItemTbl) do
		table.insert(m_rewards, {type=getRewardType(_itemid), value={itemId=_itemid,num=0}})
	end
	return m_rewards
end

-- 获取岛屿的怪
function TheHeavensIslandView:getMonstersByIsland(islandData)
	if string.isNilOrEmpty(islandData) or string.isNilOrEmpty(islandData.monster) then return {} end
	local monsterData = {}
	local monsterArr = string.split(islandData.monster, "|")
	local totalRate = 0
	for k, value in ipairs(monsterArr) do
		local valueArr = string.split(value, ";")
		totalRate = totalRate + atoi(valueArr[2])
	end
	for k, value in ipairs(monsterArr) do
		local valueArr = string.split(value, ";")
		local monsterId = valueArr[1]
		local mData = self.thCtrl:getMonsterById(monsterId)
		if mData then
			mData.monsterId = monsterId
			if islandData.id == self.curIslandId then
				local rate = (atoi(valueArr[2]) / totalRate) * MAX_RATE
				mData.rate = rate
				table.insert( monsterData, #monsterData + 1, mData )
			end
		end
	end
	if not table.isNilOrEmpty(monsterData) then
		table.sort(monsterData, function(a, b)
			local aOrder = atoi(a.cfg.order)
			local bOrder = atoi(b.cfg.order)
			if aOrder ~= bOrder then
				return aOrder < bOrder
			else
				return atoi(a.monsterId) < atoi(b.monsterId)
			end
		end)
	end
	return monsterData
end

function TheHeavensIslandView:getCurLevelIsLands()
	local skyIslandRefreshCfg = CCCommonUtilsForLua:getGroupByKey("sky_island_refresh") or {}
	local refreshCfg = {}
	for key, v in pairs(skyIslandRefreshCfg) do
		if v.sky_level then 
			local levelArr = string.split(v.sky_level, "-")
			if levelArr and #levelArr>1 and (self.exploreLv >= tonumber(levelArr[1]) and self.exploreLv <= tonumber(levelArr[2]))then
				refreshCfg = v
			end
		end
	end
	local arr = {}
	local totalRate = 0
	if not table.isNilOrEmpty(refreshCfg) then
		local landList = string.split(refreshCfg.island_id, ";")
		local rateArr =  string.split(refreshCfg.weight, ";")
		for index, landId in ipairs(landList) do
			if self:checkRequirementDevice(landId) then
				if self:checkExploreCosts(landId) then
					table.insert(arr, {id=landId,rate=atoi(rateArr[index])})
					totalRate = totalRate + atoi(rateArr[index])
				else
					table.insert(arr, {id=landId,rate=0})
				end
			end
		end
	end
	table.sort(arr, function(a,b)
		if a.rate ~= b.rate then
			return atoi(a.rate) > atoi(b.rate)
		else
			return atoi(a.id) < atoi(b.id)
		end
	end)
	return arr,refreshCfg,totalRate
end

function TheHeavensIslandView:getIslandRate(landList, islandId)
	local total = 0
	for k, v2 in pairs(landList) do
		total = total + tonumber(v2.rate)
	end
	for k, v in pairs(landList) do
		local rate = tonumber(v.rate) / total
		if islandId == k then
			return rate
		end
	end
	return nil
end

function TheHeavensIslandView:checkRequirementDevice(islandId)
	local landCfg =  self.thCtrl:getLandCfgById(islandId)
	if not landCfg then return false end
	local devicesStr = landCfg.requirement_device_level
	if not devicesStr then return true end

	local devicesArr =  string.split(devicesStr, "|")
	for _, str in pairs(devicesArr) do
		local deviceTbl = string.split(str, ";")
		if deviceTbl and #deviceTbl>1 then
			local curLevel = self.thCtrl:getDeviceLevelById(deviceTbl[1])
			return curLevel >= atoi(deviceTbl[2])
		end
	end
	return true
end

function TheHeavensIslandView:checkExploreCosts(islandId)
	local landData = self.thCtrl:getLandCfgById(islandId)
	local canExplore = true
	if landData and not string.isNilOrEmpty(landData.cost_item) then
		local costArr = string.split(landData.cost_item, "|")
		for key, value in pairs(costArr or {}) do
			local tempTbl = string.split(value, ";")
			if not table.isNilOrEmpty(tempTbl) then 
				local itemId = tempTbl[1]
				local num = tonumber(tempTbl[2])
				local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
				local count = toolInfo and toolInfo:call("getCNT") or 0
				if count < num then
					return false
				end
			end
		end
	end
	return canExplore
end

return TheHeavensIslandView