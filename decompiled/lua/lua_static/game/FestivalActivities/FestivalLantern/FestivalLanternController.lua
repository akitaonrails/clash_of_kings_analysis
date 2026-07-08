
local FestivalLanternController = class("FestivalLanternController")
local instance = nil

-----------------------消息协议 start----------------------------
--请求主界面协议
local FestivalLanternGetViewDataCmd = class("FestivalLanternGetViewDataCmd", LuaCommandBase)
function FestivalLanternGetViewDataCmd:create(activityId)
    local ret = FestivalLanternGetViewDataCmd.new()
    ret:initWithName("festivalview.data")
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function FestivalLanternGetViewDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalLanternGetViewDataCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "FestivalLanternGetViewDataCmd:handleReceive+++ ")
    FestivalLanternController.getInstance():parseData(tbl)
    CCSafeNotificationCenter:call("postNotification", "FestivalLantern:update", dict)
    return true
end

--领奖协议
local FestivalLanternGetRewardCmd = class("FestivalLanternGetRewardCmd", LuaCommandBase)
function FestivalLanternGetRewardCmd:create(activityId)
    local ret = FestivalLanternGetRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function FestivalLanternGetRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalLanternGetRewardCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "FestivalLanternGetRewardCmd:handleReceive+++ ")
    if tbl.rewardArray then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end
    CCSafeNotificationCenter:postNotification("FestivalLantern:reward",dict) 
    return true
end

--获取任务列表协议
local FestivalLanternGetTaskDataCmd = class("FestivalLanternGetTaskDataCmd", LuaCommandBase)
function FestivalLanternGetTaskDataCmd:create(activityId)
    local ret = FestivalLanternGetTaskDataCmd.new()
    ret:initWithName("festivalview.data1")
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function FestivalLanternGetTaskDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalLanternGetTaskDataCmd:handle error+++")
        return tbl
    end
    if tbl.tasks then
        FestivalLanternController.getInstance():parseTaskData(tbl.tasks)
        CCSafeNotificationCenter:postNotification("FestivalLantern:task",dict)
    end
end
-----------------------消息协议 end----------------------------

function FestivalLanternController.getInstance()
    if instance == nil then
        instance = FestivalLanternController.new()
    end
    return instance
end

function FestivalLanternController:ctor(id)
    self.actId = id or "57715" --活动ID
    self.m_activityName = ""
    self.actEndTime = 0
    self.costItemId = ""
    self.costItemNum = 0
    self.rewardConfig = {}
    self.rewardList = {}
    self.taskList = {}
end

function FestivalLanternController:purge()
    instance = nil
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalLanternController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function FestivalLanternController:createView(viewSize)
    local view = Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternView"):create(viewSize)
    return view
end

-- 必须实现的函数
function FestivalLanternController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "57715_face")
    local pic = "57715_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setScale(0.8)
        tpic:setPosition(0,0)
    end
    return tpic
end

function FestivalLanternController:getObjName()
    if not string.isNilOrEmpty(self.m_activityName) then return self.m_activityName end
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name")
    self.m_activityName = getLang(name)
    return self.m_activityName
end

function FestivalLanternController:getActivityId()
    return self.actId
end

function FestivalLanternController:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('festival_lantern_open')
end

-- 函数必须存在，依赖返回的值来判定是否开启
function FestivalLanternController:checkOpen()
    if isCrossServerNow() or not self:isActFunOpen() then return false end
    local obj = ActivityController:call("getActObj", self.actId) 
    local nowtime = tonumber(GlobalData:call("getWorldTime"))       
    if obj then
        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        self.actEndTime = eT
        local sTstr = os.date("%Y.%m.%d %H:%M:%S",tonumber(sT))
        local eTstr = os.date("%Y.%m.%d %H:%M:%S",tonumber(eT))
        local activityTimeStr = sTstr .. " ~ " .. eTstr
        if nowtime >= sT  and nowtime < eT then    
            if not self.m_hadReqInCheckOpen then
                self.m_hadReqInCheckOpen = true
                self:reqData()            
            end            
            return true                
        end
    end
    return false
end

function FestivalLanternController:reqData()
    local cmd = FestivalLanternGetViewDataCmd:create(self.actId)
    cmd:send()
end

function FestivalLanternController:reqGetReward()
    local cmd = FestivalLanternGetRewardCmd:create(self.actId)
    cmd:send()
end

function FestivalLanternController:parseData(tbl)
    self.costItemId = tbl.costItemId or ""
    self.costItemNum = atoi(tbl.costItemNum)
    self.rewardConfig = tbl.rewardConfig --奖池数据
    self.rewardList = {}
    if tbl.rewardConfig then
        table.sort(tbl.rewardConfig, function(a, b)
            return tonumber(a.showIdx) < tonumber(b.showIdx)
        end)
        local list = {}
        for i,v in ipairs(tbl.rewardConfig) do
            local rewards = GlobalData:call("getCachedRewardData",  v.rewardId)
            if not rewards then
                table.insert(list,v.rewardId)
            end
            local idx = atoi(v.showIdx)
            table.insert(self.rewardList, idx, v)
        end
        if #list > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", list)
        end
    end
end

function FestivalLanternController:getTasks()
    local cmd = FestivalLanternGetTaskDataCmd:create(self.actId)
    cmd:send()
end

function FestivalLanternController:parseTaskData(data)
    self.taskList = {}
    local rewardList = {}
    for k, v in pairs(data) do
        table.insert(self.taskList, k, v)
        table.insert(rewardList, v.rewardId)
    end
    GlobalData:call("shared"):call("requestMultiRewardData", rewardList)
end

return FestivalLanternController