--[[ 
    王者之路2021 - 控制类
    新王者之路&进阶之路 活动id = 57641
    KingRoadController_v2021
 ]]

local KingRoadType = {
    KING_ROAD       = 0, -- 王者之路
    ADVANCED_ROAD   = 1, -- 进阶之路
}

local BASE_INDEX = 10000

local KingRoadController_v2021 = class("KingRoadController_v2021")
local _instance = nil

function KingRoadController_v2021.getInstance()
    if not _instance then
        _instance = KingRoadController_v2021.new()
    end

    return _instance
end

function KingRoadController_v2021:purge()
    if _instance then
        _instance = nil 
    end
end

function KingRoadController_v2021:ctor()
    --[[
        任务表
        <kingroad_task>
            id
            type        类型，0=王者之路，1=进阶之路
            index       里程碑
            task_type   任务类型
            task_dialog 任务描述
            task_target 任务目标

            如果需要跳转，配置一下两项：
            task_go_type
            task_go
    ]]
    self.m_taskConfigList = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("kingroad_task")
    for key, value in pairs(xmlData) do
        value.type = tonumber(value.type)
        value.index = tonumber(value.index)
        value.task_type = tonumber(value.task_type)

        local realIndex = value.type * BASE_INDEX + value.index
        if not self.m_taskConfigList[realIndex] then
            self.m_taskConfigList[realIndex] = {}
        end

        self.m_taskConfigList[realIndex][value.task_type] = value
    end

    self.m_milestoneConfigList = {}
    self.m_milestoneConfigMap = {}
end

function KingRoadController_v2021:loadMailStoneConfig(type)
    -- 只加载需要的配置，王者之路和进阶之路互斥
    self.m_kingRoadType = type

    --[[
        <kingroad_milestone> (里程碑按显示顺序配置)
            id
            type  类型，0=王者之路，1=进阶之路
            title 里程碑名字
            position 显示位置，参照赛事中心表<glory_review>
            relation 节点连线相关，参照赛事中心表<glory_review>
    ]]
    self.m_milestoneConfigList = {}
    self.m_milestoneConfigMap = {}
    local tempArr = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("kingroad_milestone")
    for key, value in pairs(xmlData) do
        if type == value.type then
            value.id = atoi(value.id)
            value.type = atoi(value.type)

            local pos = string.split(value.position, ";")
            value.position = {
                x = atoi(pos[1]),
                y = atoi(pos[2]),
            }
    
            table.insert(tempArr, value)
            self.m_milestoneConfigMap[key] = value
        end
    end

    table.sort(tempArr, function (left, right)
        return left.id < right.id
    end)

    for index, value in ipairs(tempArr) do
        value.index = index
        self.m_milestoneConfigList[index] = value
    end
end

function KingRoadController_v2021:refreshTipsCount(tbl)

end

function KingRoadController_v2021:sendGetViewCmd()
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadInfoCommand_v2021").create():send()
end

function KingRoadController_v2021:getMilestoneReward(type, index)
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardCommand_v2021").create(type, index):send()
end

-- 函数必须存在，依赖返回的值来判定是否开启
function KingRoadController_v2021:checkOpen()
    if self:isOpen() then
        if not self.m_init then
            self.m_init = true
            self:sendGetViewCmd()
        end
        return true
    end
    return false
end

function KingRoadController_v2021:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("kingroad_v2021") then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57641")
        if obj then
            local nowTime = tonumber(GlobalData:call("getWorldTime"))
            local startTime = atoi(obj:getProperty("startTime"))
            local endTime = atoi(obj:getProperty("endTime"))
            local mainCityLv = FunBuildController:call("getMainCityLv")
            local limit = atoi(CCCommonUtilsForLua:getPropByIdGroup("activity_panel", "57641", "para1"))
            if nowTime >= startTime and nowTime < endTime and mainCityLv >= limit then
                return true
            end
        end
    end

    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function KingRoadController_v2021:getTipsCount()
    local count = 0
    local milestoneList = self:getMilestoneList()
    for _, value in ipairs(milestoneList) do
        if value and value.status == 1 then
            count = count + 1
        end
    end
    return count
end

-- 必须实现的函数，创建对应页面
function KingRoadController_v2021:createView(viewSize)
    return Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadView_v2021"):create(viewSize)
end

-- 必须实现的函数
function KingRoadController_v2021:getObjName()
    if atoi(self.m_kingRoadType) == KingRoadType.ADVANCED_ROAD then
        return getLang("9700367")  -- 9700367=进阶之路
    end
    
    return getLang("9700366") -- 9700366=王者之路 
end

-- 必须实现的函数
function KingRoadController_v2021:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "KingRoad2021_face")
    local pic = "kingroad_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

function KingRoadController_v2021:iconTouchCallback(key, iconCell, selectState)
    
end

function KingRoadController_v2021:updateViewData(params)
    --[[
        type  (int) 类型，0=王者之路，1=进阶之路
        endTime  活动结束的时间戳
        milestoneList (Array) 里程碑列表
            index (int) 里程碑index
            rewardId (Sting)  奖励id
            status   (long)   里程碑状态，0-未达到领奖条件，1-达到条件能领奖，2-已领取奖励
            taskList (Array)  任务列表
                id (String)      任务的配置id
                type             任务类型
                process (long)       已完成的数量
                targetNum (long) 完成任务所需目标值
    ]]

    if self.m_kingRoadType ~= params.type or #self.m_milestoneConfigList <= 0 then
        self:loadMailStoneConfig(params.type)
    end

    self.m_kingRoadType = params.type
    self.m_endTime = atoi(params.endTime)/1000

    self:updateMilestoneList(params)

    self:pushUpdateTipCountMsg()
    CCSafeNotificationCenter:postNotification("KingRoadView_v2021:updateView")
end

function KingRoadController_v2021:updateMilestoneList(params)
    local milestoneList = params.milestoneList or {}
    self.m_milestoneList = {}

    self.m_curMilestone = nil
    local tempIndex = atoi(self.m_kingRoadType) * BASE_INDEX
    for _, value in ipairs(milestoneList) do
        if value then
            value.index = atoi(value.index)
            value.config = self.m_milestoneConfigList[value.index]
            self.m_milestoneList[value.index] = value

            for taskIndex, taskValue in ipairs(value.taskList) do
                taskValue.type = atoi(taskValue.type)
                taskValue.process = atoi(taskValue.process)
                taskValue.targetNum = atoi(taskValue.targetNum)
                local realIndex = tempIndex + value.index
                taskValue.config = self.m_taskConfigList[realIndex][taskValue.type]
            end

            value.status = atoi(value.status)
            if value.status == 0 and self.m_curMilestone == nil then
                self.m_curMilestone = value
                value.isCurrent = true -- 是否为当前里程碑
            end
        end
    end

    if self.m_curMilestone == nil and #self.m_milestoneList > 0 then
        self.m_curMilestone = self.m_milestoneList[#self.m_milestoneList]
        self.m_curMilestone.isCurrent = true -- 是否为当前里程碑
    end
end

function KingRoadController_v2021:updateAfterReward(type, params)
    if atoi(self.m_kingRoadType) ~= type or not self.m_milestoneList or not params then
        return
    end

    self:updateMilestoneList(params)
    
    self:pushUpdateTipCountMsg()
    CCSafeNotificationCenter:postNotification("KingRoadView_v2021:updateView")
end

-- 刷新红点提示数量
function KingRoadController_v2021:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingRoad_v2021"), tostring(self:getTipsCount()))
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    -- CCSafeNotificationCenter:call("postNotification", "NewUserActivityMainCell:onRefreshTipCount", dict)
    -- CCSafeNotificationCenter:call("postNotification", "NewUserActivityIcon:updateRedTipCnt")
end

function KingRoadController_v2021:getMilestoneList()
    return self.m_milestoneList or {}
end

function KingRoadController_v2021:getCurMilestone()
    return self.m_curMilestone
end

function KingRoadController_v2021:getEndTime()
    return self.m_endTime or 0
end

function KingRoadController_v2021:getMilestoneConfigById(id)
    return id and self.m_milestoneConfigMap[id] or nil
end

function KingRoadController_v2021:getBgName()
    if atoi(self.m_kingRoadType) == KingRoadType.ADVANCED_ROAD then
        return "kings_road_bg_adv.png"  -- 进阶之路
    end
    
    return "kings_road_bg.png" -- 王者之路 
end



return KingRoadController_v2021