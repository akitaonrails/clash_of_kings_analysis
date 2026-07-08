
CCCommonUtilsForLua = CCCommonUtilsForLua or {}

-- 杀人
local function isFortressKillStage(  )
    -- MyPrint("isFortressKillStage")
    local obj = ActivityController:call("getActObj", "57155")
    if nil == obj then
        return false
    end
    local stage = FortressController.getInstance():getCurStage()
    return stage == 8
end

-- 采集
local function isFortressResStage( )
    -- MyPrint("isFortressResStage")
    local obj = ActivityController:call("getActObj", "57155")
    if nil == obj then
        return false
    end
    local stage = FortressController.getInstance():getCurStage()
    return stage == 3
end

-- 杀怪
local function isFortressMonsterStage( )
    -- MyPrint("isFortressMonsterStage")
    local obj = ActivityController:call("getActObj", "57155")
    if nil == obj then
        return false
    end
    local stage = FortressController.getInstance():getCurStage()
    return stage == 4
end

-- 科研
local function isFortressScienceStage( )
    -- MyPrint("isFortressScienceStage")
    local obj = ActivityController:call("getActObj", "57155")
    if nil == obj then
        return false
    end
    local stage = FortressController.getInstance():getCurStage()
    return stage == 6
end

-- 造兵
local function isFortressSoldierStage( )
    -- MyPrint("isFortressSoldierStage")
    local obj = ActivityController:call("getActObj", "57155")
    if nil == obj then
        return false
    end
    local stage = FortressController.getInstance():getCurStage()
    return stage == 7
end

-- 远征全阶段
local function isFortressActiveStage(  )
    -- MyPrint("isFortressActiveStage")
    local obj = ActivityController:call("getActObj", "57155")
    if nil == obj then
        return false
    end
    local stage = FortressController.getInstance():getCurStage()
    return stage >= 3 and stage <= 8
end

-- 在远征本国
local function isFortressSelfCountry(  )
    -- MyPrint("isFortressSelfCountry")
    return FortressController.getInstance():getMyOwnServerId() == GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
end

-- 在远征敌国
local function isFortressEnemyCountry(  )
    -- MyPrint("isFortressEnemyCountry")
	local myId = FortressController.getInstance():getMyOwnServerId()--原服id
    return myId ~= GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
end

-- 在矿脉
local function isInNeutralLandServer(  )
	-- local serverType = GlobalData:call("shared"):getProperty("serverType")
   	-- return serverType == ServerType.SERVER_NEUTRAL_LAND or serverType == ServerType.SERVER_NEUTRAL_LAND_TEST
	return PlayerInfoController:getServerType() == ServerType.SERVER_NEUTRAL_LAND
end

-- 在巨龙
local function isInDragonBattleServer()
	return PlayerInfoController:getServerType() == ServerType.SERVER_DRAGON_BATTLE
		or PlayerInfoController:getServerType() == ServerType.SERVER_DRAGON_BATTLE_GLOBAL
		or PlayerInfoController:getServerType() == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR
end

-- 在远古
local function isInBattleFieldServer()
	return PlayerInfoController:getServerType() == ServerType.SERVER_BATTLE_FIELD
end

local function isInBattleNightServer()
	return PlayerInfoController:getServerType() == ServerType.SERVER_NIGHT_ARENA 
		or PlayerInfoController:getServerType() == ServerType.SERVER_NIGHT_ARENA_TEST
end

-- 不在海域kvk服
local function isInSeaWarServer()
	return PlayerInfoController:getServerType() == ServerType.SERVER_SEA_WAR_KING 
	or PlayerInfoController:getServerType() == ServerType.SERVER_SEA_WAR 
end

local function isInFactionFightingState()
	local FactionIns = require("game.NewWorld.FactionController").getInstance()
	local curFactionState = FactionIns:getFactionState()
	return curFactionState == FACTION_STATE.FIGHTING_STATE
end

-- 特殊作用号的生效条件
local spe_eff_num_condition = 
{
	[894] = function (  )
		return isFortressResStage() and isFortressSelfCountry()
	end,
	[895] = function (  )
		return isFortressResStage() and isFortressSelfCountry()
	end,
	[896] = function (  )
		return isFortressSoldierStage() and isFortressSelfCountry()
	end,
	[897] = function (  )
		return isFortressSoldierStage() and isFortressSelfCountry()
	end,
	[898] = function (  )
		return isFortressScienceStage() and isFortressSelfCountry()
	end,
	[899] = function (  )
		return isFortressScienceStage() and isFortressSelfCountry()
	end,
	[900] = function (  )
		return isFortressMonsterStage() and isFortressSelfCountry()
	end,
	[901] = function (  )
		return isFortressKillStage() and isFortressSelfCountry()
	end,
	[902] = function (  )
		return isFortressKillStage() and isFortressEnemyCountry()
	end,
	[903] = function (  )
		return isFortressKillStage() and isFortressSelfCountry()
	end,
	[904] = function (  )
		return isFortressKillStage() and isFortressEnemyCountry()
	end,
	[905] = function (  )
		return isFortressKillStage() and isFortressSelfCountry()
	end,
	[906] = function (  )
		return isFortressKillStage() and isFortressEnemyCountry()
	end,
	[907] = isFortressKillStage,
	[908] = isFortressKillStage,
	[909] = function (  )
		return isFortressKillStage() and isFortressSelfCountry()
	end,
	[910] = function (  )
		return isFortressKillStage() and isFortressEnemyCountry()
	end,
	[911] = isFortressKillStage,
	[912] = function (  )
		return isFortressKillStage() and isFortressSelfCountry()
	end,
	[913] = function (  )
		return isFortressKillStage() and isFortressEnemyCountry()
	end,
	[914] = isFortressKillStage,
	[915] = isFortressKillStage,
	[2091] = isInNeutralLandServer,

	-- 军衔技能 王国远征出兵上限增加
	[2600] = function (  )
		return isFortressKillStage() and (isFortressEnemyCountry() or isFortressSelfCountry())
	end,
	-- 军衔巨龙出兵上限增加
	[2601] = isInDragonBattleServer,
	-- 军衔远古出兵上限增加
	[2602] = isInBattleNightServer,
	-- 军衔技能  王国远征行军速度增加百分比
	[2603] = function (  )
		return isFortressKillStage() and (isFortressEnemyCountry() or isFortressSelfCountry())
	end,
	-- 军衔矿脉出征速度增加
	[2604] = isInNeutralLandServer,
	-- 军衔技能  远征伤兵营上限增加
	[2605] = function (  )
		local result = isFortressKillStage() and (isFortressEnemyCountry() or isFortressSelfCountry())
		return result
	end,
	-- 军衔技能  矿脉伤兵营上限增加
	[2606] = isInNeutralLandServer,

	[5490] = function (  )
		return isInSeaWarServer()
	end,
	[5491] = function (  )
		return isInSeaWarServer()
	end,
	[5492] = function (  )
		return isInSeaWarServer()
	end,
	[5493] = function (  )
		return isInSeaWarServer()
	end,
	--纷争战场特殊作用号
	[6695] = isInFactionFightingState,
	[6696] = isInFactionFightingState,
	[6697] = isInFactionFightingState,
	[6698] = isInFactionFightingState,
	[6699] = isInFactionFightingState,
	[6700] = isInFactionFightingState,
	[6701] = isInFactionFightingState,
	[6702] = isInFactionFightingState,
	[6703] = isInFactionFightingState,
	[6704] = isInFactionFightingState,
	[6705] = isInFactionFightingState,
	[6706] = isInFactionFightingState,
	[6707] = isInFactionFightingState,
	[6708] = isInFactionFightingState,
	[6709] = isInFactionFightingState,
	[6710] = isInFactionFightingState,
	[6711] = isInFactionFightingState,
	[6712] = isInFactionFightingState,
	[6713] = isInFactionFightingState,
	[6714] = isInFactionFightingState,
	[6715] = isInFactionFightingState,
	[6716] = isInFactionFightingState,
	[6717] = isInFactionFightingState,
	[6718] = isInFactionFightingState,
	[6719] = isInFactionFightingState,
	[6720] = isInFactionFightingState,
	[6721] = isInFactionFightingState,
	[6722] = isInFactionFightingState,
	[6723] = isInFactionFightingState,
	[6724] = isInFactionFightingState,

	[6733] = isInFactionFightingState,
	[6734] = isInFactionFightingState,
	[6735] = isInFactionFightingState,
	[6736] = isInFactionFightingState,
	[6737] = isInFactionFightingState,
	[6738] = isInFactionFightingState,
	[6739] = isInFactionFightingState,
	[6740] = isInFactionFightingState,
	[6741] = isInFactionFightingState,
	[6742] = isInFactionFightingState,
	[6743] = isInFactionFightingState,
	[6744] = isInFactionFightingState,
	[6745] = isInFactionFightingState,
	[6746] = isInFactionFightingState,
	[6747] = isInFactionFightingState,
	[6748] = isInFactionFightingState,
	[6749] = isInFactionFightingState,
	[6750] = isInFactionFightingState,
}

function CCCommonUtilsForLua.isSpeEffNumConditionOk( num )
	-- MyPrint("CCCommonUtilsForLua.isSpeEffNumConditionOk ", num)
	if nil == num then
		return false
	end

	local fun = spe_eff_num_condition[num]
	return fun ~= nil and fun() == true
end

-- 全部的特殊num
function CCCommonUtilsForLua.fixFuncCorrelationEffNum(  )
    -- MyPrint("CCCommonUtilsForLua.fixFuncCorrelationEffNum")
    local allnum = {}
    --[[
    local t = CCCommonUtilsForLua:getGroupByKey("effect_requirement")
    for k,v in pairs(t) do
        allnum[#allnum + 1] = tonumber(v.effect)
    end]]
    for k,v in pairs(spe_eff_num_condition) do
    	allnum[#allnum + 1] = k
    end
    GlobalData:call("shared"):setProperty("allFunCorrelationEffNum", allnum)
end
