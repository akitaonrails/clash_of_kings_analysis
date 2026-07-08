-- @Author: yanwei
-- @Date: 2022-02-25 16:31:43
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 16:31:43
-- 圣器 数据类
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local RelicModel = class('RelicModel', BaseModel)

function RelicModel:init(  )
	self.control = RelicController:getInstance()
	self.m_loadData = false
	-- self._data 数据
	self._data.buildingList = {}
	self.m_luckInfo = nil -- 抽奖信息
end

function RelicModel:parse( tbl )
	self.super.parse(self, tbl)
	-- 圣器列表
	self._data.relicList = self._data.relicList or {}
	-- 建筑列表
	self._data.buildingList = self._data.buildingList or {}
	self:initBaseConfig()
	self:initGroupIds()
	self.m_loadData = true
end

function RelicModel:setBaseConfig(relicObj)
	-- 为信物设置基础配置信息
	local configModel = self.control:getConfigModel()
	local relicId = relicObj.relicId
	local baseConfig = configModel:getRelicById(relicId)
	relicObj.baseConfig = baseConfig
end

function RelicModel:initBaseConfig()
	-- 初始化基础信息
	local relicList = self:getRelicList()
	for k, v in pairs(relicList) do
		self:setBaseConfig(v)
	end
end

function RelicModel:initGroupIds()
	-- 解锁的组
	local groupIds = self._data.groupIds or {}
	-- 转成字典
	local ret = {}
	for i,v in ipairs(groupIds) do
		ret[v] = v
	end
	self._data.groupIds = ret
end

function RelicModel:checkGroupState(groupId)
	-- 检查组解锁
	local groupIds = self._data.groupIds or {}
	return not not groupIds[groupId]
end

function RelicModel:getRelicList()
	-- 圣器列表
	return self._data.relicList or {}
end

function RelicModel:getRelicById(relicId)
	-- 取圣器
	local list = self:getRelicList()
	return list[relicId]
end

function RelicModel:isLoadDone( ... )
	-- 是否加载完数据
	return self.m_loadData
end

function RelicModel:parseGetLuckInfo(tbl)
	-- 圣器奖池信息
	self.m_luckInfo = tbl
end

function RelicModel:parseLuckDraw(tbl)
	-- 抽奖
	self.m_luckInfo = self.m_luckInfo or {}
	self.m_luckInfo.relicDraws = tbl.relicDraws
	self.m_luckInfo.luckNum = tbl.luckNum
	-- 加圣器
	local relicList = tbl.relicList or {}
	for k,v in pairs(relicList) do
		self:addRelic(v)
	end
end

-- 抽卡锁定
function RelicModel:parseLocking(tbl)
	local index = tbl.index
	local drawObj = self:getRelicDrawObj(index)
	if drawObj then
		drawObj.lock = tbl.lock
	end
end

--积分兑换
function RelicModel:parseExchangeRelic(tbl)
	local relicObj = tbl.relicObj
	local luckNum = tbl.luckNum
	local luckInfo = self:getRelicLuckInfo() or {}
	if not string.isNilOrEmpty(luckNum) then
		luckInfo.luckNum = luckNum
	end
	if not table.isNilOrEmpty(relicObj) then
		self:addRelic(relicObj)
	end
end

--解锁供奉圣器槽位
function RelicModel:parseUnlockSlotPos(tbl)
	local buildingObj = tbl.buildingObj
	if not table.isNilOrEmpty(buildingObj) then
		local buildingMap = self._data.buildingList or {}
		buildingMap[buildingObj.buildingId] = buildingObj
	end
end

--安装供奉圣器
function RelicModel:parseConsecrate(tbl)
	local buildingList = tbl.buildingList
	if not table.isNilOrEmpty(buildingList) then
		local buildingMap = self._data.buildingList or {}
		for k,v in pairs(buildingList) do
			buildingMap[v.buildingId] = v
		end
		-- change relic
		local relicObjs = tbl.relicObjs or {}
		for k,v in pairs(relicObjs) do
			local relicObj = self:getRelicById(v.relicId)
			if relicObj then
				relicObj.buildingId = v.buildingId
			end
		end
	end
end

--卸载供奉圣器
--[[
	bulidingObj  变化的建筑
    relicObj 变化了的圣器对象
]]
function RelicModel:parseUnconsecrate(tbl)
	local buildingObj = tbl.buildingObj
	local relicObj = tbl.relicObj
	if not table.isNilOrEmpty(buildingObj) then
		local buildingMap = self._data.buildingList or {}
		buildingMap[buildingObj.buildingId] = buildingObj
	end
	if not table.isNilOrEmpty(relicObj) then
		local obj = self:getRelicById(relicObj.relicId)
		if obj then
			obj.buildingId = relicObj.buildingId
		end
	end
end

--升级圣器
function RelicModel:parseUpLevelRelic(tbl)
	local relicObj = tbl.relicObj
	if not table.isNilOrEmpty(relicObj) then
		self:addRelic(relicObj)
	end
end

--推送圣器相关任务
function RelicModel:parseRelicTasks(tbl)
	local groupIds = tbl.groupIds
	local buildingList = tbl.buildingList
	if not table.isNilOrEmpty(groupIds) then
		self._data.groupIds = groupIds
		self:initGroupIds()
	end
	if not table.isNilOrEmpty(buildingList) then
		-- 增量更新
		local buildingMap = self._data.buildingList or {}
		for k,v in pairs(buildingList) do
			buildingMap[v.buildingId] = v
		end
	end
end

function RelicModel:getRelicDrawObj(index)
	-- 奖池抽卡信息 index下标
	index = tostring(index)
	local luckInfo = self:getRelicLuckInfo()
	luckInfo = luckInfo or {}
	local relicDraws = luckInfo.relicDraws or {}
	for i,v in ipairs(relicDraws) do
		if v.index == index then
			return v
		end
	end
	return nil
end

function RelicModel:mergeRelicObj(oldObj, newObj)
	-- 合并
	for k, v in pairs(newObj) do
		oldObj[k] = v
	end
end

function RelicModel:addRelic(relicObj)
	-- 获得圣器
	local relicList = self:getRelicList()
	local oldObj = relicList[relicObj.relicId]
	if oldObj then
		self:mergeRelicObj(oldObj, relicObj)
	else
		self:setBaseConfig(relicObj)
		relicList[relicObj.relicId] = relicObj
	end
end

function RelicModel:getTaskInfo(type, value, num, desc)
	-- 判断解锁条件
	--[[
	//圣器解锁类型
    //（1）	建筑等级
    RELIC_TASK_BULIDING_LEVEL(340),
    //（2）	领主等级
    RELIC_TASK_USER_LEVEL(341),
    //（3）	魔宠等级
    RELIC_TASK_MAGIC_PET_LEVEL(342),
    //（4）	英雄等级
    RELIC_TASK_HERO_LEVEL(343),

    //（5）	竞技场排名 todo 需要知道活动Id
    RELIC_UNLOCK_TASK_ARENA_RANK(344),
    //（6）	竞技场进青铜、白银、黄金，123阶 todo 需要知道活动Id
    RELIC_UNLOCK_TASK_STAGE(345),
    //（7）	觉醒英雄数量
    RELIC_UNLOCK_AWAKEN_HERO_COUNT(346), 
	]]
	local task = {type = type, value = value, num = num}
	if type == '340' then
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "building", value, "name")
		task.dialog = getLang(desc, getLang(name), num)
	elseif type == '341' then
		task.dialog = getLang(desc, num)
	elseif type == '342' then
		local petCfg = NCPetController:getInstance():getConfigModel():getNightPetConfigById(value)
		local name = ''
		if petCfg then
			name = petCfg.name
		end
		task.dialog = getLang(desc, getLang(name), num)
	elseif type == '343' then
		local name = CCCommonUtilsForLua:getPropByIdGroup("general_base",value, "name")
		task.dialog = getLang(desc, getLang(name), num)
	else
		task.dialog = ''
	end
	return task
end

function RelicModel:getRelicGroupList()
	-- 圣器分组列表
	local configModel = self.control:getConfigModel()
	local relic_group = configModel:getConfigTable(configModel.TableName.relic_group)
	local groupList = {}
	for k,v in pairs(relic_group) do
		table.insert(groupList, v)
	end
	table.sort(groupList, function (a, b)
		return a.id<b.id
	end)
	local relicList = self:getRelicList()
	local ret = {}
	for i,v in ipairs(groupList) do
		-- 解锁
		local task = self:getTaskInfo(v.type, v.value, v.num, v.desc)
		local unlock = self:checkGroupState(v.id)
		--标题
		local data = {groupConfig = v, title = true}
		data.task = task
		data.unlock = unlock --解锁
		table.insert(ret, data)
		--内容
		local relics = configModel:getRelicByGroupId(v.id) or {}
		local arr = {}
		for _, relic in pairs(relics) do
			data = {groupConfig = v}
			data.task = task
			data.unlock = unlock
			data.baseConfig = relic --圣器配置
			data.relicObj = relicList[relic.id] --圣器对象
			table.insert(arr, data)
		end
		-- sort
		table.sort(arr, function (a, b)
			-- 拥有的
			local aObj = a.relicObj
			local bObj = b.relicObj
			if aObj and not bObj then
				return true
			end
			if bObj and not aObj then
				return false
			end
			local aCfg = a.baseConfig
			local bCfg = b.baseConfig
			return aCfg.id<bCfg.id
		end)
		-- 4个一组
		local temp = {}
		for _i,_v in ipairs(arr) do
			local row = math.floor((_i-1)/4+1)
			local col = (_i-1)%4+1
			temp[row] = temp[row] or {groupConfig = v, task = task, unlock = unlock, row = row, list = {}}
			_v.col = col
			temp[row]['list'][col] = _v
		end
		for _i,_v in ipairs(temp) do
			table.insert(ret, _v)
		end
	end
	return ret
end

function RelicModel:getRelicSuitList()
	-- 套装列表
	local configModel = self.control:getConfigModel()
	local suitIds = configModel:getRelicSuitSuitIds()
	local tempIds = {}
	for k,v in pairs(suitIds) do
		table.insert(tempIds, k)
	end
	-- sort
	table.sort(tempIds, function(a, b)
		return a<b
	end)
	local ret = {}
	for i,suitId in ipairs(tempIds) do
		local data = self:getRelicSuitInfo(suitId)

		table.insert(ret, data)
	end
	return ret
end

function RelicModel:getRelicSuitInfo(suitId)
	-- 根据suitId取套装信息
	local configModel = self.control:getConfigModel()
	local suitIds = configModel:getRelicSuitSuitIds()
	local data = {}
	local suits = suitIds[suitId]
	if not suits then
		return data
	end
	data.suits = suits -- 套装
	local name = suits[1].name
	local relicLevel = tonumber(suits[1].relicLevel)-- 满足的等级
	data.name = name -- 套装名字
	local suitGroup = suits[1].suitGroup
	suitGroup = string.split(suitGroup, ';')
	local relics = {}
	data.relics = relics --圣器
	data.level = 1000 -- 套装等级
	local sameBuilding = true
	local buildingId = -1
	for _i, relicId in ipairs(suitGroup) do
		local relic = {relicId = relicId}
		relic.baseConfig = configModel:getRelicById(relicId)
		relic.relicObj = self:getRelicById(relicId)
		if not relic.relicObj then
			data.level = 0
			sameBuilding = false
		else
			data.level = math.min(data.level, tonumber(relic.relicObj.level))
			local bId = relic.relicObj.buildingId
			if string.isNilOrEmpty(bId) then
				sameBuilding = false
			elseif buildingId == -1 then
				buildingId = bId
			else
				if bId ~= buildingId then
					sameBuilding = false
				end
			end
		end
		table.insert(relics, relic)
	end
	data.sameBuilding = sameBuilding -- 是否同一个建筑
	data.active = sameBuilding and data.level>=relicLevel -- 是否激活
	-- relic sort
	return data
end

function RelicModel:getRelicSuitListByIds(relicIds)
	-- 根据relicId数组 获取组成的套装
	if table.isNilOrEmpty(relicIds) then
		return {}
	end
	local configModel = self.control:getConfigModel()
	local suitIds = configModel:getRelicSuitSuitIds()
	local relicMap = {}
	for i,v in ipairs(relicIds) do
		relicMap[v] = v
	end
	local ret = {}
	local function mergeEffect(suits, level)
		-- 合并不同星级的属性
		local effectMap = {}
		for i, suit in ipairs(suits) do
			local relicLevel = tonumber(suit.relicLevel)
			if level>= relicLevel then
				effectMap[suit.effectId] = effectMap[suit.effectId] or 0
				effectMap[suit.effectId] = effectMap[suit.effectId]+tonumber(suit.value)
			end
		end
		return effectMap
	end
	for k,v in pairs(suitIds) do
		local suitGroup = v[1].suitGroup
		suitGroup = string.split(suitGroup, ';')
		local active = true
		local level = 100
		for j, rId in ipairs(suitGroup) do
			if not relicMap[rId] then
				active = false
				break
			end
			local relicObj = self:getRelicById(rId)
			if not relicObj then
				level = 0
				active = false
				break
			else
				level = math.min(level, tonumber(relicObj.level))
			end
		end
		if active then
			local effectMap = mergeEffect(v, level)
			local data = {effectMap = effectMap}
			data.suitId = k --套装Id
			data.suits = v -- 套装
			local name = v[1].name
			data.name = name -- 套装名字
			table.insert(ret, data)
		end
	end
	return ret
end

function RelicModel:getRelicBuildingList()
	-- 建筑列表
	local configModel = self.control:getConfigModel()
	local buildingMap = self._data.buildingList
	local ret = {}
	local k9 = configModel:getDataConfigByKey('k9')
	k9 = tonumber(k9 or 0)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local gold = playerInfo:getProperty("gold")
	for k,v in pairs(buildingMap) do
		local data = {}
		local buildingId = v.buildingId
		local cfg = configModel:getRelicBuildingById(buildingId)
		data.buildingId = buildingId --建筑id
		data.buildingObj = v --服务端信息
		data.buildingCfg = cfg --建筑配置
		--作用号
		data.relicNum = string.split(cfg.relicNum, ';')
		data.effect = string.split(cfg.effect, ';')
		data.value = string.split(cfg.value, ';')
		--解锁条件
		local relics = v.relics or ''
		if string.isNilOrEmpty(relics) then
			relics = {}
		else
			relics = string.split(relics, '|')
		end
		data.activeNum = 0 --激活的档位 前几档叠加
		for i = #data.relicNum, 1, -1 do
			local num = tonumber(data.relicNum[i])
			if #relics>=num then
				data.activeNum = num
				break
			end
			
		end
		data.relics = relics --圣器id
		local unlocks = tonumber(v.unlocks or 0)
		local maxNum = tonumber(cfg.maxNum)
		data.levels = {}--解锁空位
		local red = false
		for i = 1, maxNum do
			local lvData = {}
			local lvCfg = configModel:getRelicBuildingLevelByIdLevel(buildingId, i)
			lvData.levelConfig = lvCfg
			lvData.relicId = relics[i] --安装的圣器Id
			lvData.unlock = unlocks>=i --解锁
			-- 第一个锁定的显示红点
			if not lvData.unlock and gold>=k9 and not red then
				lvData.redPoint = true
				red = true
			end
			lvData.task = self:getTaskInfo(lvCfg.type, lvCfg.value, lvCfg.num, lvCfg.desc)
			table.insert(data.levels, lvData)
		end

		table.insert(ret, data)
	end
	-- sort
	table.sort(ret, function(a, b)
		return a.buildingId<b.buildingId
	end)
	return ret
end

function RelicModel:getRelicLuckInfo()
	-- 圣器抽奖信息
	return self.m_luckInfo
end

function RelicModel:getLuckySelectList()
	-- 圣器幸运宝箱可选列表
	local configModel = self.control:getConfigModel()
	local relicIds = self.m_luckInfo.relicIds
	relicIds = string.split(relicIds, ';')
	local ret = {}
	for i,id in ipairs(relicIds) do
		local baseConfig = configModel:getRelicById(id)
		local data = {
			relicId = id,
			baseConfig = baseConfig,
			level = 1,
			levelConfig = configModel:getRelicLevelByIdLevel(id, 1)
		}
		table.insert(ret, data)
	end
	return ret
end

function RelicModel:dealEffect(effectId, value)
	-- 解析effectId
	effectId = string.split(effectId, ';')
	value = string.split(value, ';')
	local ret = {}
	local configModel = self.control:getConfigModel()
	for i,v in ipairs(effectId) do
		local cfg = configModel:getRelicEffectById(v)
		local data = {effectId = v, value = value[i]}
		data.cfg = cfg
		table.insert(ret, data)
	end
	return ret
end

-- 圣器对应建筑的列表
function RelicModel:getRelicToBuildingMap()
	-- 后端维护
	local ret = {}
	local builidingList = self._data.buildingList or {}
	for k,v in pairs(builidingList) do
		local relics = v.relics or ''
		relics = string.split(relics, '|')
		for i,id in ipairs(relics) do
			if not string.isNilOrEmpty(id) then
				ret[id] = v.buildingId
			end
		end
	end
	return ret
end

-- 镶嵌圣器列表 excludes 不包含的id
function RelicModel:getUseRelicList(excludes)
	local relicList = self:getRelicList()
	local exMap = {}
	for k,v in pairs(excludes) do
		exMap[v] = v
	end
	local ret = {}
	-- local relicToBuildingMap = self:getRelicToBuildingMap()
	for k,v in pairs(relicList) do
		if not exMap[v.relicId] then
			-- v.buildingId = relicToBuildingMap[v.relicId]
			table.insert(ret, v)
		end
	end
	table.sort(ret, function (a, b)
		return a.relicId<b.relicId
	end)
	return ret
end



return RelicModel