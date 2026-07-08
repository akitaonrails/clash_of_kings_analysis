--[[
    新手活动界面Controller
    NewUserActivityMainController
]]

NewUserActivityMainController = NewUserActivityMainController or {}

local tipCountTbl = {}

local objController = {
    -- { file = "game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021", key = "KingRoad_v2021", order = 0, sigleton = true}, -- 王者之路2021
}

function NewUserActivityMainController.purge()
    for k, v in pairs(objController) do
        v.last_inst = nil
    end
    NewUserActivityMainController.hasInitCtr = false
end

function NewUserActivityMainController.sorControllerst( )
    if not NewUserActivityMainController.hasAdjusted then
        NewUserActivityMainController.hasAdjusted = true
    end

    if not NewUserActivityMainController.hasSorted then 
        NewUserActivityMainController.hasSorted = true
        table.sort( objController, function( a,b )
            return a.order < b.order
        end )
    end
end

function NewUserActivityMainController.loadLocalOrder()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("daily_order")
    if not table.isNilOrEmpty( xmlData ) then
        for k,v in pairs(objController) do
            local obj = xmlData[v.key]
            if obj then
                v.order = atoi(obj.order)
            end
        end
    end
end

function NewUserActivityMainController.initAvailableCtrlTbl()
    local BlockFuncController = require("game.controller.BlockFuncController").getInstance()
    local function callBack(data)
        local ctrl = data.last_inst
        if not ctrl then
            ctrl = data.sigleton and require(data.file).getInstance() or require(data.file).new()
            data.last_inst = ctrl
        end
    end

    local function finishCallBack()
        NewUserActivityMainController.hasInitCtr = true
        CCSafeNotificationCenter:postNotification("integrate_cell_refresh_tip_count_in_main_view") 
    end

    BlockFuncController:addBlockFunc("NewUserActivityMainController.initAvailableCtrl", callBack, {tblData = objController, finishFunc = finishCallBack})
end

function NewUserActivityMainController.getAvailableCtrlTbl( )
    if not NewUserActivityMainController.hasLoadLocalOrder then 
        NewUserActivityMainController.hasLoadLocalOrder = true
        NewUserActivityMainController.loadLocalOrder()
    end

    NewUserActivityMainController.sorControllerst()
    local ctrlTbl = {}
    for i, ctrlPath in pairs(objController) do
        local ctrl = ctrlPath.last_inst
        if not ctrl then
            ctrl = ctrlPath.sigleton and require(ctrlPath.file).getInstance() or require(ctrlPath.file).new()
            ctrlPath.last_inst = ctrl
        end
        if ctrl.checkOpen and ctrl:checkOpen() then
            if FunOpenController:isShow(ctrlPath.key) then
                local num = #ctrlTbl + 1
                local tipCountNum = ctrl.getTipsCount and ctrl:getTipsCount() 
                tipCountNum = tonumber(tipCountNum) or 0
                ctrlTbl[num] = {
                    ctrl = ctrl,
                    beSelect = false, 
                    index = num, 
                    key = ctrlPath.key, 
                    guideKey = ctrlPath.guideKey, 
                    tipsCount = tipCountNum > 0 and 1 or 0, 
                    unlock = FunOpenController:isUnlock(ctrlPath.key) and 1 or 0
                }
            end
        end
    end

    table.sort(ctrlTbl, function(a, b)
        local unlock1 = a.unlock
        local unlock2 = b.unlock
        if unlock1 ~= unlock2 then
            return unlock1 > unlock2
        else
            local count1 = a.tipsCount
            local count2 = b.tipsCount
            if count1 ~= count2 then
                return count1 > count2
            else
                return a.index < b.index
            end
        end
    end)
    
    for k, v in ipairs(ctrlTbl) do
        v.index = k
    end
    return ctrlTbl
end

function NewUserActivityMainController.getAllCtrlers()
    NewUserActivityMainController.sorControllerst()
    return objController
end

function NewUserActivityMainController.setCellCurrentTipCount(idx, tipCount)
    tipCountTbl[idx] = tipCount
end

function NewUserActivityMainController.hasTipCount()
    for k,v in pairs(tipCountTbl) do 
        if v ~= nil and v > 0 then 
            return true
        end
    end
    return false
end

-- 处理C++调用
function NewUserActivityMainController:fireEventRef( key, dict )
    if key == "totalTipCount" then
        local _count = 0
        if NewUserActivityMainController.hasInitCtr == true then
            for k,v in pairs(self.getAvailableCtrlTbl() or {}) do 
                if v.ctrl and FunOpenController:isUnlock(v.key) then 
                    local cnt = atoi(v.ctrl:getTipsCount())
                    if cnt then
                        _count = _count + cnt
                    end
                end
            end
        else
            NewUserActivityMainController.initAvailableCtrlTbl()
        end
        dict:setObject(CCString:create(tostring(_count)), "count")
    end
end

return NewUserActivityMainController
