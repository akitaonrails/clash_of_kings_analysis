local FestivalActHeroComeNodeCtr = class("FestivalActHeroComeNodeCtr")



---------领奖

local FestivalActHeroComeRewardCmd = class("FestivalActHeroComeRewardCmd",LuaCommandBase)
function FestivalActHeroComeRewardCmd.create(actID,index)
	local ret = FestivalActHeroComeRewardCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("index", CCInteger:create(index))
	ret:send() 
end



function FestivalActHeroComeRewardCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
   	local awards = tbl.awards
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end
	
  
   
    return true
end


-------------------------------- cmd end --------------------------------
local   FestivalActHeroComeInstance = nil

local FestivalActHeroComeInstance = FestivalActHeroComeInstance or nil
function FestivalActHeroComeNodeCtr.getInstance() 
	if FestivalActHeroComeInstance == nil then
		FestivalActHeroComeInstance = FestivalActHeroComeNodeCtr.new()
	end
	return FestivalActHeroComeInstance
end

function FestivalActHeroComeNodeCtr:ctor()
	
   self.activityId = "57427"
    self.taskRefreshTime = 0

end

function FestivalActHeroComeNodeCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end




function FestivalActHeroComeNodeCtr:parseData(tbl, params)
 -- dump(tbl,"FestivalActHeroComeNodeCtr-------")	
 
   self.taskRefreshTime = tonumber(tbl.refreshTime)/1000
   if tbl.missionReward then
   	  self.awards = {}
   	  local str = string.split(tbl.missionReward,"|")
   	  for i=1,#str do
   	      local item = string.split(str[i],";")
   	      if #item >1 then
   	      	local data = {}
   	      	data.reward = item[2]
   	      	data.index = i - 1
   	      	data.target = tonumber(item[1])
            table.insert( self.awards,data)
   	      end
   	  end
   	  table.sort( self.awards,function ( a,b )
   	  	 return a.index < b.index
   	  end)

   end
   if tbl.gainedAward  and tbl.gainedAward ~= "" then
      
       local str = string.split(tbl.gainedAward,";")
       if #str > 0 then
       	  for i=1,#str do
       	  	  local index = tonumber(str[i]) + 1
              if  self.awards[index] then
              	self.awards[index].gained = true
              end
       	  end
       end

   end
   self.finishTask = tbl.getOver == tbl.missionCount and tonumber(tbl.getOver)  or tonumber(tbl.getOver) + 1
   self.allTask = tbl.missionCount
   self.taskProgress = tbl.process
   self.taskTarget = tbl.target
   self.pro = tonumber(tbl.getOver)
   local taskId = tbl.missionId
   self.taskGoType = CCCommonUtilsForLua:getPropByIdGroup("advent_heroes_mission_display",taskId,"task_go_type")
   self.taskGo = CCCommonUtilsForLua:getPropByIdGroup("advent_heroes_mission_display",taskId,"task_go")
   self.taskType = tbl.missionType
   
    self.desc = CCCommonUtilsForLua:getPropByIdGroup("advent_heroes_mission_display",taskId,"task_dialog")
	CCSafeNotificationCenter:postNotification("FestivalActHeroComeNode_refresh")
end


---领奖
function FestivalActHeroComeNodeCtr:reqReward(actID,index)
	FestivalActHeroComeRewardCmd.create(actID,index)
end




return FestivalActHeroComeNodeCtr