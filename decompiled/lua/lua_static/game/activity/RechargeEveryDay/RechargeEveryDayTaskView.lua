-- @Author:fenghaibin 
-- @Date: 2019-12-23
-- @Description: 连续特惠任务显示类

local superClass = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView")
local RechargeEveryDayTaskView = class("RechargeEveryDayTaskView",superClass)
RechargeEveryDayTaskView.__index = RechargeEveryDayTaskView

function RechargeEveryDayTaskView:create(viewSize,taskData,type)
    local view = RechargeEveryDayTaskView.new()
    Drequire("game.activity.RechargeEveryDay.RechargeEveryDayTaskView_ui"):create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end

--封装数据
function RechargeEveryDayTaskView:setData()
    local taskXmlData = CCCommonUtilsForLua:getGroupByKey(self.taskXMLName) --任务表
    --分主题
    local taskArr = self.taskData.taskArr
    local tempTbl={}
    local rewardTbl = {}
    for k,v in pairs(taskArr) do
        local id = v.taskId
        local process = tonumber(v.process)
        local targetNum = tonumber(v.targetNum)
        local info = taskXmlData[id]
        local rewardId = v.rewardId
        local state = tonumber(v.state)
        if rewardId then
            rewardTbl[rewardId] = rewardId
        end
        if info then
            info.process = process
            info.targetNum = targetNum
            info.rewardId = rewardId
            info.state = state
            info.parent = self
            if self.m_type == 1 then
                local themeId = info.themeid
                if tempTbl[themeId] == nil then
                    tempTbl[themeId] = {}
                    tempTbl[themeId].taskArr = {}
                end                
                table.insert( tempTbl[themeId].taskArr, info)
            else
                if nil == tempTbl.taskArr then
                    tempTbl.taskArr = {}
                end
                table.insert( tempTbl.taskArr, info)
            end
        end
    end

    self.themeCount = 0
    self.themeTbl = {}
    local function sortByIndex(a,b)
        return tonumber(a.index) < tonumber(b.index)
    end

    local function sortByState(a, b)
        if a.state and b.state and a.process and b.process and a.targetNum and b.targetNum then
            if tonumber(a.state) < tonumber(b.state) then
                return true
            elseif tonumber(a.state) > tonumber(b.state) then
                return false
            else
				if tonumber(a.index) < tonumber(b.index) then
                    return true
                else
                    return false
                end
            end
        else
            return sortByIndex(a, b)
        end
    end
    local sortFunc = sortByState
    
    if self.m_type == 1 then
        for k,v in pairs(tempTbl) do
            local key = k            
            local index = CCCommonUtilsForLua:getPropByIdGroup(self.taskThemeName, key, "index")
            local dialogId = CCCommonUtilsForLua:getPropByIdGroup(self.taskThemeName, key, "dialogid")
            v.themeId = key
            v.index = tonumber(index)
            v.dialogId = dialogId
            local taskArr = v.taskArr
            table.sort( taskArr, sortFunc )
            table.insert( self.themeTbl,v)
            self.themeCount = self.themeCount + 1
        end
    else
        local taskArr = tempTbl.taskArr
        table.sort( taskArr, sortFunc )
        table.insert( self.themeTbl,tempTbl)
    end

    table.sort( self.themeTbl, sortFunc)
    local rewardArr = {}
    for k,v in pairs(rewardTbl) do
        table.insert( rewardArr, v )
    end
    GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
end

return RechargeEveryDayTaskView