-- @Author: yanwei
-- @Date: 2021-02-25 16:46:47
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 16:46:47
-- 英雄信物固定配置
local HeroBadgeConfigModel = class('HeroBadgeConfigModel')
function HeroBadgeConfigModel:create(  )
	local model = HeroBadgeConfigModel.new()
	model:initModel()
	return model
end

function HeroBadgeConfigModel:initModel(  )
	-- 初始化
	--英雄信物
	self.m_hero_badge_base = nil -- 信物表
	self.m_hero_badge_random = nil -- 信物属性表
	self.m_hero_badge_lvup = nil -- 等级表
	self.m_hero_badge_spskill = nil -- 专属技能表
	self.m_hero_badge_gacha_panel = nil -- 奖池表
	self.m_hero_badge_gacha_pool = nil -- 奖池概率表
	self.m_hero_badge_reforge = nil -- 属性重塑

	--信物之魂
	self.m_hero_badge_gem = nil -- 信物之魂表

	--服务器配置
	self.m_serverConfig = {}
end

function HeroBadgeConfigModel:initServerConfig(item)
	-- 服务器端的配置
	local k1 = item.k1 or '0;1|1;2|2;3|3;4|4;5|5;6' --0;1|1;2|2;3|3;4|4;5|5;6 颜色;星级
	local k1Arr = string.split(k1, '|')
	local color_star = {}
	for i,v in ipairs(k1Arr) do
		local vArr = string.split(v, ';')
		if #vArr>=2 then
			color_star[tonumber(vArr[1])] = tonumber(vArr[2])
		end
	end
	self.m_serverConfig.k1 = color_star

	--每升一级的加成
	self.m_serverConfig.k2 = tonumber(item.k2) or 0.01 
	-- 升级消耗的道具ID
	self.m_serverConfig.k3 = item.k3 or '515301'
	-- 背包容量
	self.m_serverConfig.k4 = tonumber(item.k4) or 1000
end

function HeroBadgeConfigModel:getServerConfig()
	return self.m_serverConfig
end

function HeroBadgeConfigModel:getMaxStarByColor(color)
	-- 根据颜色取得最大的星数
	local k1 = self.m_serverConfig.k1
	if k1 then
		return k1[tonumber(color)] or 1
	end
	return 1
end

function HeroBadgeConfigModel:parseXML(tbl, name, pk)
	-- 解析xml  name 表名 pk主键
	pk = pk or 'id'
	local xmlData = CCCommonUtilsForLua:getGroupByKey(name)
	for k,v in pairs(xmlData) do
		local pk_value = v[pk]
		tbl[pk_value] = v
	end
	-- local Debug = Drequire('game.hero.badge.models.HeroBadgeDebug')
	-- if false then
	-- 	if table.isNilOrEmpty(tbl) and Debug[name] then
	-- 		for k,v in pairs(Debug[name]) do
	-- 			tbl[k] = v
	-- 		end
	-- 	end
	-- end
end

function HeroBadgeConfigModel:getHeroBadgeBaseConfig()
	-- 信物属性表
	if not self.m_hero_badge_base then
		self.m_hero_badge_base = {}
		self:parseXML(self.m_hero_badge_base, 'hero_badge_base', 'id')
	end
	return self.m_hero_badge_base
end

function HeroBadgeConfigModel:getHeroBadgeRandomConfig()
	-- 信物属性表
	if not self.m_hero_badge_random then
		self.m_hero_badge_random = {}
		self.typecolorstar_random = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_random')
		for k,v in pairs(xmlData) do
			self.m_hero_badge_random[v.id] = v
			-- type_color_star查找表
			local typecolorstar = table.concat({v.type, v.color, v.star}, '_')
			self.typecolorstar_random[typecolorstar] = self.typecolorstar_random[typecolorstar] or {}
			table.insert(self.typecolorstar_random[typecolorstar], v)
		end
	end
	return self.m_hero_badge_random
end

function HeroBadgeConfigModel:getRandomById(id)
	-- 根据id取随机属性
	self:getHeroBadgeRandomConfig()
	return self.m_hero_badge_random[id]
end

function HeroBadgeConfigModel:getRandomByTypeColorStar(type, color, star)
	-- type_color_star为键查找
	self:getHeroBadgeRandomConfig()
	local typecolorstar = table.concat({type, color, star}, '_')
	return self.typecolorstar_random[typecolorstar] or {}
end
function HeroBadgeConfigModel:getAttrUpEXPByGroupLv(group,lv)
	if not self.m_hero_badge_attr_up then
		self.m_hero_badge_attr_up = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_att_up_exp')
		for k,v in pairs(xmlData) do
			if not self.m_hero_badge_attr_up[v.group] then
				self.m_hero_badge_attr_up[v.group] = {}
			end
			self.m_hero_badge_attr_up[v.group][tonumber(v.level)] = v
		end
	end
	lv = tonumber(lv)
	return self.m_hero_badge_attr_up[group][lv]
end

function HeroBadgeConfigModel:getAttrUpEXPByGroup()
	if not self.m_hero_badge_attr_up then
		self.m_hero_badge_attr_up = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_att_up_exp')
		for k,v in pairs(xmlData) do
			if not self.m_hero_badge_attr_up[v.group] then
				self.m_hero_badge_attr_up[v.group] = {}
			end
			self.m_hero_badge_attr_up[v.group][tonumber(v.level)] = v
		end
	end
	return self.m_hero_badge_attr_up
end

function HeroBadgeConfigModel:getHeroBadgeLvUpConfig()
	-- 等级表
	if not self.m_hero_badge_lvup then
		self.m_hero_badge_lvup = {}
		self.lvup_color_srar_level = {}
		self.lvupArr_color_star_level = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_lvup')
		for k,v in pairs(xmlData) do
			local id = v.id
			local color = v.color
			local star = v.star
			local level = v.level
			self.m_hero_badge_lvup[id] = v
			local _key = table.concat({color, star, level}, '_')
			self.lvup_color_srar_level[_key] = v

			self.lvupArr_color_star_level[color] = self.lvupArr_color_star_level[color] or {}
			self.lvupArr_color_star_level[color][star] = self.lvupArr_color_star_level[color][star] or {}
			table.insert(self.lvupArr_color_star_level[color][star], v)
		end

		-- 按等级排序
		for k1,v1 in pairs(self.lvupArr_color_star_level) do
			for k2,v2 in pairs(self.lvupArr_color_star_level[k1]) do
				-- k1,k2 is color,star
				table.sort(self.lvupArr_color_star_level[k1][k2], function (a, b)
					-- 按等级
					return tonumber(a.level)<tonumber(b.level)
				end)
			end
		end
	end
	return self.m_hero_badge_lvup
end

function HeroBadgeConfigModel:getLvUpByColorStarLevel(color, star, level)
	-- 根据颜色、星级、等级获取升级配置
	self:getHeroBadgeLvUpConfig()
	local _key = table.concat({color, star, level}, '_')
	return self.lvup_color_srar_level[_key]
end

function HeroBadgeConfigModel:getLvUpListByColorStar(color, star)
	-- 根据颜色、星级取一组升级数据
	color = tostring(color)
	star = tostring(star)
	return self.lvupArr_color_star_level[color] and self.lvupArr_color_star_level[color][star]
end
function HeroBadgeConfigModel:getUpGetExp(color,star,level)
    self:getHeroBadgeLvUpConfig()
	local getExp = 0
	level = tonumber(level)
	star = tonumber(star)
	for i=1,star do
		local arr = self:getLvUpListByColorStar(color,i)
		for j,v in ipairs(arr) do
			if star > i then
				getExp = getExp + tonumber(v.exp)
			else
				if level >= tonumber(v.level) then
					getExp = getExp + tonumber(v.exp)
				end
			end
	    end
	end
	return getExp
end
function HeroBadgeConfigModel:getHeroBadgeSpskillConfig()
	-- 专属技能表
	if not self.m_hero_badge_spskill then
		self.m_hero_badge_spskill = {}
		self.m_spskill_type_star = {} --type_star为键
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_spskill')
		for k,v in pairs(xmlData) do
			local id = v.id
			self.m_hero_badge_spskill[id] = v
			local tpe = v.type
			local star = v.star
			self.m_spskill_type_star[tpe..'_'..star] = v
		end
	end
	return self.m_hero_badge_spskill
end

function HeroBadgeConfigModel:getSpskillByTypeStar(tpe, star)
	-- 根据 type,star 取专属技能配置
	local key = tpe..'_'..star
	self:getHeroBadgeSpskillConfig()
	return self.m_spskill_type_star[key]
end

function HeroBadgeConfigModel:getHeroBadgeGachaPanelConfig()
	-- 奖池
	if not self.m_hero_badge_gacha_panel then
		self.m_hero_badge_gacha_panel = {}
		self:parseXML(self.m_hero_badge_gacha_panel, 'hero_badge_gacha_panel', 'id')
	end
	return self.m_hero_badge_gacha_panel
end

function HeroBadgeConfigModel:getGachaPanelById(id)
	-- 根据id取奖池配置
	self:getHeroBadgeGachaPanelConfig()
	return self.m_hero_badge_gacha_panel[id]
end

function HeroBadgeConfigModel:getHeroBadgeGemConfig()
	-- 信物之魂表
	if not self.m_hero_badge_gem then
		self.m_hero_badge_gem = {}
		self:parseXML(self.m_hero_badge_gem, 'hero_badge_gem', 'level')
	end
	return self.m_hero_badge_gem
end

function HeroBadgeConfigModel:getBadgeBaseById(id)
	-- 根据信物之魂Id获取信物之魂基础信息
	local heroBadgeBase = self:getHeroBadgeBaseConfig()
	local info = heroBadgeBase[id]
	if table.isNilOrEmpty(info) then
		Dprint('getBadgeBaseById error id = ', id)
	end
	return info
end

function HeroBadgeConfigModel:getBadgeGemByLevel(level)
	-- 根据信物之魂等级取信物
	local heroBadgeGem = self:getHeroBadgeGemConfig()
	return heroBadgeGem[tostring(level)]
end

function HeroBadgeConfigModel:getHeroBadgeGachaPoolList()
	-- 概率列表 {poolId = {color = {poolInfo, itemInfo, rate, min, max}}}
	if self.m_hero_badge_gacha_pool then
		return self.m_hero_badge_gacha_pool
	end
	self.m_hero_badge_gacha_pool = {}

	local poolSum = {}
	local MAX_VALUE = math.pow(2, 31)-1
	local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_gacha_pool')
	for k,v in pairs(xmlData) do
		local pool = v.gacha_pool
		local item_type = v.item_type -- 奖励类型
		local itemid = v.itemid -- 奖励id，暂时都为信物
		self.m_hero_badge_gacha_pool[pool] = self.m_hero_badge_gacha_pool[pool] or {}
		local itemInfo
		local color
		if item_type == "1" then
			--信物
			itemInfo = self:getBadgeBaseById(itemid)
			color =  tonumber(itemInfo.color)
		elseif item_type == "2" then
			--道具
			color = tonumber(CCCommonUtilsForLua:call("getPropById", itemid, "color"))
		end
		local data = {poolInfo = v, itemInfo = itemInfo,color = color}
		
		local colors = self.m_hero_badge_gacha_pool[pool][color] or {}
		self.m_hero_badge_gacha_pool[pool][color] = colors
		table.insert(colors, data)

		poolSum[pool] = poolSum[pool] or {sum = 0, colors = {}}
		colors = poolSum[pool].colors[color] or {max = 0, min = MAX_VALUE}
		poolSum[pool].colors[color] = colors
		local rateInfo = poolSum[pool]
		rateInfo.sum = rateInfo.sum + tonumber(v.weight)
		colors.max = math.max(colors.max, tonumber(v.weight))
		colors.min = math.min(colors.min, tonumber(v.weight))
	end
	-- 计算概率
	for poolId, pool in pairs(self.m_hero_badge_gacha_pool) do
		local rateInfo = poolSum[poolId]
		for color, infos in pairs(pool) do
			local rateColor = rateInfo.colors[color]
			for i, info in ipairs(infos) do
				info.rate = tonumber(info.poolInfo.weight)/rateInfo.sum
				info.max = rateColor.max/rateInfo.sum
				info.min = rateColor.min/rateInfo.sum
			end
		end
	end
	return self.m_hero_badge_gacha_pool
end

function HeroBadgeConfigModel:getHeroBadgeGoodsById(id)
	-- 根据id取hero_badge_goods信息
	local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("hero_badge_goods", id)
	return tbl
end

function HeroBadgeConfigModel:getBadgeBaseByHeroBadgeGoodsId(hero_badge_goods_id)
	-- 根据goodsid取信物基础配置
	local goodsInfo = self:getHeroBadgeGoodsById(hero_badge_goods_id)
	return self:getBadgeBaseById(goodsInfo.base)
end

function HeroBadgeConfigModel:getHeroBadgeReforgeConfig()
	-- 重塑
	if not self.m_hero_badge_reforge then
		self.m_hero_badge_reforge = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey('hero_badge_reforge')
		for k,v in pairs(xmlData) do
			local key = v.color..'_'..v.star
			self.m_hero_badge_reforge[key] = v
		end
	end
	return self.m_hero_badge_reforge
end

function HeroBadgeConfigModel:getHeroBadgeReforgeByColorStar(color, star)
	-- 根据颜色、星级取配置
	local config = self:getHeroBadgeReforgeConfig()
	local key = color..'_'..star
	return config[key]
end

function HeroBadgeConfigModel:getHeroBadgeAdvanceConfig()
	-- 信物属性表
	if not self.m_hero_badge_advance then
		self.m_hero_badge_advance = {}
		self:parseXML(self.m_hero_badge_advance, 'hero_badge_advance', 'id')
	end
	return self.m_hero_badge_advance
end

return HeroBadgeConfigModel
