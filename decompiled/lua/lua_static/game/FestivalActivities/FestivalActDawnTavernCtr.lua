----------------
---黎明酒馆ctr
----------------
local FestivalActDawnTavernCtr = class("FestivalActDawnTavernCtr")


local   FestivalActDawnTavernCtrInstance = nil

local FestivalActDawnTavernCtrInstance = FestivalActDawnTavernCtrInstance or nil
function FestivalActDawnTavernCtr.getInstance()
	if FestivalActDawnTavernCtrInstance == nil then
		FestivalActDawnTavernCtrInstance = FestivalActDawnTavernCtr.new()
	end
	return FestivalActDawnTavernCtrInstance
end

function FestivalActDawnTavernCtr:ctor()
     self.actData = {}
     self.activityId = '57580'
end

---主界面
function FestivalActDawnTavernCtr:reqData(activityId)
    utils.requestServer( 'tavern.data', 
    {}, nil, function ( tbl )
      self.activityId = activityId
      self:parseData(tbl)
    end )
end

function FestivalActDawnTavernCtr:parseData(tbl)
    --dump(tbl,"FestivalActDawnTavernCtr----")
    local activityId = self.activityId
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
    local actData = {}
   
    if tbl.errorMax then
        actData.errorMax = tonumber(tbl.errorMax)
    end
    if tbl.errorNum then
        actData.errorNum = tonumber(tbl.errorNum)
    end
    if tbl.dialogStr then
        actData.errorDialogStr = string.split(tbl.dialogStr,";")
    end
    if tbl.startTime then
        actData.startTime = tonumber(tbl.startTime)
    end
    if tbl.endTime then
        actData.endTime = tonumber(tbl.endTime)
    end
    self.actData[activityId] = actData
  local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
  
end

---领奖 
function FestivalActDawnTavernCtr:reqReward(activityId,dialogStr)

    utils.requestServer( 'tavern.reward', 
            {{"dialogStr",CCString:create(dialogStr)}}, nil, function ( tbl )
                if tbl.state then
                    self.actData[activityId].state = tonumber(tbl.state)
                end
                if tbl.errorNum then
                    self.actData[activityId].errorNum = tonumber(tbl.errorNum)
                end
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(activityId), "activityId")
                CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
             
             end )

end




function FestivalActDawnTavernCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end


function FestivalActDawnTavernCtr:getRedDotNum( actId )
    local redNum = 0
    return redNum
end

function FestivalActDawnTavernCtr:isOpen()
    -- 活动是否开启
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    open = open and isFunOpenByKey('dawn_tavern')
    if open then
        ActivityController.getInstance():downLoadResById(self.activityId)
    end
    return open
end

function FestivalActDawnTavernCtr:getActivityId()
    return self.activityId
end

return FestivalActDawnTavernCtr