-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 数据模型类
local ForeignCiviTechModel = class("ForeignCiviTechModel")
local ForeignCiviTechCtrIns = require('game.ForeignCiviTech.ForeignCiviTechController').getInstance()
function ForeignCiviTechModel:ctor( itemId )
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

function ForeignCiviTechModel:updateServerData( science )
	if table.isNilOrEmpty(science) then
		return
	end
	self.level = atoi(science.level)
	self.finishTime = atoi(science.endtime) / 1000
	self.finishTime = GlobalDataCtr.changeTime(self.finishTime)
end

function ForeignCiviTechModel:getId(  )
	return self.itemId
end

-- 表示是否还未解锁 －－等级为0  sciencecondition 和 buildingcondition都不满足
function ForeignCiviTechModel:isLocked(  )
	if self:getIsHide() == true then
		return true
	end

	if self.level > 0 then
		return false
	end

	return self:isScienceConditionOK() == false
end

function ForeignCiviTechModel:getCiviType(  )
	if self.m_dataCiviType == nil then
		self.m_dataCiviType = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "civilizationType")
	end
	return self.m_dataCiviType
end

function ForeignCiviTechModel:getCiviName(  )
	if self.m_dataCiviName == nil then
		self.m_dataCiviName = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "civilization_name")
	end
	return self.m_dataCiviName
end

function ForeignCiviTechModel:getCiviIcon(  )
	if self.m_dataCiviIcon == nil then
		self.m_dataCiviIcon = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "civilization_icon")
	end
	return self.m_dataCiviIcon
end

function ForeignCiviTechModel:getChapterIcon(  )
	if self.m_dataChapterIcon == nil then
		self.m_dataChapterIcon = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "chapter_icon")
	end
	return self.m_dataChapterIcon
end

function ForeignCiviTechModel:getChapterId(  )
	if self.m_dataChapterId == nil then
		self.m_dataChapterId = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "chapter")
	end
	return self.m_dataChapterId
end

function ForeignCiviTechModel:getChapterName(  )
	if self.m_dataChapterName == nil then
		self.m_dataChapterName = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "chapter_name")
	end
	return self.m_dataChapterName
end

function ForeignCiviTechModel:getName(  )
	if self.m_dataScienceName == nil then
		self.m_dataScienceName = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "science_name")
	end
	return self.m_dataScienceName
end

function ForeignCiviTechModel:getIconName(  )
	if self.m_dataIconName == nil then
		self.m_dataIconName = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "icon")..".png"
	end
	return self.m_dataIconName
end

function ForeignCiviTechModel:getCurLevel(  )
	return self.level
end

function ForeignCiviTechModel:getMaxLv(  )
	if self.m_dataMaxLv == nil then
		self.m_dataMaxLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "max_lv"))
	end
	return self.m_dataMaxLv
end

function ForeignCiviTechModel:isStudying(  )
	return self.finishTime > getWorldTime()
end

function ForeignCiviTechModel:getIsHide(  )
	if self.m_dataHide == nil then
		self.m_dataHide = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "hide") == "1"
	end
	return self.m_dataHide
end

-- 是否显示new标志
function ForeignCiviTechModel:isShowNew()
	if self.m_dataNewShow == nil then
		self.m_dataNewShow = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "new_show")
	end
	if self.m_dataNewShow == "1" then
		return not self:getIsHide()
	end
	return false
end

function ForeignCiviTechModel:getPosition()
	if self.m_dataPosition == nil then
		local pos = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "position")
		self.m_dataPosition = string.split(pos, ";")
	end

	return self.m_dataPosition
end

-- 获取所在位置的行
function ForeignCiviTechModel:getLine(  )
	local pos = self:getPosition()
	if #pos > 1 and pos[1] ~= "" then
		return tonumber(pos[1])
	end
	return 1
end

-- 获取所在位置的列
function ForeignCiviTechModel:getRow(  )
	local pos = self:getPosition()
	if #pos > 1 and pos[2] ~= "" then
		return tonumber(pos[2])
	end
	return 1
end

function ForeignCiviTechModel:getRelatedIds()
	if self.m_dataRelatedIds == nil then
		local ids = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base",self.itemId, "relation")
		if ids == "" then
			self.m_dataRelatedIds = {}
		else
			self.m_dataRelatedIds = string.split(ids, ";")
		end
	end

	return self.m_dataRelatedIds
end

function ForeignCiviTechModel:isAllConditionOK(  )
	return self:isBuildingConditionOK() and self:isScienceConditionOK() and self:isResourceConditionOK() and self:isGoodsConditionOK()
end

function ForeignCiviTechModel:isBuildingConditionOK(  )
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

function ForeignCiviTechModel:isScienceConditionOK(  )
	local condition = self:getUpScienceCondition()

	for k,v in pairs(condition) do
		local data = ForeignCiviTechCtrIns:getScienceDataById(k)
		if nil == data then
			return false
		end
		if data:getCurLevel() < v then
			return false
		end
	end

	return true
end

function ForeignCiviTechModel:isResourceConditionOK(  )
	local condition = self:getUpResourceCondition()

	for k,v in pairs(condition) do
		if CCCommonUtilsForLua:call("isEnoughResourceByType", k, v) == false then
			return false
		end
	end

	return true
end

function ForeignCiviTechModel:isGoodsConditionOK(  )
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
function ForeignCiviTechModel:getUpBuildingCondition(  )
	local refIdx = self:getCurDetailId()

	local ret = {}
	local retStarPro = {}

	local building_condition = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "building_condition")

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

function ForeignCiviTechModel:getCurDetailId(  )
	return self:getDetailIdByLevel(self:getCurLevel())
end

function ForeignCiviTechModel:getCurDetailInfo()
	local refIdx = self:getCurDetailId()
	if self.lvDetailInfo == nil or self.lvDetailInfo.refIdx ~= refIdx then
		self.lvDetailInfo = {}
		self.lvDetailInfo.refIdx = refIdx
		local science_condition = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "science_condition")
		local t = string.split(science_condition, "|")
		local ret = {}
		for i,v in ipairs(t) do
			local tt = string.split(v, ";")
			if #tt > 1 then
				ret[tt[1]] = tonumber(tt[2])
			end
		end
		self.lvDetailInfo.science_condition = ret
		
		self.lvDetailInfo.wood = tonumber(CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "wood")) or 0
		self.lvDetailInfo.food = tonumber(CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "food")) or 0
		self.lvDetailInfo.iron = tonumber(CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "iron")) or 0
		self.lvDetailInfo.stone = tonumber(CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "stone")) or 0
	end

	return self.lvDetailInfo
end

-- 参数是科技id  如果此id是我的前置科技且此id不满足我的前置科技条件  那么就返回false  其余情况一律返回true
function ForeignCiviTechModel:isThisScienceOk( scienceId )
	local condition = self:getUpScienceCondition()
	if condition[scienceId] == nil then
		return true
	end

	local data = ForeignCiviTechCtrIns:getScienceDataById(scienceId)
	if nil == data then
		return true
	end

	if data:getCurLevel() >= condition[scienceId] then
		return true
	end

	return false
end

function ForeignCiviTechModel:getUpScienceCondition(  )
	local tbl = self:getCurDetailInfo()
	return tbl.science_condition
end

-- 消耗减少固定值
function ForeignCiviTechModel:getUpResMinusEffectByType(resType)
	return 0
end

-- 不消耗资源，使用1次失效
function ForeignCiviTechModel:getUpResFreeEffectByNum( resType )
	return 0
end

-- 消耗百分比
function ForeignCiviTechModel:getUpResReduceEffectByType(resType)
	return 1
end

function ForeignCiviTechModel:getUpResourceCondition(  )
	local ret = {}

	local refInfo = self:getCurDetailInfo()
	local woodNum = refInfo.wood
	if woodNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Wood) > 0 then 
			ret[WorldResourceType.Wood] = 0
		else
			local minus = self:getUpResMinusEffectByType(WorldResourceType.Wood)
			local reduce = self:getUpResReduceEffectByType(WorldResourceType.Wood)
			ret[WorldResourceType.Wood] = math.max(0, math.floor((woodNum - minus) * reduce))
		end
	end

	local foodNum = refInfo.food
	if foodNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Food) > 0 then 
			ret[WorldResourceType.Food] = 0
		else
			local minus = self:getUpResMinusEffectByType(WorldResourceType.Food)
			local reduce = self:getUpResReduceEffectByType(WorldResourceType.Food)
			ret[WorldResourceType.Food] = math.max(0, math.floor((foodNum - minus) * reduce))
		end
	end

	local ironNum = refInfo.iron
	if ironNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Iron) > 0 then 
			ret[WorldResourceType.Iron] = 0
		else
			local minus = self:getUpResMinusEffectByType(WorldResourceType.Iron)
			local reduce = self:getUpResReduceEffectByType(WorldResourceType.Iron)
			ret[WorldResourceType.Iron] = math.max(0, math.floor((ironNum - minus) * reduce))
		end
	end

	local stoneNum = refInfo.stone
	if stoneNum > 1 then
		if self:getUpResFreeEffectByNum(WorldResourceType.Stone) > 0 then 
			ret[WorldResourceType.Stone] = 0
		else
			local minus = self:getUpResMinusEffectByType(WorldResourceType.Stone)
			local reduce = self:getUpResReduceEffectByType(WorldResourceType.Stone)
			ret[WorldResourceType.Stone] = math.max(0, math.floor((stoneNum - minus) * reduce))
		end
	end
	
	return ret
end

-- 道具条件
function ForeignCiviTechModel:getUpGoodsCondition(  )
	local refIdx = self:getCurDetailId()

	local ret = {}

	local item = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "item")
	local t = string.split(item, "|")
	for i,v in ipairs(t) do
		local tt = string.split(v, ";")
		if #tt > 1 then
			tt[1] = tonumber(tt[1])
			tt[2] = tonumber(tt[2])
			if tt[2] > 0 then
				ret[ tt[1] ] = tt[2]
			end
		end
	end

	return ret
end

function ForeignCiviTechModel:getDetailIdByLevel( level )
	if level < 0 or level >= self:getMaxLv() then
		return ""
	end

	local ret = self.lvDetailReference[level]
	if nil == ret then
		return ""
	end

	return ret
end

function ForeignCiviTechModel:getNextPowerBuff(  )
	local nextLevel = self:getCurLevel() + 1
	if nextLevel > self:getMaxLv() then
		return 0
	end
	local refIdx = self.lvDetailReference[nextLevel]
	local str = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "power")
	return atoi(str)
end

function ForeignCiviTechModel:getCurPowerBuff(  )
	local curLevel = self:getCurLevel()
	local refIdx = self.lvDetailReference[curLevel]
	local str = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "power")
	return atoi(str)
end

-- 作用号生效后研究时间
function ForeignCiviTechModel:getResearchTime(  )
	local baseTime = self:getBaseResearchTime()
	return baseTime
end

function ForeignCiviTechModel:getBaseResearchTime(  )
	local refIdx = self:getCurDetailId()
	local ret = 0
	local str = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", refIdx, "time_research")
	if str ~= "" then
		ret = tonumber(str)
	end
	return ret
end

function ForeignCiviTechModel:isHighestLv(  )
	return self.level >= self:getMaxLv()
end

function ForeignCiviTechModel:getDesCription(  )
	return CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_base", self.itemId, "description")
end

-- 根据等级显示作用值
function ForeignCiviTechModel:getBuffParaStrByLevel( level )
	local eff = self:getEffectNumValueByLv(level)
	local value = 0
	local formatEffId = 0
	for k,v in pairs(eff) do
		formatEffId = k
		value = v
	end
	local ret = DataController.LuaEffectController:getEffectFormatStr(formatEffId, value)
	return ret
end

-- 根据等级获取科技的作用号和作用值
function ForeignCiviTechModel:getEffectNumValueByLv( level )
	local ret = {}

	if level <= 0 or level > self:getMaxLv() then
		return ret
	end

	local refIdx = self.lvDetailReference[level]
	if nil == refIdx then
		return ret
	end

	local effects = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up",tostring(refIdx), "effect")
	local t1 = string.split(effects, ";")
	local values = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up",tostring(refIdx), "value")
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

-- 从0开始秒科技所花费的金币数量 包括队列的时间 和 买的资源的价值
function ForeignCiviTechModel:getInstanteGold(  )
	local researchTime = self:getResearchTime()

	-- 立即研究的金币数量 ＝ 时间换算成的金币数量 ＋ 却少的资源的数量
	local gold_time = CCCommonUtilsForLua:call("getGoldByTime", researchTime)
	local gold_resource = self:getCDResourceGold()
	local gold = gold_time + gold_resource

	return gold
end

-- 获取原价
function ForeignCiviTechModel:getOriginGold(  )
	local researchTime = self:getResearchTime()

	-- 金币数量 ＝ 时间换算成的金币数量 ＋ 少的资源的数量
	local gold_time = CCCommonUtilsForLua:call("getMGoldByTime", researchTime)
	local gold_resource = self:getCDResourceGold()
	local gold = gold_time + gold_resource

	return gold
end

function ForeignCiviTechModel:getCDResourceGold( cityType )
	local condition = self:getUpResourceCondition()
	local gold_resource = 0
	for k,v in pairs(condition) do
		if cityType and tonumber(cityType) == 1 then
			local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 5632)
			if  fix > 0 then
				local needNum = v
				local checkNum = math.max(0, needNum*(1-fix/100))
				v = math.floor(checkNum)
			end
		end
		local lack = v - CCCommonUtilsForLua:call("getCurResourceByType", k)
		local curNum = CCCommonUtilsForLua:call("getCurResourceByType", k)
		if lack > 0 then
			gold_resource = gold_resource + CCCommonUtilsForLua:call("getResGlodByType", k, lack)
		end
	end
	return gold_resource
end

return ForeignCiviTechModel