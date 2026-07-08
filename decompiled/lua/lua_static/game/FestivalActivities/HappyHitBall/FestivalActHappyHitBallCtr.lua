----------------
---欢乐碎碎求ctr
----------------

local FestivalActHappyHitBallCtr = class("FestivalActHappyHitBallCtr")

local   FestivalActHappyHitBallCtrInstance = nil

local FestivalActHappyHitBallCtrInstance = FestivalActHappyHitBallCtrInbattlepastance or nil
function FestivalActHappyHitBallCtr.getInstance()
	if FestivalActHappyHitBallCtrInstance == nil then
		FestivalActHappyHitBallCtrInstance = FestivalActHappyHitBallCtr.new()
	end
	return FestivalActHappyHitBallCtrInstance
end

function FestivalActHappyHitBallCtr:ctor()
    self.activityId = '57586'
    self.actData = {}
end

function FestivalActHappyHitBallCtr:checkActOpenAndSetId()
    local ids = {"57586", "57778"}
    local previewId = ""
    for _, id in ipairs(ids) do
        if ActivityController.getInstance():isActivityOpenWithTime(id) then
            self.activityId = id
            return
        end
        if previewId == "" and require("game.activity.ActivityPreview.ActivityPreviewController").getInstance():isOpenPreview(id, self.getInstance(), true) then
            previewId = id
        end
    end
    if previewId ~= "" then
        self.activityId = previewId
    else
        self.activityId = ids[1]
    end
end

--日常奖励入口需要实现方法
function FestivalActHappyHitBallCtr:getViewKey()
    -- 活动的key
    return "happyHitBall"
end

function FestivalActHappyHitBallCtr:checkOpen()
    if isCrossServerNow() then
		return false
	end
    self:checkActOpenAndSetId()
    local switchKey = self.activityId == '57778' and 'joy_ball_new_server' or 'balloon_blast'
    local open = isFunOpenByKey(switchKey)
    if not open then
        return false
    end
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "entrance")
    if entrance ~= '1' then
        return false
    end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))  
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    if nowtime >= sT and nowtime < eT then
        self:downLoadRes(self.activityId)
		return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActHappyHitBallCtr:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function FestivalActHappyHitBallCtr:createView(viewSize)
    local view = Drequire("game.FestivalActivities.HappyHitBall.WelfareActHappyHitBallNode"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数
function FestivalActHappyHitBallCtr:getObjName()
    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
    if #festival_info>=3 then
        return getLang(festival_info[3])
    else
        return ''
    end
end

-- 必须实现的函数
function FestivalActHappyHitBallCtr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPreview_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HappyHitBall_face")
    utils.loadDynamicResourceByFoldName("ActivityPreview_face")

    --CCLoadSprite:call("loadDynamicResourceByName", "HappyHitBall_Halloween_face")
    local icon = "HappyHitBall_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    tpic:setScale(0.5)
    return tpic
end

-- 刷新红点
function FestivalActHappyHitBallCtr:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateLuckyPlatinum"), '1')
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

-- 下载资源
function FestivalActHappyHitBallCtr:downLoadRes(activityId)
    local v = activityId
    local dynamicMd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicMd5")
    local dynamicAndroidmd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicAndroidmd5")
    local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicRes")
    local downLevel = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "down_level")
    local md5 = isAndroid() and dynamicAndroidmd5 or dynamicMd5
    if md5 ~= "" and dynamicRes ~= "" and downLevel ~= "" and not DynamicResourceController2:call("checkDynamicResource", dynamicRes) then
        DynamicResourceController2:call("initFunPackResource", dynamicRes, md5, tonumber(downLevel), 1)
    end
end

---主界面
function FestivalActHappyHitBallCtr:reqData(activityId)
    utils.requestServer( 'joyBall.data', 
    {}, nil, function ( tbl )
      self.activityId = activityId
      self:parseData(tbl)
    end )
end

function FestivalActHappyHitBallCtr:parseData(tbl)
    --dump(tbl,"FestivalActHappyHitBallCtr----",10)
    local activityId = self.activityId
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
    local actData =  self.actData[activityId]
    if not self.ballsConfig then
        self.ballsConfig = {}
        self.ballIds = {}
        local para2 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para2")
        --para2 =  "9940773001,HappyHitBall_ball1.png;9940773002,HappyHitBall_ball2.png;9940773003,HappyHitBall_ball3.png;9940773004,HappyHitBall_ball4.png"
        local ballstr = string.split(para2,";")
        for i, v in ipairs(ballstr) do
            local temp = string.split(v,",")
            local data = {pic = temp[2]}
            self.ballsConfig[temp[1]] = data
            table.insert(self.ballIds,temp[1])
        end
    end
   
    if tbl.need_energy then
        actData.needEnergy = tonumber(tbl.need_energy)
    end
    if tbl.energy then
        actData.energy = tonumber(tbl.energy)
    end
    if tbl.need_gold then
        actData.needGold = tonumber(tbl.need_gold)
    end
    if tbl.list then
        actData.rewards = {}
        for i, v in ipairs(tbl.list) do
            local data = {pic =self.ballsConfig[v.id].pic ,reward = v.reward}
            table.insert( actData.rewards, data)
        end
    end
    if tbl.itemId then
        actData.itemId = tbl.itemId
    end
    --金币限制次数
    if tbl.times_limit then
       actData.timesLimit = tonumber(tbl.times_limit)
    end
    --金币当前次数
    if tbl.cur_times then
       actData.curTimes = tonumber(tbl.cur_times)
    end
    --今天剩余的免费次数
    if tbl.remain_free then
        actData.remainFree = tonumber(tbl.remain_free)
    end
    ---每天最多能免费玩多少局
    if tbl.free_limit then
        actData.freeLimit = tonumber(tbl.free_limit)
    end
 
  local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
  
end


---游戏开始
function FestivalActHappyHitBallCtr:reqStart(activityId,type)

    utils.requestServer( 'joyBall.start', 
            {{"type",CCInteger:create(type)}}, nil, function ( tbl )
                --dump(tbl,"FestivalActHappyHitBallCtr---reqStart-")
                local data =  self.actData[self.activityId]
                if data.curTimes then
                    data.curTimes = data.curTimes + 1
                end
                if type == 2 then
                    --免费
                    data.remainFree = data.remainFree -1
                end
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(activityId), "activityId")
                CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
                local view = Drequire("game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallView1"):create(activityId)
                PopupViewController:addPopupView(view)
               
             end )

end
--游戏结束
function FestivalActHappyHitBallCtr:reqFinish(param)
   
   
    local realParam =  CCDictionary:create()
  
  
   for key, value in pairs(param) do
       realParam:setObject(CCInteger:create(value.num), key)
   end
 
 
    utils.requestServer( 'joyBall.finish', 
            {{"balls",realParam}}, nil, function ( tbl )
              
              self:parseEndData(tbl)
               
            end ,nil)

end
function FestivalActHappyHitBallCtr:parseEndData(tbl)
        --dump(tbl,"FestivalActHappyHitBallCtr---reqPay-",10)
        if tbl.reward then
            self.results = tbl
          
            CCSafeNotificationCenter:postNotification("FestivalActHappyHitBallEndView_refresh")
            
        end
end
function FestivalActHappyHitBallCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end


function FestivalActHappyHitBallCtr:getRedDotNum( actId )
    local redNum = 0
    return redNum
end


return FestivalActHappyHitBallCtr