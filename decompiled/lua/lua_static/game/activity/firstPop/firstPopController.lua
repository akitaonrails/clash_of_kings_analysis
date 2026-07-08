local SHOW_ENTER_VIEW_POPUP_TIME = "show.enter.view.popup.time"
local SHOW_ENTER_VIEW_POPUP_SIGN = "show.enter.view.popup.sign"
local _instance = nil

------------------------------------ 首弹Cell处理 start ------------------------------------

local function trueFunction()
	return true
end

-- 登录奖励监测
local function sign_pop_check()
	-- dump(" sign_pop_check ~~~~~~~ ")
	local check = false
	local bGuideDaily = false
	local portActCtr = PortActController:call("getInstance")
	local GlobalDataCtr = GlobalData:call("shared")

	if portActCtr:getProperty("m_isRdLoginDay") == 0 
		and GlobalDataCtr:getProperty("m_isFirstOpenDailyView")
		and GlobalDataCtr:getProperty("facebook_gift_k7") == 1
		then
		-- dump(" sign_pop_check ~~~~~~~ true")
		check = true

		if CCCommonUtilsForLua:call("isTestPlatformAndServer", "guide_3") 
			and portActCtr:getProperty("m_newLoginDay") == 0
			then
			local m_newPalyerRDMap = portActCtr:getProperty("m_newPalyerRDMap")
			if m_newPalyerRDMap and not table_is_empty(m_newPalyerRDMap) then
				check = false
			end
		end
	end

	if check then
		bGuideDaily = portActCtr:call("canPopNewRDView")
		_instance.m_bGuideDaily = bGuideDaily
	end

	-- dump(" sign_pop_check ~~~~~~~ check is: "..tostring(check or bGuideDaily))
	return check or bGuideDaily
end
-- 登录奖励弹出
local function sign_pop_open()
	-- dump("sign_pop_open ~~~~~~~~~~ ")
	if _instance.m_bGuideDaily then
		-- 弹出逻辑
		ActivityController.getInstance():call("showEnterViewByType", "sign_pop_guide")
	--增加7日签到的开关
	elseif CCCommonUtilsForLua:call("sign_7") then
		ActivityController.getInstance():call("showEnterViewByType", "sign_pop")
	end
end
-- 礼包弹出
local function gift_pop_open()
	-- dump("gift_pop_open ~~~~~~~~~~ ")
	ActivityController.getInstance():call("showEnterViewByType", "gift_pop")
	-- _instance:gift_pop_open()
end
-- 月卡弹出
local function month_pop_open()
	-- dump("month_pop_open ~~~~~~~~~~ ")
	_instance:month_pop_open()
end
-- 活动弹出
local function event_pop_open()
	-- dump("event_pop_open ~~~~~~~~~~ ")
	ActivityController.getInstance():call("showRandomActPop")
end
-- 7日付费弹出
local function sevenday_pop_open()
	-- dump("sevenday_pop_open ~~~~~~~~~~ ")
	if CCCommonUtilsForLua:isFunOpenByKey("luck_draw") then
		local lua_path = "game.LiBao.SevenDayPayView"
		package.loaded[lua_path] = nil
		local view = require(lua_path):create()
		PopupViewController:addPopupInView(view)
	else
		CActivityPopupUIManager:call("popupSevenDayPayView")
	end
end

-- 订阅
local function subscribe_pop_check()
	if CCCommonUtilsForLua:isFunOpenByKey("subscribe") then
		local result, item = LiBaoController.getInstance():hasItemByType(300)
		local canBuy = false
		if result then
			-- dump(item, "checkSubscribeCanBuy ~~~~~")
			local monthCardList = GlobalDataCtr.getMonthCardInfoList()
	    	if monthCardList and monthCardList[item.id] then
	    		local monthCardInfo = monthCardList[item.id]
	    		canBuy = not monthCardInfo:call("getBuy")
	    	end
		end
		return canBuy
	end
	return false
end

local function subscribe_pop_open()
	require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance():OpenView()
end

------------ 合服活动弹出
local function mergeActivity_pop_check()
	local obj = ActivityController.getInstance():getActObj("57145")
	if obj then
		return true
	end
	return false
end

local function mergeActivity_pop_open()
	-- 活动特别首弹
	LogController:postEventLog("LogActivityEntrance", {actId = "57145", pos = 4})
	ActivityController.getInstance():call("shouActUIById", "57145")
end

------------ 活动中心活动弹出
local function Activity_pop_check(activityId)
	local obj = ActivityController.getInstance():getActObj(activityId)
	if obj then
		local mlv = FunBuildController:call("getMainCityLv")
		local needLevel = obj:call("getcastle_level")
		if needLevel > mlv then
			-- 等级不符
			return false
		end
		
		local stage = nil
		if obj.getCurActivityStageAndLeftTime then
			stage = obj:getCurActivityStageAndLeftTime()
		else
			local tbl = obj:call("getCurActivityStageAndLeftTime")
			stage = tbl.curStage
		end
		if stage == ActivityStage.ActivityStage_Running then
			return true
		end
	end
	return false
end

local function Activity_pop_open(activityId)
	-- 活动特别首弹
	LogController:postEventLog("LogActivityEntrance", {actId = activityId, pos = 4,TIME = getTimeStamp()})
	ActivityController.getInstance():call("shouActUIById", activityId)
end

-- 检查右侧活动列表
local function ActivityPageCheck(pageId)
	local _pageInfo = ActivityController:call("getActPageInfo", pageId)
	if _pageInfo then
		return true		
	end
	return false
end

------------ 龙宝藏活动弹出
local function userReward_pop_check(activityId)
    if UserRewardController == nil then
        UserRewardController = Drequire("game.activity.UserReward.UserRewardController").new()
    end
    return UserRewardController:getFunOpen()
end

local function userReward_pop_open(activityId)
	local view = Drequire("game.activity.UserReward.UserRewardView"):create()
    PopupViewController:addPopupView(view)
end

-------------- 账号锁定
local function userNameLock_pop_check()
	if CCCommonUtilsForLua:isFunOpenByKey("account_lock") then
		local usernameLockOn = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("usernameLockOn")
		if usernameLockOn == 0 then
			return true
		end
	end
	return false
end

local function userNameLock_pop_open(activityId)
	local view = Drequire("game.UsernameLock.SetupUsernameLockView"):create()
    PopupViewController:addPopupView(view)
end
 
--------------- 钻石商店
local function avatarDiamondShop_pop_check ()
	Drequire('game.avatar.AvatarController')
	local inited = AvatarController:getInstance():isStoreInitialized()
	return true
	-- return inited
end

local function avatarDiamondShop_pop_open ()
	local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
	local view = AvatarViewEx.create()
	PopupViewController:call("addPopupInView", view)
end

--------------- 金币许愿
local function goldWish_pop_check ()
	-- MyPrint('goldWish_pop_check')
	Drequire('game.activity.GoldWish.GoldWishController')
	return GoldWishController.isActive()
	-- return true
end

local function goldWish_pop_open ()
	-- MyPrint('goldWish_pop_open')
	local view = Drequire("game.activity.GoldWish.GoldWishView").create()
	PopupViewController:call("addPopupInView", view)
end

--------------- 新手任务
local function newbieTask_pop_check ()
	-- MyPrint('newbieTask_pop_check')
	Drequire('game.newbieTask.NewbieTaskController')
	return NewbieTaskController.checkEffectiveFromDb()
	-- return true
end

local function newbieTask_pop_open ()
	-- MyPrint('newbieTask_pop_open')
	local view = Drequire("game.newbieTask.NewbieTaskView"):create()
	PopupViewController:call("addPopupInView", view)
end

--------------- 绑定邮箱
local function associationEmail_pop_check()
	-- MyPrint('associationEmail_pop_check')

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local associationEmail = playerInfo:getProperty("associationEmail")
	-- dump(associationEmail, "associationEmail is: ")
	if associationEmail == "" then
		local associationManager = require("game.association.AssociationManager")
		if associationManager.isEmailAssoOpen() then
			return true
		end
	end
	
	return false
end

local function associationEmail_pop_open()
	-- MyPrint('associationEmail_pop_open')
	local view = Drequire("game.association.AssociationView"):create(2, nil)
	PopupViewController:addPopupView(view, false, false)
end

------------- 王国新闻-更新公告
local function activity_1000_check()
	local open = GlobalData:call("shared"):getProperty("KingdomNews")
	if open and CCCommonUtilsForLua:isFunOpenByKey("blog") and GlobalData:call("shared"):call("checkModelAllow","blog") then
		return true
	else
		return false
	end
end

local function activity_1000_open()
	Dprint("activity_1000_open")
	require("game.blog.BlogManager")
	BlogManager.getBlogInfo(true)
end

--日常活动
local function pay_activity_check()
	local pageIds = ActivityController:call("getSortedActivityPageIds")
    if nil ~= pageIds and pageIds:count() > 1 then
    	return true
    end
    return false
end

local function pay_activity_open()
	CCSafeNotificationCenter:call("postNotification", "MSG_show_activity_page_view")
end

--国王上线通知领导
local function king_notify_check()
	if GlobalData:call("getPlayerInfo"):getProperty("officer") == "216000" then
		if FunBuildController:call("IsHaveRecordeByKey", "king_notify_pop") == false then
			return true
		end
	end

	return false
end

local function king_notify_open()
	FunBuildController:call("SendRecordeToServer", "king_notify_pop")

	local view = Drequire("game.flyHint.LuaFlyHintGuideView"):create()
	PopupViewController:addPopupView(view)
end

local function amazon_pop_check ()
    return CCCommonUtilsForLua:isFunOpenByKey("amazon_activity_support") and PlayerInfoController:getRegCountry() ~= "CN" and PlayerInfoController:getRegCountry() ~= "RU" 
        and LocalController:call("getLanguageFileName") ~= "ru"
end

local function amazon_pop_open ()
    local view = Drequire("game.Amazon.AmazonAdView").create()
    PopupViewController:addPopupView(view)
end

-- 新增类型，则新增对应的key及 check、open函数
local eventListTbl = {
	["gift_pop"] = {checkFunc = trueFunction,  openFunc = gift_pop_open},
	["sign_pop"] = {checkFunc = sign_pop_check,  openFunc = sign_pop_open},
	["month_pop"] = {checkFunc = trueFunction,  openFunc = month_pop_open},
	["event_pop"] = {checkFunc = trueFunction,  openFunc = event_pop_open},
	["sevenday_pop"] = {checkFunc = trueFunction,  openFunc = sevenday_pop_open},
	["subscribe_pop"] = {checkFunc = subscribe_pop_check,  openFunc = subscribe_pop_open},
	["mergeActivity_pop"] = {checkFunc = mergeActivity_pop_check,  openFunc = mergeActivity_pop_open},
	["userReward_pop"] = {checkFunc = userReward_pop_check,  openFunc = userReward_pop_open},
	["userNameLock_pop"] = {checkFunc = userNameLock_pop_check,  openFunc = userNameLock_pop_open},
	["avatarDiamondShop_pop"] = {checkFunc = avatarDiamondShop_pop_check,  openFunc = avatarDiamondShop_pop_open},
	["goldWish_pop"] = {checkFunc = goldWish_pop_check,  openFunc = goldWish_pop_open},
	["newbieTask_pop"] = {checkFunc = newbieTask_pop_check,  openFunc = newbieTask_pop_open},
	["associationEmail_pop"] = {checkFunc = associationEmail_pop_check,  openFunc = associationEmail_pop_open},
	["activity_1000"] = {checkFunc = activity_1000_check, openFunc = activity_1000_open},
	["pay_activity"] = {checkFunc = pay_activity_check, openFunc = pay_activity_open},
	["king_notify_pop"] = {checkFunc = king_notify_check, openFunc = king_notify_open},
    ["amazon_pop"] = {checkFunc = amazon_pop_check, openFunc = amazon_pop_open},
}
------------------------------------ 首弹Cell处理 Ended ------------------------------------

-- 读取数据格式
-- 首弹
-- 事件;次数;权重|事件;次数;权重|事件;次数;权重|
-- 对应存储格式则为
-- 事件;次数|事件;次数
-- sign_pop:登录奖励 month_pop:月卡 gift_pop:礼包 event_pop:活动 sevenday_pop 7日付费  userReward_pop:龙宝藏

local firstPopController = class("firstPopController", function() return cc.Node:create() end)
firstPopController.__index = firstPopController

function firstPopController.getInstance()
	if not _instance then
		_instance = firstPopController.new()
		_instance:retain()
	end

	return _instance
end

function firstPopController.purge()
	if _instance then
		_instance:purgeData()
		_instance:release()
	end
	_instance = nil
end

function firstPopController:ctor()
	-- self:activityShowEnterView()
	self.regCountryTbl = nil
	self.notShow = false
end

function firstPopController:purgeData()
	-- 释放相关数据
	unregisterScriptObserver(self, MSG_OLD_EXCHANGE_INIT)
	self.popTime = nil
	self.regCountryTbl = nil
    self.notShow = false
    self.m_notFirstShow = nil
end

function firstPopController:checkRegCountryTbl(key)
	if self.regCountryTbl == nil then
		self.regCountryTbl = {}
		local str = CCCommonUtilsForLua:getPropById("99033", "k4")
		-- dump(str, "firstPopController:checkRegCountryTbl str is: ")
		-- 格式为：key;country;country;country|key;country;country;country
		local tbl = string.split(str, "|")
		for _, value in pairs(tbl) do
			-- key;country;country;country
			local tmp = string.split(value, ";")
			if tmp[1] and tmp[1] ~= "" then
				local newTbl = {}
				for i = 2, #tmp do
					local country = tmp[i]
					newTbl[country] = true
				end
				self.regCountryTbl[tmp[1]] = newTbl
			end
		end
		-- dump(self.regCountryTbl, "self.regCountryTbl is: ")
	end
	-- dump(self.regCountryTbl[key], "self.regCountryTbl["..key.."] is: ")
	-- 所有条件都符合，开始限制弹出国家
	if self.regCountryTbl[key] == nil then
		return true
	else
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local country = playerInfo:call("getRegCountry")
		if self.regCountryTbl[key][country] then
			return true
		end
	end
end

function firstPopController:setPopViewShow(beShow)
	self.notShow = not beShow
end

function firstPopController:activityShowEnterView()
	-- 欧盟选择界面
	if CCCommonUtilsForLua:isFunOpenByKey("EUagreement") then
		if PlayerInfoController.isEUMember and cc.UserDefault:getInstance():getStringForKey("user_choose_area", "") == "" then
			return
		end
	elseif CCCommonUtilsForLua:isFunOpenByKey("GDRP_chooise_country_switch") then
		local area = cc.UserDefault:getInstance():getStringForKey("user_choose_area", "")
	    local channel = GlobalData:call("shared"):getProperty("analyticID")
		if area == "" and channel ~= "nstore" and channel ~= "tstore" and ImperialSceneLuaManager.getInstance().isInPermitCountry then 
			return
		end
	end

	-- 巨龙季后赛条款
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_state") and ImperialSceneLuaManager.getInstance().dragon_state_isShow then
    	return
    end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local isLocked = playerInfo:getProperty("AccountLocked")
	if isLocked == 1 then
		return
	end

	if self.notShow then
		-- 此处为强制首弹逻辑的处理，只拦截一次
		self.notShow = false
		return
	end

	local status = ToNewServerController.getInstance().status
	if status ~= 0 then
		-- 巨龙活动周, 回归玩家自动弹出活动界面
		local key = "guide_CallOfDragon_zhanyoujijie"
		if not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", key) then
			local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
			local festivalId = "30437605" -- 巨龙活动节日ID
			local activityId = "57329" -- 玩家集结活动ID
			if festivalCtl:isFestivalOpenById(festivalId) and festivalCtl:isActivityOpenById(activityId) then
				local view = Drequire("game.activity.CallOfDragon.CallOfDragonMainView"):create(festivalId)
				PopupViewController:addPopupView(view)
				local dict = CCDictionary:create()
				dict:setObject(CCString:create(activityId), "activityId")
				CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_OPEN_ACTIVIY", dict)
				FunBuildController:call("SendRecordeToServer", key)
				return
			end
		end
		-- 女神节活动周, 回归玩家自动弹出活动界面
		key = "guide_WomensDay_zhanyoujijie"
		if not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", key) or GlobalData:call("shared"):getProperty("invitationCode") ~= "" then
			local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
			local festivalId = "30437607" -- 女神节活动节日ID
			local activityId = "57342" -- 女神节玩家集结活动ID
			if festivalCtl:isFestivalOpenById(festivalId) and festivalCtl:isActivityOpenById(activityId) then
				local view = Drequire("game.activity.WomensDay.WomensDayMainView"):create(festivalId)
				PopupViewController:addPopupView(view)
				local dict = CCDictionary:create()
				dict:setObject(CCString:create(activityId), "activityId")
				CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_OPEN_ACTIVIY", dict)
				FunBuildController:call("SendRecordeToServer", key)
				return
			end
		end
	end

	if FunBuildController:call("getMainCityLv") < 3 then
		return
	end

	-- 检测是否链接弹出逻辑
	if Drequire("game.controller.CommonShareURLController").checkOpenByUrl() then
		return
	end

	-- 版本更新公告
	local sUpdateCtrl = require("game.ServerUpdate.ServerUpdateController").getInstance()
	if sUpdateCtrl:canShow() then
		sUpdateCtrl:showUpdate()
		return
	end

	-- 正在预览不首弹
	local preview = cc.UserDefault:getInstance():getBoolForKey("citystyle_preview", false)
	if preview then return end
	
	if CCCommonUtilsForLua:isFunOpenByKey("2018_christmas_ui") then
		
		local obj = ActivityController:call("getInstance"):call("getActObj", "57320")
		if obj and tonumber(obj:getProperty("endTime")) > getTimeStamp() and tonumber(obj:getProperty("startTime")) <= getTimeStamp() and not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", "xmas_login") then 
			FunBuildController:call("SendRecordeToServer", "xmas_login")
			local view = Drequire("game.activity.ChristmasDay.XmasLoginView"):create()
			PopupViewController:addPopupView(view)
			return 
		end
	end

	-- 新和服活动首弹
	if CCCommonUtilsForLua:isFunOpenByKey("good_merge_activity") then
		local obj = ActivityController:call("getInstance"):call("getActObj", "57374")
		if obj and tonumber(obj:getProperty("endTime")) > getTimeStamp() and tonumber(obj:getProperty("startTime")) <= getTimeStamp() and not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", "new_merge_activity_login") then 
			FunBuildController:call("SendRecordeToServer", "new_merge_activity_login")
			local view = Drequire("game.activity.MergeServerActivity.MergeServerLoginView"):create()
			PopupViewController:addPopupView(view)
			return 
		end
	end

	--巨龙全球赛|霸主战不弹
	local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DESPOT or 
		serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		return
	end

	--新手boss不弹
	local tutorial = TutorialBossController:getInstance()
	if tutorial:canFirstPopup() then
		return
	end
	--火鹰boss不弹
	local fireEagle = FireEagleBossController:getInstance()
	if fireEagle:canFirstPopup() then
		return
	end
    
    -- 登陆不弹出
    if not self.m_notFirstShow then
        self.m_notFirstShow = true
        return
    end

	-- dump("enter ~~~~~~~~~ activityShowEnterView ~~~~~~~~~~~~~1")
	local showEnterViewData = self:getShowEnterViewData()
	local curTime = getWorldTime()
	if not self.pushTime then
		self.pushTime = tonumber(CCCommonUtilsForLua:getPropById("99018", "k2"))
	end
	if self.popTime and curTime - self.popTime < self.pushTime then
		return
	end
	self.popTime = curTime

	-- 已弹出列表次数
	if table_is_empty(showEnterViewData) then
		local firstPopGroup = CCCommonUtilsForLua:getPropById("99033", "k1")
		-- dump(firstPopGroup, ' firstPopGroup is: ')
		local tmp = string.split(firstPopGroup, ";")
		-- dump(tmp)
		local index = math.random(1, #tmp)
		local firstPopUp = tmp[index]
		if eventListTbl[firstPopUp] then
			-- if 'avatarDiamondShop_pop' == firstPopUp then -- 不立即显示，定时检查，有数据后显示
			-- 	local retryCnt = 1
			-- 	function tryShowEnterView()
			-- 		MyPrint('tryShowEnterView', retryCnt)
			-- 		retryCnt = retryCnt + 1
			-- 		if eventListTbl[firstPopUp].checkFunc() then
			-- 			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryId)
			-- 			eventListTbl[firstPopUp].openFunc()
			-- 			self.entryId = nil
			-- 			return
			-- 		end
			-- 		if not self.entryId then
			-- 			self.entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(tryShowEnterView , 1.0, false)
			-- 		end
			-- 	end
			-- 	tryShowEnterView()
			-- elseif eventListTbl[firstPopUp].checkFunc() then
			if eventListTbl[firstPopUp].checkFunc() and self:checkRegCountryTbl(firstPopUp) then
				MyPrint("start open firstPopUp", firstPopUp)
				eventListTbl[firstPopUp].openFunc()
				self:setShowEnterViewData(showEnterViewData, firstPopUp)
				return
			end
		end
	else
		-- dump(showEnterViewData, "showEnterViewData is: ")
		local num = 0
		local maxNum = tonumber(CCCommonUtilsForLua:getPropById("99033", "k3"))
		if maxNum then
			for key, count in pairs(showEnterViewData) do
				num = num + count
			end
			if num >= maxNum then
				return
			end
		end
	end

	local eventPopList = self:getShowEnterViewConfig()
	-- eventPopList = {
	-- 	["Activity_pop_57156"] = {count = 0, rate = 100},
	-- }
	local newTbl = {}
	local rateCount = 0
	-- 检测可弹页面
	for key, event in pairs(eventPopList) do
		-- dump(" key["..key.."] is: "..tostring(showEnterViewData[key]))
		if not showEnterViewData[key] then
			showEnterViewData[key] = 0
		end
		if eventListTbl[key]    -- 必须是已存在的数据
			and (event.count <= 0 or (event.count >0 and event.count > showEnterViewData[key]))  	-- 次数允许
			and eventListTbl[key].checkFunc()  		--检测允许
			and self:checkRegCountryTbl(key) 
			then
			rateCount = rateCount + event.rate
			newTbl[#newTbl + 1] = {key = key, rateCount = rateCount}
		else
			local pos = string.find(key, "Activity_pop_")
			if pos == 1 then
				if (event.count <= 0 or (event.count >0 and event.count > showEnterViewData[key])) then
					local activityId = string.gsub(key, "Activity_pop_", "")
					if tonumber(activityId) > 0 
						and Activity_pop_check(activityId) 
						and self:checkRegCountryTbl(activityId)
						then
						rateCount = rateCount + event.rate
						newTbl[#newTbl + 1] = {key = key, rateCount = rateCount, actId = activityId, openFunc = Activity_pop_open}
					end
				end
			end

			pos = string.find(key, "ActivityPage_")
			if pos == 1 then
				if (event.count <= 0 or (event.count >0 and event.count > showEnterViewData[key])) then
					local activityPageId = string.gsub(key, "ActivityPage_", "")
					local activityId = CCCommonUtilsForLua:call("getPropByIdGroup","activity_page",activityPageId,"call_activity")
					if tonumber(activityPageId) > 0 
						and Activity_pop_check(activityId) 
						and ActivityPageCheck(activityPageId) 
						and self:checkRegCountryTbl(activityPageId)
						then
						rateCount = rateCount + event.rate
						newTbl[#newTbl + 1] = {key = key, rateCount = rateCount, actId = activityId, openFunc = Activity_pop_open}
					end
				end
			end
		end
	end
	-- dump(newTbl, "sort use event ~~~~~~")
	if #newTbl == 0 then
		return
	end
	-- 根据权重随机
	local curRate = math.random(1, rateCount)
	for i = 1, #newTbl do
		if curRate <= newTbl[i].rateCount then
			-- newTbl[i].key = "xianlianActivity_pop"
			-- dump(newTbl[i].key.." start open ~~~~~~~~~~")
			self:setShowEnterViewData(showEnterViewData, newTbl[i].key)
			if eventListTbl[newTbl[i].key] then
				eventListTbl[newTbl[i].key].openFunc()
			elseif newTbl[i].openFunc then
				newTbl[i].openFunc(newTbl[i].actId)
			end
			return
		end
	end
end

function firstPopController:getShowEnterViewConfig()
	-- local popList = "sign_pop;10;100|month_pop;1;100|gift_pop;0;300|event_pop;5;100|subscribe_pop;1;1000"
	local popList = CCCommonUtilsForLua:getPropById("99033", "k2")
	-- dump(popList, "popList is : ")
	local tbl = {}

	local tmp = string.split(popList, "|")
	for key, list in pairs(tmp) do
		local data = string.split(list, ";")
		if data[1] and data[2] and data[3] then
			tbl[data[1]] = {count = tonumber(data[2]), rate = tonumber(data[3])}
		end
	end
	-- dump(tbl, "getShowEnterViewConfig")
	return tbl
end

-- 取已弹出数据，如果没有则认为该首弹"
function firstPopController:getShowEnterViewData()
	local tomorrowTime = GlobalDataCtr.getTomorrowTime()
	local heroName = GlobalDataCtr.getPlayerName()
	local oldTime = tonumber(cc.UserDefault:getInstance():getStringForKey(SHOW_ENTER_VIEW_POPUP_TIME..heroName, ""))

	if oldTime ~= tomorrowTime then
		-- 无数据，返回空表
		cc.UserDefault:getInstance():setStringForKey(SHOW_ENTER_VIEW_POPUP_TIME..heroName, tostring(tomorrowTime))
		cc.UserDefault:getInstance():setStringForKey(SHOW_ENTER_VIEW_POPUP_SIGN..heroName, "")
		return {}
	end

	local tbl = {}
	local signStr = cc.UserDefault:getInstance():getStringForKey(SHOW_ENTER_VIEW_POPUP_SIGN..heroName, "")
	-- dump(" get signStr is: "..signStr)
	local tmp = string.split(signStr, "|")
	for key, eventList in pairs(tmp) do
		local data = string.split(eventList, ";")
		if data[1] and data[2] then
			-- tbl[#tbl+1] = {key = data[1], count = tonumber(data[2])}
			tbl[data[1]] = tonumber(data[2])
		end
	end
	return tbl
end

-- 存储规则 事件;次数
function firstPopController:setShowEnterViewData(tbl, eventKey)
	if eventKey then
		if not tbl[eventKey] then
			tbl[eventKey] = 0
		end
		tbl[eventKey] = tbl[eventKey] + 1
	end
	-- dump(tbl, "setShowEnterViewData ~~~~~~~~~")
	local signStr = ""
	for key, count in pairs(tbl) do
		signStr = signStr..key ..";"..count.."|"
	end
	local heroName = GlobalDataCtr.getPlayerName()
	cc.UserDefault:getInstance():setStringForKey(SHOW_ENTER_VIEW_POPUP_SIGN..heroName, signStr)
	return true
end

-- -- 具体逻辑处理部分
-- -- 礼包弹出逻辑
-- function firstPopController:gift_pop_open()
-- 	-- body
-- 	dump("gift_pop_open ~~~~~~~~~~ ")
-- 	if LiBaoController.getInstance():getHasInitdata() then
-- 		unregisterScriptObserver(self, MSG_OLD_EXCHANGE_INIT)
-- 		local view = RechargeACTVCell:call("create", 14)
-- 		view:call("setCloseShowGuide", true)
-- 		PopupViewController:addPopupView(view)
-- 		local popItemId = LiBaoController.getInstance():getPopItemId()
-- 		LiBaoController.getInstance():countPopupItem({itemId = popItemId})
-- 	else
-- 		registerScriptObserver(self, self.gift_pop_open, MSG_OLD_EXCHANGE_INIT)
-- 	end
-- end

function firstPopController:month_pop_open()
	-- body
	unregisterScriptObserver(self, MSG_OLD_EXCHANGE_INIT)
	if LiBaoController.getInstance():getHasInitdata() and LiBaoController.getInstance():getGoldExchangeFromListByType() then
		if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        	CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
		else
			local view = MonthCardView:call("create")
			PopupViewController:addPopupInView(view)
		end
	else
		registerScriptObserver(self, self.month_pop_open, MSG_OLD_EXCHANGE_INIT)
	end
end

return firstPopController
