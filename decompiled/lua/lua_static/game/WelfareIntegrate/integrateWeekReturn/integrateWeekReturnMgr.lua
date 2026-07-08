-- @Author: tangwen
-- @Desc:   每周回馈管理类
-- @Note:   None
local integrateWeekReturnMgr = class("integrateWeekReturnMgr")

local _instance = nil
function integrateWeekReturnMgr.getInstance()
    if _instance == nil then
        _instance = integrateWeekReturnMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function integrateWeekReturnMgr:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "WeekReturn_face")
    self:reset()

    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
end

function integrateWeekReturnMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_hadUnsetFirst = nil
end

function integrateWeekReturnMgr:purge(  )
    self:reset()
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateWeekReturnMgr:checkOpen()
    if self:isOpen() and (not isCrossServerNow()) and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then
        local valid = utils.areConditionsValid("castlelvl;6")
        return valid
    end
end

function integrateWeekReturnMgr:getActEndTime(  )
    local flag = self:checkOpen()
    if flag then
        local et = ActivityController.getInstance():getActRangeTime(self:getActId())
        return et
    end
end

function integrateWeekReturnMgr:getLocalKey(  )
    return "weekreturnkey"
end

function integrateWeekReturnMgr:hasFirstOpenFlag(  )
    local t_key = self:getLocalKey()
    local sv = utils.accessLocal(t_key,nil,'')
    if not string.isNilOrEmpty(sv) then
        local svn = tonumber(sv)
        local timeNow = utils.timeNow()
        return svn < timeNow
    end
    return true
end

function integrateWeekReturnMgr:unsetFirstFlag(  )
    local t_key = self:getLocalKey()
    local et = self:getActEndTime()
    if et and not self.m_hadUnsetFirst then
        self.m_hadUnsetFirst = true
        utils.accessLocal(t_key,tostring(et))
        self:tryUpdateTipCount()
    end
end

function integrateWeekReturnMgr:tryUpdateTipCount(  )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateWeekReturn"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateWeekReturnMgr:getActId(  )
    return "57529"
end

function integrateWeekReturnMgr:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("weekly_purchase")
    return self.m_openFlag
end

function integrateWeekReturnMgr:findOutRewardNum( taskArray )
    if self:hasFirstOpenFlag() then
        return 1
    end

    taskArray = taskArray or (self.m_curData and self.m_curData.taskArray)
    if table.isNilOrEmpty(taskArray) then
        return 0
    end

    local can_rewards = table.findAll(taskArray,function ( cur )
        return cur.rewarded == '0' and (tonumber(cur.targetNum) <= tonumber(cur.process))
    end)
    return #can_rewards
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateWeekReturnMgr:getTipsCount()
    if self.m_curData then
        return self:findOutRewardNum(self.m_curData.taskArray)
    else
        utils.requestServer('weeklypurchase.data',nil,nil,function ( tbl )
            self.m_curData = tbl
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
        end)
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateWeekReturnMgr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.integrateWeekReturn.integrateWeekReturnView"):create(nil,viewSize)

    self:requestInfo()

    return view
end

-- 必须实现的函数
function integrateWeekReturnMgr:getObjName()
    return getLang("9461366")
end

-- 必须实现的函数
function integrateWeekReturnMgr:getObjIcon()
    local pic = "weekr_02.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

function integrateWeekReturnMgr:getInfoEvent(  )
    local infoEvent = self.m_infoEvent
    if not infoEvent then
        infoEvent = utils.getEventClass():create()
        self.m_infoEvent = infoEvent
    end
    return infoEvent
end

function integrateWeekReturnMgr:requestInfo(  )
    utils.requestServer('weeklypurchase.data',nil,nil,function ( tbl )
        self.m_curData = tbl
        if not table.isNilOrEmpty(tbl.taskArray) then
            table.sort(tbl.taskArray,function ( f,s )
                return tonumber(f.taskId) < tonumber(s.taskId)
            end)
        end
        self:getInfoEvent():emit(tbl)
    end,true)
end

function integrateWeekReturnMgr:tryCleanEntry()
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function integrateWeekReturnMgr:onPaymentBack(  )
    if not self:checkOpen() then
        return
    end
    self:tryCleanEntry()
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
        self:tryCleanEntry()
        self.m_curData = nil
        self:getTipsCount()
    end, 0.5, false)
end

return integrateWeekReturnMgr

