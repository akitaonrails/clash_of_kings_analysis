-- 新怀旧首充57759控制类
local FirstRechargeCtl = class("FirstRechargeCtl")
local _instance = nil
function FirstRechargeCtl.getInstance()
    if not _instance then
        _instance = FirstRechargeCtl.new()
    end
    return _instance
end

function FirstRechargeCtl:ctor()
    self.activityId = "57759"

    --监听消息
    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
end

function FirstRechargeCtl:getActId()
    return self.activityId
end

-- 入口处红点提示
function FirstRechargeCtl:getIconRedVisible()
    local count = self:getTipsCount()
    return count > 0
end

function FirstRechargeCtl:checkIcon()
    if self:checkOpen() then
       self:tryCreateIcon()
    end
end

function FirstRechargeCtl:getIconConfig()
   return { iconName = "game.WelfareIntegrate.firstRecharge.FirstRechargeIcon", iconType = 6, order = 2 }
end

function FirstRechargeCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function FirstRechargeCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

-- 必须实现的函数，按钮显示
function FirstRechargeCtl:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("green_server_first_pay") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    if not self.isRequest then
        self.isRequest = true
        self:reqData()
    end
    local castle_level = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "castle_level")
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < atoi(castle_level) then
        return false
    end
    local isShow = not self:checkIsActEnd()
    open = open and isShow
    return open
end

function FirstRechargeCtl:checkIsActEnd()
    if not self.m_state then
        return true
    end
    if self.m_rewardedTime ~= 0 and self.m_state == "3" then
        local now = LuaController:call("getWorldTime")
        local rewardedTime = self.m_rewardedTime/1000 or 0
        local rewardedEndTime = GlobalData:call("changeTime", rewardedTime)
        if now >= rewardedEndTime then
            return true
        end
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FirstRechargeCtl:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function FirstRechargeCtl:createView(viewSize, fromType)
    local view = Drequire("game.WelfareIntegrate.firstRecharge.FirstRechargeNode"):create(self.activityId, viewSize, fromType)
    return view
end

-- 必须实现的函数：名字
function FirstRechargeCtl:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function FirstRechargeCtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "FirstRecharge_face")
    local icon = "icon_firstRecharge1.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function FirstRechargeCtl:getFirstRedKey()
    local key = string.format("FIRST_ENTER_%s_%s", self.activityId, PlayerInfoController:getUid())
    return key
end
 
function FirstRechargeCtl:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    local count = 0
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(self:getFirstRedKey(), true)
    if isFirst or self.m_state == "1" then
       count = 1
    end
    return count
end

function FirstRechargeCtl:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("FirstRechargeCtl"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:postNotification(MSG_UPDATE_TIP_COUNT_MAIN)
    CCSafeNotificationCenter:postNotification("MSG_FIRSTRECHARGE_REDPT")
end

function FirstRechargeCtl:showPopView()
    if not self:checkOpen() then
        LuaController:flyHint("", "", getLang("52512583")) 
        return
    end
    if DynamicResourceController2:call("checkDynamicResource", "FirstRecharge_face") == false then 
        LuaController:flyHint("", "", getLang("E100091")) 
        return
    end
    local view = Drequire("game.WelfareIntegrate.firstRecharge.FirstRechargeView"):create(self.activityId, viewSize)
    PopupViewController:addPopupInView(view)
    -- LogController:postEventLog("FirstRechargeView",{actId = self.activityId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
end

function FirstRechargeCtl:parseData(tbl, flag)
    self.m_payTimes = tonumber(tbl.payTimes) or 0
    self.m_reward2Time = tbl.reward2Time and tonumber(tbl.reward2Time) or 0
    self.m_rewardedTime = tbl.rewardedTime and tonumber(tbl.rewardedTime) or 0
    if tbl.state then
        self.m_state = tbl.state
    end
    if tbl.showEndTime then
        self.m_showEndTime = tonumber(tbl.showEndTime)
    end

    local str = flag and "MSG_FIRSTRECHARGE_DATATIP" or "MSG_FIRSTRECHARGE_DATA"
    CCSafeNotificationCenter:postNotification(str)
    self:pushUpdateTipCountMsg()
end

function FirstRechargeCtl:reqData()
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('greenServerFirstPay.data', params, nil, function ( tbl )
        self:parseData(tbl)
    end)
end

-- 领取奖励
function FirstRechargeCtl:reqGetReward()
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('greenServerFirstPay.reward', params, nil, function ( tbl )
        self:parseData(tbl, tbl.state == "2")
        local total = {}
        local function merge(rewardArray)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    table.insert(total, rwd)
                end
            end
        end
        merge(tbl.rewardArray1)
        merge(tbl.rewardArray2)
        if table.getn(total) > 0 then createTableFlyReward(total) end
        CCSafeNotificationCenter:postNotification("MSG_FIRSTRECHARGE_REWARDGETED")
    end)
end

function FirstRechargeCtl:onPaymentBack()
    if not self:checkOpen() then
        return
    end
    self:reqData()
end

function FirstRechargeCtl:purge()
    unregisterScriptObserver(self, "MSG_FIRSTRECHARGE_DATA")
    self.isRequest = false
    _instance = nil
end

return FirstRechargeCtl