local FestivalActGiftWarNodeCtr = class("FestivalActGiftWarNodeCtr")



local FestivalActGiftWarNodeGoCmd = class("FestivalActGiftWarNodeGoCmd",LuaCommandBase)
function FestivalActGiftWarNodeGoCmd.create(actID)
	dump(actID,"FestivalActGiftWarNodeGoCmd")
	local ret = FestivalActGiftWarNodeGoCmd.new()
	ret:initWithName("festivalview.data1")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActGiftWarNodeGoCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	 dump(tbl,"FestivalActGiftWarNodeGoCmd:handleReceive")
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActGiftWarNodeCtr.getInstance():parseGoData(tbl)
    return true
end



-------------------------------- cmd end --------------------------------
local   FestivalActGiftWarInstance = nil

local FestivalActGiftWarInstance = FestivalActGiftWarInstance or nil
function FestivalActGiftWarNodeCtr.getInstance()
	if FestivalActGiftWarInstance == nil then
		FestivalActGiftWarInstance = FestivalActGiftWarNodeCtr.new()
	end
	return FestivalActGiftWarInstance
end

function FestivalActGiftWarNodeCtr:ctor()
	self.rewardId = ""
	self.codeTime = 300
	self.leftGiftCount  = 0
	self.todayLeftCount = -1
	
	self.point  = 0
	self.giftRefreshTime = 0
    self.actId = "57423"
	self.activityId = self.actId
	self.dialogTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "para1"),";") 
end

function FestivalActGiftWarNodeCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId), self)
end




function FestivalActGiftWarNodeCtr:parseData(tbl, params)
	dump(tbl,"FestivalActGiftWarNodeCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	
    self.giftRefreshTime = tonumber(tbl.time)or 0
    self.codeTime = tonumber(tbl.cd) or 0
    self.leftGiftCount = tonumber(tbl.giftCount) 
    self.rewardId = tbl.rewardId or ""

    local timesAll = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "todayMaxLimit") )or 0

    self.todayLeftCount = math.max(0,timesAll - atoi(tbl.collectCount))
	
	CCSafeNotificationCenter:postNotification("FestivalActGiftWarNodeCtr_refresh")

	local dict = CCDictionary:create()
   dict:setObject(CCString:create(self.actId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end

function FestivalActGiftWarNodeCtr:refreshLeftGiftCount( tbl )
	if tbl.count then
		 self.todayLeftCount = tonumber(tbl.count)  or 0
		 --刷新地图
		  CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
		  --提示领取成功
		  CCCommonUtilsForLua:call("flyText",  getLang("620117"))
		  self:reqData(self.actId)
	end
	 
end
function  FestivalActGiftWarNodeCtr:refreshLeftGiftZero( tbl )
	-- body
    self.leftGiftCount = 0
    self:reqData(self.actId)
end


function FestivalActGiftWarNodeCtr:reqGo(activityId)
	FestivalActGiftWarNodeGoCmd.create(activityId)
end
function FestivalActGiftWarNodeCtr:parseGoData(tbl)
	dump(tbl,"parseGoData-----")
	self.point = tonumber(tbl.point)
	if self.point > 0 then

    	CCCommonUtilsForLua.jumpToTarget(11,self.point)
    	self:reqData(self.actId)

	end
end
function FestivalActGiftWarNodeCtr:popMapGiftWarPopView(cityIndex)
	-- local isActOpen = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isActivityOpenById(self.actId)
	local isActOpen = ActivityController.getInstance():isActivityOpenWithTime(self.actId)
	if not isActOpen then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("133083"))
	end
	if isCrossServerNow() then
		-- 跨服状态，无法查看
	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
	   return
    end  
    if self.todayLeftCount == -1 then
	 ---礼物大作战  第一次进入该界面请求一下数据
	   self:reqData(self.actId)
    end
 
    local data = {}
	data.title =  getLang( #self.dialogTbl > 0  and  self.dialogTbl[4] or  "650337")
	data.desc1 =  getLang(#self.dialogTbl > 0  and  self.dialogTbl[5] or"650342",self.todayLeftCount)
	data.desc2 = getLang(#self.dialogTbl > 0  and  self.dialogTbl[6] or "650338")
	
	data.btnText =getLang("150273")
  
	data.pic ="giftWar_lihe_bust.png"
	data.cityIndex = cityIndex
	data.matchType =  41
	data.leftCount = self.todayLeftCount 
	data.controller = self:getInstance()
	data.msg = "FestivalActGiftWarNodeCtr_refresh"
  
	--CCLoadSprite:call("loadDynamicResourceByName", "giftWar_face")
	CCLoadSprite:call("loadDynamicResourceByName", "giftWar_cat_face")				  
	local view  = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"):create(data) 
	PopupViewController:addPopupView(view)
	
	
end


function FestivalActGiftWarNodeCtr:getRedDotNum( actId )
	-- body
	local festivalCtr = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
     if  festivalCtr:isActivityOpenById(self.actId) and  self.todayLeftCount > 0 and self.leftGiftCount > 0 and self.codeTime <= 0 then
		return 1
	end
    return 0
end

--日常奖励入口需要实现方法
function FestivalActGiftWarNodeCtr:getViewKey()
    -- 活动的key
    return "giftWar"
end

function FestivalActGiftWarNodeCtr:checkOpen()
	local open = ActivityController.getInstance():isOpenWelfareById(self.activityId, 'five_gift_fight')
	if open then
		if not self.m_getData then
			self.m_getData = true
			self:reqData(self.activityId)
		end
	end
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActGiftWarNodeCtr:getTipsCount()
    if self.todayLeftCount > 0 and self.leftGiftCount > 0 and self.codeTime <= 0 then
		return 1
	end
    return 0
end

-- 必须实现的函数，创建对应页面
function FestivalActGiftWarNodeCtr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.giftWar.WelfareGiftWarNode"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数
function FestivalActGiftWarNodeCtr:getObjName()
    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
    if #festival_info>=3 then
        return getLang(festival_info[3])
    else
        return ''
    end
end

-- 必须实现的函数
function FestivalActGiftWarNodeCtr:getObjIcon()
    --CCLoadSprite:call("loadDynamicResourceByName", "giftWar_face")
	CCLoadSprite:call("loadDynamicResourceByName", "giftWar_cat_face")
    local pic = "gitWar_welfare_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
	CCCommonUtilsForLua:call("setSpriteMaxSize", tpic, 116, true)
    return tpic
end

return FestivalActGiftWarNodeCtr