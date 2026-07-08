---天降浪漫 控制类
local FestivalActivitiesRomanceInSkyCtr = class("FestivalActivitiesRomanceInSkyCtr")


-------------------------------- cmd begin --------------------------------


---免费领取
local FestivalActivitiesRomanceInSkyFreeCmd = class("FestivalActivitiesRomanceInSkyFreeCmd",LuaCommandBase)
function FestivalActivitiesRomanceInSkyFreeCmd.create(actID)	
	local ret = FestivalActivitiesRomanceInSkyFreeCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActivitiesRomanceInSkyFreeCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
    
    
    FestivalActivitiesRomanceInSkyCtr.getInstance():parseData(tbl)
    return true
end



-------------------------------- cmd end --------------------------------

local  FestivalActivitiesRomanceInSkyInstance =  FestivalActivitiesRomanceInSkyInstance or nil
function FestivalActivitiesRomanceInSkyCtr.getInstance()
	if  FestivalActivitiesRomanceInSkyInstance == nil then
		 FestivalActivitiesRomanceInSkyInstance = FestivalActivitiesRomanceInSkyCtr.new()
	end
	return  FestivalActivitiesRomanceInSkyInstance
end

function FestivalActivitiesRomanceInSkyCtr:ctor()
    self.LINE_NUM = 4
    self.rewardIdsList={} ----展示的处理好的 标题 和 rewarid
    self.rewards = {} ---全部的奖励数据
   
    ---处理数据使用           
    self.titleData = {} -- 标题数据
    self.sortRewardIds = {} --- 排好序的 rewardId
    self.sortColor = {}---排好序的color
    self.news = {}
  
end

function FestivalActivitiesRomanceInSkyCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
	
end



function FestivalActivitiesRomanceInSkyCtr:reqGetFree(activityId)
	FestivalActivitiesRomanceInSkyFreeCmd.create(activityId)
end

function FestivalActivitiesRomanceInSkyCtr:parseData(tbl, params)
	--dump(tbl,"FestivalActivitiesRomanceInSkyCtr---parseData-",10)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

    if tbl.refresh then

        local  itemCnt = tbl.refresh.now_num
        local itemid = tbl.refresh.item_id
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemid))
        local uuid = tinfo:getProperty("uuid")
        local awards = {
        {
            type = "7",
            value = {
                count = itemCnt,
                itemId = itemid,
                rewardAdd = tostring(tonumber(itemCnt) -  self.itemCnt),
                uuid = uuid
            }
        }
    }
     
   
        if awards and #awards > 0 then
            createTableFlyReward(awards)
        end 
        tbl = tbl.refresh
    end
    if tbl.item_id then
    	self.itemId = tbl.item_id
    end
    if tbl.point_id then
        self.point = tonumber(tbl.point_id)
    end
    if tbl.now_num then
        self.itemCnt = tonumber(tbl.now_num)
    end
    
    if tbl.next_free_time then
        self.itemAwardTime = tonumber(tbl.next_free_time)/1000
    end
    if tbl.refresh_time then
        self.refreshTime = tonumber(tbl.refresh_time)/1000
    end
	if tbl.reward_info then
		self.rewards = {}
		self.sortRewardIds = {}
		self.titleData = {}
       self.sortColor = {}       
        local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para1")
       -- local para1 = "gaoji.png,670830,2;xiyou.png,670829,1;putong.png,670828,1"
       
        local titleStr =  string.split(para1,";")
      
        if next(tbl.reward_info) ~= nil and #tbl.reward_info >0 then

        	for i,v in ipairs(tbl.reward_info) do
        	    if  not self.sortRewardIds[v.type] then
                     local oneTitle = string.split(titleStr[tonumber(v.type)+1],",")
                    
        	    	  self.sortRewardIds[v.type] = {}
                    ---标题数据

        	    	local titleData = {}
                    titleData.color = v.type
                    titleData.title = oneTitle[2]
                    titleData.openFlag = tonumber(oneTitle[3])
                    titleData.bgPic = oneTitle[1]
				    self.titleData[v.type] = titleData
                   table.insert(self.sortColor,v.type)

                end
        	    --存上全部数据
        	    local data = {}
        	    data.color = v.type
        	    data.status = tonumber( v.remain_num) == 0  and 1 or 0
                data.rewardId = v.reward
                data.remainNum = v.remain_num
                data.num = v.num
        	   
             
               local rwdData = GlobalData:call("getCachedRewardData",v.reward)
                rwdData = arrayToLuaTable(rwdData)   
               if not rwdData or  #rwdData <= 0 then
                  GlobalData:call("requestRewardData", v.reward)
               end
        	   
        	    self.rewards[v.reward] =  data
        	    table.insert(self.sortRewardIds[v.type],v.reward)
            end
        end

        if tbl.publish_info and next(tbl.publish_info) ~= nil  then
            self.news = {}
            for i,v in ipairs(tbl.publish_info) do
                local newsInfo = {}
                newsInfo.name = v.name
                newsInfo.sid = v.sid
                newsInfo.reward = v.reward
                newsInfo.color = v.type
               
                table.insert(self.news,newsInfo)
            end
           
        end

        ---展示按照颜色从高到低排序
        table.sort( self.sortColor, function ( a,b )
          -- body
            return tonumber(a) < tonumber(b)
        end )

       for k,v in pairs(self.sortRewardIds) do
           self:rewardSort(v)
       end
       self:refreshRewardData()
      
        CCSafeNotificationCenter:postNotification("FestivalActivitiesRomanceInSkyNode_refreshui")
       
       -- dump( self.rewards,"self.rewards----")
        --dump(self.sortRewardIds,"self.sortRewardIds----")
       --  dump(self.titleData,"self.titleData----")
        --dump(self.sortColor,"self.sortColor----")
    end

end
function FestivalActivitiesRomanceInSkyCtr:rewardSort( tbl)
			-- body
    if not tbl then return end

	table.sort( tbl, function ( rewarid1,rewarid2 )
		-- body
		local a = self.rewards[rewarid1]
		local b = self.rewards[rewarid2]
		if not a or not b then
			return false
		end

		if a.status == b.status then
			return tonumber(a.rewardId) < tonumber(b.rewardId)
		else
			return tonumber(a.status) < tonumber(b.status)
		end
	end )
end
function FestivalActivitiesRomanceInSkyCtr:refreshRewardData( ... )
	-- body

   self.rewardIdsList = {}
 
    for i,v in ipairs( self.sortColor) do
       local titleData = self.titleData[v]
       if titleData then
          table.insert(self.rewardIdsList,titleData)
          local firsrIndex = #self.rewardIdsList
          if titleData.openFlag == 1 or titleData.openFlag == 2 then
            local index = 1
            for j,rewardId in ipairs(self.sortRewardIds[titleData.color]) do
                   local index = math.floor((j-1)/4) +1 + firsrIndex
                 
                   if not self.rewardIdsList[index] then
                       self.rewardIdsList[index] = {}
                    
                   end

               table.insert(self.rewardIdsList[index],rewardId)
            end
          end

       end
    
    end
    CCSafeNotificationCenter:postNotification("FestivalActivitiesRomanceInSkyNode_refreshTbl")
end

---获得地图上mapviewmapview
function FestivalActivitiesRomanceInSkyCtr:popMapGiftBoxUnderPopView(cityIndex)
    -- body	
    local actId = "57541"	
	if isCrossServerNow() then
		-- 跨服状态，无法查看
	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
	   return
	end
	--活动未开启
	local isActOpen = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isActivityOpenById(actId)
	if not isActOpen then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
		return
	end

	local data = {}
	
	data.title =  getLang("670879")
	data.desc1 = ""
	data.desc2 = getLang( "670880")
	
	data.btnText =getLang("150273")	
	data.pic ="gift_under.png"
	data.cityIndex = cityIndex
	data.matchType =  52	
	data.msg = "FestivalActivitiesRomanceInSky_refresh"	
	data.controller = self:getInstance()
    data.rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para4")
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para3")
    --local para3 = "gift_under.png|-30,-20|1.4"
	local picStr = string.split(para3,"|")
	if #picStr > 2 then
			data.pic = picStr[1]
			data.picPos = picStr[2]
			data.picScale = picStr[3]
	end

    self:reqData(actId)

	CCLoadSprite:call("loadDynamicResourceByName", "giftBox_face")
	local view  = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"):create(data) 
	PopupViewController:addPopupView(view)
		

end
	




--奖池是否为空
function FestivalActivitiesRomanceInSkyCtr:getIsRewardPoolEmpty()
  for k,v in pairs(self.rewards) do
      if v.status ~= 1 then
         return  false
      end
  end
  return true
end

function FestivalActivitiesRomanceInSkyCtr:getRedDotNum(activityId)
	local redDotNum = 0	
	return redDotNum
end

return FestivalActivitiesRomanceInSkyCtr
