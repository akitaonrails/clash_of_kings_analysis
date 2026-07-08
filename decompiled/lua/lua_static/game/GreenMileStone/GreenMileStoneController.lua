local GreenMileStoneController = class("GreenMileStoneController")

-- 请求里程碑数据
local MileStoneDataCommand = class("MileStoneDataCommand", LuaCommandBase)

function MileStoneDataCommand.create()
    local ret = MileStoneDataCommand.new()
    ret:initWithName("milestone.data")
    return ret
end

function MileStoneDataCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GreenMileStoneController.getInstance():updateServerData(tbl)
    CCSafeNotificationCenter:postNotification("GreenMileStoneView_refreshView")
    return true
end

-- 领取里程碑奖励
local MileStoneRewardCommand = class("MileStoneRewardCommand", LuaCommandBase)

function MileStoneRewardCommand.create(id)
    local ret = MileStoneRewardCommand.new()
    ret:initWithName("milestone.reward")
    if id then
        ret:putParam("taskId", CCString:create(id))
    end
    return ret
end

function MileStoneRewardCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    createTableFlyReward(tbl.rewardArr)
    GreenMileStoneController.getInstance():updateServerData(tbl)
    CCSafeNotificationCenter:postNotification("GreenMileStoneView_refreshView")
    return true
end

local _instance = nil
function GreenMileStoneController.getInstance()
	if _instance == nil then
		_instance = GreenMileStoneController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end

function GreenMileStoneController:ctor()
    self.m_taskList = {}
    self.m_activityId = {}
end

function GreenMileStoneController:purge()
    _instance = nil
end

function GreenMileStoneController:requestData()
    local cmd = MileStoneDataCommand.create()
    cmd:send()
end

function GreenMileStoneController:requestReward(id)
    local cmd = MileStoneRewardCommand.create(id)
    cmd:send()
end

function GreenMileStoneController:updateServerData(dict)
    if not dict then
        return 
    end
    if dict.activityId then
        self.m_activityId = dict.activityId
    end 
    if dict.tasks then
        self.m_taskList = dict.tasks
    end
end

function GreenMileStoneController:getTaskList()
    return self.m_taskList
end

function GreenMileStoneController:getXmlData(taskId)
    if not self.m_xmlList then
        self.m_xmlList = {}
        local list = luaXmlController:getGroupByKey("luaxml_milestone")

        for _, data in pairs(list) do
            self.m_xmlList[data.id] = data
        end
    end

    return self.m_xmlList[taskId]
end

----主UI ICON----
function GreenMileStoneController:check()
    -- k1显示等级
    local needLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config", "GreenMileStone", "k1")) or 0
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < needLv then
        return false
    end

    -- k2消失等级
    local endLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config", "GreenMileStone", "k2")) or 0

    -- k3开服x天后消失
    local openDay = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config", "GreenMileStone", "k3")) or 0
    local curDay = utils.getCurrentOpenServerDay()
    if curDay > openDay and mainCityLv >= endLv then
        return false
    end

    if isCrossServerNow() then
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("milestone_open") then
        return false
    end
    return true
end

function GreenMileStoneController:checkIcon()
    if isCrossServerNow() then
        return
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("milestone_open") then
        return 
    end
    
    self:tryCreateIcon()
end

function GreenMileStoneController:getIconConfig()
    return { iconName = "game.GreenMileStone.GreenMileStoneIcon", iconType = 1, order = 4 }
end

function GreenMileStoneController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function GreenMileStoneController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function GreenMileStoneController:showPopView()
    if not self:check() then
        return
    end
    local view = Drequire("game.GreenMileStone.GreenMileStoneView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function GreenMileStoneController:checkShowIconRed()
    local now = getTimeStamp()
    for _, info in ipairs(self.m_taskList) do
        if info.state == "1" then
            local xmlData = self:getXmlData(info.taskId)
            if xmlData then
                local day = tonumber(xmlData.start_countdown)
                local startTime = utils.getOpenServerDaysZeroTimestamp(day)
                local continueTime = tonumber(xmlData.countdown) * 3600
                local endTime = startTime + continueTime
                -- 任务已开启且未结束时才显示红点
                if now >= startTime and now <= endTime then
                    return true
                end
            end
        end
    end
    return false
end

return GreenMileStoneController
