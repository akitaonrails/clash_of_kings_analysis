-- @Author: yanwei
-- @Date: 2022-01-05 11:24:58
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-05 11:24:58
-- 装备改造 Model
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local EquipRetrofitModel = class('EquipRetrofitModel', BaseModel)

function EquipRetrofitModel:init(  )
	self.control = EquipRetrofitController:getInstance()
	self.m_loadData = false
	self.m_effects = {} --作用号的映射表
end

function EquipRetrofitModel:parse( tbl )
	self.super.parse(self, tbl)
	self.m_loadData = true
end

function EquipRetrofitModel:reMakeEffectValue(equipInfo)
	-- 重新计算作用号
	if equipInfo:call('getBeOn') and equipInfo:call('getHeroId') == '' then
		EquipmentController:call("getInstance"):call("MakeEffectValue")
	end
end

function EquipRetrofitModel:parseRetrofit(tbl, param)
	-- 锻造
	-- 删除旧的
	local uuid = tbl.uuid
	EquipmentController:call('deleteMyEquipment', uuid)
	-- 添加新的
	local data = param:objectForKey("equip")
	local equipInfo = MyEquipmentInfo:call("create", data)
	EquipmentController:call("addMyEquipmentInfoToList", equipInfo)
end
function EquipRetrofitModel:parseUpgradeAttribute(tbl, param)
	-- 升级属性槽
	local data = param:objectForKey("equip")
	local equipInfo = MyEquipmentInfo:call("create", data)
	EquipmentController:call("addMyEquipmentInfoToList", equipInfo)
	self:reMakeEffectValue(equipInfo)
end
function EquipRetrofitModel:parseAttributeChange(tbl, param)
	-- 属性槽更改属性
	local data = param:objectForKey("equip")
	local equipInfo = MyEquipmentInfo:call("create", data)
	EquipmentController:call("addMyEquipmentInfoToList", equipInfo)
	self:reMakeEffectValue(equipInfo)
end
function EquipRetrofitModel:parseSuitChange(tbl, param)
	-- 镶嵌套装宝石
	local data = param:objectForKey("equip")
	local equipInfo = MyEquipmentInfo:call("create", data)
	EquipmentController:call("addMyEquipmentInfoToList", equipInfo)
	self:reMakeEffectValue(equipInfo)
end
--[[
	类型
	RewardTypeConfig = {
    R_WOOD = 0,
    R_STONE = 1,
    R_IRON = 2,
    R_FOOD = 3,
    R_SILVER = 4, --钢
    R_GOLD = 5,
    R_EXP = 6,
    R_GOODS = 7, --道具
	}
]]
function EquipRetrofitModel:getRetrofitCost(equipId)
	-- 合成的消耗
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
	local retrofit_item = equipCfg.retrofit_item
	local retrofit_item_rate = equipCfg.retrofit_item_rate
	local items = string.split(retrofit_item, '|')
	local ret = {}
	-- 道具 tpe -- 1道具不可变 2道具可变 6装备
	ret.items = {}
	--消耗类型#道具id;道具数量|消耗类型#资源数量
	for i,v in ipairs(items) do
		local data = {}
		if not string.isNilOrEmpty(v) then
			data.tpe = 1
			local arr = string.split(v, '#')
			data.rewardType = tonumber(arr[1])
			if data.rewardType == RewardTypeConfig.R_GOODS then
				local itemInfo = string.split(arr[2], ';')
				data.itemId = itemInfo[1]
				data.maxNum = tonumber(itemInfo[2])
			else
				data.maxNum = tonumber(arr[2])
			end
			
			table.insert(ret.items, data)
		end
	end
	-- 黑曜石
	if not string.isNilOrEmpty(retrofit_item_rate) then
		local arr = string.split(retrofit_item_rate, ';')
		local data = {}
		data.tpe = 2
		data.rewardType = RewardTypeConfig.R_GOODS
		data.itemType = tonumber(arr[1]) --道具type
		data.para5 = arr[2] -- 筛选条件
		data.maxNum = 1
		data.items = ToolController:call("getInstance"):getFitStoneDataByType(arr[2])
		table.insert(ret.items, data)
	end
	-- 装备
	ret.equips = {tpe = 6}
	ret.equips.data = {}
	local cotyledons = equipCfg.cotyledons
	if not string.isNilOrEmpty(cotyledons) then
		cotyledons = string.split(cotyledons, ';')
		ret.equips.data = cotyledons
	end
	return ret
end

function EquipRetrofitModel:getRetrofitEquips(equips)
	-- 合成时所需要的装备
	local equipMap = {}
	for i,v in ipairs(equips) do
		equipMap[v] = v
	end
	local ret = {}
	local function func(info)
		local equipId = info:call("getEquipId")
        if equipMap[tostring(equipId)] then
            table.insert(ret, info)
        end
    end
    local handler = luaRegisterHandler(func)
    EquipmentController:call("dumpMyEquipsForLua", handler)
	-- 排序
	table.sort(ret, function (a,b)
		local aWear = a:call('getBeOn')
		local bWear = b:call('getBeOn')
		if aWear ~= bWear then
			return not aWear
		end
		local aLv = a:call('getStrengthLevel')
		local bLv = b:call('getStrengthLevel')
		if aLv ~= bLv then
			return aLv>bLv
		end
		local aUuid = a:call('getUuid')
		local bUuid = b:call('getUuid')
		return aUuid<bUuid
	end)
	return ret
end

function EquipRetrofitModel:getEffectValueByFun(attributeCfg)

    local onFun = CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new")

    if onFun and attributeCfg.equip_attribute_new and attributeCfg.equip_attribute_new~= "" then 
        return attributeCfg.equip_attribute_new
    end 

    return attributeCfg.effect_value
end 

function EquipRetrofitModel:getRetrofitAttributes_New(str, equipId)
	if string.isNilOrEmpty(str) then
		str = "1;0|1;0"--属性槽等级;效果号ID
	end
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
	local attribute_max = equipCfg.attribute_max
	local attribute_ids = equipCfg.attribute_id
	attribute_ids = string.split(attribute_ids, ';')
	local ret = {}
	local attrs = string.split(str, '|') -- "1;0|1;0"  槽位等级;effectId
	for i,v in ipairs(attrs) do
		if not string.isNilOrEmpty(v) then
			local attribute_id = attribute_ids[i]
			if not attribute_id then
				break
			end
			local arr = string.split(v, ';')
			
			local attribute_level = arr[1]
			local effectId = arr[2]
			local  levelCfg = configModel:getAttributeLevelByIdAndLevel(attribute_id, attribute_level) -- 等级配置
			if effectId ~= '0' then
			
				if levelCfg then
					local effect_value = string.split(self:getEffectValueByFun(levelCfg), '|')
					for i2,v2 in ipairs(effect_value) do
						v2 = string.split(v2, ';')
						local  effectCfg = configModel:getAttributeEffectById(v2[1]) -- 属性配置
						local data = {lv = tonumber(arr[1]), id = attribute_id, maxLv = tonumber(attribute_max), effectId = arr[2]}
						data.value = v2[2] -- 属性值
						data.nextValue = configModel:getEffectValue(attribute_id, tonumber(attribute_level)+1, effectId)
						data.levelCfg = levelCfg
						data.effectCfg = effectCfg
						table.insert(ret, data)
					end
				end
			else 

				if levelCfg then
					local effect_value = string.split(self:getEffectValueByFun(levelCfg), '|')
					for i2,v2 in ipairs(effect_value) do
						v2 = string.split(v2, ';')
						local  effectCfg = configModel:getAttributeEffectById(v2[1]) -- 属性配置
						local data = {lv = tonumber(arr[1]), id = attribute_id, maxLv = tonumber(attribute_max), effectId = v2[1]}
						data.value = v2[2] -- 属性值
						data.nextValue = configModel:getEffectValue(attribute_id, tonumber(attribute_level)+1, v2[1])
						data.levelCfg = levelCfg
						data.effectCfg = effectCfg
						table.insert(ret, data)
					end
				end

				---没有激活属性的玩意

				-- local data = {lv = tonumber(arr[1]), id = attribute_id, maxLv = tonumber(attribute_max), effectId = arr[2]}
				-- data.value = 0
				-- data.nextValue = configModel:getEffectValue(attribute_id, tonumber(attribute_level)+1, effectId) 
			end
		end
	end
	return ret
	
end 


function EquipRetrofitModel:getRetrofitAttributes_Old(str, equipId)
	
	-- str后端下发信息 equipId装备id 获取特殊改造属性
	if string.isNilOrEmpty(str) then
		str = "1;0|1;0"--属性槽等级;效果号ID
	end
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
	local attribute_max = equipCfg.attribute_max
	local attribute_ids = equipCfg.attribute_id
	attribute_ids = string.split(attribute_ids, ';')
	local ret = {}
	local attrs = string.split(str, '|') -- "1;0|1;0"  槽位等级;effectId
	for i,v in ipairs(attrs) do
		if not string.isNilOrEmpty(v) then
			local attribute_id = attribute_ids[i]
			if attribute_id then
				local arr = string.split(v, ';')
				local data = {lv = tonumber(arr[1]), id = attribute_id, maxLv = tonumber(attribute_max), effectId = arr[2]}
				local attribute_level = arr[1]
				local effectId = arr[2]
				data.levelCfg = configModel:getAttributeLevelByIdAndLevel(attribute_id, attribute_level) -- 等级配置
				if effectId ~= '0' then
					data.effectCfg = configModel:getAttributeEffectById(effectId) -- 属性配置
					if data.levelCfg then
						
						local effect_value = string.split(self:getEffectValueByFun(data.levelCfg), '|')
						for i2,v2 in ipairs(effect_value) do
							v2 = string.split(v2, ';')
							if v2[1] == effectId then
								data.value = v2[2] -- 属性值
							end
						end
					end
					data.nextValue = configModel:getEffectValue(attribute_id, tonumber(attribute_level)+1, effectId)
				end
				table.insert(ret, data)
			end
		end
	end
	return ret
end

function EquipRetrofitModel:getRetrofitAttributes(str, equipId)
	-- str后端下发信息 equipId装备id 获取特殊改造属性
	local onFun = CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new")
   
	if onFun then 
		return self:getRetrofitAttributes_New(str, equipId)
	else 
		return self:getRetrofitAttributes_Old(str, equipId)
	end 
end

function EquipRetrofitModel:getRetrofitAttributesNum(str, equipId)

	
	
	-- 获取特殊改造属性 激活的数量
	if string.isNilOrEmpty(str) then
		str = "1;0|1;0"--属性槽等级;效果号ID
	end
	local num = 0

	local onFun = CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new")
	if onFun then
		local arr = self:getRetrofitAttributes_New(str, equipId)
		num = #arr
	else 
		local attrs = string.split(str, '|') -- "1;0|1;0"  槽位等级;effectId
	
		for i,v in ipairs(attrs) do
			if not string.isNilOrEmpty(v) then
				local arr = string.split(v, ';')
				if arr[2] ~= '0' then
					num = num+1
				end
			end
		end
	end 
	
	return num
end

function EquipRetrofitModel:getRetrofitAttributeNextValue(attributeId, level,effectId)
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
    return configModel:getEffectValue(attributeId, level+1, effectId)
	-- str后端下发信息 equipId装备id 获取套装改造后的宝石
end 
	

function EquipRetrofitModel:getRetrofitAttributeList(lv, attributeId, equipId)
	-- 可选的改造属性 lv等级 attributeId属性id
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
	local attribute_max = equipCfg.attribute_max
	local levelCfg = configModel:getAttributeLevelByIdAndLevel(attributeId, lv)
	local effect_value = string.split(self:getEffectValueByFun(levelCfg), '|') -- "111112111;1|111112112;1|111112113;1"
	local ret = {}

	local maxLevelCfg = configModel:getAttributeLevelByIdAndLevel(attributeId, attribute_max)
	local effect_value_max = string.split(self:getEffectValueByFun(maxLevelCfg), '|') or {}
	local attributeMap = {}
	local attributeCount = #effect_value_max
	for i,v in ipairs(effect_value_max) do
		v = string.split(v, ';')
		attributeMap[v[1]] = v[2]
	end
	
	for i,v in ipairs(effect_value) do
		v = string.split(v, ';')
		local effectCfg = configModel:getAttributeEffectById(v[1])
		local nowValue = v[2]
		local maxValue = attributeMap[v[1]]
		local data = {
			effectCfg = effectCfg,
			nowValue = nowValue,
			maxValue = maxValue,
			attributeCount = attributeCount,
		}
		table.insert(ret, data)
	end
	return ret
end

function EquipRetrofitModel:getRetrofitAttributeList_New(lv, attributeId, equipId)
	-- 可选的改造属性 lv等级 attributeId属性id
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
	local attribute_max = equipCfg.attribute_max
	local levelCfg = configModel:getAttributeLevelByIdAndLevel(attributeId, lv)
	
	local effect_value = string.split( self:getEffectValueByFun(levelCfg), '|') -- "111112111;1|111112112;1|111112113;1"
	local ret = {}

	local maxLevelCfg = configModel:getAttributeLevelByIdAndLevel(attributeId, attribute_max)
	local effect_value_max = string.split( self:getEffectValueByFun(maxLevelCfg), '|') or {}
	local attributeMap = {}
	local attributeCount = #effect_value_max
	for i,v in ipairs(effect_value_max) do
		v = string.split(v, ';')
		attributeMap[v[1]] = v[2]
	end
	
	for i,v in ipairs(effect_value) do
		v = string.split(v, ';')
		local effectCfg = configModel:getAttributeEffectById(v[1])
		local nowValue = v[2]
		local maxValue = attributeMap[v[1]]
		local data = {
			effectCfg = effectCfg,
			nowValue = nowValue,
			maxValue = maxValue,
			attributeCount = attributeCount,
		}
		table.insert(ret, data)
	end
	return ret
end

function EquipRetrofitModel:getRetrofitSuits(suitIdsStr, equipId)
	-- suitIdsStr服务器下发数据 获取套装改造后的宝石
	local configModel = self.control:getConfigModel()
	local equipCfg = configModel:getEquipDataById(equipId)
	local suit_max = tonumber(equipCfg.suit_max or 2)
	local ret = {}
	local suitIds = string.split(suitIdsStr, '|')
	for i = 1, suit_max do
		local suitId = suitIds[i]
		if not string.isNilOrEmpty(suitId) and equipCfg.ban_suit~= suitId then
			local suitInfo = EquipmentController:call('getInstance'):call('getSuitInfoById', tonumber(suitId))
			local suitCfg = configModel:getSuitDataById(suitId)
			local data = {idx = i, suitId = suitId, suitInfo = suitInfo, suitCfg = suitCfg}
			table.insert(ret, data)
		else
			table.insert(ret, {idx = i})
		end
	end
	return ret
end

function EquipRetrofitModel:getRetrofitSuitItmes(mEquipInfo)
	-- 获取装备可装的宝石  params装备信息
	local suitIdsStr = mEquipInfo:call('getSuitIdsStr')
	local equipId = mEquipInfo:call('getEquipId')
	local retrofitSuits = self:getRetrofitSuits(suitIdsStr, equipId)
	local excludes = {} -- 过滤
	for i,v in ipairs(retrofitSuits) do
		if v.suitId then
			excludes[v.suitId] = true
		end
	end

	local configModel = self.control:getConfigModel()
	local cfgs = configModel:getRetrofitSuitByEquipId(equipId)
	local ret = {}
	local num = 5
	local j = 0
	table.sort(cfgs, function(a, b)
		local aItem_id = a.item_id
		local bItem_id = b.item_id
		local aOrder = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", aItem_id, "order_num")
		local bOrder = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", bItem_id, "order_num")
		if not string.isNilOrEmpty(aOrder) and not string.isNilOrEmpty(bOrder) then
			aOrder = tonumber(aOrder)
			bOrder = tonumber(bOrder)
			return aOrder>bOrder
		end
		return aItem_id<bItem_id
	end)
	for i,v in ipairs(cfgs) do
		if not excludes[v.suit_id] then
			-- 转化成5个一组
			j = j+1
			local row = math.floor((j-1)/num)+1
			local col = (j-1)%num+1
			local data = ret[row] or {list = {}}
			ret[row] = data
			data.row = row
			local itemData = {config = v}
			itemData.row = row
			itemData.col = col
			itemData.buffs = self:getRetrofitSuitPros(v.suit_id)
			table.insert(data.list, itemData)
		end
	end
	return ret
end

function EquipRetrofitModel:getRetrofitSuitPros(suitId)
	-- 套装宝石的属性
	local suit = EquipmentController:call('getInstance'):call('getSuitInfoById', tonumber(suitId))
	local suitBuffInfos = suit:getProperty('m_suitBuffInfos')
	return suitBuffInfos
end

return EquipRetrofitModel