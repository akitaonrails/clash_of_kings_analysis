----------------
---收藏家ctr
----------------
local FestivalActCollectorCtr = class("FestivalActCollectorCtr")


local   FestivalActCollectorCtrInstance = nil

local FestivalActCollectorCtrInstance = FestivalActCollectorCtrInstance or nil
function FestivalActCollectorCtr.getInstance()
	if FestivalActCollectorCtrInstance == nil then
		FestivalActCollectorCtrInstance = FestivalActCollectorCtr.new()
	end
	return FestivalActCollectorCtrInstance
end

function FestivalActCollectorCtr:ctor()
    self.actData = {}
    self.activityId = '57579'
end

---主界面
function FestivalActCollectorCtr:reqData(activityId)
    utils.requestServer( 'collector.info', 
    {}, nil, function ( tbl )
        if activityId then
            self.activityId = activityId
        end
        self:parseData(tbl)
    end )
end

function FestivalActCollectorCtr:parseData(tbl)
    local activityId = self.activityId
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
    local actData = {cards = {}}
    if tbl.cardInfo then
        for i, v in ipairs(tbl.cardInfo) do
            local temp = string.split(v,";")
            if #temp >2 then
               local data = {limit = tonumber(temp[3]),cardType = temp[1],cardIndex = temp[2]}
                actData.cards[i] = data
            end

        end
    end
 
    if tbl.reward then
        actData.rewardId = tbl.reward
    end
    if tbl.level then
        actData.level = tbl.level
    end
    if tbl.isGetReward then
        actData.isReward = tbl.isGetReward == "1"
    end
    self.actData[activityId] = actData
    
  local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
  
end

---领奖 
function FestivalActCollectorCtr:reqReward(level)

    utils.requestServer( 'collector.getreward', 
            {{"level",CCString:create(level)}}, nil, function ( tbl )
         
            self:parseRewardData(tbl,index)
        
        end )

end

function FestivalActCollectorCtr:parseRewardData(tbl,index)
    if tbl.rewardArray and #tbl.rewardArray > 0 then
        createTableFlyReward(tbl.rewardArray)
    end
    self:reqData(self.activityId)
   
end


function FestivalActCollectorCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end


function FestivalActCollectorCtr:getRedDotNum( actId )
    local redNum = 0
    return redNum
end

function FestivalActCollectorCtr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('kingdom_collector')
end

function FestivalActCollectorCtr:getActEntrance()
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "entrance")
    return entrance
    -- return '1'
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function FestivalActCollectorCtr:checkOpen()
    if not isCrossServerNow() and self:isActFunOpen() and self:getActEntrance() == '1'
    and ActivityController.getInstance():isActivityOpenWithTime(self.activityId) then 
        if not self.m_hasInitData then
            self.m_hasInitData = true
            self:reqData(self.activityId)
        end
        return true
    end
    return false
end
  
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActCollectorCtr:getTipsCount()
    return self.m_redDotCount or 0
    -- return 1
end
  
-- 必须实现的函数，创建对应页面
function FestivalActCollectorCtr:createView(viewSize)
    local ccb_ui = "game.FestivalActivities.FestivalActCollectorNewNode_ui"
    local view = Drequire("game.FestivalActivities.FestivalActCollectorNode"):create(self.activityId, ccb_ui, viewSize)
    return view
end

-- 必须实现的函数
function FestivalActCollectorCtr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "671469"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function FestivalActCollectorCtr:getObjIcon()
    local pic = "icon_FestivalCollector_face.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

function FestivalActCollectorCtr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self.activityId)
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return FestivalActCollectorCtr