-- 十一周年新兵种控制类
local Anniversary11NewArmyCtl = class("Anniversary11NewArmyCtl")
MSG_UPDATE_ANNI11_TIP_COUNT_A = "anniversary11_update_tip_count_a"
MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A = "anniversary11_update_tip_count_main_a"

local _instance = nil
function Anniversary11NewArmyCtl.getInstance()
    if not _instance then
        _instance = Anniversary11NewArmyCtl.new()
    end
    return _instance
end

local tipCountTbl = {}--红点
local objController = {
    { file = "game.anniversary11.PlotCheckin.PlotCheckinController", order=3,activityId="57727",key="57727"},
    { file = "game.anniversary11.StageTaskNA.StageTaskNAController", order=2,activityId="57729",key="57729",singleton=true},
    { file = "game.anniversary11.FestivalLiBaoNA.FestivalLiBaoNAController", order=1,activityId="57733",key="57733",singleton=true},
    { file = "game.anniversary11.BP.Anniversary11BPNACtl", order=6,activityId="57737",key="57737",singleton=true},
    { file = "game.anniversary11.CurrentTaskNA.CurrentTaskNAController", order=5,activityId="57739",key="57739",singleton=true},
    { file = "game.anniversary11.DropTask.AnniDropTaskNAController", order=8,activityId="57741",key="57741",singleton=true},
    { file = "game.anniversary11.ArmsDrill.ArmsDrillController", order=1,activityId="57735",key="57735",singleton=true},
    { file = "game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreController", order=1,activityId="57743",key="57743",singleton=true},
    { file = "game.anniversary11.FestivalSignIn.FestivalSignInController", order=1,activityId="57731",key="57731",singleton=true},

    { file = "game.anniversary11.StageTask.StageTaskController", order=2,activityId="57730",key="57730",singleton=true},
    { file = "game.anniversary11.FestivalLiBao.FestivalLiBaoController", order=1,activityId="57734",key="57734",singleton=true},
    { file = "game.anniversary11.BP.Anniversary11BPCtl", order=6,activityId="57738",key="57738",singleton=true},
    { file = "game.anniversary11.CurrentTask.CurrentTaskController", order=5,activityId="57740",key="57740",singleton=true},
    { file = "game.anniversary11.DropTask.AnniDropTaskController", order=8,activityId="57742",key="57742",singleton=true},
    { file = "game.anniversary12.Anniversary12Controller", order=8,activityId="57776",key="57776",singleton=true},
    { file = "game.anniversary12.bp.Anniversary12BPCtl", order=8,activityId="57775",key="57775",singleton=true},
    { file = "game.anniversary11.DragonFire.DragonFireController", order=1,activityId="57777",key="57777",singleton=true}, --龙焰启礼
}

function Anniversary11NewArmyCtl:ctor()
    self.activityId = "57725"
end

function Anniversary11NewArmyCtl:getActId()
    return self.activityId
end

function Anniversary11NewArmyCtl:getActName()
    local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "name"))
    return name
end

-- 入口处红点提示
function Anniversary11NewArmyCtl:getIconRedVisible()
    local count = self:getTotalTipCount()
    return count > 0
end

function Anniversary11NewArmyCtl:checkIcon()
    if self:isOpen() then
       self:tryCreateIcon()
    end
end

function Anniversary11NewArmyCtl:isOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_main_a") then 
        return 
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    return open
end

function Anniversary11NewArmyCtl:getIconConfig()
   return { iconName = "game.anniversary11.Anniversary11NewArmyIcon", iconType = 6, order = 2 }
end

function Anniversary11NewArmyCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function Anniversary11NewArmyCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function Anniversary11NewArmyCtl:showPopView()
    if not self:isOpen() then
       LuaController:flyHint("", "", getLang("52512583")) 
       return
    end
    if DynamicResourceController2:call("checkDynamicResource", "Anniversary11NA_face") == false then 
        LuaController:flyHint("", "", getLang("E100091")) 
        return
    end
    
    local view = Drequire("game.anniversary11.Anniversary11NewArmyMainView"):create()
    PopupViewController:addPopupInView(view)
    LogController:postEventLog("BI_ANNIVERSARY_OPEN",{actId = self.activityId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
end

function Anniversary11NewArmyCtl:loadLocalOrder()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("festival_2025new")
    if not table.isNilOrEmpty( xmlData ) then
        local cfg = {}
        local showList = {}
        for i, v in pairs(xmlData) do
            if v.theme_aid == self.activityId then
                cfg[v.sub_aid] = v
            end
        end

        for k,v in pairs(objController) do
            local obj = cfg[v.activityId]
            if obj then
                v.order = atoi(obj.order)
                table.insert(showList, v)
            end
        end
        objController = showList
    end

    table.sort(objController, function( a,b )
        return a.order < b.order
    end)
end

function Anniversary11NewArmyCtl:initAvailableCtrlTbl()
    local BlockFuncController = require("game.controller.BlockFuncController").getInstance()
    local function callBack(data)
        local ctrl = data.last_inst
        if not ctrl then
            ctrl = data.singleton and require(data.file).getInstance() or require(data.file).new()
            data.last_inst = ctrl
        end
    end

    local function finishCallBack()
        self.hasInitCtr = true
        CCSafeNotificationCenter:postNotification(MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end

    BlockFuncController:addBlockFunc("initAvailableCtrl", callBack, {tblData = objController, finishFunc = finishCallBack})
end

function Anniversary11NewArmyCtl:getAvailableCtrlTbl( )
    if not self.hasLoadLocalOrder then 
        self.hasLoadLocalOrder = true
        self:loadLocalOrder()
    end

    local ctrlTbl = {}
    for i, ctrlPath in pairs(objController) do
        local ctrl = ctrlPath.last_inst
        if not ctrl then
            ctrl = ctrlPath.singleton and require(ctrlPath.file).getInstance() or require(ctrlPath.file).new()
            ctrlPath.last_inst = ctrl
        end
        if ctrl.checkOpen and ctrl:checkOpen() then
            if FunOpenController:isShow(ctrlPath.key) then
                local num = #ctrlTbl + 1
                local tipCountNum = ctrl.getTipsCount and ctrl:getTipsCount() 
                tipCountNum = tonumber(tipCountNum) or 0
                ctrlTbl[num] = {
                    ctrl = ctrl, beSelect = false, index = num, activityId = ctrlPath.activityId, key = ctrlPath.key, guideKey = ctrlPath.guideKey
                    , tipsCount = tipCountNum > 0 and 1 or 0
                    , unlock = FunOpenController:isUnlock(ctrlPath.key) and 1 or 0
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
        v.countMax = #ctrlTbl
    end
    return ctrlTbl
end

function Anniversary11NewArmyCtl:setCellCurrentTipCount(idx, tipCount)
    tipCountTbl[idx]=tipCount
end

function Anniversary11NewArmyCtl:getTotalTipCount()
	local _count = 0
    if self.hasInitCtr then
        for k,v in pairs(self:getAvailableCtrlTbl() or {}) do 
            if v.ctrl and FunOpenController:isUnlock(v.key) then 
                local cnt = atoi(v.ctrl:getTipsCount())
                if cnt then
                    _count = _count + cnt
                end
            end
        end
    else
        self:initAvailableCtrlTbl()
    end
    return _count
end

function Anniversary11NewArmyCtl:purge()
    for k, v in pairs(objController) do
        v.last_inst = nil
    end
    self.hasInitCtr = false
    _instance = nil
end

return Anniversary11NewArmyCtl
