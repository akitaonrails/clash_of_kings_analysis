local RechargeActController = class("RechargeActController")
local _RechargeActController = {}

--另类的好礼连环协议结构，丝毫没有可扩展性，不足以拿去参考
---------------Command------------------
-- 获取界面数据
local RechargeDataCmd = class("RechargeDataCmd",LuaCommandBase)
function RechargeDataCmd.create(actId)
    local ret = RechargeDataCmd.new()   
    ret.m_actId = actId
    ret:initWithName("giftserial.info")
    ret:putParam("activityId", CCString:create(actId))
    ret:send()
end

function RechargeDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("RechargeDataCmd:handle error+++")
        return tbl
    end
    RechargeActController.getInstance(self.m_actId):ackData(tbl)
    return true
end
---------------Command------------------

function RechargeActController.getInstance(actId)
    if _RechargeActController[actId] == nil then
        _RechargeActController[actId] = RechargeActController.new(actId)
        guiCommonGlobal.controllerAutoPurge(_RechargeActController[actId])
    end
    return _RechargeActController[actId]
end

function RechargeActController:ctor(actId)
    self.actId = actId --活动ID
    self.tabData = {}  
    self.xmlData = nil
    -- self:initXMLData()  
end

function RechargeActController:initXMLData()
    local XMLData = CCCommonUtilsForLua:getGroupByKey("gift_after_gift")
    self.xmlData = {}
    for k, v in pairs(XMLData or {}) do
        if v.actId == self.actId then
            local key = string.join("", v.group, "_", v.level)
            self.xmlData[key] = v
        end
    end
end

function RechargeActController:isOpen()
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local keyTbl = {
        ["57387"] = "gift_after_gift",
        ["57671"] = "gift_after_gift_new_server",
    }
    local funcKey = keyTbl[self.actId]
    -- dump(self.actId, "RechargeActController:isOpen self.actId is:")
    -- dump(funcKey, "RechargeActController:isOpen funcKey is:")
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey(funcKey) then 
        local obj = ActivityController:call("getActObj", self.actId)        
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
			if nowtime >= sT  and nowtime < eT then                
                return true                
			end
        end
    end
    return false
end

-- 请求打开界面数据
function RechargeActController:reqData( )
    RechargeDataCmd.create(self.actId)
end

function RechargeActController:ackData( data )
    if data == nil then
        return
    end

    if self.xmlData == nil then
        self:initXMLData()
    end
    -- 任务
    self.tabData = data.groupAry
    for k,v in pairs(self.tabData or {}) do
        local levelArr = v.levelAry
        local group = v.group
        local curNum = v.l_cur
        for index, cell in pairs(levelArr or {}) do
            local level = cell.level
            local key = string.join("", group, "_", level)
            local info = self.xmlData[key]
            cell.data = info
            cell.curNum = curNum
            local group_dialog = info.group_dialog
            v.group_dialog = group_dialog
        end
    end
    CCSafeNotificationCenter:postNotification("msg.RechargeActMainView.refreshView")
end


function RechargeActController:getTaskData()
    return self.v_taskTotalData
end

-- 修改任务状态
function RechargeActController:setTaskState(taskId, state) 
    local isFinish = false   
    if self.v_taskTotalData then
        for i,v in ipairs(self.v_taskTotalData) do
            if taskId == v.taskId then
                if state == 1 and v.state ~= 1 then
                    isFinish = true
                end
                v.state = state
                break
            end
        end
    end
end

-- 清理数据
function RechargeActController:purge(  )
    self.v_endTime = 0
    self.v_taskTotalData = nil
    self.xmlData = nil
end
return RechargeActController