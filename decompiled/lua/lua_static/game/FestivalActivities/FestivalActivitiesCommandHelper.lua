local FestivalActivitiesCommandHelper = class("FestivalActivitiesCommandHelper")

local actTypeToCtlMap = {
	[1]= function() return require("game.FestivalActivities.FestivalActivitiesShareController").getInstance() end,
	[4]= function() return require("game.FestivalActivities.FestivalActivitiesLotteryController").getInstance() end,
	[5]= function() return require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance() end,
    [6]= function() return require("game.FestivalActivities.FestivalActivitiesRankRwdsCtlr").getInstance() end,
	[7]= function() return require("game.FestivalActivities.FestivalActivitiesVisitController").getInstance() end,
	[8]= function() return require("game.FestivalActivities.FestivalActivitiesDonateController").getInstance() end,
	[9]= function() return require("game.FestivalActivities.FestivalActivitiesLuckyDogsController").getInstance() end,
	[10] = function() return require("game.FestivalActivities.FestivalActivitiesDragonGoldController").getInstance() end,
	[11] = function() return require("game.FestivalActivities.FestivalActivitiesDragonCaveController").getInstance() end,
	[12] = function() return require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance() end,
	[13] = function() return require("game.FestivalActivities.FestivalActivitiesBankController").getInstance() end,
	[14] = function() return require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance() end,
	[15] = function() return require("game.FestivalActivities.FestivalActivitiesBattlePassController").getInstance() end,
	[16] = function() return require("game.FestivalActivities.FestivalActivitiesWomensDayRoseController").getInstance() end,
	[17] = function() return require("game.FestivalActivities.FestivalActivitiesKillMonsterController").getInstance() end,
	[18] = function() return require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance() end,
	[20] = function() return require("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerController").getInstance() end,
	[22] = function() return require("game.FestivalActivities.FestivalActivitiesDonateController").getInstance() end,
	[25] = function() return require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance() end,
	[26] = function() return require("game.FestivalActivities.FestivalActivitiesBossGodzilaController").getInstance() end,
	[27] = function() return require("game.FestivalActivities.Favorability.FavorabilityController").getInstance() end,
	[29] = function() return require("game.FestivalActivities.FestivalActKingdomTransController").getInstance() end,
    [30] = function() return require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance() end,
    [31] = function() return require("game.FestivalActivities.FestivalActivitiesWishController").getInstance() end,
    [32] = function() return require("game.FestivalActivities.FestivalActivitiesFiveAnniversaryBlessController").getInstance() end,
    [36] = function() return require("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainCtr").getInstance() end,
    [37] = function() return require("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNodeCtr").getInstance() end,
    [38] = function() return require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance() end,

    [40] = function() return require("game.FestivalActivities.FestivalActRedPacketCtr").getInstance() end,
    [41] = function() return require("game.FestivalActivities.FestivalActivitiesBanquetController").getInstance() end,
    [42] = function() return require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance() end,
	[45] = function() return require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance() end,
	[46] = function() return require("game.FestivalActivities.luckyDraw.FestivalLuckyDrawController").getInstance() end,
	[48] = function() return require("game.FestivalActivities.FestivalActHeroComeNodeCtr").getInstance() end,
	[49] = function() return require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance() end,
    [52] = function() return require("game.FestivalActivities.FestivalActScoreProgressCtr").getInstance() end,
    [53] = function() return require("game.FestivalActivities.FestivalActBellNodeCtr").getInstance() end,
    [54] = function() return require("game.FestivalActivities.FestivalActWorldCupCtr").getInstance() end,
    [55] = function() return require("game.FestivalActivities.FestivalActVisiteSiteCtr").getInstance() end,
    [56] = function() return require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance() end,
    [57] = function() return require("game.FestivalActivities.FestivalActivitiesCallTreasureCtr").getInstance() end,
    [58] = function() return require("game.FestivalActivities.FestivalActivitiesFoXiaoBattleCtr").getInstance() end,
	[59] = function() return require("game.FestivalActivities.FestivalActEasterEggsCtr").getInstance() end,
	[61] = function() return require("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceControllerNew").getInstance() end,
	[62] = function() return require("game.FestivalActivities.FestivalActivitiesRomanceInSkyCtr").getInstance() end,
	[64] = function() return require("game.FestivalActivities.SixAnniversary.FestivalActPuzzleCtr").getInstance() end,

}

local FestivalActivitiesData = class("FestivalActivitiesData", LuaCommandBase)
function FestivalActivitiesData.create(activityId, control)
	local ret = FestivalActivitiesData.new()
	ret.m_control = control
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	local activityType = festivalCtl:getActivityTypeById(tbl.infoDic.activityId)
	local activityCtl = self.m_control
	if not activityCtl then
		activityCtl = FestivalActivitiesCommandHelper:getActivityControllerByType(activityType)
	end
	if activityCtl and activityCtl.parseData then
		activityCtl:parseData(tbl, params)
	end
end

--登录游戏请求开启的活动数据列表
local FestivalActivitiesListData = class("FestivalActivitiesListData", LuaCommandBase)
function FestivalActivitiesListData.create()
	local ret = FestivalActivitiesListData.new()
	ret:initWithName("festivalview.data_list")
	return ret
end

function FestivalActivitiesListData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	
	-- dump(tbl, "FestivalActivitiesListData")
	for activityId, data in pairs(tbl or {}) do	
		local para = params:objectForKey(activityId)
		local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
		local activityType = festivalCtl:getActivityTypeById(activityId)
		local activityCtl = FestivalActivitiesCommandHelper:getActivityControllerByType(activityType)
		if para and activityCtl and activityCtl.parseData then
			--客户端发的协议会有infoDic parseData会用到 模拟一下
			data.infoDic = { ["activityId"] = activityId }
			activityCtl:parseData(data, para)
		end
	end
end

function FestivalActivitiesCommandHelper:getActivityControllerByType(activityType)
	local activityCtlFunc = actTypeToCtlMap[tonumber(activityType)]
	local activityCtl = activityCtlFunc and activityCtlFunc()
	return activityCtl
end

function FestivalActivitiesCommandHelper:reqData(activityId, control)
	local cmd = FestivalActivitiesData.create(tostring(activityId), control)
	cmd:send()
end

function FestivalActivitiesCommandHelper:reqOpenFestivalData()
	local cmd = FestivalActivitiesListData.create()
	cmd:send()
end

return FestivalActivitiesCommandHelper
