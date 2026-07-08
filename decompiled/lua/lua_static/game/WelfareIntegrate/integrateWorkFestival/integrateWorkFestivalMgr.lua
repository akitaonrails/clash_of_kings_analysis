-- @Author: tangwen
-- @Desc:   劳动标兵管理类
-- @Note:   None
local integrateWorkFestivalMgr = class("integrateWorkFestivalMgr")

local _instance = nil
function integrateWorkFestivalMgr.getInstance()
    if _instance == nil then
        _instance = integrateWorkFestivalMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function integrateWorkFestivalMgr:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "worker_fes_face")
    self:reset()

    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
end

function integrateWorkFestivalMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_hadUnsetFirst = nil
end

function integrateWorkFestivalMgr:purge(  )
    self:reset()
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateWorkFestivalMgr:checkOpen()
    return self:isOpen() and (not isCrossServerNow()) and ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
end

function integrateWorkFestivalMgr:getActEndTime(  )
    local flag = self:checkOpen()
    if flag then
        local et = ActivityController.getInstance():getActRangeTime(self:getActId())
        return et
    end
end

function integrateWorkFestivalMgr:getLocalKey(  )
    return "weekreturnkey"
end

function integrateWorkFestivalMgr:hasFirstOpenFlag(  )
    local t_key = self:getLocalKey()
    local sv = utils.accessLocal(t_key,nil,'')
    if not string.isNilOrEmpty(sv) then
        local svn = tonumber(sv)
        local timeNow = utils.timeNow()
        return svn < timeNow
    end
    return true
end

function integrateWorkFestivalMgr:unsetFirstFlag(  )
end

function integrateWorkFestivalMgr:tryUpdateTipCount(  )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateWeekReturn"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateWorkFestivalMgr:getActId(  )
    return "57538"
end

function integrateWorkFestivalMgr:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("labor_model")
    return self.m_openFlag
end

function integrateWorkFestivalMgr:sortTask( tbl )
    if not tbl or table.isNilOrEmpty(tbl.taskList) then
        return
    end

    table.sort(tbl.taskList,function(f,s)
        local f_comp = f.cur == f.goal
        local s_comp = s.cur == s.goal
        local id_comp = tonumber(f.taskId) < tonumber(s.taskId)
        if f_comp == s_comp then
            return id_comp
        else
            return s_comp
        end
    end)
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateWorkFestivalMgr:getTipsCount()
    if not self:checkOpen() then
        return 0
    end
    if self.m_curData then
        return self:canReward(self.m_curData) and 1 or 0
    else
        utils.requestServer('laborModel.data',nil,nil,function ( tbl )
            self:sortTask(tbl)
            self.m_curData = tbl
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
        end)
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateWorkFestivalMgr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalView"):create(nil,viewSize)

    self:requestInfo()

    return view
end

-- 必须实现的函数
function integrateWorkFestivalMgr:getObjName()
    return getLang("9800411")
end

-- 必须实现的函数
function integrateWorkFestivalMgr:getObjIcon()
    local spr = utils.getSafeSprite( 'workfes_02.png', 'Ativity_iconLogo_12.png' )
    return spr
end

function integrateWorkFestivalMgr:getInfoEvent(  )
    local infoEvent = self.m_infoEvent
    if not infoEvent then
        infoEvent = utils.getEventClass():create()
        self.m_infoEvent = infoEvent
    end
    return infoEvent
end

function integrateWorkFestivalMgr:getBuyEvent(  )
    local buyEvent = self.m_buyEvent
    if not buyEvent then
        buyEvent = utils.getEventClass():create()
        self.m_buyEvent = buyEvent
    end
    return buyEvent
end

function integrateWorkFestivalMgr:getRewardEvent(  )
    local rwdEvent = self.m_rwdEvent
    if not rwdEvent then
        rwdEvent = utils.getEventClass():create()
        self.m_rwdEvent = rwdEvent
    end
    return rwdEvent
end

function integrateWorkFestivalMgr:requestReward( lvl )
    utils.requestServer('laborModel.reward',{{"lv",CCInteger:create(lvl)}},nil,function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardList) then
            createTableFlyReward(tbl.rewardList)
        end
        self.m_curData.rewardLv = tbl.nextLv
        self:getRewardEvent():emit(tbl)
        self:tryUpdateTipCount()
    end,true)
end

function integrateWorkFestivalMgr:requestInfo(  )
    local actInfo,shopInfo
    local function fn(  )
        if actInfo and shopInfo then
            actInfo.mall_data = shopInfo
            self.m_curData = actInfo
            self:getInfoEvent():emit(self.m_curData)
        end
    end

    utils.requestServer('laborModel.data',nil,nil,function ( tbl )
        self:sortTask(tbl)
        actInfo = tbl
        fn()
    end,true)


    self:getShopMgrIns():requestMallDataInfo(function ( tbl )
        shopInfo = tbl
        fn()
    end)
end

function integrateWorkFestivalMgr:tryCleanEntry()
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function integrateWorkFestivalMgr:onPaymentBack(  )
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

function integrateWorkFestivalMgr:canReward( data )
    if table.isNilOrEmpty(data) then
        return false
    end

    if not data.lv or not data.rewardLv then
        return false
    end

    return data.rewardLv ~= '-1' and (tonumber(data.rewardLv) < tonumber(data.lv) or data.curPro == data.maxPro)
end

function integrateWorkFestivalMgr:getLocalData( in_id )
	local localData = self.m_localData
	if not localData then
	    localData = CCCommonUtilsForLua:getGroupByKey("labor_model_task")
	    self.m_localData = localData
	end
	if in_id then
		return localData[in_id]
	else
		return localData
	end
end

function integrateWorkFestivalMgr:getShopMgrIns(  )
    local shopIns = self.m_shopIns
    if not shopIns then
        shopIns = require('game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalShopMgr').getInstance()
        self.m_shopIns = shopIns
    end
    return shopIns
end

function integrateWorkFestivalMgr:buyShopItem(itemId)
    self:getShopMgrIns():buyShopItem(itemId,function ( tbl )
        if not table.isNilOrEmpty(tbl.reward) then
            createTableFlyReward(tbl.reward)
        end

        if table.isNilOrEmpty(tbl and tbl.changeList) then
            return
        end

        if table.isNilOrEmpty(self.m_curData and self.m_curData.mall_data) then
            return
        end

        for _,v in ipairs(tbl.changeList) do
            local tg = v.id
            for _,v1 in ipairs(self.m_curData.mall_data.goods) do
                if v1.id == tg then
                    v1.canBuy = v.canBuy
                    v1.remain = v.remain
                end
            end
        end

        if not table.isNilOrEmpty( tbl.buyTimes ) then
            for k,v in pairs(tbl.buyTimes) do
                self.m_curData.mall_data.buyTimes[k] = v
            end
        end

        self:getBuyEvent():emit()
    end)
end

function integrateWorkFestivalMgr:pushAddScore( tbl )
    if table.isNilOrEmpty(tbl) or not tbl.score then
        return
    end
    if self.m_curData then
        self.m_curData.curPro = tbl.score
        self.m_curData.rewardLv = tbl.rewardLv
        self.m_curData.lv = tbl.lv

        if self:canReward(self.m_curData) then
            self:tryUpdateTipCount()
        end
    end

    LuaController:flyHint("workfes_02.png", getLang("9800411"), getLang("9800416",tbl.score), -300)
end

function integrateWorkFestivalMgr:tryUpdateTipCount(  )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateWorkFestival"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateWorkFestivalMgr:isMaxPro(  )
    return self.m_curData and self.m_curData.curPro == self.m_curData.maxPro
end

return integrateWorkFestivalMgr

