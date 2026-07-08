-- AllianceLegendManager = AllianceLegendManager or {}

AllianceLegendManager = class("AllianceLegendManager")

function AllianceLegendManager:ctor( )
   	self.isViewOpen = false
end

function AllianceLegendManager:dtor(  )
    
end

local _instance = nil 

function AllianceLegendManager.getInstance(  )
    if nil == _instance then
        _instance = AllianceLegendManager.new()
    end
    return _instance
end

function AllianceLegendManager.purge(  )
    if nil ~= _instance then
        _instance:dtor()
    end
    _instance = nil
end

function AllianceLegendManager:initQuestXmlData(  )
	self.m_questXmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_quest")
	self.m_rewardXmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_reward")
end

function AllianceLegendManager:getAllianceLevel( curScore ) -- 根据当前分数获得联盟等级
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_reward")
	-- dump( xmlData,"getAllianceLevel alliance_legend_reward")
	local level = 0
	for k,v in pairs(xmlData) do
		MyPrint("12432432", k, v.score_limit, v.level, curScore, level)
		if tonumber(v.score_limit) <= curScore and tonumber(v.level) > level then 
			level = tonumber(v.level)
		end
	end
	return level
end

function AllianceLegendManager:getQuestListData( )
	local cmd = Drequire("game.command.AllianceLegendListCmd"):create()
	cmd:send()
end

function AllianceLegendManager:getConfigMaxLevel(  ) -- 获得策划配置的最高等级
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_reward")
	local count = 0
	for k, v in pairs(xmlData) do
		count = count + 1
	end
	return count
end

function AllianceLegendManager:getScoreLimit(level) -- 获得当前联盟等级的分数上限
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_reward")
	local scoreLimit = 0
	for k, v in pairs(xmlData) do
		if tonumber(v.level) == level+1 then 
			scoreLimit = v.score_limit
		end
	end
	return scoreLimit
end

function AllianceLegendManager:initConfigData(dict)
	local params = dict:objectForKey("alliance_legend")
	if params then 
		local data = dictToLuaTable(params)
		if data.k5 then 
	        self.m_questRefreshTime = tonumber(data.k5)
	    end
	    if data.k7 then 
	    	self.m_globalRewardListStr = data.k7
	    end
	end
	params = dict:objectForKey("alliance_legend_condition")
	if params then 
		local data = dictToLuaTable(params)
		if data.k1 then 
			self.m_allianceLegendAlliLimit = tonumber(data.k1)
		end
		if data.k2 then 
			self.m_allianceLegendMemberLimit = tonumber(data.k2)
		end
	end
end

function AllianceLegendManager:getQuestRefreshTime()
	if self.m_questRefreshTime then 
		return self.m_questRefreshTime
	else
		MyPrint("error in AllianceLegendManager:getQuestRefreshTime")
		return 0 
	end
end

function AllianceLegendManager:getAllianceLegendMemberLimit(  )
	if self.m_allianceLegendMemberLimit then 
		return self.m_allianceLegendMemberLimit
	else
		MyPrint("error in AllianceLegendManager:getAllianceLegendMemberLimit")
		return 0 
	end
end

function AllianceLegendManager:getAllianceLegendAlliLimit(  )
	if self.m_allianceLegendAlliLimit then 
		return self.m_allianceLegendAlliLimit
	else
		MyPrint("error in AllianceLegendManager:getAllianceLegendAlliLimit")
		return 0
	end
end

function AllianceLegendManager:getAllianceGetQuestNum(level)
	local level = 1 -- 联赛功能未开发，默认等级全部为1
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_league")
	local num = 1
	for k, v in pairs(xmlData) do
		if tonumber(v.level) == level and v.get_num then 
			num = tonumber(v.get_num)
		end
	end
	return num
end

function AllianceLegendManager:getCanBuyChanceTimes( level, num ) -- 获得还可购买的领取任务次数
	local level = 1 -- 联赛功能未开发，默认等级全部为1
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_league")
	local ret = 0
	for k, v in pairs(xmlData) do
		if tonumber(v.level) == level and v.extra_cost then 
			local tmp = string.split(v.extra_cost, ";")
			ret = #tmp - num
			if ret >= 0 then
				return ret
			end
		end
	end
	MyPrint("error in AllianceLegendManager:getCanBuyChanceTimes")
	return 0
end

function AllianceLegendManager:getBuyChanceGold( level, num ) -- 获得本次购买所需金币
	local level = 1 -- 联赛功能未开发，默认等级全部为1
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_league")
	for k, v in pairs(xmlData) do
		if tonumber(v.level) == level and v.extra_cost then 
			local tmp = string.split(v.extra_cost, ";")
			if tmp[num+1] then
				return tonumber(tmp[num+1])
			end
		end
	end
	MyPrint("error in AllianceLegendManager:getBuyChanceGold")
	return 0
end

function AllianceLegendManager:getGlobalRewardList() -- 获得全服排行榜奖励信息
	MyPrint(" AllianceLegendManager:getGlobalRewardList", self.m_globalRewardListStr)
	if self.m_globalRewardListStr then 
		local globalRewardList = {}
		local ret = {}
		globalRewardList = string.split(self.m_globalRewardListStr, "|")
		for k, v in pairs(globalRewardList) do
			local tmp = string.split(v, ";")
			if #tmp == 2 then
				ret[#ret+1] = {
					rankStr = tmp[1],
					rewardId = tmp[2],
				}
				-- ret[tonumber(tmp[1])] = tmp[2]
			end
		end
		return ret
	else
		MyPrint("error in AllianceLegendManager:getGlobalRewardList. no global reward data")
		return nil
	end
end

function AllianceLegendManager:getRewardStepList(  ) -- 获得积分档位奖励
	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_reward")
	local ret = {}
	for k,v in pairs(xmlData) do 
		ret[#ret+1] = v
	end
	function sortById( a,b )
        return tonumber(a.score_limit) < tonumber(b.score_limit)
    end
    table.sort(ret, sortById)
	return ret
end



-- function AllianceLegendManager:getRewardList(  )
-- 	local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_legend_reward")
-- 	local ret = {}
	
-- end
