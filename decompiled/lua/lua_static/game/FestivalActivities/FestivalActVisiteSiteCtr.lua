----------------
--积分进度活动控制类
----------------
local FestivalActVisiteSiteCtr = class("FestivalActVisiteSiteCtr")
local FestivalActVisiteSiteRewardCmd = class("FestivalActVisiteSiteRewardCmd",LuaCommandBase)
function FestivalActVisiteSiteRewardCmd.create(actID,cityId)	
	local ret = FestivalActVisiteSiteRewardCmd.new()
	ret:initWithName("festivalview.data1")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("cityId", CCString:create(cityId))
	ret:send() 
end
function FestivalActVisiteSiteRewardCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
       return tbl
    end
    local awards = tbl.rewardData
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end   
   	FestivalActVisiteSiteCtr.getInstance():parseRewardData(tbl)
    return true
end
local FestivalActVisiteSiteRankCmd = class("FestivalActVisiteSiteRankCmd",LuaCommandBase)
function FestivalActVisiteSiteRankCmd.create(actID,cityId)	
	local ret = FestivalActVisiteSiteRankCmd.new()
	ret:initWithName("festivalview.data2")
	ret:putParam("activityId", CCString:create(actID))

	ret:send() 
end
function FestivalActVisiteSiteRankCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
       return tbl
    end
  
   	FestivalActVisiteSiteCtr.getInstance():parseRankData(tbl)
    return true
end

local FestivalActVisiteSiteShareCmd = class("FestivalActVisiteSiteRewardCmd",LuaCommandBase)
function FestivalActVisiteSiteShareCmd.create(actID)	
	local ret = FestivalActVisiteSiteShareCmd.new()
	ret:initWithName("festivalview.share")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActVisiteSiteShareCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
       return tbl
    end
   FestivalActVisiteSiteCtr.getInstance():parseShareData(tbl)
    return true
end

-------------------------------- cmd end --------------------------------
local   FestivalActVisiteSiteInstance = nil

local FestivalActVisiteSiteInstance = FestivalActVisiteSiteInstance or nil
function FestivalActVisiteSiteCtr.getInstance()
	if FestivalActVisiteSiteInstance == nil then
		FestivalActVisiteSiteInstance = FestivalActVisiteSiteCtr.new()
	end
	return FestivalActVisiteSiteInstance
end

function FestivalActVisiteSiteCtr:ctor()
	self.actId = "57514"	
	self.siteData = {}
	self.rewardIds = {}
	self.rankData = {}
	---描述 图片 资源
	self.rankPic  = string.split( CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2"),",")
    self.rankPic  = {"Alliance_Ranking2.png","Alliance_Ranking3.png","Alliance_Ranking4.png"}
	self.cityDesc = {}
	self.cityIndex = {}
   
end

function FestivalActVisiteSiteCtr:reqData(activityId)
		local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActVisiteSiteCtr:parseData(tbl)
	--dump(tbl,"FestivalActVisiteSiteCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	
	
	self.shareEndTime = tonumber(tbl.shareCd) + getTimeStamp()
	self.boxEndTime = tonumber(tbl.cdTimes) + getTimeStamp()
	self.todayLeftCount = tonumber(tbl.leftVisitTimes)
	self.state = tonumber(tbl.state) --1 可以拜访   2不能拜访只能领奖
	if tbl.rankReward then
		self.rewardIds = tbl.rankReward
	end
	if tbl.cityData then
		self.siteData = {}  
	    self.cityIndexs = {}
		for i,v in ipairs(tbl.cityData) do
			local data = {}
			data.cityId = v.cityId
			data.cityIndex = WorldController:call('getIndexByPoint', cc.p(tonumber(v.x),tonumber(v.y)))
			data.todayHot = "?"
			data.lastHot = v.hotData
			data.hotRate = v.luck
		
			data.todayBoxNum = tonumber(v.visit)--今日宝箱数量
			data.rewardboxNum = v.rewardNum and tonumber(v.rewardNum) or 0--可领奖宝箱数量
			data.rank = tonumber(v.rank)
			data.name =   self:getSiteDesc(data.cityIndex) and self:getSiteDesc(data.cityIndex).name or ""
			table.insert(self.siteData,data)
		
			self.cityIndexs[v.cityId] = data.cityIndex
	    end

	end
	CCSafeNotificationCenter:postNotification("FestivalActVisiteSiteNode_refresh")
    local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end


function FestivalActVisiteSiteCtr:reqReward(activityId,cityId)
	FestivalActVisiteSiteRewardCmd.create(activityId,cityId)	
end


function FestivalActVisiteSiteCtr:parseRewardData(tbl)
	 -- dump(tbl,"parseRewardData-------")
	  local cityId = tbl.infoDic.cityId
	  for i,v in ipairs(self.siteData) do
	      if v.cityId == cityId then
	      	  v.rewardboxNum =  v.rewardboxNum - 1
	      	   CCSafeNotificationCenter:postNotification("FestivalActVisiteSiteNode_refresh")
	      	  break
	      end
	  end
end

function FestivalActVisiteSiteCtr:reqRank(activityId)
	FestivalActVisiteSiteRankCmd.create(activityId)	
end

function FestivalActVisiteSiteCtr:parseRankData( tbl )
	-- body
	--dump(tbl,"parseRankData-------")
	 if tbl.history then
    	self.rankData = {}
    	for i,v in ipairs(tbl.history) do
    		if v.data ~= "" then
    			local data = {}
		    	data.time = tonumber(v.date)
		    	data.rank = {}
		    	local json = require("CommonLib.dkjson")
		        local jsondata = json.decode( v.data) or {}
		      
		    	for j=1,#jsondata do
		    		local value =  jsondata[j]
		    		local item = {}
		    		local desc = self:getSiteDescByCityId(value.cityId) 
			    	item.hot = value.hotData
			    	item.pic = desc and desc.pic .. ".png" or ""
			    	item.picScale = self.picScale and self.picScale[2] and tonumber(self.picScale[2]) or 1
			    	item.rank = value.rank
			    	item.rankPic = self.rankPic[tonumber(value.rank)] or ""
			    	item.cityId = value.cityId
			    	item.name = desc and desc.name or ""
			    	table.insert(data.rank,item)
		    	end
		     table.insert(self.rankData ,data)

    		end
	    	
        end
    end
end

function FestivalActVisiteSiteCtr:reqShare( actId)
 	-- body
    FestivalActVisiteSiteShareCmd.create(actId)
 end 
function FestivalActVisiteSiteCtr:parseShareData(tbl)
    --dump(tbl,"parseShareData-----")
	self.shareEndTime = tonumber(tbl.shareCd) + getTimeStamp()
	 CCSafeNotificationCenter:postNotification("FestivalActVisiteSiteNode_refresh")
	
   
    local myAllianceId = PlayerInfoController:getAllianceId()
     if myAllianceId == "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
        return
    end
    local mineUid = PlayerInfoController:getUid()
    local param = 
    {
        key = "visiteSiteShare",
        uid = mineUid,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)

    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = "681681",
        post = 39,
        extra = 
        {
        	sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 1,
            recordClickStatu = 0,
            contentInfo = 
            {
               contentType = 2,
               clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
              
            }
        }
    }

    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("4100027"))
end

function FestivalActVisiteSiteCtr:getRedDotNum( actId )
	-- body
	return 0
end

function FestivalActVisiteSiteCtr:getSiteDesc( cityIndex )
	-- body
	
	 local  cityIndex = tostring(cityIndex)
	if self.cityDesc[cityIndex] then
		return self.cityDesc[cityIndex] 
	end
   
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
	--para3 = "450,450;41576061;camel_station_tile;256954;station_1.png|750,450;41576062;camel_station_tile;256954;station_2.png|750,750;41576063;camel_station_tile;256954;station_3|450,750;41576064;camel_station_tile;256954;station_4|0.3,0.15,0.6"
     local decsStr = string.split(para3,"|")
    
     if next(decsStr) ~= nil and #decsStr > 0 then
     	for i,v in ipairs(decsStr) do
     		if i < 5 then
     		   local str = string.split(v,";")
     		   local  pos = string.split(str[1],",")
               local index = WorldController:call('getIndexByPoint', cc.p(tonumber(pos[1]),tonumber(pos[2])))
     		  if not self.cityDesc[index] then
     		 	 local data = {}
     		 	 data.name = getLang(str[2])
     		 	 data.pic = str[3]
     		 	 data.rewardId = str[4] or ""
     		 	 data.extraPic = str[5] or ""
     		 	 self.cityDesc[tostring(index)] = data
              end
          else
          	self.picScale = string.split(v,",")
     	  end
     		
     	end
     end
    
     return  self.cityDesc[cityIndex] 
end


function FestivalActVisiteSiteCtr:getSiteDescByCityId(cityid)
        return self:getSiteDesc(self.cityIndexs[cityid])
end
function FestivalActVisiteSiteCtr:popMapVisiteSitePopView(cityIndex)
	local isActOpen = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isActivityOpenById(self.actId)
	if not isActOpen then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("133083"))
	end
	if isCrossServerNow() then
		-- 跨服状态，无法查看
	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
	   return
    end  
   
	self:reqData(self.actId)
    
    local siteDesc =  self:getSiteDesc(cityIndex)
  
    local data = {}
	data.title =  siteDesc and siteDesc.name or ""
	data.desc1 =  "681686"
	data.desc2 = getLang("681685")
	
	data.btnText =getLang("106228")
    data.rewardId = siteDesc and siteDesc.rewardId or ""
	data.pic =  siteDesc and  siteDesc.pic .. ".png" or ""
	data.picScale = self.picScale and self.picScale[3] and tonumber(self.picScale[3] ) or 1
	data.cityIndex = cityIndex
	data.matchType =  51
	data.leftCount = self.todayLeftCount 
	data.controller = self:getInstance()
	data.msg = "FestivalActVisiteSiteCtr_refresh"
  
	CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")				  
	local view  = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"):create(data) 
	PopupViewController:addPopupView(view)
	
	
end

function FestivalActVisiteSiteCtr:handleClickMessage( ... )
	-- body
	local fesId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
    require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(fesId, self.actId)
end


return FestivalActVisiteSiteCtr