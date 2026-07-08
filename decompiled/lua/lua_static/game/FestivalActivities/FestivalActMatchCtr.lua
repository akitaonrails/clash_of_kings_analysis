----------------
---凯旋巡礼 控制
----------------
local FestivalActMatchCtr = class("FestivalActMatchCtr")


local   FestivalActMatchCtrInstance = nil

local FestivalActMatchCtrInstance = FestivalActMatchCtrInstance or nil
function FestivalActMatchCtr.getInstance()
	if FestivalActMatchCtrInstance == nil then
		FestivalActMatchCtrInstance = FestivalActMatchCtr.new()
	end
	return FestivalActMatchCtrInstance
end

function FestivalActMatchCtr:ctor()
     self.actData = {}
     
end

---凯旋巡礼
function FestivalActMatchCtr:reqData(activityId)
    utils.requestServer( 'festivalview.data', 
    {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
    
      self:parseData(tbl)
    end )
end

function FestivalActMatchCtr:parseData(tbl)

	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
    end	  
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
    self.actData[activityId].redNum = 0
    self.actData[activityId].isSpecial = tbl.is_champion == "1" 
 
    
	--积分进度
	local scoreData = {}
	local function createScoreData(pro,awars,type)
		local data = {}
		data.pro = tonumber(pro)
        data.type = type
        data.redNum = 0
		data.award = {}
        for i,v in ipairs(awars) do
            local reward = {}
            reward.reward = v.reward
            reward.index = i
            reward.target = tonumber(v.num)
            reward.gained = v.is_reward == "1" 
            if data.pro >= reward.target  and reward.gained == false then
                data.redNum = data.redNum  + 1
            end
            if type == 1 and tbl.is_champion == "0"  then
                reward.canReward = "0"
                local para2 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para2")
                reward.cantRewardTips = getLang(para2)
            end
            table.insert(data.award,reward)
        end
        table.sort( data.award,function ( a,b )
            return a.index < b.index
         end)

        return data
    end
    if tbl.now_num and tbl.champion_num_reward then
        scoreData[1] = createScoreData(tbl.now_num,tbl.champion_num_reward,1)
    end
	if tbl.now_num and tbl.num_reward then
        scoreData[2] = createScoreData(tbl.now_num,tbl.num_reward,2)
	end

    self.actData[activityId].scoreData = scoreData
    


  local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
  
end

---领奖 
function FestivalActMatchCtr:reqReward(activityId,isSpecial,num,index)

    utils.requestServer( 'festivalview.reward', 
            {{"activityId",CCString:create(activityId)},{"isSpecial",CCBool:create(isSpecial)},{"num",CCInteger:create(num)}}, nil, function ( tbl )
           -- dump(tbl,"parseRewardData---")
            self:parseRewardData(tbl,index)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(activityId), "activityId")
            CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
            CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
        end )

end

function FestivalActMatchCtr:parseRewardData(tbl,index)
  
    if tbl.rewards and #tbl.rewards > 0 then
        createTableFlyReward(tbl.rewards)
    end
    local actData = self.actData[tbl.infoDic.activityId]
    if not actData then return end
    local type = tbl.infoDic.isSpecial == true and 1 or 2
    local scoreData = actData.scoreData[type]
    if not scoreData then return end
  
    scoreData.award[index].gained = true
    scoreData.redNum =  scoreData.redNum - 1
end

function FestivalActMatchCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end


function FestivalActMatchCtr:getRedDotNum( actId )
	-- body
    local actData = self.actData[actId]
    if not actData then return 0 end

    local redNum = 0
    if actData and #actData.scoreData > 0 then
        for i,v in ipairs(actData.scoreData) do
            redNum = redNum + v.redNum
        end
    end
    return redNum
end
return FestivalActMatchCtr