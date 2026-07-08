local advancedRoadController = class("advancedRoadController")
local _advancedRoadController = _advancedRoadController or nil

----------------------------CMD----------------------------------
local AdvacedRoadDataCmd = class("AdvacedRoadDataCmd",LuaCommandBase)
function AdvacedRoadDataCmd.create()
    local ret = AdvacedRoadDataCmd.new()
    ret:initWithName("openservertask.up_way_ui")
    ret:send()
end

function AdvacedRoadDataCmd:handleReceive(dict)
    Dprint("AdvacedRoadDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("AdvacedRoadDataCmd:handle error+++")
        return tbl
    end
    advancedRoadController.getInstance():initData(tbl)  
    return true
end
----------------------------CMD----------------------------------

function advancedRoadController:getInstance()
    if not _advancedRoadController then 
        _advancedRoadController = advancedRoadController.new() 
    end
    return _advancedRoadController
end

-- 进阶之路是否开启
function advancedRoadController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("open_server_task") then
        local obj = ActivityController:call("getActObj", '57356')
        local nowtime = tonumber(GlobalData:call("getWorldTime"))
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
			if nowtime >= sT  and nowtime < eT then
                Dprint("KingRoadController:isOpen", obj.openActivityId)
				return obj.openActivityId == '32270501'
			end
        end
    end
    return false
end

-- 请求打开界面数据
function advancedRoadController:reqData(  )
    AdvacedRoadDataCmd.create(self)
end

function advancedRoadController:initData(tbl)
    -- dump(tbl,"hxq tbl is ")
    if not tbl.taskArray then
        return
    end
    self.v_taskTotalData = tbl.taskArray
    self.tipsCount = 0
    self.v_endTime = tonumber(tbl.endTime) or 0
    for k ,v in pairs(self.v_taskTotalData or {}) do
        local state = tonumber(v.state)
        local process = tonumber(v.process)
        local targetNum = tonumber(v.targetNum)
        if state == 0 and process >= targetNum then
            self.tipsCount = self.tipsCount + 1
        end
    end
    CCSafeNotificationCenter:postNotification("integrateAdvancedRoadView:update")
end

-- 获得提示数量
function advancedRoadController:getTipsCount()
    return self.tipsCount or 0
end
-- 获得任务数据
function advancedRoadController:getData()
    if self.v_taskTotalData then
        return self.v_taskTotalData
    end
end

--获取结束时间
function advancedRoadController:getEndTime()
    return tonumber(self.v_endTime) or 0
end

-- 清理数据
function advancedRoadController:purge(  )
    self.v_endTime = 0
    self.tipsCount = 0
    self.v_taskTotalData = nil
end

function advancedRoadController:setPushTipsNum(data)
    if data.finishTaskNum then
        self.tipsCount = tonumber(data.finishTaskNum) or 0       
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

return advancedRoadController