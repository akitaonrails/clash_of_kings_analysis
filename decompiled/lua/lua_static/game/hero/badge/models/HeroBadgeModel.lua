-- @Author: yanwei
-- @Date: 2021-02-25 16:43:38
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 16:43:38
-- 英雄信物数据
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local HeroBadgeModel = class('HeroBadgeModel', BaseModel)

function HeroBadgeModel:init(  )
	self.control = HeroBadgeController:getInstance()
	self.m_loadData = false
	self.m_poolData = nil --奖池信息
	-- self._data 信物列表
end

function HeroBadgeModel:parse( tbl )
	self.super.parse(self, tbl)
	self._data.list = self._data.list or {}
	self:initBaseConfig()
	self.m_loadData = true
end

function HeroBadgeModel:mergeObj(oldObj, newObj)
	-- 合并数据
	for k,v in pairs(newObj) do
		oldObj[k] = v
	end
end

function HeroBadgeModel:setBaseConfig(badgeObj)
	-- 为信物设置基础配置信息
	local configModel = self.control:getConfigModel()
	local itemId = badgeObj.itemId
	local baseConfig = configModel:getBadgeBaseById(itemId)
	badgeObj.baseConfig = baseConfig
end

function HeroBadgeModel:initBaseConfig()
	-- 初始化基础信息
	local badgeList = self:getHeroBadgeList()
	local newList = {}
	for k, v in ipairs(badgeList) do
		self:setBaseConfig(v)
		-- 是否专属
		local belong = v.baseConfig.belong
		local o_sp = 0
		if not string.isNilOrEmpty(belong) then
			o_sp = 1
		end
		v.special = o_sp	

		newList[v.uuid] = v
	end
	self._data.list = newList
end

function HeroBadgeModel:isLoadDone( ... )
	-- 是否加载完数据
	return self.m_loadData
end

function HeroBadgeModel:getHeroBadgeList()
	-- 英雄信物列表
	local list = self._data.list or {}
	if not self.isInitParseData then
		for k,v in pairs(list) do
			v.id = v.itemId
			v.canAdvance = self:checkCanAdvance(v)
		end
		self.isInitParseData = true
	end
	return list
end

-- 是否可进阶
function HeroBadgeModel:checkCanAdvance(v)
	if not self.m_hero_badge_advance then
		self.m_hero_badge_advance = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_advance')
		for k,v in pairs(xmlData) do
			self.m_hero_badge_advance[v.material_id] = v
		end
	end
	local state = (self.m_hero_badge_advance and self.m_hero_badge_advance[v.id]) and 1 or 0
	return state
end

function HeroBadgeModel:getHeroBadgeByUuid(uuid)
	-- 根据信物uuid取信物
	local badgeList = self:getHeroBadgeList()
	return badgeList[uuid]
end

function HeroBadgeModel:getHeroBadgeByHeroId(heroId)
	-- 根据英雄Id取信物
	local badgeList = self:getHeroBadgeList()
	for k,v in pairs(badgeList) do
		if v.put == heroId then
			return v
		end
	end
	return nil
end

function HeroBadgeModel:dealPutOn(tbl)
	-- 信物穿戴
	local heroId = tbl.heroId
	local badgeUuid = tbl.badgeUuid
	local originObj = self:getHeroBadgeByHeroId(heroId)
	if originObj then
		-- 卸下原来的
		originObj.put = '0'
	end
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	badgeObj.put = heroId -- 英雄
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	heroInfo:setHeroBadge(badgeUuid)
end

function HeroBadgeModel:dealPutOff(tbl)
	-- 信物卸载
	local badgeUuid = tbl.badgeUuid
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	local heroId = badgeObj.put
	badgeObj.put = '0'
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	heroInfo:setHeroBadge('0')
end

function HeroBadgeModel:dealAdvance(tbl, uuid)
	local badgeList = self:getHeroBadgeList()
	badgeList[uuid] = nil

	local reward = tbl.reward or {} --分解的道具
	self:addRewards(reward)

	for i,v in ipairs(tbl.newHeroBadge) do
		self:setBaseConfig(v)
		badgeList[v.uuid] = v
	end
end

function HeroBadgeModel:dealUpgrade(tbl)
	-- 信物升级
	local info = tbl.info
	local badgeUuid = info.uuid
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	self:mergeObj(badgeObj, info)
end

function HeroBadgeModel:dealUpStar(tbl)
	-- 信物升星
	local info = tbl.info
	local badgeUuid = info.uuid
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	self:mergeObj(badgeObj, info)
end

function HeroBadgeModel:dealLock(tbl)
	-- 信物锁定、解锁
	local badgeUuid = tbl.uuid
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	if badgeObj then
		badgeObj.lock = tbl.lock
	end
end

function HeroBadgeModel:dealBreak(tbl)
	-- 信物分解
	local badgeIdList = tbl.badgeIdList or {} --实际分解列表
	local badgeList = self:getHeroBadgeList()
	for i,v in ipairs(badgeIdList) do
		badgeList[v] = nil
	end

	local reward = tbl.reward or {} --分解的道具
	self:addRewards(reward)
end

function HeroBadgeModel:dealgetPoolInfo(tbl)
	-- 奖池信息 poolInfo
	self.m_poolData = tbl
	self.m_poolData.poolMap = {}
	local poolInfo = tbl.poolInfo or {}
	for i,v in ipairs(poolInfo) do
		self.m_poolData.poolMap[v.gachaPanelId] = v
	end
end

function HeroBadgeModel:dealDraw(tbl)
	-- 抽奖 reward|array|获得的道具列表
	local configModel = self.control:getConfigModel()
	local config = configModel:getGachaPanelById(tbl.gachaPanelId)
	if config.gacha_type ==  "3" then
		--抽出的都是道具
		for k,v in pairs(tbl.reward) do
			local itemId = v.itemId
			local count = v.itemCount
			local uuid = v.itemUUid
			ToolController:call("addTool", tonumber(itemId), tonumber(count) + getToolCount(itemId),uuid)                
		end  
		return 
	end
	local badgeList = self:getHeroBadgeList()
	local reward = tbl.reward or {}
	for i,v in ipairs(reward) do
		self:setBaseConfig(v)
		badgeList[v.uuid] = v
	end
end

function HeroBadgeModel:dealBadgeInfo(tbl)
    -- 信物信息改变
    local badgeList = tbl.badgeList or {}
    for i,v in ipairs(badgeList) do
        self:addBadgeInfo(v)
    end
end

function HeroBadgeModel:dealUpgradeAtt(tbl)
	local badgeUuid = tbl.badgeUuid
	local attId = tbl.attId
	local att = tbl.att
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	if badgeObj then
		badgeObj.effect = att
		local badge = tbl.info
		if badge then
			self:mergeObj(badgeObj, badge)
		end
	end
end

function HeroBadgeModel:dealBadgeAdd(badgeList)
	-- 添加信物列表
	for i,v in ipairs(badgeList) do
        self:addBadgeInfo(v)
    end
end

function HeroBadgeModel:dealReforge(tbl)
	-- 属性重塑
	local badgeUuid = tbl.badgeUuid
	local attId = tbl.attId
	local costBadge = tbl.costBadge
	local reforge = tbl.reforge
	-- merge
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	badgeObj.reforge = reforge
	-- del
	local badgeList = self:getHeroBadgeList()
	if not string.isNilOrEmpty(costBadge) then
		costBadge = string.split(costBadge, ';')
		for i,id in ipairs(costBadge) do
			badgeList[id] = nil
		end
	end
end

function HeroBadgeModel:dealReforgeSave(tbl)
	-- 属性重塑保存
	local badgeUuid = tbl.badgeUuid
	local reforge = tbl.reforge
	local effect = tbl.effect
	-- merge
	local badgeObj = self:getHeroBadgeByUuid(badgeUuid)
	badgeObj.reforge = reforge
	badgeObj.effect = effect
end

function HeroBadgeModel:addBadgeInfo(badge)
    -- 添加信物 有合并 无添加
    local uuid = badge.uuid
    local badgeListData = self:getHeroBadgeList()
    local badgeObj = self:getHeroBadgeByUuid(uuid)
    if badgeObj then
        self:mergeObj(badgeObj, badge)
    else
        badgeListData[uuid] = badge
        self:setBaseConfig(badge)
    end
end

function HeroBadgeModel:addRewards( goods )
	-- 改变道具的数量
	local rwdArr = luaToArray(goods)  
	local rwdInfo = RewardController:call("retReward", rwdArr)
end

function HeroBadgeModel:getBadgeChangeList(heroId)
	local badgeSortStr = CCCommonUtilsForLua:getPropByIdGroup("general_base",heroId, "hero_badge_sort")
	local tmpVec = string.split(badgeSortStr, ";")

	local function checkBadgeSort(v)
		local sortStr = (v.baseConfig and v.baseConfig.sort_label) or ""
		local sortVec = string.split(sortStr, "|")
		for _, v in ipairs(tmpVec) do
			for _, v2 in ipairs(sortVec) do
				if v==v2 then
					return true
				end
			end
		end
		return false
	end

	-- 信物更换界面信物列表
	local res = {}
	local badgeList = self:getHeroBadgeList()
	heroId = tostring(heroId)
	local wearBadgeObj = nil
	for k,v in pairs(badgeList) do
		if v.put=='0' then
			local belong = (v.baseConfig and v.baseConfig.belong) or ""
			local isBelong = heroId==belong
			if checkBadgeSort(v) or isBelong then
				table.insert(res, v)
			end
		elseif v.put==heroId then
			wearBadgeObj = v
			table.insert(res, v)
		end
	end
	table.sort(res, function(a,b)
		-- 排序规则
		--[[
			已装备信物排第一
			该英雄专属信物在前、通用信物在后，非专属最后
			品质由高到低
			itemId/id由高到低
			星级由高到低
			强化等级由高到低
			非该英雄专属信物则不显示
		]]
		--已装备
		local putA = tonumber(a.put)
		if putA>0 then
			putA = 1
		end
		local putB = tonumber(b.put)
		if putB>0 then
			putB = 1
		end
		if putA~=putB then
			return putA>putB --true A在B前
		end
		
		--品质
		local colorA = tonumber(a.baseConfig.color)
		local colorB = tonumber(b.baseConfig.color)
		if colorA ~= colorB then
			return colorA>colorB
		end
		--专属
		local belongA = a.baseConfig.belong
		if string.isNilOrEmpty(belongA) then
			belongA = 1
		elseif(belongA == heroId) then
			belongA = 2
		else
			belongA = 0
		end
		local belongB = b.baseConfig.belong
		if string.isNilOrEmpty(belongB) then
			belongB = 1
		elseif(belongB == heroId) then
			belongB = 2
		else
			belongB = 0
		end
		if belongA ~= belongB then
			return belongA>belongB
		end
		-- itemId/id
		local itemIdA = tonumber(a.itemId)
		local itemIdB = tonumber(b.itemId)
		if itemIdA ~= itemIdB then
			return itemIdA > itemIdB
		end
		--星级
		local starA = tonumber(a.star)
		local starB = tonumber(b.star)
		if starA~=starB then
			return starA>starB
		end
		--等级
		local levelA = tonumber(a.level)
		local levelB = tonumber(b.level)
		if levelA~=levelB then
			return levelA>levelB
		end
		-- uuid
		return a.uuid>b.uuid
	end)
	return res, wearBadgeObj
end

function HeroBadgeModel:getUpInfo(selects, badgeObj)
	-- 获取升级后的信息
	local sumExp = 0
	for i,v in ipairs(selects) do
		
	end
end

function HeroBadgeModel:getHeroBadgeBagList1()
	-- 背包列表
	local res = {}
	local badgeList = self:getHeroBadgeList()
	local wearBadgeObj = nil
	for k,v in pairs(badgeList) do
		table.insert(res, v)
	end

	table.sort(res, function (a,b)
		--[[
			已装备
			专属
			品质
			星级
			等级
		]]
		--已装备
		local putA = tonumber(a.put)
		if putA>0 then
			putA = 1
		end
		local putB = tonumber(b.put)
		if putB>0 then
			putB = 1
		end
		if putA~=putB then
			return putA>putB --true A在B前
		end
		--专属
		local belongA = a.baseConfig.belong
		if string.isNilOrEmpty(belongA) then
			belongA = 0
		else
			belongA = 1
		end
		local belongB = b.baseConfig.belong
		if string.isNilOrEmpty(belongB) then
			belongB = 0
		else
			belongB = 1
		end
		if belongA ~= belongB then
			return belongA>belongB
		end
		--品质
		local colorA = tonumber(a.baseConfig.color)
		local colorB = tonumber(b.baseConfig.color)
		if colorA ~= colorB then
			return colorA>colorB
		end
		--星级
		local starA = tonumber(a.star)
		local starB = tonumber(b.star)
		if starA~=starB then
			return starA>starB
		end
		--等级
		local levelA = tonumber(a.level)
		local levelB = tonumber(b.level)
		if levelA~=levelB then
			return levelA>levelB
		end
		-- uuid
		return a.uuid>b.uuid
	end)
	return res
end

function HeroBadgeModel:getHeroBadgeBagList()
	-- 背包列表
	local res = {}
	local badgeList = self:getHeroBadgeList()
	local wearBadgeObj = nil
	for k,v in pairs(badgeList) do
		table.insert(res, v)
	end

	table.sort(res, function (a,b)
		--[[
			品质
			id
			星级
			等级
			已装备
		]]
		local itemIdA = tonumber(a.itemId)
		local itemIdB = tonumber(b.itemId)
		if itemIdA ~= itemIdB then
			return itemIdA > itemIdB
		end
		--品质
		local colorA = tonumber(a.baseConfig.color)
		local colorB = tonumber(b.baseConfig.color)
		if colorA ~= colorB then
			return colorA>colorB
		end
		--星级
		local starA = tonumber(a.star)
		local starB = tonumber(b.star)
		if starA~=starB then
			return starA>starB
		end
		--等级
		local levelA = tonumber(a.level)
		local levelB = tonumber(b.level)
		if levelA~=levelB then
			return levelA>levelB
		end
		--已装备
		local putA = tonumber(a.put)
		if putA>0 then
			putA = 1
		end
		local putB = tonumber(b.put)
		if putB>0 then
			putB = 1
		end
		if putA~=putB then
			return putA>putB --true A在B前
		end
		-- uuid
		return itemIdA > itemIdB
	end)
	return res
end

function HeroBadgeModel:getFilterHeroBadge(badgeObjs, selects)
	-- 筛选
	local function filter(obj)
		-- 品质
		local c_color = selects['color'] or {}
		if not table.isNilOrEmpty(c_color) then
			local o_q = tonumber(obj.baseConfig.color)
			if not c_color[o_q] then
				return false
			end
		end
		-- 星级
		local c_star= selects['star'] or {}
		if not table.isNilOrEmpty(c_star) then
			local o_st = tonumber(obj.star)
			if not c_star[o_st] then
				return false
			end
		end
		-- 是否专属
		local c_special = selects['special'] or {}
		if not table.isNilOrEmpty(c_special) then
			local belong = obj.baseConfig.belong
			local o_sp = 0
			if not string.isNilOrEmpty(belong) then
				o_sp = 1
			end
			if not c_special[o_sp] then
				return false
			end
		end
		-- 制定id
		local c_id = selects['ids'] or {}
		if not table.isNilOrEmpty(c_id) then
			if not c_id[obj.itemId] then
				return false
			end
		end

		return true
	end

	local res = {}
	for i,v in ipairs(badgeObjs) do
		if filter(v) then
			table.insert(res, v)
		end
	end
	return res
end

function HeroBadgeModel:getQualityNums(dataList)
	-- 查找相同品质的数量
	local res = {}
	for i,v in ipairs(dataList) do
		local color = tonumber(v.baseConfig.color)
		local arr = res[color] or {}
		res[color] = arr
		table.insert(arr, v)
	end
	return res
end

function HeroBadgeModel:isIncludeState( badgeObj, states )
	-- 信物是否包含某种状态
	-- 目前支持 put, lock锁定
	states = states or {}
	for i,v in pairs(states) do
		if v == 'lock' then
			local lock = tonumber(badgeObj.lock) or 0
			if lock == 1 then
				return true
			end
		elseif v == 'put' then
			local heroId = tonumber(badgeObj.put) or 0
			if heroId>0 then
				return true
			end
		end
	end
	return false
end

function HeroBadgeModel:getNextState(badgeObj, checkLevel)
	-- 获取下一步的操作  1升级 2 升星 3最大等级
	local configModel = self.control:getConfigModel()
	local baseConfig = badgeObj.baseConfig
	local color = baseConfig.color
	local star = badgeObj.star
	local level = badgeObj.level
	-- 要监测的等级
	checkLevel = tonumber(checkLevel) or tonumber(level)
	checkLevel = checkLevel+1
	local nextConfig = configModel:getLvUpByColorStarLevel(color, star, checkLevel)
	if nextConfig then
		return 1
	end
	local maxStar = configModel:getMaxStarByColor(color)
	if tonumber(star)<maxStar then
		return 2
	end
	return 3
end

function HeroBadgeModel:getMaxLevelByObj(badgeObj)
	-- 取得当前星级的最大等级
	local configModel = self.control:getConfigModel()
	local baseConfig = badgeObj.baseConfig
	local color = baseConfig.color
	local star = badgeObj.star
	local lvList = configModel:getLvUpListByColorStar(color, star)
	local maxLevel = 0
	if not table.isNilOrEmpty(lvList) then
		maxLevel = tonumber(lvList[#lvList].level)
	end
	return maxLevel
end

function HeroBadgeModel:getBadgePros(badgeObj, isNext)
	-- 获取信物的属性
	local configModel = self.control:getConfigModel()
	local effect = badgeObj.effect --格式: 属性id;属性值|属性id;属性值
	local baseEffect = badgeObj.baseEffect or '' --0级的基础值
	local res = {} --结果
	local baseConfig = badgeObj.baseConfig
	local star = badgeObj.star
	local tpe = baseConfig.type
	local color = baseConfig.color
	local put = badgeObj.put
	local belong = baseConfig.belong
	local maxPro = configModel:getMaxStarByColor(color)
    local effectLv = badgeObj.attUpLevel --格式: 属性id;等级|属性id;等级
	local pros = {}
	local effectArr = string.split(effect, '|')
	local effectLvArr = {}
	if not string.isNilOrEmpty(effectLv) then
		 local tempArr = string.split(effectLv, '|')
		 for i,v in ipairs(tempArr) do
			local temp = string.split(v, ';')
			effectLvArr[temp[1]] = tonumber(temp[2])
		 end
	end
	for i,v in ipairs(effectArr) do
		local vArr = string.split(v, ';')
		if #vArr>=2 then
			table.insert(pros, {badgeUuid = badgeObj.uuid, id = vArr[1], config = configModel:getRandomById(vArr[1]),
			value = vArr[2], active = true,lv = effectLvArr[vArr[1]]})
		end
	end
	if #pros<maxPro then
		for i = #pros+1, maxPro do
			table.insert(pros, {active = false, star = i, baseConfig = baseConfig})
		end
	end
	-- next 
	local nextLevel = false
	local nextStar = false
	if isNext then
		local nextState = self:getNextState(badgeObj)
		nextLevel = nextState == 1
		nextStar = nextState == 2
	end

	res.fixed = {} -- 固定属性1
	res.random = {} -- 随机属性2
	if #pros>0 then
		pros[1].type = 1
		table.insert(res.fixed, pros[1])
		if nextLevel then
			pros[1].nextLevel = true
			-- 取0级的基础值
			local baseValue = 0
			baseEffect = string.split(baseEffect, ';')
			if #baseEffect>1 then
				baseValue = tonumber(baseEffect[2]) or 0
			end
			pros[1].add = pros[1].config.att_up_value_base or tonumber(configModel:getServerConfig().k2 or 0.01)*baseValue
		end
		local maxNum = #pros
		for i = 2, maxNum do
			pros[i].type = 2
			if nextStar and i == tonumber(star)+1 then
				pros[i].nextStar = true
			end
			table.insert(res.random, pros[i])
		end
	end

	res.special = {} -- 专有属性3
	for i = 1, maxPro do
		local type_star = configModel:getSpskillByTypeStar(tpe, i)
		if type_star then
			local item = {config = type_star, value = type_star.value, active = false, type = 3}
			table.insert(res.special, item)
			if tonumber(star)>=i and put == belong then
				item.active = true
			end
		end
	end
	return res
end

function HeroBadgeModel:getActiveBadgePros(badgeObj)
	-- 激活的属性
	local res = {}
	local pros = self:getBadgePros(badgeObj)
	local keys = {'fixed', 'special', 'random'}
	for i,v in ipairs(keys) do
		for i2,pro in ipairs(pros[v]) do
			if pro.active then
				table.insert(res, pro)
			end
		end
	end
	return res
end

function HeroBadgeModel:getPoolList(poolData)
	-- 奖池列表
	local poolData = self.m_poolData or {}
	local configModel = self.control:getConfigModel()
	local poolList = {}
	local poolInfo = poolData.poolInfo or {}
	local nowTime = getWorldTime()
	for i,v in ipairs(poolInfo) do
		local id = v.gachaPanelId
		v.baseConfig = configModel:getGachaPanelById(id)
		-- check time
		local gacha_type = v.baseConfig.gacha_type
		if gacha_type == '2' then -- 限时
			local startTime = tonumber(v.startTime)/1000
			local endTime = tonumber(v.endTime)/1000
			if nowTime>=startTime and nowTime<=endTime then
			   table.insert(poolList, v)
			end
		elseif gacha_type == '3' then
			if not(poolData.drawObj and poolData.drawObj.panelIds and 
			   string.find(poolData.drawObj.panelIds, id) ) then
			   table.insert(poolList, v)
			end
		else
			table.insert(poolList, v)
		end
	end
	-- 排序
	table.sort(poolList, function (a, b)
		local display_orderA = tonumber(a.baseConfig.display_order) or 0
		local display_orderB = tonumber(b.baseConfig.display_order) or 0
		return display_orderA<display_orderB
	end)
	return poolList
end

function HeroBadgeModel:getPoolInfoById(id)
	-- 根据 id取奖池配置
	local poolMap = self.m_poolData.poolMap
	return poolMap[id]
end

function HeroBadgeModel:getPoolRateByGachaPool(gacha_pool, select)
	-- 根据gacha_pool 获取概率列表 {title是否是标题}
	gacha_pool = tostring(gacha_pool)
	select = select or {}
	local configModel = self.control:getConfigModel()
	local gachaPoolList = configModel:getHeroBadgeGachaPoolList()
	gachaPoolList = gachaPoolList[gacha_pool] or {}
	local res = {}
	local colors = {0,1,2,3,4,5}
	for k,v in ipairs(colors) do
		local colorsInfo = gachaPoolList[v]
		if colorsInfo then
			local tInfo = {title = true, color = v, max = 0, min = 0}
			table.insert(res, tInfo)
			local temp = colorsInfo[1]
			tInfo.min = temp.min
			tInfo.max = temp.max
			-- 选中
			if select[v] then
				for k2, v2 in ipairs(colorsInfo) do
					table.insert(res, v2)
				end
			end
		end
	end
	return res
end

function HeroBadgeModel:getBagTotalNum()
	-- 背包信物数量
	local badgeList = self:getHeroBadgeList()
	local num = 0
	for k,v in pairs(badgeList) do
		num = num + 1
	end

	return num
end

function HeroBadgeModel:getReforgeList(color, ex_uuid)
	-- 重塑的信物列表 color 信物的颜色 ex_uuid排除的id
	local res = {}
	color = tonumber(color)
	local badgeList = self:getHeroBadgeList()
	for k,v in pairs(badgeList) do
		local put = tonumber(v.put or 0)
		local _color = tonumber(v.baseConfig.color)
		if put<=0 and _color>=color and v.uuid~=ex_uuid then
			table.insert(res, v)
		end
	end

	table.sort(res, function (a,b)
		--[[
			专属
			星级
			等级
		]]
		--专属
		local belongA = a.baseConfig.belong
		if string.isNilOrEmpty(belongA) then
			belongA = 0
		else
			belongA = 1
		end
		local belongB = b.baseConfig.belong
		if string.isNilOrEmpty(belongB) then
			belongB = 0
		else
			belongB = 1
		end
		if belongA ~= belongB then
			return belongA<belongB
		end
		--星级
		local starA = tonumber(a.star)
		local starB = tonumber(b.star)
		if starA~=starB then
			return starA<starB
		end
		--等级
		local levelA = tonumber(a.level)
		local levelB = tonumber(b.level)
		if levelA~=levelB then
			return levelA<levelB
		end
		-- uuid
		return a.uuid>b.uuid
	end)
	return res
end

function HeroBadgeModel:getReforgeInfo(badgeUuid, star)
	-- 获取信物重塑信息 star第几条属性
	local heroBadge = self:getHeroBadgeByUuid(badgeUuid)
	local effect = heroBadge.effect
    local reforge = heroBadge.reforge
    effect = string.split(effect, '|')
    reforge = string.split(reforge, '|')

	local ret = {}
	star = tonumber(star)
	local nowEffect = effect[star]
	nowEffect = string.split(nowEffect, ';')
	ret.effect = {effect = nowEffect[1], value = nowEffect[2]}
	for i,v in ipairs(reforge) do
		if not string.isNilOrEmpty(v) then
			local nowReforge = string.split(v, ';')
			if nowEffect[1] == nowReforge[1] then
				ret.reforge = {effect = nowReforge[1], reforge = nowReforge[2], value = nowReforge[3]}
			end
		end
	end
	return ret
end

return HeroBadgeModel