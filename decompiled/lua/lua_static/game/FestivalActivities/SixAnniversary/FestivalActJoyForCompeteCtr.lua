----------------
--欢乐争霸 控制类
----------------
local FestivalActJoyForCompeteCtr = class("FestivalActJoyForCompeteCtr")


local   FestivalActJoyForCompeteCtrInstance = nil

local FestivalActJoyForCompeteCtrInstance = FestivalActJoyForCompeteCtrInstance or nil
function FestivalActJoyForCompeteCtr.getInstance()
	if FestivalActJoyForCompeteCtrInstance == nil then
		FestivalActJoyForCompeteCtrInstance = FestivalActJoyForCompeteCtr.new()
	end
	return FestivalActJoyForCompeteCtrInstance
end

function FestivalActJoyForCompeteCtr:ctor()
     self.actData = {}
     
end

function FestivalActJoyForCompeteCtr:reqData(activityId)
    utils.requestServer( 'festivalview.data', 
    {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
    
      self:parseData(tbl)
    end )
end

function FestivalActJoyForCompeteCtr:parseData(tbl)
	--dump(tbl,"FestivalActJoyForCompeteCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
    end	  
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
    self.actData[activityId].redNum = 0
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
            reward.configId = v.configId
            reward.target = tonumber(v.advance)
            reward.gained = v.state == "2"  -- state|int|是否领取（0，未达到；1，未领取；2，已领取）
            if  v.state == "1"  then
                data.redNum = data.redNum  + 1
            end
            table.insert(data.award,reward)
        end
        table.sort( data.award,function ( a,b )
            return a.index < b.index
         end)

        return data
	end
	if tbl.dayScore and tbl.dayTask then
        scoreData[2] = createScoreData(tbl.dayScore,tbl.dayTask,2)
	end
    if tbl.allScore and tbl.allTask then
       scoreData[1] = createScoreData(tbl.allScore,tbl.allTask,1)
    end
    self.actData[activityId].scoreData = scoreData
    


  local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
  
end

---领奖 0 登陆领奖 1 拼图累计领奖  2 拼图完成领奖
function FestivalActJoyForCompeteCtr:reqReward(activityId,configId,type)

    utils.requestServer( 'festivalview.reward', 
            {{"activityId",CCString:create(activityId)},{"configId",CCString:create(configId)},{"type",CCInteger:create(type)}}, nil, function ( tbl )
           -- dump(tbl,"parseRewardData---")
            self:parseRewardData(tbl)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(activityId), "activityId")
            CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
            CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
        end )

end

function FestivalActJoyForCompeteCtr:parseRewardData(tbl,index)
  
    if tbl.reward and #tbl.reward > 0 then
        createTableFlyReward(tbl.reward)
    end
    local actData = self.actData[tbl.infoDic.activityId]
    if not actData then return end
    local scoreData = actData.scoreData[tonumber(tbl.infoDic.type)]
    if not scoreData then return end
    local index = tonumber(tbl.infoDic.configId)
    scoreData.award[index].gained = true
    scoreData.redNum =  scoreData.redNum - 1
end

function FestivalActJoyForCompeteCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end


function FestivalActJoyForCompeteCtr:getRedDotNum( actId )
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
return FestivalActJoyForCompeteCtr