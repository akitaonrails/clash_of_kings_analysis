local FestivalActivitiesVisitController = class("FestivalActivitiesVisitController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
-------------------------------- SendShare cmd begin --------------------------------

local SendShareCmd = class("SendShareCmd", LuaCommandBase)
function SendShareCmd.req(activityId)
	local ret = SendShareCmd.new()
	ret:initWithName("festivalview.share")
	ret:putParam("activityId", CCString:create(activityId))
	ret:send()
end

function SendShareCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesVisitController.getInstance():refreshShareTime(tbl,params)
	return true
end

-------------------------------- SendShare cmd end --------------------------------

function FestivalActivitiesVisitController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesVisitController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesVisitController:ctor()
	self.m_data = {}
	self.activityId = '57475'
end

function FestivalActivitiesVisitController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId), self)
end

function FestivalActivitiesVisitController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesVisitController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		if data.hasTarget and not data.hasReceived then
			redDotNum = redDotNum + 1
		end
	end
	return redDotNum
end

function FestivalActivitiesVisitController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}	
	--当前是否有npc
	if params:objectForKey("hasNPC") then
		tblData["hasTarget"] = params:valueForKey("hasNPC"):getCString() == "1" and true or false
	else
		tblData["hasTarget"] = false
	end

	--当前npc的奖励已经领取过了
	if params:objectForKey("alreadyRewarded") and params:valueForKey("alreadyRewarded"):getCString() == "1" then
		tblData["hasReceived"] = true
	else
		tblData["hasReceived"] = false
	end

	--刷新倒计时
	if params:objectForKey("lessTime") then
		tblData["refreshTime"] = tonumber(params:valueForKey("lessTime"):getCString()) / 1000 + 5
	else
		tblData["refreshTime"] = 60
	end
	--是第几个npc
	if params:objectForKey("positionindex") then
		tblData["positionIndex"] = tonumber(params:valueForKey("positionindex"):getCString())
	else
		tblData["positionIndex"] = -1
	end
	--npcId
	if params:objectForKey("monsterId") then
		tblData["monsterId"] = params:valueForKey("monsterId"):getCString()
	else
		tblData["monsterId"] = ""
	end	

	--需要挂载特效的稀有道具
	if params:objectForKey("shineItemId") then
		tblData["rareItems"] = string.split(params:valueForKey("shineItemId"):getCString(),";")
	else
		tblData["rareItems"] = {}
	end

	--下次可分享的时间戳 
	if params:objectForKey("nextShareTime") then
		tblData["nextShareTime"] = tonumber(params:valueForKey("nextShareTime"):getCString()) / 1000 + 1	
	end

	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesVisitController:sendShareMsg(activityId)
	if activityId ~= nil then
		SendShareCmd.req(activityId)
	end
end

function FestivalActivitiesVisitController:refreshShareTime(tbl,params)
	local activityId = tbl.infoDic.activityId
	--下次可分享的时间戳 
	if nil ~= self.m_data[activityId] and params:objectForKey("nextShareTime") then
		self.m_data[activityId]["nextShareTime"] = tonumber(params:valueForKey("nextShareTime"):getCString()) / 1000 + 1	
	end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)	
end

-------------入口移植-----------------

--日常奖励入口需要实现方法
function FestivalActivitiesVisitController:getViewKey()
    -- 活动的key
    return "festivalVisit"
end

function FestivalActivitiesVisitController:checkOpen()
    local open = isFunOpenByKey('christmas_2019_npc')
    if not open then
        return
    end
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "entrance")
    if entrance ~= '1' then
        return false
    end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))  
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    if nowtime >= sT and nowtime < eT then
        self:downLoadRes(self.activityId)
		return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActivitiesVisitController:getTipsCount()
    -- return self:getRedDotNum()
	return 0
end

-- 必须实现的函数，创建对应页面
function FestivalActivitiesVisitController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.Visit.WelfareVisitNode"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数
function FestivalActivitiesVisitController:getObjName()
    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
    if #festival_info>=3 then
        return getLang(festival_info[3])
    else
        return ''
    end
end

-- 必须实现的函数
function FestivalActivitiesVisitController:getObjIcon()
	local obj = ActivityController:call("getActObj", self.activityId)
	if obj then
		obj:loadActivityRes()
	end
	CCLoadSprite:call("loadDynamicResourceByName", "halloween_candy1_face")
    local icon = self:getActThemeName()..'_icon.png'
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    return tpic
end

-- 下载资源
function FestivalActivitiesVisitController:downLoadRes(activityId)
    local v = activityId
    local dynamicMd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicMd5")
    local dynamicAndroidmd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicAndroidmd5")
    local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicRes")
    local downLevel = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "down_level")
    local md5 = isAndroid() and dynamicAndroidmd5 or dynamicMd5
    if md5 ~= "" and dynamicRes ~= "" and downLevel ~= "" and not DynamicResourceController2:call("checkDynamicResource", dynamicRes) then
        DynamicResourceController2:call("initFunPackResource", dynamicRes, md5, tonumber(downLevel), 1)
    end
end

function FestivalActivitiesVisitController:getActThemeName()
	-- 策划配置的主题图片名
	local monsterInfo = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para2")
	local monsterTbl = string.split(monsterInfo, ";")
	if #(monsterTbl or {}) >= 4 then
		local bgPic = monsterTbl[2]
		return bgPic
	end
	local bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "picture")
	return bgPic
end

return FestivalActivitiesVisitController