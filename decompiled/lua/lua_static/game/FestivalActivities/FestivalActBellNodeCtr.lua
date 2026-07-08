
----敲钟活动控制类
local FestivalActBellNodeCtr = class("FestivalActBellNodeCtr")


----敲钟协议
local FestivalActBellCmd = class("FestivalActBellCmd",LuaCommandBase)
function FestivalActBellCmd.create(actID)
	local ret = FestivalActBellCmd.new()
	ret:initWithName("festivalview.wish")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActBellCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	 if type(tbl) == "boolean" then
       return tbl
    end
   
    FestivalActBellNodeCtr.getInstance():parseData(tbl)
    --FestivalActBellNodeCtr.getInstance():shareToChat(1)
    CCSafeNotificationCenter:postNotification("FestivalActBellNodeCtr_playAnimation")
    return true
end
-----分享协议
local FestivalActBellShareCmd = class("FestivalActBellShareCmd",LuaCommandBase)
function FestivalActBellShareCmd.create(actID)
	local ret = FestivalActBellShareCmd.new()
	ret:initWithName("festivalview.share")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActBellShareCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
       return tbl
    end
   
    FestivalActBellNodeCtr.getInstance():parseData(tbl)
    FestivalActBellNodeCtr.getInstance():shareToChat(1)
    return true
end
-----领奖协议
local FestivalActBellRewardCmd = class("FestivalActBellRewardCmd",LuaCommandBase)
function FestivalActBellRewardCmd.create(actID,rwdIndex)
	
	local ret = FestivalActBellRewardCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("targetId", CCString:create(rwdIndex))
	ret:send() 
end
function FestivalActBellRewardCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	-- dump(tbl,"FestivalActBellRewardCmd:handleReceive")
    if type(tbl) == "boolean" then
        return tbl
    end
    local awards = tbl.reward
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end  
   	 FestivalActBellNodeCtr.getInstance():parseRewardData(tbl)
    return true
end

-------------------------------- cmd end --------------------------------
local   FestivalActBellInstance = nil

local FestivalActBellInstance = FestivalActBellInstance or nil
function FestivalActBellNodeCtr.getInstance()
	if FestivalActBellInstance == nil then
		FestivalActBellInstance = FestivalActBellNodeCtr.new()
	end
	return FestivalActBellInstance
end

function FestivalActBellNodeCtr:ctor()

   self.rewardNum = 0
   self.leftBellTimes = 0
end

function FestivalActBellNodeCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActBellNodeCtr:parseData(tbl, params)
	--dump(tbl,"FestivalActBellNodeCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
    self.actId = activityId

    if tbl.reward then
        self.reward =  tbl.reward
    end
	if tbl.refresh then
		tbl = tbl.refresh
	end
	if tbl.is_shared then
		self.isShare = tbl.is_shared == "1"
	end

	if tbl.process_num then
		self.pro = tonumber(tbl.process_num)
	end

	if tbl.bellNum and tbl.needBellNum then
		self.isBell = tonumber(tbl.bellNum)>= tonumber(tbl.needBellNum)
		self.leftBellTimes = math.max(tonumber(tbl.needBellNum) - tonumber(tbl.bellNum),0)
	end

	if tbl.box_information then
		 self.rewardNum = 0
		self.awards = {}
		for i,v in ipairs(tbl.box_information) do
			local reward = {}
	      	reward.reward = v.reward_id
	      	reward.index = tonumber(v.target_id)
	      	reward.target = tonumber(v.target_score)
	      	reward.gained = v.has_got == "1"
	      	if not self.isBell  then
	      		reward.canReward =  "0" 
                reward.cantRewardTips = getLang("670809")
	      	end
	      	
	      	if v.has_got == "2" then
	      		self.rewardNum = self.rewardNum + 1
	      	end
	        table.insert(self.awards,reward)
        end
    end
   
    if tbl.taskInfo then
    	local task = {}
    	task.taskTarget = tbl.taskInfo.taskTarget --当前任务目标值
    	task.taskPro = tbl.taskInfo.taskPro --- 当前任务进度
    	task.finishNum = tbl.taskInfo.finishNum-- 任务完成的次数
    	task.finishLimit = tbl.taskInfo.finishLimit ---任务完成上限
    	self.taskInfo = task
        if tbl.state then
        	self.state = tonumber(tbl.state) -- 0 加入联盟可以敲钟  1 未加入联盟  2 加入联盟无法敲钟
        end
       
    end
   
	CCSafeNotificationCenter:postNotification("FestivalActBellNodeCtr_refresh")

	local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end

function FestivalActBellNodeCtr:reqReward(activityId,index)
	FestivalActBellRewardCmd.create(activityId,index)
end

function FestivalActBellNodeCtr:reqBell(activityId)
	FestivalActBellCmd.create(activityId)
end
function FestivalActBellNodeCtr:reqShare( activityId )
	-- body
	FestivalActBellShareCmd.create(activityId)
end


function FestivalActBellNodeCtr:parseRewardData(tbl)

	if tbl.infoDic.targetId and self.awards[tonumber(tbl.infoDic.targetId)] then
         self.awards[tonumber(tbl.infoDic.targetId)].gained = true
	end

	--刷新小红点
	self.rewardNum = math.max(0,self.rewardNum - 1)
	local dict = CCDictionary:create()
   dict:setObject(CCString:create(tbl.infoDic.activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end
function FestivalActBellNodeCtr:getRedDotNum( actId )
	-- body
	if self.rewardNum > 0 then
		return self.rewardNum
	elseif not self.isBell then
		return 1
	end

	return 0
end
function FestivalActBellNodeCtr:shareToChat(type)
	  local playerInfo = GlobalData:call("getPlayerInfo")
     if type == 1 then
     	
	    if playerInfo:call("isInAlliance") == false then
	        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
	        return
	    end
     end
	local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    
    local param = 
    {
        key = "BellShareChat",
        uid = mineUid,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = type,
        channelId = myAllianceId,
        content = "670721",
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


function FestivalActBellNodeCtr:handleClickMessage( ... )
	-- body
	local fesId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
    require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(fesId, self.actId)
end

return FestivalActBellNodeCtr
