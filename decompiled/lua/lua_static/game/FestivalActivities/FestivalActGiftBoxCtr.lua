-------------
--天降礼盒控制类
-------------
local FestivalActGiftBoxCtr = class("FestivalActGiftBoxCtr")
local FestivalActGiftBoxNodeCmd = class("FestivalActGiftBoxNodeCmd",LuaCommandBase)
function FestivalActGiftBoxNodeCmd.create(actID)	
	local ret = FestivalActGiftBoxNodeCmd.new()
	ret:initWithName("godDropBox.getView")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActGiftBoxNodeCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActGiftBoxCtr.getInstance():parseData(tbl)
    return true
end

-------------------------------- cmd end --------------------------------
local   FestivalActGiftBoxInstance = nil

local FestivalActGiftBoxInstance = FestivalActGiftBoxInstance or nil
function FestivalActGiftBoxCtr.getInstance()
	if FestivalActGiftBoxInstance == nil then
		FestivalActGiftBoxInstance = FestivalActGiftBoxCtr.new()
	end
	return FestivalActGiftBoxInstance
end

function FestivalActGiftBoxCtr:ctor()
	self.actId = "57494"	
	self.todayLeftCount = -1 	
	self.point  = 0
	self.state = 0
	self.endTime = 0

	self.dialogTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "para1"),";") 
end

function FestivalActGiftBoxCtr:reqData(activityId)
	FestivalActGiftBoxNodeCmd.create(activityId)	
end




function FestivalActGiftBoxCtr:parseData(tbl)
	--dump(tbl,"FestivalActGiftBoxCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	  

	self.todayLeftCount = tonumber(tbl.leftGameTimes)
	self.state = tonumber(tbl.gainState)	
	self.endTime = tonumber(tbl.nextTime)/1000
	self.point = tonumber(tbl.point)

	CCSafeNotificationCenter:postNotification("FestivalActGiftBoxCtr_refresh")
end
---获得地图上mapviewmapview
function FestivalActGiftBoxCtr:popMapGiftBoxUnderPopView(cityIndex)
	-- body		
	if isCrossServerNow() then
		-- 跨服状态，无法查看
	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
	   return
	end
	--活动未开启
	local isActOpen = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isActivityOpenById(self.actId)
	if not isActOpen then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
		return
	end

	local data = {}
	data.leftCount = self.todayLeftCount
	data.title =  getLang( #self.dialogTbl > 0  and  self.dialogTbl[5] or  "670702")
	data.desc1 =  getLang(#self.dialogTbl > 0  and  self.dialogTbl[6] or"670701",self.todayLeftCount)
	data.desc2 = getLang(#self.dialogTbl > 0  and  self.dialogTbl[7] or "670703")
	
	data.btnText =getLang("150273")	
	data.pic ="gift_under.png"
	data.cityIndex = cityIndex
	data.matchType =  50	
	data.msg = "FestivalActGiftBoxCtr_refresh"	
	data.controller = self:getInstance()
    data.rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
	--local para3 = "gift_under.png|-10,-10|0.9"
	local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
	local picStr = string.split(para3,"|")
	if #picStr > 2 then
			data.pic = picStr[1]
			data.picPos = picStr[2]
			data.picScale = picStr[3]
	end

    self:reqData(self.actId)

	CCLoadSprite:call("loadDynamicResourceByName", "giftBox_face")
	local view  = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"):create(data) 
	PopupViewController:addPopupView(view)
		

end
	




return FestivalActGiftBoxCtr