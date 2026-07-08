--[[ 
    巨龙热身赛：
        战场服为巨龙服，serverType=3
        global isDragonWarmUp为true
 ]]

local DragonWarmUpManager = class("DragonWarmUpManager")
--主状态
DragonWarmStage = {    
    None = 0, --未开启阶段
    SignUp = 1, --报名阶段
    Apply = 2, --匹配阶段（开始匹配）    
    Battle = 3, --战斗阶段
    Finish = 4, --比赛结束（退出战场）
    Sleep = 6, --休息阶段
}

--子状态
DragonWarmSubStage = {
    None = 0, 
    PreApply = 1, --准备阶段（报名后，匹配前）
    ApplySuc = 2, --匹配完成（匹配到对手）
    PreBattle = 3,--进入战场（不能出征）
    StartBattle = 4, --开始出征
}

local DragonWarmUpCommandCtl = Drequire("game.dragonWarmUpBattle.DragonWarmUpCommand")

--热身赛信息
local warmUpInfo = nil
--出战管理信息
local managerInfo = nil
--报名时间信息
local warmUpSignInfo = nil
--匹配信息
local matchInfo = nil
--是否打开赛程界面
local dragonMarchOpenFlag = true

--进入战场后限制
local battleLimitInfo = nil

local __instance = nil
function DragonWarmUpManager.getInstance(  )
	if nil == __instance then
		__instance = DragonWarmUpManager.new()
	end
	return __instance	
end

--判断是否在热身赛战场（SERVER_DRAGON_BATTLE,...）
function DragonWarmUpManager:isDragonGlobalServer()
	-- local serverType = GlobalData:call("shared"):getProperty("serverType")
	-- MyPrint("isDragonGlobalServer", serverType == ServerType.SERVER_DRAGON_BATTLE)
	-- return serverType == ServerType.SERVER_DRAGON_BATTLE
end

--请求热身赛活动数据
function DragonWarmUpManager:requestActivityData(open)
	-- open = open or false
	-- dragonMarchOpenFlag = open

	if true then --CCCommonUtilsForLua:isFunOpenByKey("wag_switch") 
		-- body
		--请求比赛数据
		DragonWarmUpCommandCtl:reqWarmUpInfo()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
	end
end

--打开巨龙热身赛界面
function DragonWarmUpManager:openDragonWarmUpView()
	-- if warmUpInfo.mainStage == DRAGON_WARMUP_SIGNUP_STAGE or warmUpInfo.mainStage == DRAGON_WARMUP_GROUP_STAGE  or warmUpInfo.seasonOver then
	-- 	local view = Drequire("game.dragonWorldCup.DragonWorldCupView"):create()
	-- 	PopupViewController:call("addPopupInView", view)
	-- elseif warmUpInfo.mainStage == DRAGON_WARMUP_KNOCK_STAGE and warmUpInfo.extra_knock_out then
	-- 	local lua_path = "game.dragonWorldCup.DragonWorldCupExtraKnockView"
	-- 	package.loaded[lua_path] = nil
	-- 	local view = require(lua_path):create()
	-- 	PopupViewController:call("addPopupInView", view)
	-- elseif warmUpInfo.mainStage == DRAGON_WARMUP_KNOCK_STAGE then
	-- 	local view = require("game.dragonWorldCup.DragonWorldCupAgainstView"):create()
	-- 	PopupViewController:call("addPopupInView", view)
	-- elseif warmUpInfo.mainStage == DRAGON_WARMUP_PLAYOFF_STAGE then
	-- 	local view = require("game.dragonWorldCup.DragonWorldCupPlayOffView"):create()
	-- 	PopupViewController:call("addPopupInView", view)
	-- end
end

--请求报名信息
function DragonWarmUpManager:reqSignUpInfo()
	DragonWarmUpCommandCtl:reqSignUpInfo()
end
--解析协议返回的报名时间信息
function DragonWarmUpManager:parseSignUpInfo(tbl)
	warmUpSignInfo = {}
	warmUpSignInfo.rooms = tbl.rooms or {}
	warmUpSignInfo.fightBeginTime = (tonumber(tbl.fightBeginTime) or 0)/1000
	warmUpSignInfo.mainStage = tonumber(tbl.state) or 0
	warmUpSignInfo.applyState = (tbl.teamApplyState and tbl.teamApplyState ~= "0")
	warmUpSignInfo.index = tonumber(tbl.index) or -1
	CCSafeNotificationCenter:postNotification("msg.DragonWarmUpTimeView.getDataBack")
end

function DragonWarmUpManager:getWarmUpSignInfo()
	return warmUpSignInfo
end

--报名提交
function DragonWarmUpManager:sendSignUpCmd(index)
	if nil == index or index < 0 then
		return
	end
	DragonWarmUpCommandCtl:sendSignUpCmd(index)
end

--报名成功
function DragonWarmUpManager:applySuccess(index)
	--热身赛主状态
	warmUpInfo.subStage = DragonWarmSubStage.PreApply
	--报名成功
	warmUpInfo.applyState = true
	warmUpSignInfo.applyState = true
	for k,v in pairs(warmUpSignInfo.rooms or {}) do
		if tonumber(v.index) == index then
			v.state = "1"
		end
	end
	CCSafeNotificationCenter:postNotification("msg.DragonWarmUpTimeView.getDataBack")
end

--[[ 
    getInfo
  报名阶段
  applyEndTime(long)    报名结束时间
  teamApplyState(int)   是否报名（0没有1报了）
  battleBeginTime(long)  报名联盟才会发，比赛开始时间（真正的，算过第几个时段的）
  匹配阶段
  matchEndTime 匹配结束时间(没有报名)
  teamApplyState(int)    联盟是否报名（0没有1报了）
  bye(int)        内容是1，表示轮空了（报名轮空才有）
  enemy(obj)        对手信息（里面好多东西，你可以先照着原来返回的写，不明白了直接问我，报名没轮空才有）
  battleBeginTime(long)  比赛开始时间（如果是没报名为比赛阶段开始时间，即开始那天0点；如果是报名了就是这个联盟比赛真正开始时间）
  战斗阶段
  bye(int)        内容是1，表示轮空了（报名轮空才有）
  teamApplyState(int)    联盟是否报名（0没有1报了）
  nextApplyTime long 在战斗阶段会发，下次报名时间
  --战斗开始时间
  battleBeginTime = tonumber(infoTable.battleBeginTime) or 0
  --战斗结束时间
  battleEndTime = tonumber(infoTable.battleEndTime) or 0
  canFight(int)      是否可以出战（1可以0不可以，在玩家联盟选的时间的时候）
 ]]

--热身赛信息
function DragonWarmUpManager:parseWarmUpData(infoTable)
    dump(infoTable,"hxq DragonWarmUpManager:parseWarmUpData infoTable is")
	--热身赛信息
	warmUpInfo = {}
	--热身赛主状态
 	warmUpInfo.mainStage = tonumber(infoTable.state)	
    
    warmUpInfo.seasonOver = (warmUpInfo.mainStage == DragonWarmStage.None)
     --联盟是否报名
	warmUpInfo.applyState = (infoTable.teamApplyState and infoTable.teamApplyState ~= "0")
	--显示未报名界面
	warmUpInfo.showNoJoinTag = (warmUpInfo.mainStage == DragonWarmStage.SignUp and warmUpInfo.applyState == false)

    local now = LuaController:call("getTimeStamp")
	--报名结束时间
	warmUpInfo.applyEndTime = (tonumber(infoTable.applyEndTime) or 0)/1000
	--匹配结束时间 
	warmUpInfo.matchEndTime = (tonumber(infoTable.matchEndTime) or 0)/1000
	--是否在出战名单
	warmUpInfo.canEnterBattle = (infoTable.canFight and infoTable.canFight ~= "0")
	--战斗开始时间
	warmUpInfo.battleBeginTime = (tonumber(infoTable.battleBeginTime) or 0)/1000
	--战斗结束时间
    warmUpInfo.battleEndTime = (tonumber(infoTable.battleEndTime) or 0)/1000
    --下一轮报名开始
    warmUpInfo.nextApplyTime = (tonumber(infoTable.nextApplyTime) or 0)/1000
	--休息状态
	warmUpInfo.restState = (warmUpInfo.mainStage == DragonWarmStage.Sleep)
	--比赛轮空
	warmUpInfo.miss = (infoTable.bye and infoTable.bye == "1") 
	--休息结束时间
	warmUpInfo.restEndTime = (tonumber(infoTable.endTime) or 0)/1000
    if infoTable.enemy then
        warmUpInfo.matchState = true
        self:parseMatchData(infoTable.enemy)
    end
    --热身赛子状态,客户端自己判断
	self:setSubStage()
	CCSafeNotificationCenter:postNotification("msg.DragonWarmUpView.getDataBack")	
end

--计算子状态
function DragonWarmUpManager:setSubStage()
    warmUpInfo.subStage = DragonWarmSubStage.None
    --报名阶段划分
    if warmUpInfo.mainStage == DragonWarmStage.SignUp then
        warmUpInfo.subStage = warmUpInfo.applyState and DragonWarmSubStage.PreApply or DragonWarmSubStage.None
    end
    --匹配阶段划分
    if warmUpInfo.mainStage == DragonWarmStage.Apply then
        warmUpInfo.subStage = warmUpInfo.matchState and DragonWarmSubStage.ApplySuc or DragonWarmSubStage.None
    end    
end

function DragonWarmUpManager:getWarmUpData()
	return warmUpInfo or {}
end

--正在战斗
function DragonWarmUpManager:isInBattle()
	if warmUpInfo == nil then return false end
	if warmUpInfo.battleBeginTime == nil then return false end
	if warmUpInfo.battleEndTime == nil then return false end

	local now = LuaController:call("getTimeStamp")
	return now >= warmUpInfo.battleBeginTime and now < warmUpInfo.battleEndTime
end

--能否修改出战名单
function DragonWarmUpManager:canNotModifyBattleList()
    return warmUpInfo.subStage == DragonWarmSubStage.PreApply
end

--战斗结束
function DragonWarmUpManager:isBattleOver()
	if warmUpInfo == nil then return end
	if warmUpInfo.battleEndTime == nil then return false end

	local now = LuaController:call("getTimeStamp")
	return now >= warmUpInfo.battleEndTime
end



--匹配信息
function DragonWarmUpManager:parseMatchData(infoTable, allianceId)
	--匹配信息
	matchInfo = {}
	--战斗开始时间戳
	matchInfo.battleBeginTime = warmUpInfo.battleBeginTime
	--战力
	matchInfo.fightPower = tonumber(infoTable.fightPower)
	--联盟abbr
	matchInfo.abbr = infoTable.abbr
	--联盟name
	matchInfo.name = infoTable.name
	--联盟icon
	matchInfo.icon = infoTable.icon
	--联盟leader
	matchInfo.leader = infoTable.leader
	--所在服务器编号
	matchInfo.kingId = tonumber(infoTable.kingId)
	--服务器名字
	matchInfo.kingName = infoTable.kingName
	--胜率
    matchInfo.winRate = tonumber(infoTable.wins)
    --出战人数
    matchInfo.curmember = tonumber(infoTable.curmember)
    --总人数
    matchInfo.maxmember = tonumber(infoTable.maxmember)
    --排名
    matchInfo.rankNum = tonumber(infoTable.rankNum)
end

--获取rank图
function DragonWarmUpManager:getRankFlagPicName(rank)
    local res = ""
    local rankType = "1"
    if rank == nil then
        return ""
    end
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_rank")
    if xmlData then
        for k,v in pairs(xmlData) do
            if tonumber(v.min_A) <= rank and tonumber(v.max_A) >= rank then
                rankType = v.rank
                break
            end
        end
    end
    res = "duanwei_"..rankType..".png"
    return res
end

--请求成员列表信息
function DragonWarmUpManager:reqManagerListInfo()
	DragonWarmUpCommandCtl:reqManagerList()
end
--出战人员调整
function DragonWarmUpManager:sendMamberAdjust(uid,state)
	if nil == uid or nil == state then return end
	DragonWarmUpCommandCtl:reqMamberAdjust(uid,tonumber(state))
end

function DragonWarmUpManager:parseMamberState(info)
	local uid = info.uid
	for k,v in pairs(managerInfo.managerInfo or {}) do
		if v.uid == uid then
			info.fight = tonumber(info.state) or 0
			info.isSelected = (info.fight ~= 0)
			break
		end
	end
	CCSafeNotificationCenter:postNotification("msg.DragonWarmUpManagerCell.callback", CCString:create(uid))
end

--出战管理
function DragonWarmUpManager:parseManagerData(infoTable)
	-- dump(infoTable,"hxq infoTable is")
	--重置报名信息
	managerInfo = {}
	--最大选中人数
	managerInfo.maxFightNum = tonumber(infoTable.maxFightNum) or 15
	--联盟排名
	managerInfo.myRank = tonumber(infoTable.myRank) or 0
	--已选人数
	managerInfo.fightNum = tonumber(infoTable.fightNum) or 0
	--联盟成员信息
	managerInfo.members = {}
	managerInfo.selectNum = 0

	if type(infoTable.list) == "table" then
		for _, info in ipairs(infoTable.list) do
			--战斗状态  0未选择、1出战
			info.fight = tonumber(info.fight) or 0
			info.isSelected = (info.fight ~= 0)
			if (info.isSelected) then
				managerInfo.selectNum = managerInfo.selectNum + 1
			end
			managerInfo.members[#managerInfo.members + 1] = info
		end
	end
	CCSafeNotificationCenter:postNotification("msg.DragonWarmUpManagerView.dataBack")	
end


--加入巨龙战场
function DragonWarmUpManager:enterDragonBattle(allianceId, isOb)
	isOb = isOb or false

	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE then

	elseif isOb then

	else
		--不在出战名单
		if not warmUpInfo.canEnterBattle then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200224"))
			return
		end
		--无出征队列
		local marchCnt = WorldController:call("getCurrentMarchCount")--当前出征队列数量
		if marchCnt > 0 then
			local diaglog = YesNoDialog:call("show", getLang("108744"))
			return
		end
		--伤兵
		local serverType = GlobalData:call("shared"):getProperty("serverType")
        local totalDead = ArmyController:call("getTotalDead")
		local queueNum = QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL)
		if ( (serverType ~= ServerType.SERVER_DRAGON_BATTLE) and (totalDead > 0 or queueNum > 0)) then
			local function callback() DragonWarmUpManager:healSoldier() end
			local callfunc = cc.CallFunc:create(callback)
			local diaglog = YesNoDialog:call("show", getLang("140146"), callfunc)
			diaglog:call("setYesButtonTitle", getLang("138113"))
			return		
		end
	end
    
	if DynamicResourceController2:call("checkDynamicResource", "dragon_map") and DynamicResourceController2:call("checkDynamicResource", "dragonGlobal") then 
		GameController:call("showWaitInterface")
		DragonWarmUpManager:sendEnterDragonCommand(allianceId, isOb)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"), 3, 0, true)
	end

end

--退出战场
function DragonWarmUpManager:leaveBattle()
	DragonWarmUpCommandCtl:sendLeaveBattleCmd()
end

--进入战场后请求，获取出征时间和进入战场时间
function DragonWarmUpManager:reqBattleLimitInfo()
	--判断是否是巨龙演武场
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local isDragonWarmUp = GlobalData:call("shared"):getProperty("isDragonWarmUp")
	if isDragonWarmUp and serverType == ServerType.SERVER_DRAGON_BATTLE then
		DragonWarmUpCommandCtl:sendBattleLimitInfoCmd()
	end	
end

function DragonWarmUpManager:parseBattleLimitInfo(info)
	dump(info,"hxq parseBattleLimitInfo info is")
	--[[ 
		enterTime(long)    进入战场时间
		marchTime(long)    可以出征的时间 
		nextGiftTime	   下次领奖时间
		nextReward		   下次领奖的rewardId
	]]
	battleLimitInfo = {}
	battleLimitInfo.enterTime = (tonumber(info.enterTime) or 0)/1000
	battleLimitInfo.marchTime = (tonumber(info.marchTime) or 0)/1000	
	battleLimitInfo.nextGiftTime = (tonumber(info.nextGiftTime) or 0)/1000
	battleLimitInfo.nextReward = info.nextReward or ""
	CCSafeNotificationCenter:postNotification("msg.dragonWarmUpIcon.refresh")
end

--请求获取宝箱奖励
function DragonWarmUpManager:sendGetRewardCmd()
	DragonWarmUpCommandCtl:sendGetRwdCmd()
end

--解析领奖信息
function DragonWarmUpManager:parseGetRewardInfo(info)
	if nil == battleLimitInfo then
		battleLimitInfo = {}
	end
	battleLimitInfo.nextGiftTime = (tonumber(info.nextGiftTime) or 0)/1000
	battleLimitInfo.nextReward = info.nextReward or ""
	CCSafeNotificationCenter:postNotification("msg.dragonWarmUpIcon.refresh")	
	if info.reward then		
		local allRewards = {}
		for k, v in pairs(info.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

function DragonWarmUpManager:getBattleLimitInfo()
	return battleLimitInfo
end

--加入巨龙战场请求
function DragonWarmUpManager:sendEnterDragonCommand(allianceId, isOb)
	DragonWarmUpCommandCtl:sendEnterBattleCmd()
end

--数据对比请求
function DragonWarmUpManager:reqComparisonData()
	local cmd = require("game.command.DragonBattleComparisonCmd"):create()
	cmd:send()
end

--进入巨龙战场
function DragonWarmUpManager:enterDragonBattleWorld(infoTable)
	-- dump(infoTable,"hxq enterDragonBattleWorld infoTable is ")
	if infoTable == nil then return end
	if infoTable.serverInfo == nil then return end

	GameController:call("removeWaitInterface")

	CCSafeNotificationCenter:postNotification("removeAllHint")

	SceneController:call("clearShowBG")

 	local instance = WorldMapView:call("instance")
 	if instance then
 		instance:call("removeCover")
 	end

 	-- 原生界面打开或进程进入onpause后，就不做操作
 	local scene = CCDirector:sharedDirector():getRunningScene()
    if cc.Texture2D:getIsOnPause() == false then
    	local winSize = CCDirector:sharedDirector():getIFWinSize()
        local texture = cc.RenderTexture:create(winSize.width, winSize.height)
        texture:beginWithClear(0, 0, 0, 1.0)
        scene:visit()
        texture:endToLua()
        SceneController:call("setShowBG", texture)
    end

 	local originalGameUid = CCUserDefault:sharedUserDefault():getStringForKey("game_uid", "")
 	local originalPort = CCUserDefault:sharedUserDefault():getIntegerForKey("account_port", 0)
 	local originalServerIp = CCUserDefault:sharedUserDefault():getStringForKey("account_ip", "")
 	local originalServerZone = CCUserDefault:sharedUserDefault():getStringForKey("account_zone", "")
 	local originAccountUuid = CCUserDefault:sharedUserDefault():getStringForKey("account_uuid", "")
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_ip", originalServerIp)
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_zone", originalServerZone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("original_account_port", originalPort)
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_game_uid", originalGameUid)
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_uuid", originAccountUuid)
 	CCUserDefault:sharedUserDefault():flush()

 	local serverInfo = infoTable.serverInfo
 	local ip = serverInfo.ip
 	local zone = serverInfo.zone
 	local port = tonumber(serverInfo.port) or 8088
 	local gameUid = infoTable.uid

 	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", ip)
 	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", zone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", port)
 	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", gameUid)

 	if (CCCommonUtilsForLua:call("getIsUseDES")) then
        DESUserDefault:call("setValueForKey", "game_uid", gameUid)
    end

    CCUserDefault:sharedUserDefault():flush()
    GameController:call("ResetGame")
end

--离开巨龙战场
function DragonWarmUpManager:leaveDragonBattle(infoTable)
	if infoTable == nil then return end
	if infoTable.serverInfo == nil then return end

	CCSafeNotificationCenter:postNotification("removeAllHint")

	SceneController:call("clearShowBG")

 	local instance = WorldMapView:call("instance")
 	if instance then
 		instance:call("removeCover")
 	end

 	--原生界面打开或进程进入onpause后，就不做操作
   local scene = CCDirector:sharedDirector():getRunningScene()
    if cc.Texture2D:getIsOnPause() == false then
    	local winSize = CCDirector:sharedDirector():getIFWinSize()
        local texture = cc.RenderTexture:create(winSize.width, winSize.height)
        texture:beginWithClear(0, 0, 0, 1.0)
        scene:visit()
        texture:endToLua()
        SceneController:call("setShowBG", texture)
   	end


 	local serverInfo = infoTable.serverInfo
 	local ip = serverInfo.ip
 	local zone = serverInfo.zone
 	local port = tonumber(serverInfo.port) or 8088
 	local gameUid = infoTable.uid

 	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", ip)
 	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", zone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", port)
 	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", gameUid)

 	if (CCCommonUtilsForLua:call("getIsUseDES")) then
        DESUserDefault:call("setValueForKey", "game_uid", gameUid)
    end

    CCUserDefault:sharedUserDefault():flush()
    GameController:call("ResetGame")
end

--必须修复伤兵才能进
function DragonWarmUpManager:healSoldier( )
	local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HOSPITAL)
	if buildId <= 0 then return end

	if QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL) > 0 then
		local buildType = math.floor(buildId / 1000)
		local qid = 0
		local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
		if qType ~= -1 then
			qid = QueueController:call("getMinTimeQidByType", qType)
		end

		local qInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
		local qInfo = qInfos[qid]
		if qInfo then
			local lastTime = qInfo:getProperty("finishTime") - qInfo:getProperty("startTime")
			local costGold = CCCommonUtilsForLua:call("getGoldByTime", lastTime)

			if PopupViewController:call("getCanPopPushView") then
				local function callback() DragonWarmUpManager:onCostGoldBack(qid, costGold) end
				local callfunc = cc.CallFunc:create(callback)
				YesNoDialog:call("showTime", getLang("140147"), callfunc, lastTime, getLang("104903"), false)
			else
				if costGold > 0 then
					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
					local gold = playerInfo:getProperty("gold")
					if gold < costGold then
						YesNoDialog:call("gotoPayTips")
						return
					end
				end
				
				QueueController:call("startCCDQueue", qid, "", false, costGold "", 1)
			end

			return
		end
	else
		local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
		PopupViewController:call("removeAllPopupView")
		
		local dict = CCDictionary:create()
		dict:setObject(buildInfo, "buildInfo")
		dict:setObject(CCString:create("BuildingHospitalPopUpView"), "name")
		LuaController:call("openPopViewInLua", dict) 
	end	
end

function DragonWarmUpManager:onCostGoldBack(qid, costGold)
	if costGold > 0 then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local gold = playerInfo:getProperty("gold")
		if gold < costGold then
			YesNoDialog:call("gotoPayTips")
			return
		end
	end

	QueueController:call("startCCDQueue", qid, "", false, costGold, "", 1)
end

--是否是区域小组赛
function DragonWarmUpManager:isGroupBattle()
	return warmUpInfo.mainStage == DRAGON_WARMUP_GROUP_STAGE or false
end

--是否是淘汰赛
function DragonWarmUpManager:isKnockBattle()
	return warmUpInfo.mainStage == DRAGON_WARMUP_KNOCK_STAGE or false
end

--是否是决赛
function DragonWarmUpManager:isPlayOff()
	return warmUpInfo.mainStage == DRAGON_WARMUP_PLAYOFF_STAGE or false
end

function DragonWarmUpManager:getNormalObItemId()
	return group_ob_item
end

function DragonWarmUpManager:getPlayOffObItemId()
	return playoff_ob_item
end

function DragonWarmUpManager:getCountryIcon(country)
	country = CCCommonUtilsForLua:call("getCountryIconByName", country)
	local miniTag = "TAG_" .. country
	if not CCLoadSprite:call("getSF", miniTag) then
		miniTag = "TAG_UN.png"
	end
	return miniTag
end

function DragonWarmUpManager:getManagerData()
	return managerInfo or {}
end

function DragonWarmUpManager:getMatchData()
	return matchInfo or {}
end

function DragonWarmUpManager:getBattleRoomInfo()
	return battleRoomInfo or {}
end

-- 处理C++调用
function DragonWarmUpManager:fireEventRef( key, dict )
	if nil ~= battleLimitInfo and key == "isOB" then
		local _nowStamp = GlobalData:call("getTimeStamp")
		-- 开战前准备阶段也认为是观察模式
		if _nowStamp < battleLimitInfo.marchTime + 4 then
			dict:setObject(CCString:create('1'), "isOB")
		end		
	end
end

function DragonWarmUpManager:purge()
	warmUpInfo = nil
	managerInfo = nil	
	matchInfo = nil
	warmUpMatchInfo = nil
	dragonMarchOpenFlag = nil
	warmUpSignInfo = nil
	battleLimitInfo = nil
end

return DragonWarmUpManager
