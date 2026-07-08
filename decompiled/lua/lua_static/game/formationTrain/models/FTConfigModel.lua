-- @Author: yanwei
-- @Date:   2020-01-17 14:04:53
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-30 15:29:45
-- 阵法的本地配置数据
local FTCombinationNums = {2, 4, 6, 8} --套装组成套的数量
local FTConfigModel = class('FTConfigModel')
function FTConfigModel:create(  )
	local model = FTConfigModel.new()
	model:initModel()
	return model
end

function FTConfigModel:initModel(  )
	-- 初始化
	self.formation_train_basic = {}
	self.formation_train_combination = {}
	self.formation_train_random_new = {}
	self.formation_train_effect = {}
	self.formation_train_activity = {}
	self.formation_train_dataConfig = {}
	self.formation_train_draw_dataConfig = {}
	self.auction_dataConfig = {}
end

function FTConfigModel:initFormationTrainBasic(  )
	-- 阵法的基础属性
	local xmlData = CCCommonUtilsForLua:getGroupByKey('formation_train_basic')
	for k,v in pairs(xmlData) do
		local id = v.id
		self.formation_train_basic[id] = v
	end
end

function FTConfigModel:getForMationTrainBasic(  )
	if table.isNilOrEmpty(self.formation_train_basic) then
		self:initFormationTrainBasic()
	end
	return self.formation_train_basic
end

function FTConfigModel:initFormationTrainCombination(  )
	-- 阵法的套装属性
	local xmlData = CCCommonUtilsForLua:getGroupByKey('formation_train_combination')
	for k,v in pairs(xmlData) do
		local quality = v.quality --品质
		local group = v.group -- 兵种
		local num = v.num -- 数量
		local key = self:getCombinationKey(quality, group, num)
		self.formation_train_combination[key] = v
	end
end

function FTConfigModel:getFormationTrainCombination(  )
	if table.isNilOrEmpty(self.formation_train_combination) then
		self:initFormationTrainCombination()
	end
	return self.formation_train_combination
end

function FTConfigModel:initFormationTrainEffect(  )
	-- 阵法的作用值
	local xmlData = CCCommonUtilsForLua:getGroupByKey('formation_train_effect')
	for k,v in pairs(xmlData) do
		local effect = v.effect
		self.formation_train_effect[effect] = v
	end
end

function FTConfigModel:getFormationTrainEffect(  )
	if table.isNilOrEmpty(self.formation_train_effect) then
		self:initFormationTrainEffect()
	end
	return self.formation_train_effect
end

function FTConfigModel:initFormationTrainRandom(  )
	-- 阵法随机作用号
	local xmlData = CCCommonUtilsForLua:getGroupByKey('formation_train_random_new')
	for k,v in pairs(xmlData) do
		self.formation_train_random_new[v.id] = v
	end
end

function FTConfigModel:getFormationTrainRandom(  )
	if table.isNilOrEmpty(self.formation_train_random_new) then
		self:initFormationTrainRandom()
	end
	return self.formation_train_random_new
end

function FTConfigModel:getRandomConfigById(id)
	-- 根据ID取random
	local random_config = self:getFormationTrainRandom()
	return random_config[id]
end

function FTConfigModel:initFormationTrainActivity(  )
	--阵法奖池
	local xmlData = CCCommonUtilsForLua:getGroupByKey('formation_train_activity')
	for k,v in pairs(xmlData) do
		local index = v.index
		self.formation_train_activity[index] = v
	end
end

function FTConfigModel:getFormationTrainActivity(  )
	if table.isNilOrEmpty(self.formation_train_activity) then
		self:initFormationTrainActivity()
	end
	return self.formation_train_activity
end

function FTConfigModel:getFormationTrainActivityByDrawID( drawId )
	local config_activity = self:getFormationTrainActivity()
	return config_activity[drawId] or {}
end

function FTConfigModel:getPoolPic2ByDrawId( drawId )
	-- 根据drawId获取旗帜图片
	local pics = {
		[0] = 'ft_btn_luck.png',
		[1] = 'ft_flag_1.png',
		[2] = 'ft_flag_2.png',
		[3] = 'ft_flag_3.png',
		[4] = 'ft_flag_4.png',
		[5] = 'ft_flag_5.png',
		[6] = 'ft_flag_6.png',
		[7] = 'ft_flag_7.png',
		[8] = 'ft_flag_8.png',
	}
	return pics[drawId] or 'ft_btn_luck.png'
end

function FTConfigModel:getPoolPicByDrawId( drawId )
	-- 根据drawId获取奖池底图
	local pics = {
		[0] = 'ft_pool_icon0.png',
		[1] = 'ft_pool_icon1.png',
		[2] = 'ft_pool_icon1.png',
		[3] = 'ft_pool_icon1.png',
		[4] = 'ft_pool_icon1.png',
		[5] = 'ft_pool_icon1.png',
		[6] = 'ft_pool_icon1.png',
		[7] = 'ft_pool_icon1.png',
		[8] = 'ft_pool_icon1.png',
	}
	return pics[drawId] or 'ft_pool_icon0.png'
end

function FTConfigModel:getPoolPicByDrawIdNew( drawId )
	-- 根据drawId获取奖池底图
	local pics = {
		[0] = 'ftn_pool_icon0.png',
		[1] = 'ftn_pool_icon1.png',
		[2] = 'ftn_pool_icon2.png',
		[3] = 'ftn_pool_icon3.png',
		[4] = 'ftn_pool_icon4.png',
		[5] = 'ftn_pool_icon1.png',
		[6] = 'ftn_pool_icon2.png',
		[7] = 'ftn_pool_icon3.png',
		[8] = 'ftn_pool_icon4.png',
	}
	return pics[drawId] or 'ftn_pool_icon0.png'
end

--[[]
	k1	多久重置一次免费（单位分钟，配1就是每分钟重置，60就是按照小时重置，1440为按天重置。两次不用非要相差配置的时间，只要不是同一分钟/小时/天即可）
	k2	每天的免费次数
	k3	基础阵法手册数量
	k4	不同品质合成需要的道具与道具数量，索引和配置的品质字段对应，0是第一个1是第二个	itemId,num;itemId,num|itemId,num;itemId,num|itemId,num;itemId,num
	k5	抽卡道具
	k6	不同品质随机数量 1;1|2;2|3;3|4;4
	k7 解锁阵法页的花费,包括那两个免费的 0|0|100
	k8	抽一次消耗数量
	k10 背包的容量
	k13 阵法开启等级
]]
-- 解析dataconfig
function FTConfigModel:initDataConfig( tbl )
	--testyanwei
	-- local FTDebug = Drequire('game.formationTrain.FTDebug')
	-- tbl = FTDebug.dataConfig

	self.formation_train_dataConfig = tbl
end

--[[
	k1  周期开始时间 yyyy-mm-dd hh:mm:ss
	k2  一个卡池时间长度（分钟） 1440分钟
	k3  几个周期一循环       8
	k4  多少抽可以换一个橙色阵法
]]
function FTConfigModel:initDrawDataConfig( tbl )
	-- 抽卡循环位置的配置
	self.formation_train_draw_dataConfig = tbl or {}
end

function FTConfigModel:getDrawMaxScore(  )
	-- 多少抽可以换一个橙色阵法
	return tonumber(self.formation_train_draw_dataConfig.k4) or 100
end

function FTConfigModel:getDrawMaxScoreFree(  )
	-- 多少免费抽可以换一个橙色阵法
	return tonumber(self.formation_train_draw_dataConfig.k9) or 100
end

function FTConfigModel:getLuckDrawPosition(  )
	-- 获取抽卡的一些配置信息 获取位置
	local Utils = Drequire('game.formationTrain.utils.Utils')
	local cfg = self.formation_train_draw_dataConfig
	local k1 = cfg.k1
	if true then
		--暂时不用这个配置
		return 1
	end
	local k2 = tonumber(cfg.k2)
	local k3 = tonumber(cfg.k3)
	local originTime = Utils.formatDateToTime(k1)
	local leftTime = getTimeStamp() - originTime
	local d = math.floor(leftTime/(k2*60))
	local position = d%k3 + 1
	return position
end

function FTConfigModel:getCombNums( ... )
	-- 组成套装件数的数组
	return FTCombinationNums
end

function FTConfigModel:parseFTMergeConsume(  )
	-- 合成消耗 "214968;100_214968;200_214968;300_214968;400_214968;500"
	if self._ftMergeConsume then
		return self._ftMergeConsume
	end
	local k4 = self.formation_train_dataConfig.k4
	local qualitys = string.split(k4, '_')
	local merges = {}
	for i,v in ipairs(qualitys) do
		merges[i] = {}
		local _item = string.split(v, ';')
		if #_item>=2 then
			merges[i][_item[1]] = tonumber(_item[2])
		end
	end
	self._ftMergeConsume = merges
	return merges
end

function FTConfigModel:getDrawFreeNum( ... )
	-- 获取抽卡免费的最大次数
	local k2 = self.formation_train_dataConfig.k2
	return atoi(k2)
end

-- 获取抽卡
function FTConfigModel:getDrawCostItemId()
	return self.formation_train_dataConfig.k5
end

function FTConfigModel:getBagMax(  )
	-- 获取背包容量
	return tonumber(self.formation_train_dataConfig.k10) or 1000
end

function FTConfigModel:parseFTPageUnlockCost(  )
	-- 解锁阵法页花费 k7="0|0|3000|3000|3000"
	if self._ftPageUnlockCost then
		return self._ftPageUnlockCost
	end
	local k7 = self.formation_train_dataConfig.k7
	local costs = string.split(k7, '|')
	self._ftPageUnlockCost = costs
	return costs
end

function FTConfigModel:getFTOpenLevel(  )
	-- 阵法的开启等级
	return tonumber(self.formation_train_dataConfig.k13 or 21)
end

function FTConfigModel:getFTMaxRandomNumByQuality(color)
	-- k6	不同品质随机数量 1;1|2;2|3;3|4;4
	color = tostring(color)
	local str = self.formation_train_dataConfig.k6 or ''
	local arr = string.split(str, '|')
	local res = {}
	for i,v in ipairs(arr) do
		local color_num = string.split(v, ';')
		if #color_num>=2 then
			res[color_num[1]] = color_num[2]
		end
	end
	return tonumber(res[color]) or 0
end

function FTConfigModel:getFTSumMergeConsume( quality1, quality2 )
	-- 合成的总消耗
	quality1 = tonumber(quality1)
	quality2 = tonumber(quality2)
	local merges = self:parseFTMergeConsume()
	local m1 = merges[quality1]
	local m2 = merges[quality2]
	local sumMerge = {}
	for k,v in pairs(m1) do
		sumMerge[k] = v
	end
	for k,v in pairs(m2) do
		if sumMerge[k] then
			sumMerge[k] = sumMerge[k]+v
		else
			sumMerge[k] = v
		end
	end
	return sumMerge
end

function FTConfigModel:getFTBasicConfigById( ftId )
	--根据阵法固定属性Id获取阵法的固定属性
	local config = self:getForMationTrainBasic()
	local baseConfig = config[ftId]
	if not baseConfig then
		Dprint('formation_train_basic--ftId not fond', ftId)
	end
	return baseConfig or {}
end

function FTConfigModel:getFTCombinationByKey( key )
	-- 根据套装key获取阵法属性信息
	local config = self:getFormationTrainCombination()
	return config[key]
end

function FTConfigModel:getFTEffectByKey( effect )
	-- 根据作用号取得作用号相关描述
	local config_effect = self:getFormationTrainEffect()
	local eftValue = config_effect[effect];
	if not eftValue then
		Dprint('formation_train_effect--effect not fond', effect)
	end
	return eftValue or {}
end

function FTConfigModel:getFTEffectQuality( effect, num )
	-- 获取作用号的品质 num要比较的值
	num = atoi(num)
	local obj = self:getFTEffectByKey(effect)
	local value = obj.value --区间
	local quality = obj.quality --值
	local values = string.split(value, '|')
	local qualitys = string.split(quality, '|')
	local sum = #values
	for i,v in ipairs(values) do
		if i<sum then
			local left = atoi(v)
			local right = atoi(values[i+1])
			if num>=left and num<right then
				return qualitys[i]
			end
		end
	end
	return qualitys[sum]
end

function FTConfigModel:getFTEffectByPros( parmas )
	-- 根据属性值获取属性
	local res = {}
	local config_effect = self:getFormationTrainEffect()
	for k,v in pairs(config_effect) do
		local find = true
		for k1,v1 in pairs(parmas) do
			local c_value = v[k1]
			if not c_value then
				break
			end
			find = string.find(c_value, tostring(v1))
			if not find then
				break
			end
		end
		if find then
			table.insert(res, v)
		end
	end
	table.sort(res, function ( a,b )
		return tonumber(a.id) < tonumber(b.id)
	end)
	return res
end

function FTConfigModel:getFTAutoBreak(  )
	-- 自动分解列表
	local group = {1,2,3,4}
	local quality = {1,2,3,4,5}
	local res = {}
	for ig,vg in ipairs(group) do
		res[vg] = {}
		for iq,vq in ipairs(quality) do
			res[vg][vq] = {}
		end
	end
	local config_effect = self:getFormationTrainEffect()
	for k,v in pairs(config_effect) do
		local strGroup = v.group
		local strPosition = v.position
		if not string.isNilOrEmpty(strGroup) and not string.isNilOrEmpty(strPosition)  then
			local groups = string.split(strGroup, ',')
			for _,vGroup in ipairs(group) do
				local iGroup = tonumber(vGroup)
				local iQuality = tonumber(v.quality)
				table.insert(res[iGroup][iQuality], {effectConfig = v, tpe = 1, select = 0})--tpe == 1表示内容 select是否选中
			end
		end
	end
	for ig,vg in ipairs(group) do
		for iq,vq in ipairs(quality) do
			table.sort(res[vg][vq], function ( a,b )
				return tonumber(a.effectConfig.id)<tonumber(b.effectConfig.id)
			end)
		end
	end
	return res
end

function FTConfigModel:getCombinationKey( quality, group, num )
	-- 获取套装的key
	local key = table.concat({quality, group, num}, '_')
	return key
end

function FTConfigModel:getFTCombinationByObj( ftObj )
	-- 根据阵法球获取他所有的套装属性
	local combinations = {}
	local baseConfig = ftObj.baseConfig
	local quality = baseConfig.quality
	local group = baseConfig.group
	for k,v in pairs(FTCombinationNums) do
		local key = self:getCombinationKey(quality, group, v)
		local combination = self:getFTCombinationByKey(key)
		if combination then
			combinations[key] = combination
		end
	end
	return combinations
end

function FTConfigModel:getFTCombDialog( combination )
	-- 获取套装的专有描述
	local effects = self:parseEffectByComb(combination)
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	local control = FormationTrainCtr:getInstance()
	local Dialog = combination.Dialog --加成
	local sum = #effects
	if sum >= 1 then
		local eft = effects[1]
		local extra = ''
		local num = eft.num
		local valuetype = tonumber(eft.effectConfig.valuetype)
		local strValue = control:getValueByValueType(num, valuetype)
		return getLang(Dialog, strValue)
	end
end

function FTConfigModel:getFTcombinationByPage( page )
	-- 获取阵法页的属性
	local res = {}
	for k,obj in pairs(page) do
		local baseConfig = obj.baseConfig
		local quality = baseConfig.quality
		local group = baseConfig.group
		local key = table.concat({quality, group}, "_" )
		res[key] = res[key] or {idxs = {}, num = 0}
		res[key].num = res[key].num+1
		table.insert(res[key].idxs, k)
	end
	local combinations = {} --套装描述
	local idxs = {} --生效位置
	local function getMaxComb(key, num)
		--查找最大的套装
		for i = num, 1, -1 do
			local keyTab = string.split(key, '_')
			local _key = self:getCombinationKey(keyTab[1], keyTab[2], i)
			local comb = self:getFTCombinationByKey(_key)
			if comb then
				return comb, _key, i
			end
		end
	end
	--新规则为数量向下兼容比如4件的一定包含2件的
	for k,v in pairs(res) do
		if v.num>=FTCombinationNums[1] then
			--查找所有的阵法
			for suitNum = v.num, 1, -1 do
				local keyTab = string.split(k, '_')
				local key = self:getCombinationKey(keyTab[1], keyTab[2], suitNum)
				local comb = self:getFTCombinationByKey(key)
				if comb then
					combinations[key] = comb
					idxs[key] = {num = suitNum, idxs = table.sub(v.idxs,1,suitNum)}
				end
			end
		end
	end

	return combinations, idxs
end

function FTConfigModel:getBagCombination( ... )
	-- 获取背包的阵法列表 {group:{num:{quality:{套装配置}}}}
	if self._bagCombination then
		return self._bagCombination
	end
	local bagCombs = {}
	local config_combination = self:getFormationTrainCombination()
	for k,v in pairs(config_combination) do
		local group = tonumber(v.group) -- 兵种
		local num = tonumber(v.num) -- 数量
		local quality = tonumber(v.quality) --品质
		bagCombs[group] = bagCombs[group] or {}
		bagCombs[group][num] = bagCombs[group][num] or {}
		bagCombs[group][num][quality] = bagCombs[group][num][quality] or {}
		bagCombs[group][num][quality] = v
	end
	self._bagCombination = bagCombs
	return self._bagCombination
end

function FTConfigModel:parseEffectByObjEffect( effect )
	-- 解析阵法的作用号
	local effects = {}
	if string.isNilOrEmpty(effect) then
		return effects
	end
	local effs = string.split(effect, '|')
	local idx = 1
	local effs = string.splitNSep(effect,"|;")
	for _,v in pairs(effs) do
		local key = v[1]
		local value = tonumber(v[2])
		local effectConfig = self:getFTEffectByKey(key)
		effects[#effects+1] = {idx = idx, effect = key, num = value, effectConfig = effectConfig} --effect作用
		idx = idx+1
	end
	return effects
end

function FTConfigModel:parseEffectByComb( comb )
	-- 解析套装的作用号
	local effects = {}
	local effect = comb.effect
	local num = comb.value
	local effs = string.split(effect, '|')
	local nums = string.split(num, '|')
	local idx = 1
	for i, v in pairs(effs) do
		local key = v
		local value = tonumber(nums[i])
		if not effects[key] then
			local effectConfig = self:getFTEffectByKey(key)
			effects[key] = {idx = idx, effect = key, num = value, effectConfig = effectConfig} --effect作用号 num总的属性值 effectConfig作用号的配置
			idx = idx+1
		else
			effects[key].num = effects[key].num + value
		end
	end
	local res = {}
	for k,v in pairs(effects) do
		res[v.idx] = v
	end
	return res
end

function FTConfigModel:parselvUpItems( lvUpItems )
	-- 升级所需道具和数量
	local items = {}
	local arr = string.split(lvUpItems, '|')
	for i,v in ipairs(arr) do
		local arr2 = string.split(v, ';')
		if #arr2 >=2 then
			table.insert(items, {item = arr2[1], num = tonumber(arr2[2])})
		end
	end
	return items
end

function FTConfigModel:getBestEffectByQuality( effect )
	-- 根据玩家属性，获取最优的属性信息
	local effectInfo = self:parseEffectByObjEffect(effect)
	local bestQuality = 1
	local num = 0
	for i,v in ipairs(effectInfo) do
		local effectConfig = v.effectConfig
		local quality = tonumber(effectConfig.quality)
		if quality == bestQuality then
			num = num+1
		elseif quality>bestQuality then
			bestQuality = quality
			num = 1
		end
	end
	return bestQuality, num
end

function FTConfigModel:getDataConfigByKey(key)
    -- 阵法的data_config
    return CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "formation_train", key) or ""
end

function FTConfigModel:initAuctionDataConfig( item )
	--阵法拍卖行配置
	--[[
        ret.putInt("tax", SELL_TAX);                 //出售税率 千分比
        ret.putInt("inc", INC_RATIO);    //加价幅度 千分比
        ret.putInt("coinId", COIN_ID);              //阵法币道具Id
        ret.putUtfString("sell_time", SELL_TIME);    //上架时间 8;12 单位h
        ret.putUtfString("sell_coin", SELL_COIN);    //上架手续费 100;200 千分比
        ret.putInt("fix_init_price",FIX_INIT_PRICE); ////竞拍价最低一口价百分比例 k17
        wing_item_id 天使羽毛道具ID
        wing_max_num 最大羽毛上架数量
         //下架手续费千分比
        ret.putInt("put_off_cost", PUT_OFF_COST);
        //新需求：没被标价，下架也需要收费;下架手续费千分比
        ret.putInt("put_off_cost_no_free", PUT_OFF_COST_NO_FREE);
        //主动刷新的时间 限制 单位ms
		refresh_period_limit

		//羽毛单价设置上限
		ret.putInt("wing_max_price", WINGS_MAX_PRICE);
		
		//自动扫货
		//自动扫货：价格的下限
		ret.putInt("quick_buy_min_price", QUICK_BUY_MIN_PRICE);
		//自动扫货：价格的上限
		ret.putInt("quick_buy_max_price", QUICK_BUY_MAX_PRICE);
		//自动扫货：默认拉动条数量
		ret.putInt("quick_buy_max_count", QUICK_BUY_MAX_COUNT);
		//自动扫货：免费刷新的城堡等级
		ret.putInt("quick_buy_free_level", QUICK_BUY_FREE_LEVEL);
		//自动扫货：非付费玩家每天免费次数
		ret.putInt("quick_buy_free_times", QUICK_BUY_FREE_TIMES);

        --邮件标题的类型
  		//被加价返还货币 k9
        ret.putUtfString("t_over_price",MAIL_OVER_PRICE);
        //卖出后结算货币 k10
        ret.putUtfString("t_calc_buy",MAIL_CALC_BUY);
        //未卖出返还商品 k11
        ret.putUtfString("t_return",MAIL_RETURN);
        //卖出后邮寄商品 k12
        ret.putUtfString("t_send",MAIL_SEND);
        //被被人一口价 k13
        ret.putUtfString("t_over_fix",MAIL_OVER_FIX);
        //被自己一口价退还 k16
        ret.putUtfString("t_fix_return",MAIL_FIX_RETURN);
        //被下架，退还白金币邮件
        ret.putUtfString("t_put_off_return", MAIL_PUT_OFF_RETURN);

        6000079 	物品未卖出，已下架
		6000080 	物品已卖出，请收取货币
		6000081 	竞拍失败，竞价被超过
		6000082 	竞拍失败，被别人一口价拍下
		6000083 	竞拍成功，物品已获取
		6100017     竞拍失败，被自己一口价拍下
		6100021     竞拍失败，卖家已经付费下架

		//合服关闭上架
		ret.putLong("m_close_puton", MERGE_CLOSE_PUTON);
		
		sell_fix_coin //上架的固定费用

	]]
	local res = {}
	res.tax = tonumber(item.tax) or 0
	res.inc = tonumber(item.inc) or 0
	res.coinId = item.coinId
	res.sell_time = string.split(item.sell_time, ';')
	res.sell_coin = string.split(item.sell_coin, ';')
	res.fix_init_price = item.fix_init_price or 30
	res.wing_max_num = item.wing_max_num or 5000000
	res.wing_itemId = item.wing_item_id or '36005606'
	res.put_off_cost = item.put_off_cost or 200
	res.put_off_cost_no_free = item.put_off_cost_no_free or 100
	res.refresh_period_limit = item.refresh_period_limit or 500
	res.quick_buy_min_price = tonumber(item.quick_buy_min_price) or 1
	res.quick_buy_max_price = tonumber(item.quick_buy_max_price) or 2300000000
	res.quick_buy_max_count = tonumber(item.quick_buy_max_count) or 100
	res.quick_buy_free_level = tonumber(item.quick_buy_free_level) or 30
	res.quick_buy_free_times = tonumber(item.quick_buy_free_times) or 5
	res.wing_max_price = tonumber(item.wing_max_price) or 20

	res.t_over_price = item.t_over_price or ''
	res.t_calc_buy = item.t_calc_buy or ''
	res.t_return = item.t_return or ''
	res.t_send = item.t_send or ''
	res.t_over_fix = item.t_over_fix or ''
	res.t_fix_return = item.t_fix_return or ''
	res.t_put_off_return = item.t_put_off_return or ''
	res.titleDialog = {
		[res.t_return] = getLang('6000079'),
		[res.t_calc_buy] = getLang('6000080'),
		[res.t_over_price] = getLang('6000081'),
		[res.t_over_fix] = getLang('6000082'),
		[res.t_send] = getLang('6000083'),
		[res.t_fix_return] = getLang('6100017'),
		[res.t_put_off_return] = getLang('6100021'),
	}
	res.m_close_puton = tonumber(item.m_close_puton or 0)
	res.sell_fix_coin = string.split(item.sell_fix_coin or '', ';')
	self.auction_dataConfig = res
	-- dump(res, '------auction_dataConfig')
end

function FTConfigModel:getAuctionDataConfig(  )
	--yanwei test
	-- self.auction_dataConfig = Drequire('game.formationTrain.utils.Debug')['auction_dataConfig']
	-- dump(self.auction_dataConfig, 'getAuctionDataConfig')
	return self.auction_dataConfig or {}
end

function FTConfigModel:getAuctionMailTitle( title )
	local cfg = self:getAuctionDataConfig()
	return cfg.titleDialog[title] or ''
end

return FTConfigModel