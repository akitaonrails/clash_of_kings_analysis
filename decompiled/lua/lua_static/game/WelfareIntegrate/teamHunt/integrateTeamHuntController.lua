--[[ 
    怪物猎人控制类
    2020.4.27   Awen
 ]]
local integrateTeamHuntController = class("integrateTeamHuntController")
integrateTeamHuntController.__index = integrateTeamHuntController
local _instance = nil
local ACTIVITY_PANEL_ID = "57539"

function integrateTeamHuntController:ctor()
    return self
end

function integrateTeamHuntController.getInstance()
    if not _instance then
        _instance = integrateTeamHuntController.new()
    end

    return _instance
end

function integrateTeamHuntController:getViewKey()
    return "integrateTeamHunt"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateTeamHuntController:checkOpen()
    if isFunOpenByKey("team_hunt") then
        local obj = ActivityController:call("getActObj", ACTIVITY_PANEL_ID)
		if obj then
            local nowtime = atoi(GlobalData:call("getWorldTime"))
			local sT = atoi(obj:getProperty("startTime"))
            local eT = atoi(obj:getProperty("endTime"))
            if nowtime >= sT  and nowtime < eT then
                if self.TaskArray == nil then
                    self:reqData()
                end
				return true
			end
        end
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateTeamHuntController:getTipsCount()
    local count = atoi(self.NewFinishCount)
    for i,v in ipairs(self.TaskArray or {}) do
        if atoi(v.status) == 1 then
            count = count + 1
        end
    end

    return count
end

-- 必须实现的函数，创建对应页面
function integrateTeamHuntController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.teamHunt.integrateTeamHuntView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateTeamHuntController:getObjName()
    return getLang("6912010")  --6912010=怪物猎人
end

-- 必须实现的函数
function integrateTeamHuntController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "TeamHunt_face")
    local pic = "TeamHunt_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

--============================================================
function integrateTeamHuntController:initConfig(dict)
    local item = dict:objectForKey("team_hunt")
    if item then
        item = dictToLuaTable(item)
        if not table.isNilOrEmpty(item) then
            self.ItemArray = string.split(item.k6 or "",";")
        end
    end
end

function integrateTeamHuntController:setNewFinishCount(count)
    self.NewFinishCount = count --count是个增量
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

------------------------------
local TeamHuntGetDataCmd = class("TeamHuntGetDataCmd",LuaCommandBase)
function TeamHuntGetDataCmd.req()
    local ret = TeamHuntGetDataCmd.new()
    ret:initWithName("teamHunt.getMissionView")
    ret:send()
end

function TeamHuntGetDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("TeamHuntGetDataCmd:handle error+++")
        return tbl
    end
    integrateTeamHuntController.getInstance():ackData(tbl)
    return true
end

-- 请求基础数据
function integrateTeamHuntController:reqData()
    TeamHuntGetDataCmd.req()
end

function integrateTeamHuntController:ackData(data)
    if data then
        local obj = ActivityController:call("getActObj", ACTIVITY_PANEL_ID)
		if obj then
            self.Time = obj:getProperty("endTime")
        end

        -- 任务
        self.TaskArray = {}
        for i,v in ipairs(data.missions or {}) do
            local isOpen = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","team_hunt_task",v.missionId,"isOpen"))
            if isOpen == 1 then
                local xmlTitle = CCCommonUtilsForLua:call("getPropByIdGroup","team_hunt_task",v.missionId,"name")
                local xmlGo = CCCommonUtilsForLua:call("getPropByIdGroup","team_hunt_task",v.missionId,"go")
                local xmlGoType = CCCommonUtilsForLua:call("getPropByIdGroup","team_hunt_task",v.missionId,"go_type")
                
                table.insert(self.TaskArray, {
                    taskId = v.missionId, 
                    title = xmlTitle,
                    cur = math.min(atoi(v.value), atoi(v.needTimes)), 
                    max = v.needTimes, 
                    status = v.status,  --0-初始状态，1-达到条件能领奖，2-已领取奖励
                    rewardId = v.rewardId,
                    go = xmlGo,
                    goType = xmlGoType,
                })
            end
        end
        self:sortTask()

        -- 宝箱
        self.BoxArray = {}
        local curScore = atoi(data.score)
        for i,v in ipairs(data.ach or {}) do
            table.insert(self.BoxArray, {
                curPro = data.score,
                target = v.score,
                reward = v.rewardId,
                state = curScore >= atoi(v.score) and "2" or "0",   -- 0-未达到   2-已达到
                rewardIndex = i,
                dontGetRewardButShow = true,
            })
        end
        if #(self.BoxArray) > 0 then
            table.sort(self.BoxArray, function (a,b)
                return atoi(a.target) < atoi(b.target) 
            end)
            for i = 1, #self.BoxArray do
                if i == 1 then
                    self.BoxArray[1].bottom = "0"
                else
                    self.BoxArray[i].bottom = self.BoxArray[i - 1].target
                end
            end
        end

        CCSafeNotificationCenter:postNotification("integrateTeamHuntView:refresh")

        self.NewFinishCount = 0
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("integrateTeamHunt"), "1")
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    end
end

function integrateTeamHuntController:sortTask()
    if self.TaskArray then
        table.sort(self.TaskArray, function(a, b)
            local aStatue = atoi(a.status)
            local bStatue = atoi(b.status)
            if aStatue == bStatue then
                return atoi(a.taskId) < atoi(b.taskId)
            else
                if aStatue == 2 then
                    return false
                elseif bStatue == 2 then
                    return true
                else
                    return aStatue > bStatue
                end
            end
            return false
        end)
    end
end

------------------------------
local TeamHuntTaskRewardCmd = class("TeamHuntTaskRewardCmd",LuaCommandBase)
function TeamHuntTaskRewardCmd.req(taskId)
    local ret = TeamHuntTaskRewardCmd.new()
    ret:initWithName("teamHunt.fetchMissionAward")
    ret:putParam("missionId", CCString:create(taskId))
    ret:send()
end

function TeamHuntTaskRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("TeamHuntTaskRewardCmd:handle error+++")
        return tbl
    end
    integrateTeamHuntController.getInstance():ackTaskReward(tbl)
    return true
end

-- 请求任务奖励
function integrateTeamHuntController:reqTaskReward(taskId)
    TeamHuntTaskRewardCmd.req(taskId)
end

function integrateTeamHuntController:ackTaskReward(data)
    for _,v in ipairs(self.TaskArray or {}) do
        if v.taskId == data.infoDic.missionId then
            -- 更新本地任务状态
            v.status = 2
            self:sortTask()
            CCSafeNotificationCenter:postNotification("integrateTeamHuntView:refreshTask")

            -- 弹奖励
            if data.rewardArray then
                local allRewards = {}
                for k, v in pairs(data.rewardArray) do
                    allRewards[#allRewards + 1] = v
                end
                createTableFlyReward(allRewards)
            end
            break
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateTeamHunt"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

return integrateTeamHuntController