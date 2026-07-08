ActivityPowerAddTaskState =
{
    TASK_STATE_NOT    = 0, --未开始
    TASK_STATE_ENABLE  = 1, --可领奖
    TASK_STATE_FINISH    = 2  --已领取
}

local ActivityPowerAddCtl = class("ActivityPowerAddCtl")

local _ActivityPowerAddCtlInstance = nil

function ActivityPowerAddCtl.getInstance()
    if not _ActivityPowerAddCtlInstance then
        _ActivityPowerAddCtlInstance = ActivityPowerAddCtl.new()
    end
    return _ActivityPowerAddCtlInstance
end


function ActivityPowerAddCtl:ctor()
    self.activityId = "57762"
    self.beginTime = 0
    self.endTime = 0
    self.rewardCount = 0
end

function ActivityPowerAddCtl.purge()
	_ActivityPowerAddCtlInstance = nil
end

-- 必须实现的函数，创建对应页面
function ActivityPowerAddCtl:createView(viewSize)
    LogController:sendUserBehaviorEvent("power_improve", 0, "", "", "", "entry")
    local view = Drequire("game.activity.ActivityPowerAdd.ActivityPowerAddView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function ActivityPowerAddCtl:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function ActivityPowerAddCtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "57762_face")
    local spr = getSafeSprite("icon_powerAdd_188.png", "Ativity_iconLogo_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
    return spr
end

function ActivityPowerAddCtl:checkIcon()
    if self:checkOpen() then
       self:tryCreateIcon()
    end
end

function ActivityPowerAddCtl:getIconConfig()
   return { iconName = "game.activity.ActivityPowerAdd.ActivityPowerAddIcon", iconType = 1, order = 2 }
end

function ActivityPowerAddCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function ActivityPowerAddCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function ActivityPowerAddCtl:checkOpen()
    --城内
    local isMainSceneOK = false
    local isFunOn = false
    local isActTime = false
    local isPersonalTime = false
    while true do
        local sceneId = SceneController:call("getCurrentSceneId")
        if sceneId == SCENE_ID_MAIN then
            isMainSceneOK = true
        else
            break
        end

        --活动开关
        isFunOn = CCCommonUtilsForLua:isFunOpenByKey("power_improve")
        if not isFunOn then
            break
        end

        --活动时间
        isActTime = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
        if not isActTime then
            break
        end
        
        --个人满足某条件才触发的活动，不同于固定时间活动，这个活动时间段每个玩家是不同的，但该时间介于配置的总活动时间内
        if self.beginTime > 0 and self.endTime > 0 then
            local nowtime = getTimeStamp() 
            if nowtime >= self.beginTime and nowtime < self.endTime then
                isPersonalTime = true
            end
        end

        --不要删这个break
        break
    end
    local isOpen = isMainSceneOK and isFunOn and isActTime and isPersonalTime
    return isOpen
end

-- 更新活动显示消失时间
function ActivityPowerAddCtl:updateActTime(tbl)
    self.beginTime = tonumber(tbl.beginTime)/1000
    self.endTime = tonumber(tbl.endTime)/1000
    self.rewardCount = tonumber(tbl.rewardCount or 0)
   local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId == SCENE_ID_MAIN then
        if self:checkOpen() then
            self:tryCreateIcon()
        else
            self:tryDestroyIcon()
        end
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("ActivityPowerAddCtl"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function ActivityPowerAddCtl:getTipsCount()
    return self.rewardCount
end

--获取任务列表任务状态数据
local ActivityPowerAddGetTaskStateCommand = class("ActivityPowerAddGetTaskStateCommand", LuaCommandBase)
function ActivityPowerAddGetTaskStateCommand:create()
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityPowerAddGetTaskStateCommand.new()
    ret:initWithName("powerImprove.info")
 
    return ret
end

function ActivityPowerAddGetTaskStateCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then --报错了
        return tbl
    end
    --dump(tbl, "ActivityPowerAddGetTaskStateCommand", 10)
    
    CCSafeNotificationCenter:postNotification("MsgActivityPowerAddGetTaskStateSucc", params)
    return true
end

function ActivityPowerAddCtl:sendCmdGetData()
    local reqCmd = ActivityPowerAddGetTaskStateCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

--领取奖励
local ActivityPowerAddGetRewardCommand = class("ActivityPowerAddGetRewardCommand", LuaCommandBase)
function ActivityPowerAddGetRewardCommand:create(rwdId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityPowerAddGetRewardCommand.new()
    ret:initWithName("powerImprove.reward")
    ret:putParam("index", CCInteger:create(tonumber(rwdId)))
 
    return ret
end

function ActivityPowerAddGetRewardCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then --报错了
        return tbl
    end
    --dump(tbl, "ActivityPowerAddGetRewardCommand", 10)

    if not table.isNilOrEmpty(tbl.reward) then
        local rwdArr = luaToArray(tbl.reward)
        PortActController:call("flyReward", rwdArr, false)
        local rwdInfo = RewardController:call("retReward", rwdArr)
        CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    end
    
    CCSafeNotificationCenter:postNotification("MsgActivityPowerAddGetRewardSucc", params)
    return true
end

function ActivityPowerAddCtl:sendCmdGetRewardData(rwdId)
    local reqCmd = ActivityPowerAddGetRewardCommand:create(rwdId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

return ActivityPowerAddCtl
