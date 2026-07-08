----------------
--积分进度活动控制类
----------------
local FestivalActScoreProgressCtr = class("FestivalActScoreProgressCtr")
local FestivalActScoreProgressRewardCmd = class("FestivalActScoreProgressRewardCmd",LuaCommandBase)
function FestivalActScoreProgressRewardCmd.create(actID,type,score)	
	local ret = FestivalActScoreProgressRewardCmd.new()
	ret:initWithName("festivalview.data1")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("type", CCInteger:create(type))
	ret:putParam("score", CCInteger:create(score))
	ret:send() 
end
function FestivalActScoreProgressRewardCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
       return tbl
    end
    local awards = tbl.rewardArray
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end   
   	FestivalActScoreProgressCtr.getInstance():parseRewardData(tbl)
    return true
end

-------------------------------- cmd end --------------------------------
local   FestivalActScoreProgressInstance = nil

local FestivalActScoreProgressInstance = FestivalActScoreProgressInstance or nil
function FestivalActScoreProgressCtr.getInstance()
	if FestivalActScoreProgressInstance == nil then
		FestivalActScoreProgressInstance = FestivalActScoreProgressCtr.new()
	end
	return FestivalActScoreProgressInstance
end

function FestivalActScoreProgressCtr:ctor()
	self.actId = "57509"	
	self.rewardNum = 0
	self.isFirstEnter = true
end

function FestivalActScoreProgressCtr:reqData(activityId)
		local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActScoreProgressCtr:parseData(tbl)
	--dump(tbl,"FestivalActScoreProgressCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	  

    if tbl.myScore then
    	self.myScore = tonumber(tbl.myScore )
    end

    if tbl.monsterId then
    	self.monsterId = tbl.monsterId 
    end
    
    if tbl.scoreData then
    	self.scoreData = {}
    	self.rewardNum  = 0 
       if #tbl.scoreData  > 0 then
       	  for i,v in ipairs(tbl.scoreData) do
       	  	  local data = {}
       	  	  data.minScore = tonumber(v.minScore)
       	  	  data.curScore = tonumber(v.curScore)
       	  	  data.type = tonumber(v.type)
       	  	  data.award = {}
       	  	  local str = string.split(v.rewardData,"|")
			  for i=1,#str do
			      local item = string.split(str[i],";")
			      if #item >2 then
			      	local reward = {}
			      	reward.reward = item[2]
			      	reward.index = i
			      	reward.target = tonumber(item[1])
			      	reward.gained = item[3] == "2"
			      	 if self.myScore < data.minScore then
                        reward.canReward = "0"
                        reward.cantRewardTips = getLang("681658",data.minScore)
                    end
			        table.insert(data.award,reward)
			        if item[3] == "1" then
			        	 self.rewardNum = self.rewardNum +1
			        end
			       
			      end
			   end
			   table.sort( data.award,function ( a,b )
			  	  return a.index < b.index
			   end)

			   table.insert( self.scoreData,data)
       	  end
       end

    end
    CCSafeNotificationCenter:postNotification("FestivalActScoreProgressCtr_refresh")
    local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end


function FestivalActScoreProgressCtr:reqReward(activityId,type,score)
	FestivalActScoreProgressRewardCmd.create(activityId,type,score)	
end


function FestivalActScoreProgressCtr:parseRewardData(tbl)
	self.rewardNum  = math.min(0,self.rewardNum - 1)
	local dict = CCDictionary:create()
   dict:setObject(CCString:create(tbl.infoDic.activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end


function FestivalActScoreProgressCtr:getRedDotNum( actId )
	-- body
    if self.rewardNum > 0 then
		return self.rewardNum
	end
	return 0
end




return FestivalActScoreProgressCtr