-- @Author: yanwei
-- @Date: 2022-02-25 16:36:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 16:36:05
-- 圣器配置文件
local RelicConfigModel = class('RelicConfigModel')
local TableName = {
	relic = "luaxml_relic_base", --圣器表
	relic_level = "luaxml_relic_level", --圣器升级表
	relic_group = "luaxml_relic_group", -- 圣器分组表
	relic_suit = "luaxml_relic_suit", --圣器套装表
	relic_building = "luaxml_relic_building", --圣器建筑表
	relic_building_level = "luaxml_relic_building_level", --圣器建筑槽位解锁表
	relic_effect = "luaxml_relic_effect", --圣器作用号表
}
function RelicConfigModel:create(  )
	local model = RelicConfigModel.new()
	model:initModel()
	return model
end

function RelicConfigModel:initModel(  )
	self.TableName = TableName
    self.m_table_cfg = {} --圣器表
	self.m_relic_cfg_group = nil --按组记录圣器
	self.m_relic_level_cfg = nil-- relicId_level做键
	self.m_relic_level_max_cfg = nil -- relicId做键最大等级表
	self.m_relic_building_level_cfg = nil --buildingId_level做键
	self.m_relic_suit_cfg_suitId = nil --按suitId做键

	self.m_data_config = nil --dataconfig
	self:initDataConfig()
end

function RelicConfigModel:initDataConfig()
	-- 基础配置
	--[[
		1	id	id
		2	k1	圣器系统初次开始时间
		3	k2	奖池刷新的周期，单位h
		4	k3	每期取到奖池个数
		5	k4	每次积分获得的幸运积分
		6	k5	幸运积分上限
		7	K6	锁住时额外消耗道具4字数组；隔开
		8	K7	1个道具兑换金币价值
		9	K8	每日兑换上限
		10	K9	孔位提前解锁花费金币
		11	K10	拉霸道具goodsid

		<ItemSpec id="relicbase" k1="2020-12-31-02-00" k2="168" k3="5" k4="100" k5="1000" k6="1;3;5;10;15" k7="11111" k8="50" k9="100000" k10="36010190"/>
	]]
	local default = {
		k1="2020-12-31-02-00",
		k2="168",
		k3="5",
		k4="100",
		k5="1000",
		k6="1;3;5;10;15",
		k7="11111",
		k8="50",
		k9="100000",
		k10="36010190"
	}

	local dict = CCCommonUtilsForLua:call("getPropDictByIdGroup", "data_config", 'relicbase')
    local tbl = dictToLuaTable(dict)
	for k,v in pairs(default) do
		tbl[k] = tbl[k] or v
	end
	tbl.k6 = string.split(tbl.k6, ';')
	self.m_data_config = tbl
end

function RelicConfigModel:getConfigTable(table_name)
	-- 获取某一张表
	local cfg = self.m_table_cfg[table_name]
	if cfg then
		return cfg
	end
	cfg = luaXmlController:getGroupByKey(table_name)
	self.m_table_cfg[table_name] = cfg
	-- 特殊处理
	if table_name == TableName.relic then
		self.m_relic_cfg_group = {}
		for k,v in pairs(cfg) do
			local groupId = v.groupId
			self.m_relic_cfg_group[groupId] = self.m_relic_cfg_group[groupId] or {}
			table.insert(self.m_relic_cfg_group[groupId], v)
		end
	elseif table_name == TableName.relic_level then
		self.m_relic_level_cfg = {}
		self.m_relic_level_max_cfg = {}
		for k,v in pairs(cfg) do
			local key = table.concat({v.relicId,'_',v.level}, '')
			self.m_relic_level_cfg[key] = v

			local level = tonumber(v.level)
			local tmp = self.m_relic_level_max_cfg[v.relicId]
			if not tmp then
				self.m_relic_level_max_cfg[v.relicId] = v
			else
				local tmpLevel = tonumber(tmp.level)
				if level>tmpLevel then
					self.m_relic_level_max_cfg[v.relicId] = v
				end
			end
		end
	elseif table_name == TableName.relic_building_level then
		self.m_relic_building_level_cfg = {}
		for k,v in pairs(cfg) do
			local key = table.concat({v.buildingId,'_',v.level}, '')
			self.m_relic_building_level_cfg[key] = v
		end
	elseif table_name == TableName.relic_suit then
		self.m_relic_suit_cfg_suitId = {}
		for k,v in pairs(cfg) do
			local key = v.suitId
			self.m_relic_suit_cfg_suitId[key] = self.m_relic_suit_cfg_suitId[key] or {}
			table.insert(self.m_relic_suit_cfg_suitId[key], v)
		end
		for i,v in pairs(self.m_relic_suit_cfg_suitId) do
			table.sort(v, function(a, b)
				return tonumber(a.relicLevel)<tonumber(b.relicLevel)
			end)
		end
	end
	return cfg
end

function RelicConfigModel:getRelicById(id)
	-- 取圣器配置
	local tbl = self:getConfigTable(TableName.relic)
	return tbl[id]
end

function RelicConfigModel:getRelicByGroupId(groupId)
	-- 根据分组圣器
	self:getConfigTable(TableName.relic)
	return self.m_relic_cfg_group[groupId]
end

function RelicConfigModel:getRelicLevelByIdLevel(relicId, level)
	-- 圣器升级配置
	local key = table.concat({relicId,'_',level}, '')
	self:getConfigTable(TableName.relic_level)
	return self.m_relic_level_cfg[key]
end

function RelicConfigModel:getRelicLevelMaxById(relicId)
	-- 圣器最大等级配置
	self:getConfigTable(TableName.relic_level)
	return self.m_relic_level_max_cfg[relicId]
end

function RelicConfigModel:getRelicGroupById(id)
	-- 取圣器分组配置
	local tbl = self:getConfigTable(TableName.relic_group)
	return tbl[id]
end

function RelicConfigModel:getRelicSuitById(id)
	-- 取圣器套装配置
	local tbl = self:getConfigTable(TableName.relic_suit)
	return tbl[id]
end

-- 套装suitId做键的表
function RelicConfigModel:getRelicSuitSuitIds()
	self:getConfigTable(TableName.relic_suit)
	return self.m_relic_suit_cfg_suitId
end

function RelicConfigModel:getRelicBuildingById(id)
	-- 取圣器建筑配置
	local tbl = self:getConfigTable(TableName.relic_building)
	return tbl[id]
end

function RelicConfigModel:getRelicBuildingLevelByIdLevel(buildingId, level)
	-- 圣器建筑解锁配置
	local key = table.concat({buildingId,'_',level}, '')
	self:getConfigTable(TableName.relic_building_level)
	return self.m_relic_building_level_cfg[key]
end

function RelicConfigModel:getRelicEffectById(id)
	-- 取圣器作用号配置
	local tbl = self:getConfigTable(TableName.relic_effect)
	return tbl[id]
end

function RelicConfigModel:getDataConfigByKey(key)
	-- 取dataconfig
	return self.m_data_config[key]
end

return RelicConfigModel