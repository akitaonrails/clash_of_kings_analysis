-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-18 18:16:00

-- kpi 加红点流程
-- 1. ActivityController:tryInitSubActivity 添加初始化mgr
-- 2. kpi mgr 实例 必须要有 m_actId 或者取得 m_actId 的方法getActId
-- 3. kpi mgr 实例 getRedDotCount 获取红点
-- 4. add 红点调用 KpiActRedDotMgr addDot dot_key:区分红点
-- 5. remove 红点调用 KpiActRedDotMgr removeDot

local superClass = require("game.RedDotMgr.RedDotMgr")
local KpiActRedDotMgr = class("KpiActRedDotMgr",superClass)

local _instances = {}
function KpiActRedDotMgr.getInstance(controlType)
    controlType = controlType or 1
    if _instances[controlType] == nil then
        
        local redDotGroup = controlType ==  1 and "kpi_act" or "kpi_act2"

        _instances[controlType] = KpiActRedDotMgr.new(redDotGroup)
        guiCommonGlobal.controllerAutoPurge(_instances[controlType])
    end
    return _instances[controlType]
end

function KpiActRedDotMgr:checkActHasRedDots( actIds )
    local activityCtrlIns = ActivityController.getInstance()

    for _,v in ipairs(actIds) do
        local mgrIns = activityCtrlIns:accessActMgrIns(v)
        if mgrIns and mgrIns.getRedDotCount then
            local red_cnt = mgrIns:getRedDotCount()
            local actId = mgrIns.getActId and mgrIns:getActId() or mgrIns.m_actId
            if red_cnt > 0 and actId ~= nil then
                self:addDot(actId)
            end
        end
    end
end

return KpiActRedDotMgr