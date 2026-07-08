-- @Author: yanwei
-- @Date: 2021-07-19 14:35:48
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 14:35:48
-- 宠物列表
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local NCPetModel = class('NCPetModel', BaseModel)

function NCPetModel:init(  )
	self.control = NCPetController:getInstance()
	self.m_loadData = false
	self.m_effects = {} --作用号的映射表
end

function NCPetModel:parse( tbl )
	self.super.parse(self, tbl)
	self._data.list = self._data.list or {}
	self:initBaseConfig()
	self:initPetEffects()
	self:initPetPower()
	CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
	self.m_loadData = true
	self:bindHeroPet()
end

function NCPetModel:setBaseConfig(petObj)
	-- 为宠物设置基础配置信息
	local configModel = self.control:getConfigModel()
	local baseId = petObj.baseId
	local baseConfig = configModel:getNightPetConfigById(baseId)
	petObj.baseConfig = baseConfig
	-- 为宠物设置默认的军团技能
	if (baseConfig.armyskill_group_switch == '1') and (not petObj.armySkill) then
		local armySkill = {
			level = '1',
			stage = '1',
			active = '0',
			groupId = baseConfig.armyskill_group,
		}
		petObj.armySkill = petObj.armySkill or armySkill
	end
end

function NCPetModel:initBaseConfig()
	-- 初始化基础信息
	local petList = self:getPetData()
	local newList = {}
	for k, v in ipairs(petList) do
		self:setBaseConfig(v)
		newList[v.baseId] = v
	end
	self._data.list = newList
end

function NCPetModel:isLoadDone( ... )
	-- 是否加载完数据
	return self.m_loadData
end

function NCPetModel:getPetData()
	-- 英雄宠物信息
	return self._data.list or {}
end

function NCPetModel:getPetObjById(baseId)
	-- 根据baseId取宠物数据
	local petData = self:getPetData()
	return petData[baseId]
end

function NCPetModel:initPetEffects()
	-- 初始化宠物的作用号表
	self.m_effects = {}
	local petData = self:getPetData()
	local parseBuff = function (buffs)
		-- 解析作用号数组
		if table.isNilOrEmpty(buffs) then
			return
		end
		for i,v in ipairs(buffs) do
			local effectId = v.effectId
			local temp = self.m_effects[effectId] or {}
			self.m_effects[effectId] = temp
			table.insert(temp, v)
		end
	end
	for k,v in pairs(petData) do
		local skills = v.skill
		for i, skill in ipairs(skills) do
			parseBuff(skill.buff)
			parseBuff(skill.buffUsable)
		end
	end
end

function NCPetModel:getPetPower()
	-- 获取宠物之力
	return self._data.power
end

function NCPetModel:initPetPower()
	-- 初始化宠物之力
	local power = self:getPetPower()
	-- test
	if not power then
		self._data.power = {level = 1, exp = 0, lvLimit = 10, isFirst = false}
		power = self._data.power
	end
	if power then
		--处理等级变化
		power.lastLevel = power.level
		--处理进度变化
		power.originLevel = power.level
		power.originExp = power.exp
	end
end

function NCPetModel:dealPetPower(power)
	-- 处理宠物之力
	local _power = self:getPetPower()
	if _power and power then
		for k,v in pairs(power) do
			_power[k] = v
		end
	end
end

function NCPetModel:haveChangePetPower()
	-- 宠物之力是否有变化
	local power = self:getPetPower()
	if power then
		return power.originLevel~=power.level or power.originExp~=power.exp
	end
end

function NCPetModel:haveChangePetPowerLevel()
	-- 宠物之力等级是否有变化
	local power = self:getPetPower()
	if power then
		return power.lastLevel~=power.level
	end
end

function NCPetModel:showPetPowerEnd()
	-- 展示完毕
	local power = self:getPetPower()
	if power then
		power.originLevel = power.level
		power.originExp = power.exp
	end
end

function NCPetModel:showPetPowerLevelEnd()
	-- 展示完毕
	local power = self:getPetPower()
	if power then
		power.lastLevel = power.level
	end
end

function NCPetModel:getPetPowerList()
	-- 各等级的列表
	local power = self:getPetPower()
	local ret = {}
	if power then
		local lvLimit = tonumber(power.lvLimit)
		local configModel = self.control:getConfigModel()
		for i = 0, lvLimit do
			local cfg = configModel:getNightPetPowerByLevel(i)
			if cfg then
				table.insert(ret, cfg)
			end
		end
	end
	return ret
end

function NCPetModel:getPetPowerUpData(lastLevel, level)
	-- 宠物之力升级
	local configModel = self.control:getConfigModel()
	local ret = {}
	ret.data = {} -- difference
	local data = ret.data
	local lastCfg = configModel:getNightPetPowerByLevel(lastLevel)
	local cfg = configModel:getNightPetPowerByLevel(level)
	for i,v in ipairs(cfg.data) do
		local info = {}
		info.des = v.des
		info.showvalue = v.showvalue
		local lastInfo = lastCfg.data[i]
		if not lastInfo then
			info.isNew = true -- 新增属性
		elseif v.showvalue~=lastInfo.showvalue then
			info.isAdd = true -- 变化属性
		end
		table.insert(data, info)
	end
	ret.config = cfg
	return ret
end

function NCPetModel:canItemMergePet(baseId)
	-- 是否用碎片可以合成宠物
	local configModel = self.control:getConfigModel()
	local pet_config = configModel:getNightPetConfigById(baseId)
	local pet_stage_config = configModel:getNightPetStageExpConfigByStage(1)
	local costitem_num = tonumber(pet_stage_config.costitem_num)
	local itemId = tonumber(pet_config.item)
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	local now_num = 0
	if tinfo then
		now_num = tinfo:call("getCNT")
	end
	return now_num>=costitem_num, now_num, costitem_num
end

function NCPetModel:mergeObj(oldObj, newObj)
	-- 合并数据
	for k,v in pairs(newObj) do
		oldObj[k] = v
	end
end

function NCPetModel:addPetObj(_obj)
	-- 有则修改，无则添加
	local oldObj = self:getPetObjById(_obj.baseId)
	if oldObj then
		self:mergeObj(oldObj, _obj)
	else
		local petData = self:getPetData()
		self:setBaseConfig(_obj)
		petData[_obj.baseId] = _obj
	end
end

function NCPetModel:parseItemMerge(tbl)
	-- 合成
	local petObj = tbl.petObj
	if petObj then
		self:addPetObj(petObj)
	end
	self:initPetEffects()
end

function NCPetModel:parseUpgrade(tbl)
	-- 升级
	local baseId = tbl.baseId
	local petObj = tbl.petObj
	if petObj then
		-- petObj.level = tbl.level
		-- petObj.exp = tbl.exp
		-- 更新整个宠物信息
		self:addPetObj(petObj)
	end
	self:initPetEffects()
end

function NCPetModel:parseUpStage(tbl)
	-- 突破
	local petObj = tbl.petObj
	if petObj then
		self:addPetObj(petObj)
	end
	self:initPetEffects()
end

function NCPetModel:parseFinishTrain(tbl)
	-- 宠物训练完成
	local petObj = tbl.petObj
	if petObj then
		self:addPetObj(petObj)
	end
	self:initPetEffects()
end

function NCPetModel:parseDrawTrain(tbl)
	-- 召唤
	local pets = tbl.pets or {}
	for i,v in ipairs(pets) do
		self:addPetObj(v)
	end
	if #pets>0 then
		-- 优化
		self:initPetEffects()
	end
end

local PetState = {
    CanMerge = 1, -- 可合成
    HaveMerge = 2, --已合城
    NoMerge = 3, -- 不可合成
}

function NCPetModel:getPetListInfo(baseId)
	-- 根据宠物ID获取宠物列表的信息
	local obj = self:getPetObjById(baseId)
	local configModel = self.control:getConfigModel()
	local v = configModel:getNightPetConfigById(baseId)
	local info = nil
	if obj then
		info = {state = PetState.HaveMerge, baseConfig = v, petObj = obj, baseId = baseId}
	else
		local canMerge, now, sum = self:canItemMergePet(baseId)
		if canMerge then
			-- 可合成
			info = {state = PetState.CanMerge, baseConfig = v, nowNum = now, sumNum = sum, baseId = baseId}
		else
			info = {state = PetState.NoMerge, baseConfig = v, nowNum = now, sumNum = sum, baseId = baseId}
		end
	end
	return info
end

function NCPetModel:getPetList(pet_type)
	-- 宠物列表 pet_type过滤条件0为所有
	-- tpe 1标题 2内容 3空提示
	-- state 1可合成 2已合成 3不可合成
	local configModel = self.control:getConfigModel()
	local configList = configModel:initNightPetConfig()
	local list_get = {}
	local list_notget = {}
	pet_type = tostring(pet_type)
	for k,v in pairs(configList) do
		if pet_type ~= '0' and pet_type ~= v.pet_type then
		elseif not self.control:shouldShowPet(k) then
		else
			local petInfo = self:getPetListInfo(k)
			local state = petInfo.state
			if state == PetState.CanMerge or state == PetState.HaveMerge then
				list_get[#list_get+1] = petInfo
			elseif state == PetState.NoMerge then
				list_notget[#list_notget+1] = petInfo
			end
		end
	end
	-- sort
	local sort = function (a, b)
		-- 排序
		--[[
			（1）宠物是否处于可解锁状态，是>否
			（2）宠物是否获得，是>否
			（3）宠物阶段，高>低
			（4）宠物等级，高>低
			（5）宠物稀有度，高>低
			（6）宠物id，高>低
		]]
		local stateA = tonumber(a.state)
		local stateB = tonumber(b.state)
		if stateA ~= stateB then
			return stateA<stateB
		end
		if stateA == stateB and stateA == PetState.HaveMerge then
			local dataA = a.petObj
			local dataB = b.petObj
			local stageA = tonumber(dataA.stage)
			local stageB = tonumber(dataB.stage)
			if stageA ~= stageB then
				return stageA>stageB
			end
			local levelA = tonumber(dataA.level)
			local levelB = tonumber(dataB.level)
			if levelA ~= levelB then
				return levelA>levelB
			end
		end
		local valueA = tonumber(a.baseConfig.value)
		local valueB = tonumber(b.baseConfig.value)
		if valueA ~= valueB then
			return valueA>valueB
		end
		return a.baseId<b.baseId
	end

	table.sort(list_get, sort)
	table.sort(list_notget, sort)

	local ret = {}
	local allList = {}
	local function insertData(list, tpe)
		-- 插入数据
		local startIdx = #ret
		for i,v in ipairs(list) do
			local idx = startIdx + math.floor((i-1)/4)+1
			local tbl = ret[idx] or {tpe = tpe, data = {}}
			ret[idx] = tbl
			table.insert(tbl.data, v)
			table.insert(allList, v)
		end
	end
	table.insert(ret, {tpe = 1, dialog = '111122'})
	insertData(list_get, 2)
	if #list_get<=0 then
		table.insert(ret, {tpe = 3, dialog = '52237273'})
	end
	table.insert(ret, {tpe = 1, dialog = '150299', opacity = 150})
	insertData(list_notget, 2)
	return ret, allList
end

function NCPetModel:getPetUpgradeInfo(petObj)
	-- 宠物经验
    local configModel = self.control:getConfigModel()
    local nowExp = petObj.exp
    local expConfig = configModel:getNightPetExpConfigByLevel(petObj.level) --下一级的配置
	local stageConfig = self.control:getConfigModel():getNightPetStageExpConfigByStage(petObj.stage)
	local level = tonumber(petObj.level)
	local maxLevel = tonumber(stageConfig.unlock_level)
    local rarity = petObj.baseConfig.value
    if expConfig and expConfig['exp'..rarity] and level<maxLevel then
		local need = expConfig['exp'..rarity]
		return {can = true, cur = nowExp, need = need}
	else
		return {can = false, cur = 'Max', need = 'Max'}
	end
end

function NCPetModel:getExpItems()
    -- 获取宠物升级的道具
	local configModel = self.control:getConfigModel()
    local str_items = configModel:getUpPetItems()
    local tbl = {}
    if str_items ~= "" then
        tbl = string.split(str_items, ';')
    end
    return tbl
end

function NCPetModel:checkExpOver(baseId, tpe, itemId)
	-- 检查经验溢出
	local petObj = self:getPetObjById(baseId)
	if not petObj then
		return
	end
	local nowExp = petObj.exp
	local level = petObj.level
	local stageConfig = self.control:getConfigModel():getNightPetStageExpConfigByStage(petObj.stage)
	local maxLevel = stageConfig.unlock_level
	local totalExp = self.control:getConfigModel():getTotalExpByLevel(level, maxLevel, petObj.baseConfig.value)
	totalExp = totalExp-nowExp

	local expItems = self:getExpItems()
	--1点击相应道具 2提升一级 3一键升级
	if tpe == 1 then
		local tInfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
		if tInfo then
			local expValue = tonumber(tInfo:getProperty('para1')) or 1
			local num = 1
			return expValue*num>totalExp
		end
	elseif tpe == 2 then
		local oneLevelExp = self.control:getConfigModel():getTotalExpByLevel(level, tonumber(level)+1, petObj.baseConfig.value)
		oneLevelExp = oneLevelExp-nowExp
		for i,v in ipairs(expItems) do
			local tInfo = ToolController:call("getToolInfoForLua", tonumber(v))
			if tInfo then
				local expValue = tonumber(tInfo:getProperty('para1')) or 1
				local num = tInfo:call('getCNT')
				if expValue*num>=oneLevelExp then
					-- enough
					local need = math.ceil(oneLevelExp/expValue)
					return need*expValue > totalExp
				else
					oneLevelExp = oneLevelExp - expValue*num
					totalExp = totalExp - num*expValue
				end
			end
		end
	elseif tpe == 3 then
		for i,v in ipairs(expItems) do
			local tInfo = ToolController:call("getToolInfoForLua", tonumber(v))
			if tInfo then
				local expValue = tonumber(tInfo:getProperty('para1')) or 1
				local num = tInfo:call('getCNT')
				if expValue*num>=totalExp then
					-- enough
					return totalExp%expValue ~= 0
				else
					totalExp = totalExp - num*expValue
				end
			end
		end
	end
	return false
end

function NCPetModel:getPetUpStageInfo(petObj)
	-- 能否进阶
	local configModel = self.control:getConfigModel()
	local baseConfig = petObj.baseConfig
	local stage = tonumber(petObj.stage)
	local maxStage = tonumber(baseConfig.max_stage) or 1
	-- level
	local stageConfig = configModel:getNightPetStageExpConfigByStage(stage)
	local level = tonumber(petObj.level)
	local maxLevel = tonumber(stageConfig.unlock_level)
	-- fragment
	local itemId = tonumber(baseConfig.item)
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	local now_num = 0
	if tinfo then
		now_num = tinfo:call("getCNT")
	end
	local nextStage = math.min(stage+1, maxStage)
	stageConfig = configModel:getNightPetStageExpConfigByStage(nextStage)
	local needNum = tonumber(stageConfig.costitem_num)
	local canStage = stage<maxStage and now_num>=needNum -- level>=maxLevel 不需要判断等级
	return {canStage = canStage, curFrag = now_num, needFrag = needNum, max = stage>=maxStage}
end

function NCPetModel:getPetStageSkill(petObj)
	-- 获取本阶解锁的技能
	local configModel = self.control:getConfigModel()
	local baseConfig = petObj.baseConfig
	local stage = tonumber(petObj.stage)
	local skill = petObj.skill or {}
	local tempSkill = {}
	for i,v in ipairs(skill) do
		tempSkill[v.groupId] = v
	end
	local ret = {}
	local function insertSkill(groupId)
		-- 构建技能数据
		local data = {}
		data.groupId = groupId
		data.petSkillObj = tempSkill[groupId]
		data.groupConfig = configModel:getNightPetSkillGroupById(groupId)
		local lv = data.petSkillObj.level
		data.baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, lv)
		table.insert(ret, data)
	end
	local strSkill = baseConfig['skill_group_'..stage] or ''
	local groups = string.split(strSkill, ';')
	for _,v2 in ipairs(groups) do
		if not string.isNilOrEmpty(v2) then
			insertSkill(v2)
		end
	end
	return ret
end

-------------petSkill---------------
function NCPetModel:addPetSkill(baseId, petSkillObj)
	-- 添加宠物技能
	local petObj = self:getPetObjById(baseId)
	if table.isNilOrEmpty(petSkillObj) or table.isNilOrEmpty(petObj) then
		assert(false, "addPetSkill error:")
		return
	end
	for i,v in ipairs(petObj.skill) do
		if v.groupId == petSkillObj.groupId then
			self:mergeObj(petObj.skill[i], petSkillObj)
			petObj.skill[i].cTime = petSkillObj.cTime
			return
		end
	end
	table.insert(petObj.skill, petSkillObj)
end

function NCPetModel:parseSkillUpgrade(tbl)
	-- 技能升级
	local baseId = tbl.baseId
	local petSkillObj = tbl.skillObj
	self:addPetSkill(baseId, petSkillObj)
	self:initPetEffects()
end

function NCPetModel:parseSkillUse(tbl)
	-- 技能使用
	local baseId = tbl.baseId
	local groupId = tbl.groupId
	local petSkillObj = tbl.skillObj
	self:addPetSkill(baseId, petSkillObj)

	self.control:dealUsePetSkill(baseId, groupId, tbl.effectArray)
	self:initPetEffects()
end

function NCPetModel:parseCommonSkillUse(tbl)
	-- 公共技能的使用
	local baseId = tbl.baseId
	local petSkillObj = tbl.skillObj
	local groupId = petSkillObj.groupId
	self:addPetSkill(baseId, petSkillObj)

	self.control:dealUsePetSkill(baseId, groupId, tbl.effectArray)
	self:initPetEffects()
end

function NCPetModel:parseArmySkillUpgrade(tbl)
	-- 军团技能升级
	local baseId = tbl.baseId
	local obj = self:getPetObjById(baseId)
	if obj then
		obj.armySkill = tbl.armySkill
	end
end

function NCPetModel:parseArmySkillActive(tbl)
	-- 军团技能激活
	local baseId = tbl.baseId
	local obj = self:getPetObjById(baseId)
	if obj then
		obj.armySkill = tbl.armySkill
	end
end

function NCPetModel:parseArmySkillUpstage(tbl)
	-- 军团技能进阶
	local baseId = tbl.baseId
	local obj = self:getPetObjById(baseId)
	if obj then
		obj.armySkill = tbl.armySkill
	end
end

function NCPetModel:parseBindHero(tbl)
	-- 绑定英雄
	local heroId = tbl.heroId
	local baseId = tbl.baseId

	--解绑旧的
	local petObj = self:getPetObjByHeroId(heroId)
	if petObj then
		petObj.heroId = nil
	end
	-- 绑定新的
	local newPetObj = self:getPetObjById(baseId)
	if newPetObj then
		newPetObj.heroId = heroId
	end
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	heroInfo:setNightPet(baseId)
end

function NCPetModel:parseUnbindHero(tbl)
	-- 解绑定英雄
	local heroId = tbl.heroId
	local baseId = tbl.baseId
	local petObj = self:getPetObjById(baseId)
	if petObj then
		petObj.heroId = nil
	end
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	heroInfo:setNightPet('0')
end

function NCPetModel:dealPetUnbindGeneral(tbl)
	-- 英雄被抓的推送
	local baseId = tbl.petId
	if not string.isNilOrEmpty(baseId) then
		local petObj = self:getPetObjById(baseId)
		if petObj then
			petObj.heroId = nil
		end
	end
end

function NCPetModel:getPetObjByHeroId(heroId)
	-- 根据英雄id获取宠物
	heroId = tonumber(heroId)
	local petList = self:getPetData()
	for k,v in pairs(petList) do
		if tonumber(v.heroId or 0) == heroId then
			return v
		end
	end
end

function NCPetModel:getPetSkillObjById(petObj, groupId)
	-- 根据ID查找技能
	local skills = petObj.skill
	for i,v in ipairs(skills) do
		if v.groupId == groupId then
			return v
		end
	end
end

function NCPetModel:isPetSkillInCD(petSkillObj)
	-- 技能是否在冷却中
	local endTime = tonumber(petSkillObj.cTime) or 0 -- 结束时间戳
	endTime = endTime/1000
	local leftTime = endTime - getTimeStamp()
	return leftTime>=0, leftTime
end

function NCPetModel:isPetSkillActive(petSkillObj)
	-- 是否激活中
	local endTime = tonumber(petSkillObj.actTime) or 0 -- 结束时间戳
	endTime = endTime/1000
	local leftTime = endTime - getTimeStamp()
	return leftTime>=0, leftTime
end

function NCPetModel:getPetSkillList(petObj)
	-- 技能列表
	local configModel = self.control:getConfigModel()
	local skillList = {}
	skillList[1] = {} -- 基础技能
	skillList[2] = {} -- 军团技能
	local baseConfig = petObj.baseConfig
	local skill = petObj.skill or {}
	local tempSkill = {}
	for i,v in ipairs(skill) do
		tempSkill[v.groupId] = v
	end
	local maxStage = baseConfig.max_stage
	maxStage = tonumber(maxStage) or 3
	local function insertSkill(groupId, needStage)
		-- 构建技能数据
		local data = {}
		data.groupId = groupId
		data.needStage = needStage
		data.petSkillObj = tempSkill[groupId]
		data.groupConfig = configModel:getNightPetSkillGroupById(groupId)
		if data.petSkillObj then
			local lv = data.petSkillObj.level
			data.baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, lv)
		else
			data.baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, 1)
		end
		-- 1.基础技能 2.军团技能
		local groupType = data.groupConfig.skill_group_type or '1'
		groupType = tonumber(groupType)
		table.insert(skillList[groupType], data)
	end
	for i = 1, maxStage do
		local strSkill = baseConfig['skill_group_'..i] or ''
		local groups = string.split(strSkill, ';')
		for _,v2 in ipairs(groups) do
			if not string.isNilOrEmpty(v2) then
				insertSkill(v2, i)
			end
		end
	end
	return skillList
end

function NCPetModel:getCommonSkillList(pet_type)
	-- 快捷使用中技能列表
	pet_type = tostring(pet_type)
	local ret = {}
	local petData = self:getPetData()
	for k, v in pairs(petData) do
		if v.baseConfig.pet_type == pet_type then
			local skills = v.skill or {}
			for i,skill in ipairs(skills) do
				local groupConfig = self:getPetSkillConfig(skill).groupConfig
				if groupConfig.skill_type == '2' then
					-- 主动技能
					local data = {}
					data.petObj = v
					data.petSkillObj = skill
					table.insert(ret, data)
				end
			end
		end
	end
	return ret
end

function NCPetModel:getCommonSkill(baseId, groupId)
	-- 取技能
	local data = {}
	local petObj = self:getPetObjById(baseId)
	if not petObj then
		return nil
	end
	local petSkillObj = self:getPetSkillObjById(petObj, groupId)
	if not petSkillObj then
		return nil
	end
	data.petObj = petObj
	data.petSkillObj = petSkillObj
	return data
end

function NCPetModel:getPetSkillUpgradeInfo(petSkillObj)
	-- 获取技能升级信息
	local configModel = self.control:getConfigModel()
	local groupId = petSkillObj.groupId
	local level = tonumber(petSkillObj.level)
	local nowExp = tonumber(petSkillObj.exp)
	local groupConfig = configModel:getNightPetSkillGroupById(groupId)
	local baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, level)
	if baseConfig and baseConfig['skill_level_exp'] then
		local need = tonumber(baseConfig['skill_level_exp'])
		local needLevel = tonumber(baseConfig.pet_level_limit) or level
		local can = true --tonumber(nowExp)<tonumber(need)
		return {can = can, cur = nowExp, need = need}
	else
		return {can = false, max = true, cur = 'Max', need = 'Max'}
	end
end

function NCPetModel:getPetSkillConfig(petSkillObj)
	-- 获取宠物技能相关的配置
	local configModel = self.control:getConfigModel()
	local data = {}
	local groupId = petSkillObj.groupId
	data.groupConfig = configModel:getNightPetSkillGroupById(groupId)
	local skillLv = petSkillObj.level
	if skillLv then
		data.baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, skillLv)
		data.effects = {}
		local maxNum = 6 --最大效果数
		for i = 1, maxNum do
			local id = data.baseConfig['effect_'..i]
			if not string.isNilOrEmpty(id) then
				local effectCfg = configModel:getNightPetSkillEffectById(id)
				if not table.isNilOrEmpty(effectCfg) then
					table.insert(data.effects, effectCfg)
				end
			end
		end
	end
	return data
end

function NCPetModel:getEffectValue(num)
	-- 取得作用号的值
	num = tostring(num)
	local buffs = self.m_effects[num]
	if table.isNilOrEmpty(buffs) then
		return 0
	end
	local now = getTimeStamp()
	local ret = 0
	for i, v in ipairs(buffs) do
		local beginTime = tonumber(v.beginTime)/1000
		local endTime = tonumber(v.endTime)/1000
		-- check time
		if now>=beginTime and now<=endTime then
			ret = ret + tonumber(v.effectValue)
		end
	end
	return ret
end

function NCPetModel:getPetSkillPros()
	-- 宠物属性
	local configModel = self.control:getConfigModel()
	local effects = {}
	local petData = self:getPetData()
	local parseBuff = function (buffs)
		-- 解析作用号数组
		if table.isNilOrEmpty(buffs) then
			return
		end
		for i,v in ipairs(buffs) do
			local effectId = v.effectId
			local temp = effects[effectId] or {}
			effects[effectId] = temp
			table.insert(temp, v)
		end
	end
	for k,v in pairs(petData) do
		local skills = v.skill
		for i, skill in ipairs(skills) do
			-- 被动
			parseBuff(skill.buff)
		end
	end

	local effectsCfg = configModel:getNightPetAttributeConfig()
	local ret = {}
	for k,v in pairs(effectsCfg) do
		if not string.isNilOrEmpty(v.effect) then
			local effectIds = string.split(v.effect, '|')
			local tbl = {effects = {}, value = 0, attributeId = k, config = v}
			for i,id in ipairs(effectIds) do
				id = string.split(id, ';')[1]
				table.insert(tbl.effects, id)
				local active = effects[id]
				if active then
					local value = 0
					for i2,buff in ipairs(active) do
						value = value + tonumber(buff.effectValue)
					end
					tbl.value = tbl.value+value
				end
			end
			-- area
			if tbl.value>0 then
				local group = ret[v.area] or {}
				ret[v.area] = group
				table.insert(group, tbl)
			end
		end

	end
	--sort
	for k,v in pairs(ret) do
		table.sort(v, function (a, b)
			return tonumber(a.config.order)<tonumber(b.config.order)
		end)
	end

	--title
	local title = configModel:getNightPetAttributeConfigTitle()
	local _titles = {}
	for k,v in pairs(title) do
		table.insert(_titles, k)
	end
	table.sort(_titles, function (a, b)
		return tonumber(a)<tonumber(b)
	end)
	-- result
	local _ret = {}
	for i,v in ipairs(_titles) do
		local areas = ret[v]
		if not table.isNilOrEmpty(areas) then
			local titleCfg = configModel:getNightPetAttributeConfigByArea(v)
			table.insert(_ret, {title = true, area = v, config = titleCfg})
			for i2, cfg in ipairs(areas) do
				table.insert(_ret, cfg)
			end
		end
	end
	return _ret
end

function NCPetModel:getArmySkill(petObj)
	-- 军团技能
	local configModel = self.control:getConfigModel()
	local baseConfig = petObj.baseConfig
	local groupId = baseConfig.armyskill_group
	if string.isNilOrEmpty(groupId) then
		return nil
	end
	local armyskill_group_switch = tonumber(baseConfig.armyskill_group_switch or 0)
	if armyskill_group_switch == 0 then
		return nil
	end
	local data = {}
	data.groupId = groupId
	data.armySkill = petObj.armySkill
	data.groupConfig = configModel:getNightPetSkillGroupById(groupId)
	if data.armySkill then
		local lv = data.armySkill.level
		data.baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, lv)
	else
		data.baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, 1)
	end
	return data
end

function NCPetModel:getArmySkillState(petObj)
	-- 获取当前状态 state 0激活 1升级 2进化 3最大
	local configModel = self.control:getConfigModel()
	local baseConfig = petObj.baseConfig
	local rarity = baseConfig.value
	local max_stage = tonumber(baseConfig.max_stage)
	local lv = 1
	local active = 0
	local nowStage = 1
	if petObj.armySkill then
		lv = tonumber(petObj.armySkill.level)
		active = tonumber(petObj.armySkill.active or 0)
		nowStage = tonumber(petObj.armySkill.stage)
	end
	local data = {}
	data.nowStage = nowStage
	for i = 1, max_stage do
		local cfg = configModel:getArmySkillRuleConfigByStageValue(i, rarity)
		local max = cfg.unlock_level
		max = tonumber(max)
		if lv<=max then
			-- state lv
			data.state = 1
			local nowLv = lv
			local maxLv = max
			data.needStage = tonumber(cfg.unlock_pet_stage or max_stage)
			if lv==max then
				data.state = 2
			end
			-- local lv
			if i>1 then
				local cfg_last = configModel:getArmySkillRuleConfigByStageValue(i-1, rarity)
				local baseLv = cfg_last.unlock_level
				baseLv = tonumber(baseLv)
				nowLv = lv-baseLv
				maxLv = maxLv-baseLv
			end
			if i<max_stage and lv==max then
				local cfg_next = configModel:getArmySkillRuleConfigByStageValue(i+1, rarity)
				data.needStage = tonumber(cfg_next.unlock_pet_stage)
			end
			data.nowLv = nowLv
			data.maxLv = maxLv
			break
		end
	end
	local cfg_max = configModel:getArmySkillRuleConfigByStageValue(max_stage, rarity)
	local max_level = tonumber(cfg_max.unlock_level)
	if active == 0 then
		data.state = 0
		data.armyskill_group_cost = baseConfig.armyskill_group_cost
		--激活取第一条的属性
		local cfg = configModel:getArmySkillRuleConfigByStageValue(1, rarity)
		data.needStage = tonumber(cfg.unlock_pet_stage)
	elseif lv == max_level then
		data.state = 3
	end
	--items
	local skillBase = configModel:getNightPetSkillBaseByGroupLv(baseConfig.armyskill_group, lv)
	data.armySkillUpCost = skillBase.armySkillUpCost
	--check items
	data.itemEnough = true
	local Utils = Drequire('game.formationTrain.utils.Utils')
	local itemStr = data.armySkillUpCost
	if data.state == 0 then
		itemStr = data.armyskill_group_cost
	end
	if not string.isNilOrEmpty(itemStr) then
		local items = string.split(itemStr, '|')
		for i,v in ipairs(items) do
			local itemInfo = string.split(v, ';')
			local count = Utils.getItemNum(itemInfo[1])
			if count<tonumber(itemInfo[2]) then
				data.itemEnough = false
				break
			end
		end
	end
	return data
end

function NCPetModel:checkArmySkillRedPoint(petObj)
	-- 军团技能红点
	if petObj.baseConfig.armyskill_group_switch ~= '1' then
		return false
	end
	if not petObj.armySkill then
		return false
	end
	local stateInfo = self:getArmySkillState(petObj)
	local state = stateInfo.state
	if state == 0 or state == 2 then
		-- stage
		local stage = tonumber(petObj.stage)
		local needStage = stateInfo.needStage
		if stage<needStage then
			return false
		end
		-- item
		return stateInfo.itemEnough
	end
	return false
end

function NCPetModel:getArmySkillDes(groupId, level)
	-- 获取军团技能的描述
	local configModel = self.control:getConfigModel()
	local baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, level)
	if not baseConfig then
		return null
	end
	local ret = {}
	local des = baseConfig.des
	local armyDesPara = baseConfig.armyDesPara
	des = string.split(des, '|')
	armyDesPara = string.split(armyDesPara, '|')
	for i,v in ipairs(des) do
		if not string.isNilOrEmpty(v) then
			local data = {dialog = v, params = string.split(armyDesPara[i], ';')}
			table.insert(ret, data)
		end
	end
	return ret
end

function NCPetModel:getArmySkillDesRule(baseId)
	-- 军团技能描述规则
	local configModel = self.control:getConfigModel()
	local baseConfig = configModel:getNightPetConfigById(baseId)
	local groupId = baseConfig.armyskill_group
	local rarity = baseConfig.value
	local max_stage = baseConfig.max_stage
	local ret = {}
	for i = 1, tonumber(max_stage) do
		local cfg = configModel:getArmySkillRuleConfigByStageValue(i, rarity)
		local unlock_level = cfg.unlock_level
		local des = self:getArmySkillDes(groupId, unlock_level)
		ret[i] = des
	end
	return ret
end

function NCPetModel:getHeroPetList(heroId)
	-- 英雄可选择的宠物列表
	local ret = {}
	local petList = self:getPetData()
	for i,v in pairs(petList) do
		local baseConfig = v.baseConfig
		local switch = tonumber(baseConfig.armyskill_group_switch or 0)
		if switch == 1 then
			table.insert(ret, v)
		end
	end
	heroId = tonumber(heroId or 0)
	table.sort(ret, function (a, b)
		--[[
			（1）魔物军团技能玩家是否已激活 已激活>未激活
			（2）是否当前所选英雄携带魔物 是>不是
			（3）是否其他英雄所携带魔物 不是>是
			（4）魔物品阶 高>低
			（5）魔物id 高>低
		]]
		local aActive = tonumber(a.armySkill.active or 0)
		local bActive = tonumber(b.armySkill.active or 0)
		if aActive~=bActive then
			return aActive>bActive
		end
		if heroId>0 then
			local aEqual = tonumber(a.heroId ) == heroId
			local bEqual = tonumber(b.heroId) == heroId
			if aEqual or bEqual then
				return aEqual
			end
		end
		local aHero = (a.heroId~=nil)
		local bHero = (b.heroId~=nil)
		if aHero ~= bHero then
			return not aHero
		end
		local aStage = tonumber(a.stage)
		local bStage = tonumber(b.stage)
		if aStage ~= bStage then
			return aStage>bStage
		end

		local aCfg = a.baseConfig
		local bCfg = b.baseConfig
		return a.baseId<a.baseId
	end)
	return ret
end

function NCPetModel:bindHeroPet()
	-- 绑定英雄、宠物
	if (not self.m_loadData) or (not HeroManager.loadServerData) then
		return
	end
	local heroList = HeroManager:getHeroInfo()
	for k,v in pairs(heroList) do
		if v.obtain then
			local petId = v:getNightPet()
			if not string.isNilOrEmpty(petId) and petId ~= '0' then
				local petObj = self:getPetObjById(petId)
				if petObj then
					petObj.heroId = k
				end
			end
		end
	end
end

return NCPetModel
