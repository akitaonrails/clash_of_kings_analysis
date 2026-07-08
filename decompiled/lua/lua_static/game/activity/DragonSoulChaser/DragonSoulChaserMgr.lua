-- @Author: tangwen
-- @Date:   2019-07-03 17:08:03
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-19 11:27:42
local DragonSoulChaserMgr = class("DragonSoulChaserMgr")
local Use_Fake = false and LUA_DEBUG == 1
local _instance = nil
function DragonSoulChaserMgr.getInstance()
    if _instance == nil then
        _instance = DragonSoulChaserMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function DragonSoulChaserMgr:ctor()
    self.m_infoEvent = utils.getEventClass():new()
    self.m_boxEvent = utils.getEventClass():new()
    self.m_taskId = "57420"
end

function DragonSoulChaserMgr:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("activity_dragon_treasure_task")
    return self.m_openFlag
end

function DragonSoulChaserMgr:getActId(  )
    return self.m_taskId
end

local convertKeys = {
    rewardId = "taskReward",
}

--[[
    通信协议：
festivalview.data>{"activityId":"A"}
taskDataArray(array) {
  taskId(String) 任务id
  process(number) 进度值
  finishCount(number) 任务已完成次数
  taskReward(String) 任务奖励
  targetNum(number) 任务目标值
}
]]

local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create()
    local ret = GetInfoCmd.new()
    ret:initWithName("festivalview.data")
    ret:putParam("activityId", CCString:create(DragonSoulChaserMgr.getInstance().m_taskId))
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if not tbl.taskDataArray then
        return true
    end

    for i,v in ipairs(tbl.taskDataArray) do
        for k2,v2 in pairs(convertKeys) do
            v[k2] = v[v2]
        end
    end

    local mgrIns = DragonSoulChaserMgr.getInstance()
    mgrIns.m_taskInfo = tbl
    mgrIns.m_infoEvent:emit(tbl)
    return true
end

function DragonSoulChaserMgr:getInfoEvent(  )
    return self.m_infoEvent
end

function DragonSoulChaserMgr:purge()
    self.m_taskInfo = nil
    self.m_openFlag = nil
    -- self.m_infoEvent:removeAll()

    -- _instance = nil
end

function DragonSoulChaserMgr:getMyScore()
    return self.m_taskInfo and self.m_taskInfo.process or 0
end

function DragonSoulChaserMgr:requestInfo(  )
    if Use_Fake then
        local tbl = {}
        local tbl = utils.jsonDecode([[
            {"taskDataArray":[{"state":"0","taskId":"33406200","process":"0","targetNum":"1","rewardId":"254589"},{"state":"0","taskId":"33406204","process":"0","targetNum":"5","rewardId":"254438"},{"state":"0","taskId":"33406209","process":"0","targetNum":"1","rewardId":"254593"}]}
            ]])
        
        local mgrIns = DragonSoulChaserMgr.getInstance()
        mgrIns.m_taskInfo = tbl
        mgrIns.m_infoEvent:emit(tbl)
    else
        GetInfoCmd.create():send()
    end
end

function DragonSoulChaserMgr:showView(  )
	local view = nil
	if self:isOpen() then
		view = Drequire("game.activity.DragonSoulChaser.DragonSoulChaserView"):create()
    	PopupViewController:addPopupInView(view)
	end
	return view
end

function DragonSoulChaserMgr:getTaskData(  )
    local tasksData = {
        commandName = "",
        commandExtParamTbl = {},
        taskXMLName = "activity_dragontreasure_misson",
        taskThemeName = "activity_dragontreasure_theme",
    }

    tasksData.taskArr = self.m_taskInfo and self.m_taskInfo.taskDataArray
    if tasksData.taskArr then
        utils.dump(tasksData.taskArr,"tasksData.taskArr hrehhh")
    end

    return tasksData
end

function DragonSoulChaserMgr:getProgressData()
    if not self.m_taskInfo then
        return
    end

    local res = utils.parseBoxProgressData(self.m_taskInfo,self.m_taskInfo.process)
    return res
end

function DragonSoulChaserMgr:_getLocalData( key,memKey,isMap )
    memKey = isMap and (memKey .. "Map") or memKey
    local td = self[memKey]
    if not td then
        td = CCCommonUtilsForLua:getGroupByKey(key)
        if not isMap then
            td = table.map2arr(td)
        end
        self[memKey] = td
    end
    return td
end

function DragonSoulChaserMgr:getThemeData( isMap )
    return self:_getLocalData("activity_dragontreasure_theme","m_themeData",isMap)
end

function DragonSoulChaserMgr:getMissionData( isMap )
    return self:_getLocalData("activity_dragontreasure_misson","m_missionData",isMap)
end

return DragonSoulChaserMgr