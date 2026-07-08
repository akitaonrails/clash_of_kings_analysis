-- @Author: yanwei
-- @Date:   2020-01-17 11:30:29
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-19 11:28:19
-- 阵法的背包Model
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local FTBagModel = class('FTBagModel', BaseModel)

function FTBagModel:init(  )
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.maxExtEffects = nil --额外属性最大值数组
	self.m_loadData = false
	self.m_bagFilterSelects = {} --背包筛选选项
end

function FTBagModel:parse( tbl )
	self.super.parse(self, tbl)
	self:initBaseConfig()
	self:updateAllMaxExtEffects()
	self.m_loadData = true

	self:sortPool()
	self:checkBuildFlag()
end

function FTBagModel:isLoadDone( ... )
	--是否加载完数据
	return self.m_loadData
end

function FTBagModel:checkBuildFlag(  )
	--刷新旗帜上的图标
	-- local pic2 = self:getPoolPic2()
	-- local dict = CCDictionary:create()
	-- dict:setObject(CCString:create(tostring(1)), 'show')
	-- if not self.control:checkFTLevelOpen() then
	-- 	dict:setObject(CCString:create(tostring(0)), 'show')
	-- end
	-- dict:setObject(CCString:create(pic2), 'pic')
	-- postNotification('showBuildFlagIcon', dict)
	return false -- 屏蔽旗帜上的气泡
end

function FTBagModel:initBaseConfig(  )
	--初始化基础属性 套装属性
	local info = self:getFTObjs()
	local newInfo = {} --改成键值对的方式，方便增删改查
	for _,obj in pairs(info) do
		if type(obj) == 'table' then
			self:setBaseConfig(obj)
			local uuid = obj.uuid--唯一ID
			newInfo[uuid] = obj
		end
	end
	self._data.info = newInfo
end

function FTBagModel:setBaseConfig( ftObj )
	-- 设置阵法基础属性
	if type(ftObj) ~= 'table' then
		Dprint('ftObj err')
		return
	end
	local configModel = self.control:getConfigModel()
	local basicId = ftObj.basicId
	--基础属性
	ftObj.baseConfig = configModel:getFTBasicConfigById(basicId)
	--套装属性
	local combination = configModel:getFTCombinationByObj(ftObj)
	ftObj.combination = combination
end

function FTBagModel:dealAddFTObj( ftObj )
	-- 添加
	local info = self:getFTObjs()
	self:setBaseConfig(ftObj)
	info[ftObj.uuid] = ftObj
	ftObj.new = true

	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:dealDelFTObj( uuid )
	-- 删除
	local info = self:getFTObjs()
	info[uuid] = nil

	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:getFTObjs(  )
	--阵法球的列表
	return self._data.info or {}
end

function FTBagModel:getBagCount(  )
	-- 获取背包阵法数量
	local num = 0
	local ftObjs = self:getFTObjs()
	for k,v in pairs(ftObjs) do
		num = num+1
	end
	return num
end

function FTBagModel:getFtObjByUUID( uuid )
	-- 获取uuid对应的阵法球
	local ftObjs = self:getFTObjs()
	return ftObjs[uuid]
end

function FTBagModel:getBindState( uuid )
	-- -1 未开启 0未绑定 1绑定
	if not isFunOpenByKey('BeCrossedFormation') then
		return -1
	end
	local ftObj = self:getFtObjByUUID(uuid)
	if ftObj.bind == '1' then
		return 1
	end
	return 0
end

function FTBagModel:changeFTObjs( arr )
	-- 镶嵌、卸载
	self:_mergeFTObjs(arr)
end

function FTBagModel:_mergeFTObjs( arr )
	-- 合并阵法数据
	local objs = self:getFTObjs()
	for k,v in pairs(arr) do
		local uuid = v.uuid
		local oldObj = objs[uuid]
		if oldObj and type(v) == 'table' then
			for _k, _v in pairs(v) do
				oldObj[_k] = _v
			end
		end
	end
end

function FTBagModel:breakFTObj( uuid )
	-- 分解阵法球
	local objs = self:getFTObjs()
	objs[uuid] = nil
	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:breakBatchFTObjs( uuids )
	-- 批量分解 分号分隔，要分解的uuid
	local uuidArr = string.split(uuids, ';')
	local objs = self:getFTObjs()
	for i, uuid in ipairs(uuidArr) do
		objs[uuid] = nil
	end
	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:addRewards( goods )
	-- 改变道具的数量
	local rwdArr = luaToArray(goods)  
	local rwdInfo = RewardController:call("retReward", rwdArr)
	CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
end

function FTBagModel:lockFTObj( uuid,lock )
	-- 锁定阵法球
	local obj = self:getFtObjByUUID(uuid)
	if obj then
		obj.lock = lock
	end
end

function FTBagModel:collectFTObj(uuid, collect)
	-- 收藏
	local obj = self:getFtObjByUUID(uuid)
	if obj then
		obj.collect = collect
	end
end

function FTBagModel:lockBatchFTObj( uuids )
	-- 批量锁定阵法球
	local uuidArr = string.split(uuids, ';')
	for i,uuid in ipairs(uuidArr) do
		local obj = self:getFtObjByUUID(uuid)
		if obj then
			obj.lock = 1
		end
	end
end

function FTBagModel:chooseFtObj( firstObj, secondObj, selObj )
	local selFtObj
	-- 选择合成的阵法
	local data = self:getData()
	data.merge = nil

	local objs = self:getFTObjs()
	if selObj.uuid == firstObj.uuid then
		--选择第一个
		objs[secondObj.uuid] = nil
		selFtObj = firstObj
	elseif selObj.uuid == secondObj.uuid then
		--选择第二个
		objs[firstObj.uuid] = nil
		selFtObj = secondObj
	else
		--选择第三个
		objs[secondObj.uuid] = nil
		objs[firstObj.uuid] = nil
		objs[selObj.uuid] = selObj
		selObj.new = true
		self:setBaseConfig(selObj)
		selFtObj = selObj
	end
	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
	return selFtObj
end
--[[
	balls(array)	获得的新的阵法球obj
	freeTimes(int)		当天剩余刷新次数
	updateTime(long)	上次抽卡重置时间
	breakGoods(array)  自动分解给的道具，汇总
	score(int)	阵法抽取积分

	autoBreak(int)	1，用来表示被分解了，没被分解的没有这个字段

	activityId(String)
    freeTimes(int)    当天剩余免费次数（卡池没有免费不传）
    updateTime(long)  抽卡免费次数刷新时间（卡池没有免费不传
	
]]
function FTBagModel:drawFTObj( tbl )
	-- 抽卡
	local ftObjs = self:getFTObjs()
	for i,obj in ipairs(tbl.balls) do
		self:setBaseConfig(obj)
		if not(obj.autoBreak and obj.autoBreak == '1') then
			ftObjs[obj.uuid] = obj
			obj.new = true
		end
	end
	self._data.freeTimes = tbl.freeTimes
	self._data.updateTime = tbl.updateTime
	if tbl.breakGoods then
		self:addRewards(tbl.breakGoods)
	end
	self._data.score = tbl.score
	self._data.freeScore = tbl.freeScore
	self._data.canExchangeTimes = tbl.canExchangeTimes
	--更新抽卡次数
	local poolData = self:getDrawPoolDataByActivityId(tbl.activityId)
	poolData.freeTimes = tbl.freeTimes
	poolData.updateTime = tbl.updateTime
	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:changePageName( page, name )
	-- 改变阵法页的名字
	page = tonumber(page)
	local pData = self:getPageByIdx(page)
	pData.name = name
end

function FTBagModel:newPage( pageIdx )
	-- 解锁新的阵法页
	pageIdx = tonumber(pageIdx)
	local pageData = self:getPageData()
	--num顺序id state状态 0空闲 1出征 defence 是否守城中
	pageData[pageIdx] = {num = pageIdx, state = 0, defence = 0}
end

function FTBagModel:changePageState( idx,state )
	-- 改变阵法页的状态
	if not self:isLoadDone() then
		return
	end
	local info = self:getPageByIdx(idx)
	if info then
		info.state = state
	end
end

function FTBagModel:setPageDefence( defence )
	-- 设置守军阵法页  defence(int)	设置后守军阵法页，0代表没有阵法页
	local page = tonumber(defence)
	local pageData = self:getPageData()
	for k,v in pairs(pageData) do
		if k==page then
			v.defence = 1
		else
			v.defence = 0
		end
	end
end

function FTBagModel:updateAllMaxExtEffects(  )
	-- 根据兵种、位置分类 确定额外属性的最大值
	local configModel = self.control:getConfigModel()
	local ftObjs = self:getFTObjs()
	local maxEffects = {}
	for uuid,obj in pairs(ftObjs) do
		local baseConfig = obj.baseConfig
		local group = baseConfig.group
		local position = baseConfig.position
		local effKey = table.concat({group, position}, '_')
		local effs = maxEffects[effKey] or {}
		maxEffects[effKey] = effs
		local effects = configModel:parseEffectByObjEffect(obj.extraEffect)
		for k,v in pairs(effects) do
			local effId = v.effect
			if not effs[effId] or v.num>effs[effId] then
				effs[effId] = v.num
			end
		end
	end
	self.maxExtEffects = maxEffects
end

function FTBagModel:getAllMaxExtEffects(  )
	-- 根据兵种、位置分类 确定额外属性的最大值
	if not self.maxExtEffects then
		self:updateAllMaxExtEffects()
	end
	return self.maxExtEffects
end

function FTBagModel:getMaxExtEffectByObj(ftObj)
	-- 根据阵法球 额外属性的最大值
	local maxEffects = self:getAllMaxExtEffects()
	local baseConfig = ftObj.baseConfig
	local group = baseConfig.group
	local position = baseConfig.position
	local effKey = table.concat({group, position}, '_')
	return maxEffects[effKey]
end

function FTBagModel:checkHaveMaxExtEffect(ftObj)
	-- 检查有没有最高的effect
	local maxEffects = self:getAllMaxExtEffects()
	local configModel = self.control:getConfigModel()
	local effects = configModel:parseEffectByObjEffect(ftObj.extraEffect)
	local maxEffect = self:getMaxExtEffectByObj(ftObj, maxEffects)
	for k,v in pairs(effects) do
		local key = v.effect
		local old = maxEffect[key]
		local new = v.num
		if old and new >= old then
			return true
		end
	end
	return false
end

function FTBagModel:getFTPages(  )
	-- 阵法页
	local info = self:getFTObjs()
	local ftPages = {}
	for _, obj in pairs(info) do
		--在哪页阵法页上（0表示没镶嵌）
		local page = atoi(obj.page) or 0
		ftPages[page] = ftPages[page] or {}
		local position = atoi(obj.baseConfig.position)
		if page == 0 then
			table.insert(ftPages[page], obj)
		else
			ftPages[page][position] = obj
		end
	end
	return ftPages
end

function FTBagModel:getPageCount(  )
	return #self:getPageData()
end

function FTBagModel:getPageData(  )
	return self._data.pageData
end

function FTBagModel:getPageByIdx( idx )
	-- 单个阵法页信息
	idx = tonumber(idx)
	if self._data and self._data.pageData then
		return self._data.pageData[idx]
	end
	return nil
end

function FTBagModel:getPageNameByIdx( idx,show )
	-- 阵法页的名字 show是否显示后缀
	idx = tonumber(idx)
	local pageObj = self:getPageByIdx(idx)
	if not pageObj then
		return ''
	end
	local name = pageObj.name
	if name == nil or name == '' then
		name = getLang('9711830', idx)--阵法页
	end
	if show then
		local state = tonumber(pageObj.state)
		if state == -1 then
			--9700224=守城使用中
			name = table.concat({name, '(', getLang('9700224'), ')'}, '')
		end
	end
	return name
end

function FTBagModel:getPageStateByIdx( idx )
	-- 获取阵法页的状态  状态 0空闲 1出征
	local pageObj = self:getPageByIdx(idx)
	if not pageObj then
		return nil
	end
	return tonumber(pageObj.state)
end

function FTBagModel:getBestPage(  )
	-- 获得最优的空闲阵法页
	local bestPage = -1
	local maxFight = 0
	local ftPages = self:getFTPages()
	for k,v in pairs(ftPages) do
		if k ~= 0 then
			local pageInfo = self:getPageByIdx(k)
			local state = tonumber(pageInfo.state)
			if state == 0 then
				local fight = 0
				for _,obj in pairs(v) do
					fight = fight + tonumber(obj.power)
				end
				Dprint('getBestPage--', k, fight)
				if fight>maxFight then
					bestPage = k
					maxFight = fight
				end
			end
		end
	end
	return bestPage
end

function FTBagModel:getPageUnLockCost(  )
	-- 解锁阵法页的花费
	local costs = self.control:getConfigModel():parseFTPageUnlockCost()
	local idx = #self:getPageData()+1
	return costs[idx]
end

function FTBagModel:getPageEffects( page )
	-- 获取阵法页的属性总览
	local effects = {}
	local configModel = self.control:getConfigModel()
	local function insertObjEffect( effect )
		-- 插入阵法球作用号
		if not effect or effect == '' then
			return
		end
		local effs = string.split(effect, '|')
		for _,v in pairs(effs) do
			local k_v = string.split(v, ';')
			local key = k_v[1]
			local value = tonumber(k_v[2])
			if not effects[key] then
				local effectConfig = configModel:getFTEffectByKey(key)
				effects[key] = {effect = key, total = value, effectConfig = effectConfig, comb = 0} --effect作用号 total总的属性值 effectConfig作用号的配置 comb套装属性加成
			else
				effects[key].total = effects[key].total + value
			end
		end
	end

	local function insertCombEffect( comb )
		-- 插入阵法作用号
		local effect = comb.effect
		local num = comb.value
		local effs = string.split(effect, '|')
		local nums = string.split(num, '|')
		for i, v in pairs(effs) do
			local key = v
			local value = tonumber(nums[i])
			if not effects[key] then
				local effectConfig = configModel:getFTEffectByKey(key)
				effects[key] = {effect = key, total = value, effectConfig = effectConfig, comb = value} --effect作用号 total总的属性值 effectConfig作用号的配置 comb套装属性加成
			else
				effects[key].total = effects[key].total + value
				effects[key].comb = effects[key].comb + value
			end
		end

	end
	-- 阵法球
	for k, obj in pairs(page) do
		local thisEffect = obj.thisEffect --固定
		local extraEffect = obj.extraEffect --随机
		insertObjEffect(thisEffect)
		insertObjEffect(extraEffect)
	end
	--套装
	local combinations = configModel:getFTcombinationByPage(page)
	for k, comb in pairs(combinations) do
		insertCombEffect(comb)
	end
	--按作用号id排序
	local res = {}
	for k,v in pairs(effects) do
		res[#res+1] = v
	end
	table.sort(res, function ( e1, e2 )
		local cfg1 = e1.effectConfig
		local cfg2 = e2.effectConfig
		return tonumber(cfg1.id or 0) < tonumber(cfg2.id or 0)
	end)
	return res
end

function FTBagModel:getPageCombEffect( page )
	-- 获取阵法页套装的套装属性
	local configModel = self.control:getConfigModel()
	local combinations, idxs = configModel:getFTcombinationByPage(page)
	--根据品质兵种分组
	local res = {}
	for k,v in pairs(combinations) do
		local quality = v.quality
		local group = v.group
		local key = table.concat({quality, group}, "_" )
		local _idxs = idxs[k].idxs
		res[key] = res[key] or {}
		table.insert(res[key], {combination = v, idxs = _idxs})
	end
	local result = {}
	for k,v in pairs(res) do
		result[#result+1] = v
		--按数量排序
		table.sort(v, function ( comb1, comb2 )
			return tonumber(comb1.combination.num)<tonumber(comb2.combination.num)
		end)
	end

	--根据品质排序
	table.sort(result, function ( list1, list2 )
		return tonumber(list1[1].combination.quality)>tonumber(list2[1].combination.quality)
	end)
	return result
end

--@desc: 根据位置、兵种（可选）返回背包内未穿戴的阵法球
--@itemPosition:位置
--@group: 兵种
--@exUUID 排除UUID
--@return:table
function FTBagModel:getNotWornItems( itemPosition,group, exUUID )
	if group ~= nil then
		group = tonumber(group)
	end
	-- 未穿戴的列表
	local configModel = self.control:getConfigModel()
	local info = self:getFTObjs()
	local items = {}
	if itemPosition then
		itemPosition = tonumber(itemPosition)
	end
	for _,obj in pairs(info) do
		local page = tonumber(obj.page) or 0
		local position = tonumber(obj.baseConfig.position)
		local _group = tonumber(obj.baseConfig.group)
		if page == 0 and (itemPosition == nil or position == itemPosition) then
			if group == nil or _group == group then --兵种
				if exUUID == nil or exUUID ~= obj.uuid then --排除uuid
					table.insert(items, obj)
				end		
			end			
		end
	end
	-- 按排序
	self:sortFTObjs(items)
	--转化为4个一组
	local res = {}
	for i, obj in pairs(items) do
		local idx1 = math.floor((i-1)/4)+1
		local idx2 = (i-1)%4+1
		res[idx1] = res[idx1] or {}
		res[idx1][idx2] = obj
	end
	return res, items
end

function FTBagModel:getBagItems( ... )
	-- 背包列表
	local configModel = self.control:getConfigModel()
	local info = self:getFTObjs()
	local items = {}
	for _,obj in pairs(info) do
		table.insert(items, obj)
	end
	--排序
	self:sortFTObjs(items)
	--转化为4个一组
	local res = {}
	for i, obj in pairs(items) do
		local idx1 = math.floor((i-1)/4)+1
		local idx2 = (i-1)%4+1
		res[idx1] = res[idx1] or {}
		res[idx1][idx2] = obj
	end
	return res, #items
end

function FTBagModel:getAuctPutOnItems( ... )
	-- 拍卖行上架的阵法
	local info = self:getFTObjs()
	local items = {}
	local merge = self:getLastMerge()
	local mergeTbl = {}
	if merge then
		mergeTbl[merge.first] = true
		mergeTbl[merge.second] = true
	end
	for _,obj in pairs(info) do
		if obj.bind ~= '1' and obj.page == '0' and not mergeTbl[obj.uuid] then
			table.insert(items, obj)
		end
	end
	--排序
	self:sortFTObjs(items)
	--转化为4个一组
	local res = {}
	for i, obj in pairs(items) do
		local idx1 = math.floor((i-1)/4)+1
		local idx2 = (i-1)%4+1
		res[idx1] = res[idx1] or {}
		res[idx1][idx2] = obj
	end
	return res, #items
end

function FTBagModel:getBagSuitItems(  )
	-- 背包中套装列表 {group:{num:{quality:{套装配置}}}}
	local configModel = self.control:getConfigModel()
	return configModel:getBagCombination()
end

function FTBagModel:getBagSuitItemsByGnq( group,num,quality )
	if not group or not num or not quality then
		return
	end
	local allItems = self:getBagSuitItems()
	local suitItems = {}
	local groupData = allItems[group]
	if groupData then
		for n,numData in pairs(groupData) do
			if n <= num then
				for q,qualityData in pairs(numData) do
					if q == quality then
						table.insert(suitItems, qualityData)
					end
				end
			end
		end
	end
	return suitItems
end


function FTBagModel:getBagSuitObjs( ... )
	-- 背包中套装列表对应的阵法
	local objs = self:getFTObjs()
	local bagObjs = {}
	for k,v in pairs(objs) do
		local group = tonumber(v.baseConfig.group)
		bagObjs[group] = bagObjs[group] or {}
		table.insert(bagObjs[group], v)
	end
	--按排序
	for k,v in pairs(bagObjs) do
		self:sortFTObjs(v)
	end
	return bagObjs
end
--[[
	quality = {--品质
		2,3,4,5
	},
	combination = {--套装
		1,2,3,4,5,6,7,8
	},
	position = {--位置
		1,2,3,4,5,6,7,8
	},
	wear_lock = {--穿戴锁定
		1,2,3,4--未穿戴  穿戴  未解锁  解锁
	},
	extra_group = {--额外属性兵种
		1,2,3,4,5,6,7,8
	}
]]
function FTBagModel:getFilterObjs( objs,selects, sortParams )
	-- 获取筛选后的数组 objs待筛选的数组(二维数组)，selects条件
	if table.isNilOrEmpty(selects) then
		local num = 0
		local items = {}
		for k,v in ipairs(objs) do
			for k2,v2 in ipairs(v) do
				num = num+1
				table.insert(items, v2)
			end
		end
		return objs, num, items
	end

	local configModel = self.control:getConfigModel()
	local function filter( obj )
		-- 筛选的方法
		local c_quality = selects['quality'] or {}
		if not table.isNilOrEmpty(c_quality) then
			local o_q = tonumber(obj.baseConfig.quality)
			if not c_quality[o_q] then
				return false
			end
		end
		
		local c_combination = selects.combination or {}
		if not table.isNilOrEmpty(c_combination) then
			local comb = nil
			for _,v in pairs(obj.combination) do
				comb = v
				break;
			end
			local o_q = tonumber(comb.group)
			if not c_combination[o_q] then
				return false
			end
		end
		local c_position = selects.position or {}
		if not table.isNilOrEmpty(c_position) then
			local o_p = tonumber(obj.baseConfig.position)
			if not c_position[o_p] then
				return false
			end
		end
		local c_wear_lock = selects.wear_lock or {}
		if not table.isNilOrEmpty(c_wear_lock) then
			local o_w = tonumber(obj.page)
			if o_w == 0 then
				o_w = 1
			else
				o_w = 2
			end
			if (c_wear_lock[1] or c_wear_lock[2]) and (not c_wear_lock[o_w]) then
				return false
			end
			local o_l = tonumber(obj.lock)
			if o_l == 0 then
				o_l = 3
			else
				o_l = 4
			end
			if (c_wear_lock[3] or c_wear_lock[4]) and (not c_wear_lock[o_l]) then
				return false
			end
		end
		local c_extra_group = selects.extra_group or {}
		if not table.isNilOrEmpty(c_extra_group) then
			local o_extras = configModel:parseEffectByObjEffect(obj.extraEffect)
			local contain = false
			for k,v in pairs(o_extras) do
				local eft_group = tonumber(v.effectConfig.group)
				if c_extra_group[eft_group] then
					contain = true
					break
				end
			end
			if not contain then
				return false
			end
		end

		return true
	end
	local items = {}
	for i1, v1 in ipairs(objs) do
		for i2,v2 in ipairs(v1) do
			if filter(v2) then
				items[#items+1] = v2
			end
		end
	end
	-- 排序
	self:sortFTObjs(items, sortParams)
	--转化为4个一组
	local res = {}
	for i, obj in pairs(items) do
		local idx1 = math.floor((i-1)/4)+1
		local idx2 = (i-1)%4+1
		res[idx1] = res[idx1] or {}
		res[idx1][idx2] = obj
	end
	return res, #items, items
end

function FTBagModel:getQualityNums( objs )
	-- 查找相同品质的数量 objs二维数组
	local items = {}
	for i1, v1 in ipairs(objs) do
		for i2,obj in ipairs(v1) do
			local quality = tonumber(obj.baseConfig.quality)
			local arr = items[quality] or {}
			items[quality] = arr
			table.insert(arr, obj)
		end
	end
	return items
end

function FTBagModel:getAutoBreakUUIDS( objs, selects )
	--根据筛选的规则筛选出符合要求的uuid
	--selects形式{group = {qualityObj = {qualityEffect = {quality =1,0}}}}
	local configModel = self.control:getConfigModel()
	local items = {}
	local check = function ( obj )
		--监测属性都在筛选的里边
		local baseConfig = obj.baseConfig
		local group = tonumber(baseConfig.group)
		local extraEffect = obj.extraEffect
		local groupData = selects[group]
		if not groupData then
			return false
		end
		local qualityObj = tonumber(baseConfig.quality)
		local quaObjData = groupData[qualityObj]
		if not quaObjData then
			return false
		end
		local effects = configModel:parseEffectByObjEffect(extraEffect)
		if #effects<=0 then
			return false
		end
		for i,v in ipairs(effects) do
			local effectConfig = v.effectConfig
			local quality = tonumber(effectConfig.quality)
			if quaObjData[quality] ~= 1 then
				return false
			end
		end
		return true
	end
	local first = true
	for i1, v1 in ipairs(objs) do
		for i2,obj in ipairs(v1) do
			if check(obj) and (not self:isIncludeState(obj, {'lock', 'wear'})) then
				if not first then
					table.insert(items, ';')
				end
				table.insert(items, obj.uuid)
				first = false
			end
		end
	end
	return table.concat(items, '')
end

function FTBagModel:getExtMaxUuids( objs )
	-- 获取一键锁定的uuid（包含有额外属性最高）
	local tabCnt = {}
	for i1, v1 in ipairs(objs) do
		for i2,obj in ipairs(v1) do
			local haveMax = self:checkHaveMaxExtEffect(obj)
			if haveMax then
				table.insert(tabCnt, obj.uuid)
				table.insert(tabCnt, ';')
			end
		end
	end
	if #tabCnt>0 then
		tabCnt[#tabCnt] = nil
		return table.concat(tabCnt)
	else
		return nil
	end
end

function FTBagModel:getDrawInfor(  )
	-- 获取抽卡相关的参数
	local draw = {
		freeTimes = self._data.freeTimes,
		updateTime = self._data.updateTime,
	}
	return draw
end

function FTBagModel:checkDrawFreeNum(  )
	-- 检查抽卡免费次数
	local updateTime = self._data.updateTime/1000
	local nowTime = getTimeStamp()
	if nowTime>=updateTime then
		local configModel = self.control:getConfigModel()
		self._data.freeTimes = configModel:getDrawFreeNum()
	end
end

function FTBagModel:getBattleItems( params )
	-- 获取出征阵法选择的Items
	local pageData = self:getPageData()
	--转化为4个一组
	local res = {}
	for i,obj in ipairs(pageData) do
		local idx1 = math.floor((i-1)/4)+1
		local idx2 = (i-1)%4+1
		res[idx1] = res[idx1] or {}
		res[idx1][idx2] = {page = i, params = params}
	end
	return res
end

function FTBagModel:setLastMerge( tbl )
	-- 设置合成中
	local data = self:getData()
	data.merge = tbl
end

function FTBagModel:getLastMerge(  )
	-- 上次没有合成完
	local data = self:getData()
	local merge = data.merge
	return merge
end

function FTBagModel:parseBattleReport( balls )
	-- 处理战报详情中的数据
	local res = {}
	local configModel = self.control:getConfigModel()
	for k,v in ipairs(balls) do
		-- 设置阵法基础属性
		local basicId = v.basicId
		--基础属性
		v.baseConfig = configModel:getFTBasicConfigById(basicId)
		local position = tonumber(v.baseConfig.position)
		res[position] = v
	end
	return res
end

function FTBagModel:checkBagMax(  )
	-- 检查背包是否满了
	local configModel = self.control:getConfigModel()
	local bagMax = configModel:getBagMax()
	local bagCount = self:getBagCount()
	return bagCount>=bagMax
end

function FTBagModel:ipairsSelf(t, sortFunc)
	--支持自定义func迭代器
    local keys = {}
    local values = {}
    for k, v in pairs(t) do
        keys[#keys + 1] = k
    end
    if not sortFunc then
    	sortFunc = function ( k1,k2 )
    		-- 键的比对函数，支持字符串比对
    		local n1 = tonumber(k1)
    		local n2 = tonumber(k2)
    		if n1 and n2 then
    			return n1<n2
    		else
    			return k1<k2
    		end
    	end
    end
    table.sort(keys, sortFunc) 

    local index = 0
    return function()
        index = index + 1
        return keys[index], t[keys[index]]
    end
end

function FTBagModel:sortFTObjs( ftObjs, sortParams )
	-- 阵法排序排序 按照（品质、兵种、位置）排序
	sortParams = sortParams or {}
	table.sort(ftObjs, function ( obj1, obj2 )
		local cfg1 = obj1.baseConfig
		local cfg2 = obj2.baseConfig
		if sortParams.collect then --收藏
			local c1 = tonumber(obj1.collect)
			local c2 = tonumber(obj2.collect)
			if c1 ~= c2 then
				return c1>c2
			end
		end
		local q1 = tonumber(cfg1.quality)
		local q2 = tonumber(cfg2.quality)
		if q1 ~= q2 then
			return q1>q2
		end
		local g1 = tonumber(cfg1.group)
		local g2 = tonumber(cfg2.group)
		if g1 ~= g2 then
			return g1<g2
		end
		local p1 = tonumber(cfg1.position)
		local p2 = tonumber(cfg2.position)
		return p1<p2
	end)
end

function FTBagModel:dealAutoBreak( choose )
	--设置自动分解的字符串
	self._data.autoBreak = choose
end
--[[
autoBreak(String)	1;1;2;3|2;2|3;3		
						自动分解目前设置。竖线分隔group，后面是品质
]]
function FTBagModel:parseAutoBreakToSelects( strAutoBreak )
	-- 解析自动分级的字符串
	local res = {}
	local autoBreak = strAutoBreak or self._data.autoBreak or ''
	if string.isNilOrEmpty(autoBreak) then
		return res
	end
	local groupData = string.split(autoBreak, '|')
	for i,v in ipairs(groupData) do
		local quaObjData = string.split(v, ';')
		if #quaObjData>2 then
			local group = tonumber(quaObjData[1])
			local quaObj = tonumber(quaObjData[2])
			res[group] = res[group] or {}
			res[group][quaObj] = res[group][quaObj] or {}
			for j = 3,#quaObjData do
				local quaEff = tonumber(quaObjData[j])
				res[group][quaObj][quaEff] = 1
			end
		end
	end
	return res
end

function FTBagModel:parseAutoBreakToStr( selects )
	-- 解析自动分解为字符串
	local res = {}
	local resFirst = true
	for group, groupData in pairs(selects) do
		for quaObj, quaObjData in pairs(groupData) do
			local first = true
			for quality, value in pairs(quaObjData) do
				if value == 1 then
					if first then
						if not resFirst then
							res[#res+1] = '|'
						end
						res[#res+1] = group
						res[#res+1] = ';'
						res[#res+1] = quaObj
					end
					res[#res+1] = ';'
					res[#res+1] = quality
					first = false
					resFirst = false
				end
			end
		end
	end
	return table.concat(res, '')
end

function FTBagModel:getDrawScore(  )
	-- 获取抽卡分数
	return tonumber(self._data.score) or 0, tonumber(self._data.freeScore) or 0
end

function FTBagModel:getDrawnExchangeTimes()
	-- 抽卡的倍数
	return tonumber(self._data.canExchangeTimes) or 0
end

function FTBagModel:dealExchange( tbl )
	-- 抽卡积分奖励
	local ftObjs = self:getFTObjs()
	if not isFunOpenByKey('new_formation_cumulative_reward') then
		local obj = tbl.ball
		self:setBaseConfig(obj)
		ftObjs[obj.uuid] = obj
		obj.new = true
	else
		-- 新积分抽奖
		local ballList = tbl.ballList or {}
		for i,obj in ipairs(ballList) do
			self:setBaseConfig(obj)
			ftObjs[obj.uuid] = obj
			obj.new = true
		end
	end
	
	self._data.score = tbl.score
	self._data.freeScore = tbl.freeScore
	self._data.canExchangeTimes = tbl.canExchangeTimes
	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:dealPushAdd( tbl )
	-- 推送添加
	local balls = tbl.balls or {}
	local ftObjs = self:getFTObjs()
	for i,obj in ipairs(balls) do
		self:setBaseConfig(obj)
		ftObjs[obj.uuid] = obj
		obj.new = true
	end
	--更新额外属性的最大值
	self:updateAllMaxExtEffects()
end

function FTBagModel:getDrawPool( )
	-- 获取抽卡奖池
	return self._data.pool or {}
end

function FTBagModel:getDrawPoolDataByActivityId( activityId )
	local pool = self:getDrawPool()
	for i,v in ipairs(pool) do
		if v.activityId == activityId then
			return v
		end
	end
	return {}
end

function FTBagModel:sortPool(  )
	-- 奖池排序
	local pool = self:getDrawPool()
	table.sort(pool, function ( a, b )
		return tonumber(a.priority)<tonumber(b.priority)
	end)
end

function FTBagModel:getPoolPic2(  )
	-- 获取旗帜上显示的图片
	local configModel = self.control:getConfigModel()
	local pool = self:getDrawPool()
	local drawId = 0
	for i,v in ipairs(pool) do
		local _drawId = tonumber(v.drawId)
		if drawId ~= _drawId then
			drawId = _drawId
			break
		end
	end
	local pic2 = configModel:getPoolPic2ByDrawId(drawId)
	return pic2
end

function FTBagModel:dealPool( tbl )
	-- 抽卡奖池
	local pool = tbl.pool or {}
	self._data.pool = pool
	self:sortPool()
end

function FTBagModel:getAllPros(ftObj)
	-- 得到阵法的固定，随机属性
	--数据
	local configModel = self.control:getConfigModel()
	local datas = {}
	--固定
	local thisEffect = ftObj.thisEffect
	local effects = configModel:parseEffectByObjEffect(thisEffect)
	for i,v in ipairs(effects) do
		v.type = 1
		datas[#datas+1] = v
	end
	--随机
	local extraEffect = ftObj.extraEffect
	local ext_effects = configModel:parseEffectByObjEffect(extraEffect)
	local maxEffect = self:getMaxExtEffectByObj(ftObj)
	for i,v in ipairs(ext_effects) do
		v.type = 2
		datas[#datas+1] = v
	end
	return datas
end

function FTBagModel:getLevelEffects(ftObj)
	-- 获取升级的属性
	local configModel = self.control:getConfigModel()
	local thisEffect = ftObj.thisEffect
	local nextEffect = ftObj.nextEffect
	local thisEffs = configModel:parseEffectByObjEffect(thisEffect)
	local nextEffs = configModel:parseEffectByObjEffect(nextEffect)
	local res = {}
	for i,v in pairs(thisEffs) do
		res[#res+1] = {effect = v, next = nextEffs[i]}
	end
	return res
end

function FTBagModel:setNewState(ftObj, state)
	-- 新获得的状态
	ftObj.new = state
end

function FTBagModel:setBagFilters( selects )
	-- 设置背包筛选
	self.m_bagFilterSelects = selects
end

function FTBagModel:getBagFilters(  )
	return self.m_bagFilterSelects or {}
end

function FTBagModel:isIncludeState( ftObj, states )
	-- 阵法是否包含某种状态
	-- 目前支持 wear穿戴, lock锁定
	states = states or {}
	for i,v in pairs(states) do
		if v == 'lock' then
			local lock = tonumber(ftObj.lock) or 0
			if lock == 1 then
				return true
			end
		elseif v == 'wear' then
			local page = tonumber(ftObj.page) or 0
			if page>0 then
				return true
			end
		end
	end
	return false
end

function FTBagModel:getRandomEffects(basicId, quality)
	-- 获取随机的属性列表
	local configModel = self.control:getConfigModel()
	local baseConfig = configModel:getFTBasicConfigById(basicId)
	local random = baseConfig.random or ''
	random = string.split(random, '|')
	local res = {}
	for i, v in ipairs(random) do
		local data = {}
		local random_config = configModel:getRandomConfigById(v)
		data.random = random_config
		if random_config and random_config.quality == quality then
			local effect = random_config.effect
			local effect_config = configModel:getFTEffectByKey(effect)
			data.effect = effect_config
			if effect_config and effect_config.optional == '1' then
				table.insert(res, data)
			end
		end
	end
	return res
end

return FTBagModel