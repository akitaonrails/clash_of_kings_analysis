HighTechData = class("HighTechData")
HighTechResearchCmd = class("HighTechResearchCmd", LuaCommandBase)
HighTechResearchByGoldCmd = class("HighTechResearchByGoldCmd", LuaCommandBase)
HighTechResearchImmediateCmd = class("HighTechResearchImmediateCmd", LuaCommandBase)
HighTechController = class("HighTechController")

local HigtTechShowType = {
	EffectValue = 0, -- 作用号形式
	Value = 1, -- 取值形式
}

function HighTechData:ctor( itemId )
	-- itemId  string
	self.itemId = itemId

	-- lvDetailReference   key--lv integer   value--detailIdx string
	self.lvDetailReference = {}
	self.lvDetailInfo = {}

	-- 研究的结束时间 带时区的
	self.finishTime = 0

	-- 当前等级
	self.level = 0
end

function HighTechData:updateServerData( dict )
	if nil == dict then
		return
	end
	self.level = dict:valueForKey("level"):intValue()
	self.finishTime = dict:valueForKey("endtime"):doubleValue() / 1000
	self.finishTime = GlobalDataCtr.changeTime(self.finishTime)
end

function HighTechData:updateByServerData(data)
	self.level = atoi(data.level)
	self.finishTime = atoi(data.endtime) / 1000
	self.finishTime = GlobalDataCtr.changeTime(self.finishTime)
end

function HighTechData:getId(  )
	return self.itemId
end

-- 表示是否还未解锁 －－等级为0  sciencecondition 和 buildingcondition都不满足
function HighTechData:isLocked(  )
	if self:getIsHide() == true then
		return true
	end

	if self.level > 0 then
		return false
	end

	return self:isScienceConditionOK() == false
end

function HighTechData:getShowType()
	-- 科技的类型
	-- 不填0：saga_tower_science_up表中用effect和value这2个字段才显示所加值(作用号)
	-- 1：saga_tower_science_up表中不用填effect也显示value（纯取值的形式）
	if self.m_showType == nil then
		self.m_showType = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "showType")
		self.m_showType = tonumber(self.m_showType) or 0
	end
	return self.m_showType
end

function HighTechData:getBookId(  )
	if self.m_dataBookId == nil then
		self.m_dataBookId = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "book")
	end
	return self.m_dataBookId
end

function HighTechData:getBookName(  )
	if self.m_dataBookName == nil then
		self.m_dataBookName = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "book_name")
	end
	return self.m_dataBookName
end

function HighTechData:getBookIcon(  )
	if self.m_dataBookIcon == nil then
		self.m_dataBookIcon = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "book_icon")
	end
	return self.m_dataBookIcon
end

function HighTechData:getChapterId(  )
	if self.m_dataChapterId == nil then
		self.m_dataChapterId = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "chapter")
	end
	return self.m_dataChapterId
end

function HighTechData:getChapterName(  )
	if self.m_dataChapterName == nil then
		self.m_dataChapterName = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "chapter_name")
	end
	return self.m_dataChapterName
end

function HighTechData:getName(  )
	if self.m_dataScienceName == nil then
		self.m_dataScienceName = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "science_name")
	end
	return self.m_dataScienceName
end

function HighTechData:getIconName(  )
	if self.m_dataIconName == nil then
		self.m_dataIconName = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "icon")..".png"
	end
	return self.m_dataIconName
end

function HighTechData:getCurLevel(  )
	return self.level
end

function HighTechData:getMaxLv(  )
	if self.m_dataMaxLv == nil then
		self.m_dataMaxLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "max_lv"))
	end
	return self.m_dataMaxLv
end

function HighTechData:isStudying(  )
	return self.finishTime > getWorldTime()
end

function HighTechData:getIsHide(  )
	if self.m_dataHide == nil then
		self.m_dataHide = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "hide") == "1"
	end
	return self.m_dataHide
end

-- 是否显示new标志
function HighTechData:isShowNew()
	if self.m_dataNewShow == nil then
		self.m_dataNewShow = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "new_show")
	end
	if self.m_dataNewShow == "1" then
		return not self:getIsHide()
	end
	return false
end

function HighTechData:getPosition()
	if self.m_dataPosition == nil then
		local pos = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "position")
		self.m_dataPosition = string.split(pos, ";")
	end

	return self.m_dataPosition
end

-- 获取所在位置的行
function HighTechData:getLine(  )
	local pos = self:getPosition()
	if #pos > 1 and pos[1] ~= "" then
		return tonumber(pos[1])
	end
	return 1
end

-- 获取所在位置的列
function HighTechData:getRow(  )
	local pos = self:getPosition()
	if #pos > 1 and pos[2] ~= "" then
		return tonumber(pos[2])
	end
	return 1
end

function HighTechData:getRelatedIds()
	if self.m_dataRelatedIds == nil then
		local ids = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_base",self.itemId, "relation")
		if ids == "" then
			self.m_dataRelatedIds = {}
		else
			self.m_dataRelatedIds = string.split(ids, ";")
		end
	end

	return self.m_dataRelatedIds
end

function HighTechData:isAllConditionOK(  )
	return self:isBuildingConditionOK() and self:isScienceConditionOK() and self:isResourceConditionOK() and self:isGoodsConditionOK()
end

function HighTechData:isBuildingConditionOK(  )
	local condition,starCond = self:getUpBuildingCondition()

	local con_MBL = GlobalData:call("shared"):getProperty("MaxBuildLv")
	for k,v in pairs(condition) do
		local buildstarpro = starCond[k] or 0
		if v >  con_MBL or buildstarpro > 0 then
			local honorlv = v - con_MBL
			if FunBuildController:call("isExistBuildByTypeStarnum", tonumber(k), honorlv, buildstarpro) then
				return true
			else
				return false
			end
		else
			if FunBuildController:call("isExistBuildByTypeLv", k, v) == false then
				return false
			end
		end
		
	end
	return true
end

function HighTechData:isScienceConditionOK(  )
	local condition = self:getUpScienceCondition()

	for k,v in pairs(condition) do
		local data = HighTechController.getInstance():getScienceDataById(k)
		if nil == data then
			return false
		end
		if data:getCurLevel() < v then
			return false
		end
	end

	return true
end

function HighTechData:isResourceConditionOK(  )
	local condition = self:getUpResourceCondition()

	for k,v in pairs(condition) do
		if CCCommonUtilsForLua:call("isEnoughResourceByType", k, v) == false then
			return false
		end
	end

	return true
end

function HighTechData:isGoodsConditionOK(  )
	local condition = self:getUpGoodsCondition()

	for k,v in pairs(condition) do
		local toolinfo = ToolController:call("getToolInfoForLua", k)
		if nil == toolinfo then
			return false
		end
		if toolinfo:call("getCNT") < v then
			return false
		end
	end

	return true
end

-- 获取当前要升到下一等级的建筑条件
-- 返回建筑的类型 等级
function HighTechData:getUpBuildingCondition(  )
	local refIdx = self:getCurDetailId()

	local ret = {}
	local retStarPro = {}

	local building_condition = CCCommonUtilsForLua:getPropById(refIdx, "building_condition")

	local t = string.split(building_condition, ";")
	for i,v in ipairs(t) do
		if v ~= "" then
			v = tonumber(v)
			local starPro = 0
			if v > 9999999 then
				starPro = v % 100
				v = math.floor(v/100)
			end
			local blv = v % 100
			ret[v - blv] = blv
			retStarPro[v - blv] = starPro
		end
	end

	return ret,retStarPro
end

function HighTechData:getCurDetailId(  )
	return self:getDetailIdByLevel(self:getCurLevel())
end

function HighTechData:getCurDetailInfo()
	local refIdx = self:getCurDetailId()
	if self.lvDetailInfo == nil or self.lvDetailInfo.refIdx ~= refIdx then
		self.lvDetailInfo = {}
		self.lvDetailInfo.refIdx = refIdx
		local science_condition = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up", refIdx, "science_condition")
		local t = string.split(science_condition, "|")
		local ret = {}
		for i,v in ipairs(t) do
			local tt = string.split(v, ";")
			if #tt > 1 then
				ret[tt[1]] = tonumber(tt[2])
			end
		end
		self.lvDetailInfo.science_condition = ret
		
		self.lvDetailInfo.wood = tonumber(CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up", refIdx, "wood")) or 0
		self.lvDetailInfo.food = tonumber(CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up", refIdx, "food")) or 0
		self.lvDetailInfo.iron = tonumber(CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up", refIdx, "iron")) or 0
		self.lvDetailInfo.stone = tonumber(CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up", refIdx, "stone")) or 0
	end

	return self.lvDetailInfo
end

-- 参数是科技id  如果此id是我的前置科技且此id不满足我的前置科技条件  那么就返回false  其余情况一律返回true
function HighTechData:isThisScienceOk( scienceId )
	local condition = self:getUpScienceCondition()
	if condition[scienceId] == nil then
		return true
	end

	local data = HighTechController.getInstance():getScienceDataById(scienceId)
	if nil == data then
		return true
	end

	if data:getCurLevel() >= condition[scienceId] then
		return true
	end

	return false
end

function HighTechData:getUpScienceCondition(  )
	local tbl = self:getCurDetailInfo()
	return tbl.science_condition
end

function HighTechData:getUpResMinusEffectByType(resType)
	local effId = 0
	if resType == WorldResourceType.Wood then
		effId = 2955 --2955  升级秘术消耗木减少（木消耗减少固定值） 
	elseif resType == WorldResourceType.Food then
		effId = 2954 --2954  升级秘术消耗粮减少（粮消耗减少固定值） 
	elseif resType == WorldResourceType.Iron then
		effId = 2956 --2956  升级秘术消耗铁减少（铁消耗减少固定值） 
	elseif resType == WorldResourceType.Stone then
		effId = 2957 --2957  升级秘术消耗银减少（粮消耗减少固定值）
	end
	local ret = CCCommonUtilsForLua:call("getEffectValueByNum", effId)
	return ret
end

function HighTechData:getUpResFreeEffectByNum( resType )
	local effId = 0
	if resType == WorldResourceType.Wood then
		effId = 2951 --2951  升级秘术不消耗木（木消耗0）（使用1次失效）
	elseif resType == WorldResourceType.Food then
		effId = 2950 --2950  升级秘术不消耗粮（粮消耗0）（使用1次失效）
	elseif resType == WorldResourceType.Iron then
		effId = 2952 --2952  升级秘术不消耗铁（铁消耗0）（使用1次失效）
	elseif resType == WorldResourceType.Stone then
		effId = 2953 --2953  升级秘术不消耗银（粮消耗0）（使用1次失效） 
	end
	local ret = CCCommonUtilsForLua:call("getEffectValueByNum", effId)
	return ret
end

function HighTechData:getEidDrummerValueById(effNum)
	local value = 0
	if not ActivityController.getInstance():isActivityOpen("57702") then 
		return value
	end
	local luaEffectCtr = DataController.LuaEffectController
	local eidDrummerArr = luaEffectCtr:getEffectInfoByKey("EID_DRUMMER")
	if eidDrummerArr then
		value = eidDrummerArr[tostring(effNum)] or 0
	end
	return value
end

function HighTechData:getUpResReduceEffectByType(resType, isIgnoreLuckyDayEffect, isOriginGold )
	local effId = 0
	if resType == WorldResourceType.Wood then
		effId = 768
	elseif resType == WorldResourceType.Food then
		effId = 769
	elseif resType == WorldResourceType.Iron then
		effId = 770
	elseif resType == WorldResourceType.Stone then
		effId = 771
	end
	local temp = (1 - CCCommonUtilsForLua:call("getEffectValueByNum", 521) / 100 - CCCommonUtilsForLua:call("getEffectValueByNum", effId) / 100 - CCCommonUtilsForLua:call("getEffectValueByNum", 2095) / 100) 

	if isIgnoreLuckyDayEffect == true or isOriginGold == true then 
		local drummer_e2095 = self:getEidDrummerValueById(2095)
		if drummer_e2095 > 0 then
			local e_2095 = CCCommonUtilsForLua:call("getEffectValueByNum", 2095)
			e_2095 = e_2095 - drummer_e2095
			temp = (1 - CCCommonUtilsForLua:call("getEffectValueByNum", 521) / 100 - CCCommonUtilsForLua:call("getEffectValueByNum", effId) / 100 - e_2095 / 100) 
		end
	end
	
	if isIgnoreLuckyDayEffect ~= true then
		temp = temp * (1 - CCCommonUtilsForLua:call("getEffectValueByNum", 522) / 100)
	end

	return math.max(temp, 0.01)
end

function HighTechData:getUpResourceConditionWithoutLuckyDayEffect(  )
	local ret = {}
	local strnum = ""

	local refInfo = self:getCurDetailInfo()
	local woodNum = refInfo.wood
	if woodNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Wood) > 0 then 
			ret[WorldResourceType.Wood] = 0
		else
			ret[WorldResourceType.Wood] = math.max(0, math.floor((woodNum - self:getUpResMinusEffectByType(WorldResourceType.Wood)) * self:getUpResReduceEffectByType(WorldResourceType.Wood, true)))
		end
	end

	local foodNum = refInfo.food
	if foodNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Food) > 0 then 
			ret[WorldResourceType.Food] = 0
		else
			ret[WorldResourceType.Food] = math.max(0, math.floor((foodNum - self:getUpResMinusEffectByType(WorldResourceType.Food)) * self:getUpResReduceEffectByType(WorldResourceType.Food, true)))
		end
	end

	local ironNum = refInfo.iron
	if ironNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Iron) > 0 then 
			ret[WorldResourceType.Iron] = 0
		else
			ret[WorldResourceType.Iron] = math.max(0, math.floor((ironNum - self:getUpResMinusEffectByType(WorldResourceType.Iron)) * self:getUpResReduceEffectByType(WorldResourceType.Iron, true)))
		end
	end

	local stoneNum = refInfo.stone
	if stoneNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Stone) > 0 then 
			ret[WorldResourceType.Stone] = 0
		else
			ret[WorldResourceType.Stone] = math.max(0, math.floor((stoneNum - self:getUpResMinusEffectByType(WorldResourceType.Stone)) * self:getUpResReduceEffectByType(WorldResourceType.Stone, true)))
		end
	end
	return ret
end

function HighTechData:getUpResourceCondition(isOriginGold)
	local ret = {}

	local refInfo = self:getCurDetailInfo()
	local woodNum = refInfo.wood
	if woodNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Wood) > 0 then 
			ret[WorldResourceType.Wood] = 0
		else
			ret[WorldResourceType.Wood] = math.max(0, math.floor((woodNum - self:getUpResMinusEffectByType(WorldResourceType.Wood)) * self:getUpResReduceEffectByType(WorldResourceType.Wood, false, isOriginGold)))
		end
	end

	local foodNum = refInfo.food
	if foodNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Food) > 0 then 
			ret[WorldResourceType.Food] = 0
		else
			ret[WorldResourceType.Food] = math.max(0, math.floor((foodNum - self:getUpResMinusEffectByType(WorldResourceType.Food)) * self:getUpResReduceEffectByType(WorldResourceType.Food, false, isOriginGold)))
		end
	end

	local ironNum = refInfo.iron
	if ironNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Iron) > 0 then 
			ret[WorldResourceType.Iron] = 0
		else
			ret[WorldResourceType.Iron] = math.max(0, math.floor((ironNum - self:getUpResMinusEffectByType(WorldResourceType.Iron)) * self:getUpResReduceEffectByType(WorldResourceType.Iron, false, isOriginGold)))
		end
	end

	local stoneNum = refInfo.stone
	if stoneNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Stone) > 0 then 
			ret[WorldResourceType.Stone] = 0
		else
			ret[WorldResourceType.Stone] = math.max(0, math.floor((stoneNum - self:getUpResMinusEffectByType(WorldResourceType.Stone)) * self:getUpResReduceEffectByType(WorldResourceType.Stone, false, isOriginGold)))
		end
	end
	
	return ret
end

-- 道具条件
function HighTechData:getUpGoodsCondition(  )
	local refIdx = self:getCurDetailId()

	local ret = {}

	local item = CCCommonUtilsForLua:getPropById(refIdx, "item")
	local t = string.split(item, "|")
	for i,v in ipairs(t) do
		local tt = string.split(v, ";")
		if #tt > 1 then
			tt[1] = tonumber(tt[1])
			tt[2] = tonumber(tt[2])
			-- 210090 是科研石
			-- 2958  升级秘术不消耗科研石（科研石消耗0）（使用1次失效）
			if tt[1] == 210090 then
				if CCCommonUtilsForLua:call("getEffectValueByNum", 2958) > 0 then
					tt[2] = 0
				else
                    tt[2] = tt[2] - CCCommonUtilsForLua:call("getEffectValueByNum", 2961) -- 2961  升级秘术减少固定科研石（科研石减少固定值）  先减后计算百分比
					tt[2] = tt[2] - CCCommonUtilsForLua:call("getEffectValueByNum", 767)
					tt[2] = math.max(tt[2], 0)
				end
				-- 升级秘术科研石消耗减少(百分比）2138
				tt[2] = tt[2] * (1 - CCCommonUtilsForLua:call("getEffectValueByNum", 2138) / 100)
			end
			if tt[2] > 0 then
				ret[ tt[1] ] = tt[2]
			end
		end
	end

	return ret
end

function HighTechData:getDetailIdByLevel( level )
	if level < 0 or level >= self:getMaxLv() then
		return ""
	end

	local ret = self.lvDetailReference[level]
	if nil == ret then
		return ""
	end

	return ret
end

function HighTechData:getNextPowerBuff(  )
	local refIdx = self:getCurDetailId()

	local str = CCCommonUtilsForLua:getPropById(refIdx, "power")
	if str == "" then
		return 0
	end

	return tonumber(str)
end

function HighTechData:getResearchTime(isOriginGold)
	-- 775  研习秘术绝对时间减少（单位：小时）
	-- 2959  升级秘术不需要时间（时间消耗0）（使用1次失效） 
	-- 2960  升级秘术时间减少（时间减少固定值h）
	if CCCommonUtilsForLua:call("getEffectValueByNum", 2959) > 0 then 
		return 3
	else
		local baseTime = self:getBaseResearchTime()
		local effect_2960 = CCCommonUtilsForLua:call("getEffectValueByNum", 2960)
		local effect_520 = CCCommonUtilsForLua:call("getEffectValueByNum", 520)
		local effect_2094 = CCCommonUtilsForLua:call("getEffectValueByNum", 2094)
		local effect_775 = CCCommonUtilsForLua:call("getEffectValueByNum", 775)
		
		local value_1 = baseTime - effect_2960 * 3600
		local value_2 = 1 + ( effect_520 + effect_2094 ) / 100

		local drummer_e2094 = self:getEidDrummerValueById(2094)
		if isOriginGold and drummer_e2094 >0 then
			drummer_e2094 = effect_2094 - drummer_e2094
			value_2 = 1 + ( effect_520 + drummer_e2094 ) / 100
		end
		
		local eff = value_1 / value_2 - effect_775 * 3600
		return math.max(3, eff)
	end
end

function HighTechData:getBaseResearchTime(  )
	local refIdx = self:getCurDetailId()
	local ret = 0
	local str = CCCommonUtilsForLua:getPropById(refIdx, "time_research")
	if str ~= "" then
		ret = tonumber(str)
	end
	return ret
end

function HighTechData:isHighestLv(  )
	return self.level >= self:getMaxLv()
end

function HighTechData:getDesCription(  )
	return CCCommonUtilsForLua:getPropById(self.itemId, "description")
end

-- 根据等级显示作用值
function HighTechData:getBuffParaStrByLevel( level )
	local eff = {}
	local showType = self:getShowType()
	if showType == HigtTechShowType.Value then
		eff = self:getValueByLv(level)
	else
		eff = self:getEffectNumValueByLv(level)
	end
	local value = 0
	for k,v in pairs(eff) do
		value = v
	end

	local showtype = CCCommonUtilsForLua:getPropById(self.itemId, "show")
	if showtype == "1" then
		return tostring(value) .. "%"
	else
		return tostring(value)
	end
end

-- 根据等级获取科技的作用号和作用值
function HighTechData:getEffectNumValueByLv( level )
	local ret = {}

	if level <= 0 or level > self:getMaxLv() then
		return ret
	end

	local refIdx = self.lvDetailReference[level]
	if nil == refIdx then
		return ret
	end

	local effects = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up",tostring(refIdx), "effect")
	local t1 = string.split(effects, ";")
	local values = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up",tostring(refIdx), "value")
	local t2 = string.split(values, ";")

	if #t1 ~= #t2 then
		return ret
	end
	
	for i=1,#t1 do
		if t1[i] ~= "" and t2[i] ~= "" then
			ret[tonumber(t1[i])] = tonumber(t2[i])
		end
	end

	return ret
end

function HighTechData:getValueByLv( level )
	local ret = {}

	if level < 0 or level > self:getMaxLv() then
		return ret
	end

	local refIdx = self.lvDetailReference[level]
	if nil == refIdx then
		return ret
	end

	local values = CCCommonUtilsForLua:getPropByIdGroup("saga_tower_science_up",tostring(refIdx), "value")
	local t2 = string.split(values, ";")
	for i=1,#t2 do
		if not string.isNilOrEmpty(t2[i]) then
			ret[i] = tonumber(t2[i])
		end
	end

	return ret
end

-- 从0开始秒科技所花费的金币数量 包括队列的时间 和 买的资源的价值
function HighTechData:getInstanteGold(  )
	local researchTime = self:getResearchTime()

	-- 立即研究的金币数量 ＝ 时间换算成的金币数量 ＋ 却少的资源的数量
	local gold_time = CCCommonUtilsForLua:call("getGoldByTime", researchTime)
	local gold_resource = self:getCDResourceGold()
	local gold = gold_time + gold_resource

	return gold
end

-- 获取原价
function HighTechData:getOriginGold(  )
	local researchTime = self:getResearchTime(true)

	-- 金币数量 ＝ 时间换算成的金币数量 ＋ 少的资源的数量
	local gold_time = CCCommonUtilsForLua:call("getMGoldByTime", researchTime)
	local gold_resource = self:getCDResourceGold(true)
	local gold = gold_time + gold_resource
	return gold
end

function HighTechData:getCDResourceGold(isOriginGold)
	local condition = self:getUpResourceCondition(isOriginGold)
	local gold_resource = 0
	for k,v in pairs(condition) do
		local lack = v - CCCommonUtilsForLua:call("getCurResourceByType", k)
		if lack > 0 then
			gold_resource = gold_resource + CCCommonUtilsForLua:call("getResGlodByType", k, lack)
		end
	end
	return gold_resource
end

--------------------------【消息】-----------------------------
function HighTechResearchCmd:ctor(scienceid)
	self.super.ctor(self, "sagatower.research")
	self:putParam("scienceid", CCInteger:create(tonumber(scienceid)))
end

function HighTechResearchCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "sagatower.research" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	HighTechController.getInstance():endResearchHighTech(params)
	return true
end


function HighTechResearchByGoldCmd:ctor( scienceid )
	self.super.ctor(self, "sagatower.research_by_gold")
	self:putParam("scienceid", CCInteger:create(tonumber(scienceid)))
end

function HighTechResearchByGoldCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "sagatower.research_by_gold" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	HighTechController.getInstance():endResearchHighTechByGold(params)
	return true
end


function HighTechResearchImmediateCmd:ctor( scienceid , multySpeedType, items)
	self.super.ctor(self, "sagatower.research_immediately")
	self:putParam("scienceid", CCInteger:create(tonumber(scienceid)))
	self:putParam("multySpeedType", CCInteger:create(tonumber(multySpeedType)))
	self:putParam("items", CCString:create(items))
end

function HighTechResearchImmediateCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "sagatower.research_immediately" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	HighTechController.getInstance():endResearchHighTechImmediate(params)
	return true
end

---------------------------------------------------------------
function HighTechController:ctor(  )
	self.books = {}
	self.data = {}
	self.initXml = false
	self.serverDict = nil
	self.bookToItem = {}
	self.cachedUpHighTechId = nil
end

function HighTechController:dtor(  )
	if (self.serverDict ~= nil) then
		self.serverDict:release()
		self.serverDict = nil
	end
end

local _instance = nil 

function HighTechController.getInstance(  )
	if nil == _instance then
		_instance = HighTechController.new()
	end
	return _instance
end

function HighTechController.purge(  )
	if nil ~= _instance then
		_instance:dtor()
	end
	_instance = nil
end

function HighTechController:lazyInitXmlData()
	if self.initXml == false then
		self:initXmlData()
		-- 贤者之塔科技配置
		if isFunOpenByKey("new_sagetower_science_v1") then
			self:initScienceData()
		else
			self:initServerDataCore()
		end
		self.initXml = true
	end
end

function HighTechController:initXmlData( )
	local xmlmanager = LocalController:call("DBXMLManager")
    local dict = xmlmanager:call("getGroupByKey", "saga_tower_science_base")
    if nil == dict then
    	return
    end
	local allKeys = dict:allKeys()
	if nil == allKeys then
		return
	end
	local data = arrayToLuaTable(allKeys)
	if nil == data then
		return
	end
	local cnt = #data
	for i=1,cnt do
		local itemId = data[i]
		local newdata = HighTechData.new(itemId)
		self.data[itemId] = newdata
		if self.books[newdata:getBookId()] then
			if newdata:isShowNew() and self.books[newdata:getBookId()].newShow == false then
				self.books[newdata:getBookId()].newShow = newdata:isShowNew()
			end
		else
			self.books[newdata:getBookId()] = {name = newdata:getBookName(), icon = newdata:getBookIcon(), itemId = itemId, newShow=newdata:isShowNew()}
		end
		self:setBookToItem(newdata:getBookId(),itemId)
	end

	-- 详细信息
    dict = xmlmanager:call("getGroupByKey", "saga_tower_science_up")
    if nil == dict then
    	return
    end

	--耗时405毫秒
	local tmp = dictToLuaTable(dict)
	for k,v in pairs(tmp) do
		local eleid = v.id --data[i]
		local itemId = v.science_id -- ele:valueForKey("science_id"):getCString()
		local lv = tonumber(v.science_lv) --ele:valueForKey("science_lv"):intValue()
		if nil ~= self.data[itemId] then
			self.data[itemId].lvDetailReference[lv] = eleid
		end
	end
end

function HighTechController:reqScienceData()
	utils.requestServer("sagetower.science.new",nil,nil,function ( tbl )
        self.sagetower_science = tbl.sagetower_science
    end)
end

function HighTechController:initScienceData()
	for i,v in ipairs(self.sagetower_science or {}) do
		if self.data[v.id] then
			self.data[v.id]:updateByServerData(v)
		end
	end
end

function HighTechController:initServerData( dict )
	if nil == dict then
		return
	end

	local sagetower_science = dict:objectForKey("sagetower_science")
	if (sagetower_science == nil) then
		return
	end

	dict:retain()
	self.serverDict = dict
end

function HighTechController:initServerDataCore()
	local dict = self.serverDict
	if nil == dict then
		return
	end

	local sagetower_science = dict:objectForKey("sagetower_science")
	if nil ~= sagetower_science then
		sagetower_science = tolua.cast(sagetower_science, "CCArray")
		local cnt = sagetower_science:count()
		for i=0, cnt - 1 do
			local science = sagetower_science:objectAtIndex(i)
			self:updateScienceServerData(science)
		end
	end

	dict:release()
	self.serverDict = nil
end

function HighTechController:getScienceDataById( scienceid )
	self:lazyInitXmlData();
	if nil == scienceid then
		return nil
	end
	scienceid = tostring(scienceid)
	return self.data[scienceid]
end

function HighTechController:getHighTechInfo()
	self:lazyInitXmlData();
	return self.data or {}
end

function HighTechController:getValidBookIds(  )
	self:lazyInitXmlData();
	local ret = {}

	local books = {}
	for k,v in pairs(self.data) do
		if v:isLocked() == false then
			local bookId = v:getBookId()
			books[bookId] = true
		end
	end

	for k,_ in pairs(books) do
		ret[#ret + 1] = k
	end

	table.sort(ret, function ( a, b )
		return tonumber(a) < tonumber(b)
	end)
	return ret
end

function HighTechController:getValidChaperIdsByBookId( bookId )
	self:lazyInitXmlData();
	if nil == bookId then
		return {}
	end
	
	local ret = {}
	bookId = tostring(bookId)
	local chapterIds = {}
	for k,v in pairs(self.data) do
		if v:getBookId() == bookId and v:isLocked() == false then
			chapterIds[v:getChapterId()] = true
		end
	end
	for k,_ in pairs(chapterIds) do
		ret[#ret + 1] = k
	end

	table.sort(ret, function ( a, b )
		return tonumber(a) < tonumber(b)
	end)
	return ret
end

-- 获取一个没有解锁的章节
function HighTechController:getInvalidPageChapterIdByBookId( bookId )
	self:lazyInitXmlData();
	local validChapters = {}
	for k,v in pairs(self.data) do
		if v:getBookId() == bookId and v:isLocked() == false then
			validChapters[v:getChapterId()] = true
		end
	end

	local allChapters = {}
	for k,v in pairs(self.data) do
		if v:getBookId() == bookId and v:getIsHide() == false then
			allChapters[v:getChapterId()] = true
		end
	end

	local max = math.max(#allChapters, #validChapters)
	for i = 1, max do
		local index = tostring(i)
		if allChapters[index] == true and validChapters[index] ~= true then
			return index
		end
	end

	return nil
end

function HighTechController:getValidScienceIdsByChapterBookId(bookId, chapterId )
	self:lazyInitXmlData();
	if nil == chapterId or nil == bookId then
		return ret
	end
	
	local ret = {}
	chapterId = tostring(chapterId)

	for k,v in pairs(self.data) do
		if v:getIsHide() == false and v:getChapterId() == chapterId and v:getBookId() == bookId then
			ret[#ret + 1] = k
		end
	end
	
	return ret
end

function HighTechController:getBookNameByBookId( bookId )
	self:lazyInitXmlData();
	if nil == bookId then
		return ""
	end

	local bookname = self.books[bookId]["name"]
	if nil == bookname then
		return ""
	end

	return bookname
end

function HighTechController:getBookIconByBookId( bookId )
	self:lazyInitXmlData();
	if nil == bookId then
		return ""
	end

	local iconname = self.books[bookId]["icon"]
	if nil == iconname then
		return ""
	end

	return iconname
end

function HighTechController:isBookShowNew( bookId )
	self:lazyInitXmlData();
	if nil == bookId then
		return false
	end

	if self.books[bookId] then
		return self.books[bookId].newShow
	end

	return false
end

function HighTechController:startResearchHightech( itemId )
	self:lazyInitXmlData();
	local data = self:getScienceDataById(itemId)
	if nil == data then
		return false
	end

	if data:isStudying() then
		return false
	end

	if data:isLocked() then
		return false
	end

	if data:isAllConditionOK() == false then
		return false
	end

	local cmd = HighTechResearchCmd.new(tonumber(itemId))
	cmd:send()
	self:storageResearchHighTech(itemId)
	return true
end

function HighTechController:endResearchHighTech( dict )
	self:lazyInitXmlData();
	if nil == dict then
		return
	end

	local science = dict:objectForKey("science")
	self:updateScienceServerData(science)
	
	local queue = dict:objectForKey("queue")
	QueueController:call("addQueueInfo", queue)
	
	CCSafeNotificationCenter:call("postNotification", "msg_hightech_researchBegan", science:objectForKey("id"))
end

-- 资源不足时
function HighTechController:startResearchHightechByGold( scienceid )
	self:lazyInitXmlData();
	local data = self:getScienceDataById(scienceid)
	if nil == data then
		return false
	end

	if data:isStudying() then
		return false
	end

	if data:isLocked() then
		return false
	end

	if data:isScienceConditionOK() == false or data:isBuildingConditionOK() == false or data:isGoodsConditionOK() == false then
		return false
	end
	
	local cmd = HighTechResearchByGoldCmd.new(tonumber(scienceid))
	cmd:send()
	self:storageResearchHighTech(scienceid)
	return true
end

function HighTechController:endResearchHighTechByGold( dict )
	self:lazyInitXmlData();
	if nil == dict then
		return
	end
	
	local science = dict:objectForKey("science")
	self:updateScienceServerData(science)

	local queue = dict:objectForKey("queue")
	QueueController:call("addQueueInfo", queue)

	if nil ~= dict:objectForKey("gold") then
		local gold = dict:valueForKey("gold"):doubleValue()
		local playerInfo = GlobalData:call("getPlayerInfo")
		playerInfo:setProperty("gold", gold)
        CCSafeNotificationCenter:postNotification("city_resources_update")
	end

	CCSafeNotificationCenter:call("postNotification", "msg_hightech_researchBegan", science:objectForKey("id"))
end

function HighTechController:startResearchHightechImmediate( scienceid , multySpeedType, items)
	self:lazyInitXmlData();
	local data = self:getScienceDataById(scienceid)
	if nil == data then
		return false
	end

	if data:isStudying() then
		return false
	end

	if data:isLocked() then
		return false
	end

	if data:isScienceConditionOK() == false or data:isBuildingConditionOK() == false or data:isGoodsConditionOK() == false then
		return false
	end

	local cmd = HighTechResearchImmediateCmd.new(tonumber(scienceid), tonumber(multySpeedType), items)
	cmd:send()
	self:storageResearchHighTech(scienceid)
	return true
end

function HighTechController:endResearchHighTechImmediate( dict )
	self:lazyInitXmlData();
	if nil == dict then
		return
	end
	
	local science = dict:objectForKey("science")
	self:updateScienceServerData(science)

	if nil == science then
		return
	end
	local itemId = science:valueForKey("id"):getCString()
	self:endFinishSearch(itemId)

	if nil ~= dict:objectForKey("gold") then
		local gold = dict:valueForKey("gold"):doubleValue()
		local playerInfo = GlobalData:call("getPlayerInfo")
		playerInfo:setProperty("gold", gold)
        CCSafeNotificationCenter:postNotification("city_resources_update")
	end

	CCSafeNotificationCenter:call("postNotification", "msg_hightech_immediate", CCString:create(tostring(itemId)))
end

function HighTechController:endFinishSearch( scienceid )
	self:lazyInitXmlData();
	if nil == scienceid then
		return
	end
	
	scienceid = tostring(scienceid)

	local data = self.data[scienceid]
	if nil == data then
		return
	end

	data.finishTime = 0

	-- 客户端改变作用值和作用号
	local nowLvEff = data:getEffectNumValueByLv(data:getCurLevel())
	local preLvEff = data:getEffectNumValueByLv(data:getCurLevel() - 1)
	for now_num, now_value in pairs(nowLvEff) do
		if nil ~= preLvEff[now_num] then
			local def = now_value - preLvEff[now_num]
			local eff = GlobalData:call("getEffectValueByNum", now_num)
			GlobalData:call("setEffectValueByNum", now_num, eff + def)
		else
			local eff = GlobalData:call("getEffectValueByNum", now_num)
			GlobalData:call("setEffectValueByNum", now_num, eff + now_value)
		end
	end
	for pre_num,pre_value in pairs(preLvEff) do
		if nil == nowLvEff[pre_num] then
			local eff = GlobalData:call("getEffectValueByNum", pre_num)
			GlobalData:call("setEffectValueByNum", pre_num, eff - pre_value)
		end
	end
	-- 发通知
	CCSafeNotificationCenter:call("postNotification", "msg_hightech_finishSearch", CCString:create(scienceid))
end

function HighTechController:endCancelSearch( dict )
	self:lazyInitXmlData();
	dict = tolua.cast(dict, "CCDictionary")
	local science = dict:objectForKey("science")
	self:updateScienceServerData(science)

	CCSafeNotificationCenter:call("postNotification", "msg_hightech_cancelSearch", science:objectForKey("id"))
end

-- 同步某一个科技的信息
function HighTechController:updateScienceServerData( science )
	if nil == science then
		return
	end

	local scienceid = science:valueForKey("id"):getCString()
	local data = self.data[scienceid]
	if nil ~= data then
		data:updateServerData(science)
	end
end

function HighTechController:endCDSearch( dict )
	if nil == dict then
		return
	end
	
	self:lazyInitXmlData();
	local itemObj = dict:objectForKey("itemObj")
	if nil == itemObj then
		return
	end

	local science = itemObj:objectForKey("science")
	self:updateScienceServerData(science)

	local finished = dict:valueForKey("finished"):boolValue()
	if finished and science then
		local scienceid = science:valueForKey("id"):getCString()
		self:endFinishSearch(scienceid)
	else
		CCSafeNotificationCenter:call("postNotification", "msg_hightech_endCDSearch", science:objectForKey("id"))
	end
end

function HighTechController:endFinishQueue(dict)
	if nil == dict then
		return
	end
	
	self:lazyInitXmlData()
	local data = dictToLuaTable(dict)
	if data.itemObj and data.itemObj.science then
		local scienceid = data.itemObj.science.id
		local scienceData = self.data[scienceid]
		if scienceData then
			scienceData:updateByServerData(data.itemObj.science)
		end
		self:endFinishSearch(scienceid)
	end
end

function HighTechController:isHaveScienceByScienceIdLevel( scienceId, level )
	self:lazyInitXmlData();

	local data = self:getScienceDataById(scienceId)
	if nil == data then
		return false
	end
	if data:getCurLevel() >= level then
		return true
	end
	return false
end

function HighTechController:storageResearchHighTech( scienceId )
	cc.UserDefault:getInstance():setStringForKey("research_hightech_id", tostring(scienceId))
	cc.UserDefault:getInstance():flush()
end

-- 得到新解锁的高科
function HighTechController:getUnlockHighTechIds(  )
	self:lazyInitXmlData();

	local retId
	local retUnlockIds = {}
	local newResearchId = cc.UserDefault:getInstance():getStringForKey("research_hightech_id", "")

	-- 看现有逻辑没有研究Id时，无需后续判断
	if newResearchId == "" then
		return newResearchId, retUnlockIds
	end

	local str = cc.UserDefault:getInstance():getStringForKey("unlock_hightech_ids", "")

	if str ~= "" then
		local t1 = string.split(str, ";")
		local t2 = {}
		for i=1,#t1 do
		 	if t1[i] ~= "" then
		 		t2[ t1[i] ] = true
		 	end
		end 
		for k,v in pairs(self.data) do
			if t2[k] == nil then
				local bIsLocked = v:isLocked()
				if bIsLocked == false then
					retUnlockIds[#retUnlockIds + 1] = k
				end
			end
		end
	end
	-- 刷新一次存盘的解锁科技
	self:updateUnlockHighTechIds()
	return newResearchId, retUnlockIds
end

-- 刷新锁定条件并存档
function HighTechController:updateUnlockHighTechIds()
	self:lazyInitXmlData();
	local str = ""
	local strTbl = {}
	for k,v in pairs(self.data) do
		local bLocked = v:isLocked()
		if bLocked == false then
			table.insert(strTbl, tostring(k))
			table.insert(strTbl, ";")
		end
	end
	if not table.isNilOrEmpty(strTbl) then
		str = table.concat(strTbl)
	end
	cc.UserDefault:getInstance():setStringForKey("unlock_hightech_ids", str)
	cc.UserDefault:getInstance():flush()
end

-- 获取正在升级的高级科技的数据 如果当前没有在研究 就返回nil
function HighTechController:getCurResearchingHighTechData(  )
	self:lazyInitXmlData();
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid < QID_MAX and qinfo then
		local ssid = qinfo:getProperty("itemId")
		local ssdata = self:getScienceDataById(ssid)
		if nil ~= ssdata then
			return ssdata
		end
	end

	return nil
end

--  获取正在研究的科技的进度 如果没有研究 就返回1
function HighTechController:getCurResearchingPro(  )
	self:lazyInitXmlData();
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid < QID_MAX and qinfo then
		local leftTime = qinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		if leftTime < 0 then
			return 1
		end
		local totalTime = qinfo:getProperty("totalTime")
		local pro = 1 - leftTime / totalTime
		pro = math.min(1, pro)
		pro = math.max(0, pro)
		return pro
	end
	return 1
end

function HighTechController:setBookToItem(bookid,itemId )
	local list = self.bookToItem[bookid] 
	if nil== list  then 
		list = {}
	end
	list[#list + 1] = itemId
	self.bookToItem[bookid]  = list
end

-- 获取某本书的研习进度
function HighTechController:getBookPro( bookId )	
	self:lazyInitXmlData();
	bookId = tostring(bookId)
	local totalLevelCnt = 0
	local nowLevelCnt = 0

	local itemList = self.bookToItem[bookId]
	for k = 1,#itemList ,1 do 
		local itemId = itemList[k]
		local v =  self.data[itemId]
		if v ~= nil and v:getIsHide() == false then 
			totalLevelCnt = totalLevelCnt + v:getMaxLv()
			nowLevelCnt = nowLevelCnt + v:getCurLevel()
		end
	end

	if totalLevelCnt == 0 then
		return 0
	end

	local pro = nowLevelCnt / totalLevelCnt
	pro = math.max(0, pro)
	pro = math.min(1, pro)

	return pro
end

function HighTechController:checkAndShowNpcAni(  )
	local newResearchId, unlockIds = self:getUnlockHighTechIds()
	if newResearchId == "" or #unlockIds == 0 then
		return
	end
	self:storageResearchHighTech("")
	local data = self:getScienceDataById(newResearchId)
	if nil == data then
		return
	end
	local finishname = getLang(data:getName())
	local strs = {}

	for i=1,#unlockIds do
		local data = self:getScienceDataById(unlockIds[i])
		if nil == data then
			return
		end
		strs[#strs + 1] = getLang(data:getName())
	end

	-- 146534={0}秘术研习成功，恭喜您已解锁{1}，{2}，{3}秘术！
	-- 146535={0}秘术研习成功，恭喜您已解锁{1}，{2}秘术！
	-- 146536={0}秘术研习成功，恭喜您已解锁{1}秘术！
    
	local showStr = ""
	if #strs >= 3 then
		showStr = getLang("146534", finishname, strs[1], strs[2], strs[3])
	elseif #strs == 2 then
		showStr = getLang("146535", finishname, strs[1], strs[2])
	elseif #strs == 1 then
		showStr = getLang("146536", finishname, strs[1])
	else
	end
	if #strs == 0 then
		return
	end
	require("game.CommonPopup.LuaNpcTalkView")
	local view = LuaNpcTalkView.create({showStr}, LuaNpcTalkType.GuideWoman)
	if view == nil then
		return
	end
	local callback = function (  )
		local curView = PopupViewController:call("getCurrentPopupView")
		if curView ~= nil then
			local className = curView.class.__cname
			if className == "HighTechUpView" then
				PopupViewController:call("removePopupView", curView)
			elseif className == "HighTechBookView" then
				local tdata = self:getScienceDataById(unlockIds[1])
				if nil ~= tdata then
					local HighTechChapterView = Drequire("game.HighTech.HighTechChapterView")
					local chapterview = HighTechChapterView.create(tdata:getBookId())
					PopupViewController:call("addPopupInView", chapterview)
					if nil ~= chapterview then
						chapterview:setViewByChapterId(tdata:getChapterId())
					end
				end
			end
		end

		local HighTechUpView = Drequire("game.HighTech.HighTechUpView")
		PopupViewController:call("addPopupView", HighTechUpView.create(unlockIds[1]))
	end
	view.m_btn:setVisible(true)
	-- 115018=查看
	CCCommonUtilsForLua:call("setButtonTitle", view.m_btn, getLang("115018"))
	view:setButtonCallBack(callback)
	PopupViewController:call("addPopupView", view)
end

function HighTechController:showCachedUpView()
	if nil == self.cachedUpHighTechId then
		return
	end
	local HighTechUpView = Drequire("game.HighTech.HighTechUpView")
	local view = HighTechUpView.create(self.cachedUpHighTechId)
	PopupViewController:call("addPopupView", view)
	self.cachedUpHighTechId = nil
end

-- 单个贤者战力
function HighTechController:getSingleSagaPower(id, level)
	local summary = PowerCtrl:getInstance():getSummary("SingleSaga")
	local power = summary:summaryPower(id, level)
	return power
end