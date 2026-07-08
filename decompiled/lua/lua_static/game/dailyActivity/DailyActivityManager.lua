local DailyActivityManager = DailyActivityManager or {}
local managerData = {}
local OPEN = "1"


local FUN_BUILD_SACRIFICE = 428000 --许愿池
local Activitys = {} --已经提示了的活动
local xmlData = {}
DAILY_REWARD = "1" --签到界面
DAILY_LOTTERY = "2" --抽奖界面
DAILY_ACTIVE_REWARD = "3" --酒馆界面
DAILY_ACTIVITY = "4" --活动中心界面
DAILY_NEWBEE_REWARD = "5" --新兵物资
DAILY_WISH = "6" --许愿界面
DAILY_TIME_REWARD = "7" --时间礼包界面
DAILY_GROUWTH_FUND = "8"   -- 新手成长基金
DAILY_GOLD_VOW = "9"   -- 新手成长基金
DAILY_NEW_BEE = "10"   -- 新手城堡
TIME_LIMIT_BUFF = "11"  --服务器限时增益
ACTIVITY_THREE_YEAR = "12"  --服务器限时增益
DAILY_NEWBIE_TASK = "13"  --新手任务
USERNAME_LOCK = "14" --账号锁
TO_NEW_SERVER = "15" --召回
LUCKY_RETURN = "16" --王者归来
AUCTION_HOUSE = "17" --拍卖行

--"账号锁"每次登陆只提示一次
g_showUserNameLockRedTip = g_showUserNameLockRedTip or true 

--"新手成长基金"购买提示，只显示一次
g_showGoldVowBuyRedTip = g_showGoldVowBuyRedTip or true

--"拍卖行"提示，只显示一次
g_showAuctionHouseRedTip = g_showAuctionHouseRedTip or true

--"城堡升级奖励"提示，只显示一次
g_showCastleUpdateRedTip = g_showCastleUpdateRedTip or true

function DailyActivityManager.initConfig(dataConfig)
	-- 初始化flop_card数据
    if dataConfig ~= nil then
        local flopCardConfig = dataConfig:objectForKey("flop_card_activity")
        if nil ~= flopCardConfig then
        	flopCardConfig = tolua.cast(flopCardConfig, "CCDictionary")
        	if nil ~= flopCardConfig then
        		flopCardConfig = dictToLuaTable(flopCardConfig)
        		if nil ~= flopCardConfig then
        			DailyActivityManager.flop_refresh_cost = flopCardConfig.k1 --每次刷新消耗的代币
        			DailyActivityManager.flop_cost = flopCardConfig.k2 --每次翻牌消耗的代币
        			DailyActivityManager.flop_refrsh_rate = flopCardConfig.k3 --卡组刷新的概率
        			DailyActivityManager.flop_nextCard_limit = tonumber(flopCardConfig.k4) --至少翻几张牌才能刷新下一轮
        			MyPrint("flop_refresh_cost", DailyActivityManager.flop_refresh_cost)
        			MyPrint("flop_cost", DailyActivityManager.flop_cost)
        			MyPrint("flop_refrsh_rate", DailyActivityManager.flop_refrsh_rate)
        			MyPrint("flop_nextCard_limit", DailyActivityManager.flop_nextCard_limit)
        		end
        	end
        end

        local flopCardLibaoConfig = dataConfig:objectForKey("flop_card_libao")
        if nil ~= flopCardLibaoConfig then
        	flopCardLibaoConfig = tolua.cast(flopCardLibaoConfig, "CCDictionary")
        	if nil ~= flopCardLibaoConfig then
        		flopCardLibaoConfig = dictToLuaTable(flopCardLibaoConfig)
        		if nil ~= flopCardLibaoConfig then
        			DailyActivityManager.flop_itemId = flopCardLibaoConfig.k4 --消耗代币ID
        			DailyActivityManager.flop_libao = flopCardLibaoConfig.k1 --活动礼包赠送代币
        			MyPrint("flop_itemId", DailyActivityManager.flop_itemId)
        			MyPrint("flop_libao", DailyActivityManager.flop_libao)
        		end
        	end
        end
    end
	
	if #managerData > 0 then 
		return 
	end
	xmlData = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "event_conform"))
	-- dump(xmlData, 'DailyActivityManager.initConfig')
	DailyActivityManager.updateManagerData()
end

-- 幸运回归  ItemSpec  57241
-- 王者归来  ItemSpec  57242
function DailyActivityManager.getSpecialActivityEndtime(actId)
	local bIsSpeAct, endtime = false, -1
	if actId == "57241" then
		local ctl = ToNewServerController.getInstance()
		local now = getTimeStamp()
		if 4 == ctl.status and now <= ctl.chooseEndTime then
			endtime = (ctl.chooseEndTime - now)/1000
		end
		bIsSpeAct = true
	elseif actId == "57242" then --LUCKY_RETURN
		local ctl = ToNewServerController.getInstance()
		if (1 == ctl.status or 5 == ctl.status) and ctl.endTime>getTimeStamp() then
			endtime = ctl.endTime-ctl.startTime
		end
		bIsSpeAct = true
	end
	return bIsSpeAct, endtime
end

function DailyActivityManager.updateSpecialActivityEndtime()
	local ctl = ToNewServerController.getInstance()
	local now = getTimeStamp()
	if ctl.status and  ctl.chooseEndTime and 4 == ctl.status and now < ctl.chooseEndTime then 
		ctl.chooseEndTime = ctl.chooseEndTime - 1000 --幸运回归时间
	end
	if ctl.status and ctl.endTime and (1 == ctl.status or 5 == ctl.status) and ctl.endTime > now then
		ctl.endTime = ctl.endTime - 1
	end
end

function DailyActivityManager.isSpecialActivity(actId)
    local tblSpecialActIds = {["57241"]="57241",["57242"]="57242"}
    return tblSpecialActIds[actId] ~= nil 
end

function DailyActivityManager.addSpecialActivities( nowActivityTbl )
	if not CCCommonUtilsForLua:isFunOpenByKey("add_special_activity") then 
		return 
	end
    local tblSpecialActIds = {"57241","57242"}
    for k,v in pairs(tblSpecialActIds) do 
		local isSpeAct, endTime = DailyActivityManager.getSpecialActivityEndtime(v)
		--单纯判断玩家状态和endTime不足以阻止列表添加，该活动后台是否发送数据也应判断
		local obj = ActivityController:call("getInstance"):call("getActObj", v)
		if not obj then
			return
		end
        if (isSpeAct and endTime > 0) then
            table.insert(nowActivityTbl , v)
        elseif v == "57242" then -- 王者归来 只要已激活就添加到活动列表
            local ctl = ToNewServerController.getInstance()
            if ctl.status == 2 or ctl.status == 5 then
                table.insert(nowActivityTbl, v)
            end
        end
    end
end

function DailyActivityManager.updateManagerData()
	-- local tempData = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "event_conform"))
	local tempData = xmlData
	isCanPrayFreely = false --许愿池是否可以免费许愿 
	managerData = {}
	local mainCityLv = FunBuildController:call("getMainCityLv")
	for k, v in ipairs4ScatteredT(tempData) do
		if (v.open == OPEN and tonumber(v.level) and tonumber(v.level) <= mainCityLv) then
			v.finish = false
			if (v.type == DAILY_NEWBIE_TASK) then
				Drequire('game.newbieTask.NewbieTaskController')
				local newbieTaskCtl = NewbieTaskController.getInstance()
				if newbieTaskCtl:isEffective() then
					v.enable = newbieTaskCtl:canClaimReward()
					managerData[#managerData + 1] = v
				end
			elseif (v.type == DAILY_NEWBEE_REWARD) then
				local wallLv = FunBuildController:call("getWallLv")
				local newPalyerRDMap = PortActController:call("getInstance"):getProperty("m_newPalyerRDMap")
				if (wallLv >= 2 and sizen(newPalyerRDMap) > 0) then
					local get = PortActController:call("getNewHaveGetReward") -- 今天是否领奖 1为领过
					local days = PortActController:call("getNewLoginDay") -- 第几天
					v.enable = (days < 7 and get == 0) and true or false
					v.finish = (get == 1) and true
					managerData[#managerData + 1] = v
				end
			--增加七日签到开关
			elseif (v.type == DAILY_REWARD) and (CCCommonUtilsForLua:isFunOpenByKey("sign_7"))then
				local isRdLoginDay = PortActController:call("getInstance"):getProperty("m_isRdLoginDay")
				v.enable = (isRdLoginDay ~= 1) and true or false
				v.finish = (isRdLoginDay == 1) and true
				managerData[#managerData + 1] = v
			elseif (v.type == DAILY_TIME_REWARD) then
					v.enable = PortActController:call("isCanRwd")
					managerData[#managerData + 1] = v
			elseif (v.type == DAILY_LOTTERY) then
				local cost = LotteryController:call("getLotteryCost1")
				v.enable = (cost == 0) and true or false
				managerData[#managerData + 1] = v
			elseif (v.type == DAILY_ACTIVE_REWARD) then
				local activePoints = DailyActiveController:call("getActivePoints")
				local totalPoints = DailyActiveController:call("getTotalPoint")
				v.enable = DailyActiveController:call("canGetReward")
				v.finish = (activePoints >= totalPoints and v.enable == false) and true or false
				managerData[#managerData + 1] = v
			elseif (v.type == DAILY_WISH) then
				--先判断有没有许愿池 = = 
				local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SACRIFICE)
				if buildId > 0 then
					local sacrificeInfo = GlobalData:call("shared"):getProperty("sacrificeInfo")
					v.enable = sacrificeInfo:call("canFreePray")
					isCanPrayFreely = v.enable
					if ((not v.enable) and sacrificeInfo:call("canPray") == false) then
						v.finish = true
					end
					managerData[#managerData + 1] = v
				end
			elseif (v.type == DAILY_ACTIVITY) then
				v.enable = DailyActivityManager.signActivity()
				managerData[#managerData + 1] = v
			elseif v.type == DAILY_GROUWTH_FUND then
				-- 新手成长基金
				local show,reason = GrowthFundController:checkEnableState()
				if show then 
					managerData[#managerData + 1] = v 
					v.enable = g_showGoldVowBuyRedTip
				end
			elseif v.type == DAILY_GOLD_VOW then
				-- 金币许愿
				v.enable = GoldVowController:checkEnableState()
				if v.enable then
					managerData[#managerData + 1] = v
				end
			elseif v.type == DAILY_NEW_BEE then 
				--城堡升级奖励
				local state, reason = NewbeeCastleController:checkEnableState()
				if state then
					managerData[#managerData + 1] = v
					v.enable = g_showCastleUpdateRedTip
				end
			elseif v.type == TIME_LIMIT_BUFF then
				--服务器限时增益
				if CCCommonUtilsForLua:isFunOpenByKey("server_buff") then 	
					local TimeLimitBuffManager = require("game.TimeLimitBuff.TimeLimitBuffManager").getInstance()
					v.enable = TimeLimitBuffManager:checkEnableState()
					if v.enable then
						managerData[#managerData + 1] = v
					end
				end
			elseif v.type == ACTIVITY_THREE_YEAR then 
				local obj = ActivityController:call("getActObj", "57192")
				if tonumber(mainCityLv) >= tonumber(v.level ) and obj ~= nil then
					managerData[#managerData + 1] = v
				end
			elseif v.type == USERNAME_LOCK then
				local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
				local userNameIsNotLocked = (CCCommonUtilsForLua:isFunOpenByKey("account_lock")) and (playerInfo:getProperty("usernameLockOn") == 0)
				if userNameIsNotLocked then 
					v.enable = g_showUserNameLockRedTip
					managerData[#managerData + 1] = v
				end
			elseif v.type == TO_NEW_SERVER then
				-- if has NOT choosen
				local ctl = ToNewServerController.getInstance()
				local now = getTimeStamp()
				if 4 == ctl.status and now <= ctl.chooseEndTime then
					managerData[#managerData + 1] = v
				end
			elseif v.type == LUCKY_RETURN then
				-- if has choosen
				local ctl = ToNewServerController.getInstance()
				if (1 == ctl.status or 5 == ctl.status) and ctl.endTime>getTimeStamp() then
					managerData[#managerData + 1] = v
				end
			elseif (v.type == AUCTION_HOUSE) then --拍卖行
				local isCityLvOk = mainCityLv >= 6
				local isAucFunOn = CCCommonUtilsForLua:isFunOpenByKey("auction")
				local isAuctionHouseOpenNow = (cc.UserDefault:getInstance():getStringForKey("AuctionHouseStatus", "") == "1")
				if isCityLvOk and isAucFunOn and isAuctionHouseOpenNow then
					managerData[#managerData + 1] = v
					v.enable = g_showAuctionHouseRedTip
				end
			end
		end
	end
	local function sort(left, right)
		if left.type == DAILY_NEWBEE_REWARD and right.type ~= DAILY_NEWBEE_REWARD then
			return true
		elseif left.type ~= DAILY_NEWBEE_REWARD and right.type == DAILY_NEWBEE_REWARD then
			return false
		else
			if left.finish == right.finish then
				if left.enable == right.enable then
					return left.order < right.order
				else
					return left.enable
				end
			else
				return not left.finish
			end
		end
		
	end

	table.sort(managerData, sort)
end

--标记正在进行的活动
function DailyActivityManager.signActivity()
	local activityDatas = arrayToLuaTable(ActivityController:call("getRunningActivityIds"))
	local ret = false
	for actId,v in pairs(activityDatas) do
		Activitys[actId] = "signed"
		ret = true
	end

	-- for _, actId in ipairs(activityDatas) do
	-- 	local actInfo = ActivityController:call("getActObj", actId)
	-- 	local stageInfo = actInfo:call("getCurActivityStageAndLeftTime")
	-- 	local curStage = stageInfo.curStage
	-- 	if curStage == ActivityStage.ActivityStage_Running then
	-- 		if (Activitys[actId] == nil) then
	-- 			Activitys[actId] = "signed"
	-- 		end
	-- 	end
	-- end

	-- for k, v in pairs(Activitys) do
	-- 	if (v == "signed") then
	-- 		return true
	-- 	end
	-- end

	return ret
end

--解除标记
function DailyActivityManager.unsignActivitys()
	for k, v in pairs(Activitys) do
		Activitys[k] = "unsigned"
	end
end

function DailyActivityManager.getActivityData()
	MyPrint("DailyActivityManager.getActivityData")
	DailyActivityManager.updateManagerData()
	return managerData or {}
end

function DailyActivityManager.gotoSystem(systemType)
	local remove_tip = false
	
	if (systemType == DAILY_NEWBIE_TASK) then
		local view = Drequire("game.newbieTask.NewbieTaskView"):create()
		PopupViewController:call("addPopupInView", view)
	elseif (systemType == DAILY_REWARD) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("PortActView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (systemType == DAILY_LOTTERY) then
        if not isFunOpenByKey("luckyWheel") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))    --146313=功能暂未开放，敬请期待！
            return
        end

		if LotteryController:call("isLotteryOn") then
			local lotteryInfo = LotteryController:call("shared"):getProperty("lotteryInfo")
			local lotteryType = lotteryInfo:getProperty("type")
			local panelName = ""
			if (lotteryType == 2) then
				panelName = "LotteryAct2View"
			else
				panelName = "LotteryActView"
			end		
			local dict = CCDictionary:create() 
			dict:setObject(CCString:create(panelName), "name")
			LuaController:call("openPopViewInLua", dict)
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("111153")) --//111153=尊敬的领主，由于当地法律规定，转盘暂时关闭。
			return
		end
	elseif (systemType == DAILY_ACTIVE_REWARD) then
		onFireEvent("open_DailyActiveView")
	elseif (systemType == DAILY_ACTIVITY) then
		if CCCommonUtilsForLua:isFunOpenByKey("battlefield_activity_merge") then
			local view = Drequire("game.activityCenter.ActivityAndCrossServerView"):create(0)
			PopupViewController:call("addPopupInView", view)
		else
			local view = Drequire("game.activityCenter.ActivityListView_New"):create()
			PopupViewController:call("addPopupInView", view)
	    end
	    
		remove_tip = false
		DailyActivityManager.unsignActivitys()
	elseif (systemType == DAILY_NEWBEE_REWARD) then
		local lua_path = "game.CommonPopup.NewPlayerSignInRewardView"
		package.loaded[lua_path] = nil
		require(lua_path)
		local view = NewPlayerSignInRewardView:create()
		PopupViewController:call("addPopupInView", view)
	elseif (systemType == DAILY_WISH) then
		local SacrificePopUpView = Drequire("game.sacrifice.SacrificePopUpView")
		local view = SacrificePopUpView:create()
		PopupViewController:addPopupInView(view)
		remove_tip = DailyActivityManager.isCanPrayFreely or true
	elseif (systemType == DAILY_TIME_REWARD) then
		local view = Drequire("game.LiBao.TimeRewardView"):create()
		PopupViewController:addPopupView(view)
	elseif (systemType == DAILY_GROUWTH_FUND) then
		local view = Drequire("game.LiBao.GrowthFundView"):create()
		PopupViewController:addPopupInView(view)
		g_showGoldVowBuyRedTip = false
	elseif (systemType == DAILY_GOLD_VOW) then
		local view = Drequire("game.LiBao.GoldVow.GoldVowView"):create()
		PopupViewController:addPopupInView(view)
	elseif (systemType == DAILY_NEW_BEE) then
		local view = Drequire("game.activity.NewbeeCastle.NewbeeCastleView"):create()
		PopupViewController:addPopupInView(view)
		g_showCastleUpdateRedTip = false
	elseif (systemType == TIME_LIMIT_BUFF) then
		local view = myRequire("game.TimeLimitBuff.TimeLimitBuffView"):create()
		PopupViewController:addPopupView(view)
	elseif  (systemType == ACTIVITY_THREE_YEAR) then
		PopupViewController:call("addPopupInView", myRequire("game.anniversary3.anniversary3view").create())
		MyPrint("do nothing")
	elseif (systemType == USERNAME_LOCK) then
		local view = Drequire("game.UsernameLock.SetupUsernameLockView"):create()
		PopupViewController:addPopupView(view)
		g_showUserNameLockRedTip = false
	elseif (systemType == TO_NEW_SERVER) then
		local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.ToNewServerChooseView_V2"):create()
		PopupViewController:addPopupInView(view)
	elseif (systemType == LUCKY_RETURN) then
		local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
		PopupViewController:addPopupInView(view)
	elseif (systemType == AUCTION_HOUSE) then
		g_showAuctionHouseRedTip = false
		AuctionHouseController:pullAuctionHouseViewData()
		-- LuaController:call("pushNotice", 132303, 0, getLang("167001"), "0", "2", 28)
	end
	return remove_tip
end

function DailyActivityManager.showTip()
		local tempData = xmlData
	managerData = {}
	local mainCityLv = FunBuildController:call("getMainCityLv")
	for k, v in ipairs4ScatteredT(tempData) do
		if (v.open == OPEN and tonumber(v.level) and tonumber(v.level) <= mainCityLv) then
			v.finish = false
			if (v.type == DAILY_NEWBIE_TASK) then
				Drequire('game.newbieTask.NewbieTaskController')
				local newbieTaskCtl = NewbieTaskController.getInstance()
				if newbieTaskCtl:isEffective() then
					v.enable = newbieTaskCtl:canClaimReward()
					managerData[#managerData + 1] = v
					return true
				end
			elseif (v.type == DAILY_NEWBEE_REWARD) then
				local wallLv = FunBuildController:call("getWallLv")
				local newPalyerRDMap = PortActController:call("getInstance"):getProperty("m_newPalyerRDMap")
				if (wallLv >= 2 and sizen(newPalyerRDMap) > 0) then
					local get = PortActController:call("getNewHaveGetReward") -- 今天是否领奖 1为领过
					local days = PortActController:call("getNewLoginDay") -- 第几天
					v.enable = (days < 7 and get == 0) and true or false
					v.finish = (get == 1) and true
					managerData[#managerData + 1] = v
					return true
				end
			elseif (v.type == DAILY_REWARD) then
				local isRdLoginDay = PortActController:call("getInstance"):getProperty("m_isRdLoginDay")
				v.enable = (isRdLoginDay ~= 1) and true or false
				v.finish = (isRdLoginDay == 1) and true
				managerData[#managerData + 1] = v
				return true
			elseif (v.type == DAILY_TIME_REWARD) then
					v.enable = PortActController:call("isCanRwd")
					managerData[#managerData + 1] = v
					return true
			elseif (v.type == DAILY_LOTTERY) then
				local cost = LotteryController:call("getLotteryCost1")
				v.enable = (cost == 0) and true or false
				managerData[#managerData + 1] = v
				return true
			elseif (v.type == DAILY_ACTIVE_REWARD) then
				local activePoints = DailyActiveController:call("getActivePoints")
				local totalPoints = DailyActiveController:call("getTotalPoint")
				v.enable = DailyActiveController:call("canGetReward")
				v.finish = (activePoints >= totalPoints and v.enable == false) and true or false
				managerData[#managerData + 1] = v
				return true
			elseif (v.type == DAILY_WISH) then
				--先判断有没有许愿池 = = 
				local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SACRIFICE)
				if buildId > 0 then
					local sacrificeInfo = GlobalData:call("shared"):getProperty("sacrificeInfo")
					v.enable = sacrificeInfo:call("canFreePray")

					if ((not v.enable) and sacrificeInfo:call("canPray") == false) then
						v.finish = true
					end
					managerData[#managerData + 1] = v
					return true
				end
			elseif (v.type == DAILY_ACTIVITY) then
				v.enable = DailyActivityManager.signActivity()
				managerData[#managerData + 1] = v
				return true
			elseif v.type == DAILY_GROUWTH_FUND then
				-- 新手成长基金
				v.enable = GrowthFundController:checkEnableState()
				if v.enable then
					return true
				end
			elseif v.type == DAILY_GOLD_VOW then
				-- 金币许愿
				v.enable = GoldVowController:checkEnableState()
				if v.enable then
					return true
				end
			elseif v.type == DAILY_NEW_BEE then
				-- 金币许愿
				-- if NewbeeCastleController == nil then
				-- 	NewbeeCastleController = Drequire("game.activity.NewbeeCastle.NewbeeCastleController").new()
				-- end
				local state = NewbeeCastleController:checkEnableState()
				if state then
					return true
				end
			elseif v.type == TIME_LIMIT_BUFF then
				--服务器限时增益
				if CCCommonUtilsForLua:isFunOpenByKey("server_buff") then
					local TimeLimitBuffManager = require("game.TimeLimitBuff.TimeLimitBuffManager").getInstance()
					v.enable = TimeLimitBuffManager:checkEnableState()
					MyPrint("buffview enable:",v.enable)
					if v.enable then
						return true
					end
				end
			elseif v.type == ACTIVITY_THREE_YEAR then 
				local obj = ActivityController:call("getActObj", "57192")
				if tonumber(mainCityLv) >= tonumber(v.level ) and obj ~= nil then
					return true
				end
			elseif v.type == USERNAME_LOCK then
				local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
				v.enable = (CCCommonUtilsForLua:isFunOpenByKey("account_lock")) and (playerInfo:getProperty("usernameLockOn") == 0)
				if v.enable then 
					return true
				end
			end
		end
	end

	return false
end

function DailyActivityManager.purge()
	managerData = {}
	Activitys = {}
end

return DailyActivityManager
