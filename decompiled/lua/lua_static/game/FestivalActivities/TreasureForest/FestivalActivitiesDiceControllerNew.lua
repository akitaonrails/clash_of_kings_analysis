--珍宝森林  数据处理
local FestivalActivitiesDiceControllerNew = class("FestivalActivitiesDiceControllerNew")

-------------------------------- getinfo cmd begin --------------------------------
local FestivalActivitiesDiceExplore = class("FestivalActivitiesDiceExplore", LuaCommandBase)
function FestivalActivitiesDiceExplore.create(activityId)
	local ret = FestivalActivitiesDiceExplore.new()
	ret:initWithName("festivalview.dice")
	ret:putParam("activityId", CCString:create(activityId))
	ret:send() 
end

function FestivalActivitiesDiceExplore:handleReceive(dict)
	local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
    tbl.isNotRefresh = true
	FestivalActivitiesDiceControllerNew.getInstance():parseData(tbl)
	CCSafeNotificationCenter:postNotification("FestivalActivitiesDice_playAnimation")
    return true


end
-------------------------------- getinfo cmd end --------------------------------

-------------------------------- getDiceNum begin --------------------------------
local FestivalActivitiesDiceReset = class("FestivalActivitiesDiceReset", LuaCommandBase)
function FestivalActivitiesDiceReset.create(activityId)
	local ret = FestivalActivitiesDiceReset.new()
	ret:initWithName("festivalview.reset")
	ret:putParam("activityId", CCString:create(activityId))
	ret:send() 
end

function FestivalActivitiesDiceReset:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDiceControllerNew.getInstance():parseData(tbl)
	return true
end
------------------------------- getDiceNum end --------------------------------

 local FestivalActivitiesDiceCtrNewInstance = FestivalActivitiesDiceCtrNewInstance or nil
function FestivalActivitiesDiceControllerNew.getInstance()
	if FestivalActivitiesDiceCtrNewInstance == nil then
		FestivalActivitiesDiceCtrNewInstance = FestivalActivitiesDiceControllerNew.new()
	end
	return FestivalActivitiesDiceCtrNewInstance
end


function FestivalActivitiesDiceControllerNew:ctor()
	self.m_data = {}
end

function FestivalActivitiesDiceControllerNew:reqData(activityId)
    local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActivitiesDiceControllerNew:reqExplore(activityId)
	
	FestivalActivitiesDiceExplore.create(tostring(activityId))
	
end

function FestivalActivitiesDiceControllerNew:reqReset( activityId )
	-- body
	FestivalActivitiesDiceReset.create(activityId)
end

function FestivalActivitiesDiceControllerNew:getData(activityId)
	
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end



function FestivalActivitiesDiceControllerNew:parseData(tbl)
	--dump(tbl, "FestivalActivitiesDiceControllerNew:parseData",10)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
    self.actId = activityId
	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end
    
	-- data
	local tblData = self.m_data[activityId]
	
		--掷骰子奖励
	if tbl.reward then
		tblData.diceRewards = tbl.reward 
	end
   
	tblData.step = tbl.step and tonumber(tbl.step) or 0
	if  tbl.random_reward then
        tblData.radomRewards = tbl.random_reward 
	end
	
	local isPostRefresh =  tbl.isNotRefresh
	if tbl.refresh then
		tbl = tbl.refresh
	end
  
	if tbl.random_configs then
		--珍宝奖励
		for i,v in ipairs(tbl.random_configs) do
			local index = v.index
			if not tblData.rewards then
				tblData.rewards = {}
			end
			if not tblData.rewards[index] then
				tblData.rewards[index] = v
				local rank = math.ceil(i/5)
				if not tblData.rewardIndexs then
					tblData.rewardIndexs = {}
				end
				if not tblData.rewardIndexs[rank] then
					tblData.rewardIndexs[rank] = {}
				end
				table.insert(tblData.rewardIndexs[rank],index)

				local rwdData = GlobalData:call("getCachedRewardData",v.rewardId)
                rwdData = arrayToLuaTable(rwdData)   
               if not rwdData or  #rwdData <= 0 then
                  GlobalData:call("requestRewardData", v.rewardId)
               end
				 
			else
				tblData.rewards[index].status = v.status
			end
		end
		
	end
  
	if tbl.configs and tbl.is_special then
		--珍宝奖励
		tblData.chessType = tbl.is_special == "0" and 1 or 2
	    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para4")
	   -- para4 = "dige_1.png,dige_2.png;dige_3.png"
	    local bgPicStr = string.split(para4,";")
		local bgPic = string.split(bgPicStr[tblData.chessType],",")
		if #bgPic > 1 then
			if not self.random then
				local randomIndex = cc.UserDefault:getInstance():getIntegerForKey("diceDiBgCommon_key", 0)
				self.random = randomIndex == 0 and 1 or randomIndex
			end
			if tblData.floor and tblData.floor ~= tonumber(tbl.floor) then
				local random = math.random(1,#bgPic)
				if self.random ~= random then
					self.random = random
					cc.UserDefault:getInstance():setIntegerForKey("diceDiBgCommon_key", self.random)
				end
			  
			end
		end
		
	    for i,v in ipairs(tbl.configs) do
			
			if  not tblData.chessReward then
				tblData.chessReward ={}
			end
			if not tblData.chessReward[tblData.chessType] then
				tblData.chessReward[tblData.chessType] = {}
			end
			local index =tonumber(v.index)  + 1
			if not tblData.chessReward[tblData.chessType][index] then
			    v.bgPic = #bgPic > 1 and  bgPic[self.random] or bgPic[1]
				table.insert( tblData.chessReward[tblData.chessType],v)
				
				 local rwdData = GlobalData:call("getCachedRewardData",v.rewardId)
		         rwdData = arrayToLuaTable(rwdData)   
		         if not rwdData or  #rwdData <= 0 then
		             
		            GlobalData:call("requestRewardData", v.rewardId)
		         end
			else
				tblData.chessReward[tblData.chessType][index].status = v.status
				if tblData.floor ~= tonumber(tbl.floor) then
					tblData.chessReward[tblData.chessType][index].bgPic = #bgPic > 1 and bgPic[self.random] or bgPic[1]
				end
				
			end
		end
	end

  
	if tbl.floor then
		tblData.floor = tonumber(tbl.floor)
	end
	if tbl.index_now then
		tblData.curIndex = tonumber(tbl.index_now)
	end
	
	if tbl.need_gold then
		tblData.gold = tonumber(tbl.need_gold)
	end
	if tbl.item_id then
		tblData.itemId = tbl.item_id
	end
  
	--刷新界面
    if  not isPostRefresh then
    	
       local dict = CCDictionary:create()
	   dict:setObject(CCString:create(activityId), "activityId")
	   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
	 
	end
	
end

function FestivalActivitiesDiceControllerNew:postRedMsg(actId)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(actId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end 

function FestivalActivitiesDiceControllerNew:getRedDotNum( actId )
	-- body
	 local data = self:getData(actId)
	 if data then
	    return getToolCount(data.itemId) >= 1 and 1 or 0
	 end

	return 0
end



return FestivalActivitiesDiceControllerNew
