-- @Author:fenghaibin 
-- @Date: 2022-12-15
-- @Description: 五龙送福活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local FiveDragonsBlessingMgr = class("FiveDragonsBlessingMgr",superClass)

local _instance = nil
function FiveDragonsBlessingMgr.getInstance()
    if _instance == nil then
        _instance = FiveDragonsBlessingMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function FiveDragonsBlessingMgr:purge()
    superClass.purge(self)
    self.m_taskData = nil
end

function FiveDragonsBlessingMgr:ctor()
    superClass.ctor(self,"57693","FiveDragonsBlessing_face","five_dragons_blessing_open")
end

function FiveDragonsBlessingMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function FiveDragonsBlessingMgr:reqData( )
    utils.requestServer("fdb.getData",nil,nil,function ( tbl )
        self.m_curData = tbl
        if self.rewardList then
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        else
            self:reqRewards()
        end
    end)
end

function FiveDragonsBlessingMgr:reqRewards()
    local rewardIdList = {}
    local rwdId = self.m_curData.configRewardId
    local rwd = GlobalData:call("getCachedRewardData", rwdId)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData ~= 0 then 
        local rewardList = self.rewardList or {}
        table.insertWithSort(rewardList,{id=v,data=rwdData},function ( f,s )
            return tonumber(f.id) < tonumber(s.id)
        end)
        self.rewardList = rewardList
    else
        table.insertUnique(rewardIdList,rwdId)
    end

    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function FiveDragonsBlessingMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function FiveDragonsBlessingMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        self.rewardList = self.rewardList or {}
        for _,v in pairs(data) do
            self.rewardList[v.id] = v
        end
    end
    self:getEvent('refreshViewEvent'):emit(self.m_curData)
end

function FiveDragonsBlessingMgr:getRewards( rwdId )
    return self.rewardList and self.rewardList[rwdId] or nil
end

function FiveDragonsBlessingMgr:reqReceiveRwd( )
    utils.requestServer("fdb.receive",nil,nil,function ( tbl )
        self.m_curData.receiveId = tbl.receiveId
        createTableFlyReward(tbl.rewards)
        self:getEvent('refreshViewEvent'):emit(tbl)
    end)
end

function FiveDragonsBlessingMgr:reqExchangeItem(reqStr)
    utils.requestServer("fdb.exchangeItem",{
        {'itemIds',CCString:create(reqStr)}
    },nil,function ( tbl )
        LuaController:flyHint("", "", getLang('80000054'))
        self:getEvent('refreshViewEvent'):emit(tbl)
    end)
end

function FiveDragonsBlessingMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function FiveDragonsBlessingMgr:showView(  )
    if not self:isOpen() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("168108"))
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.FiveDragonsBlessing.FiveDragonsBlessingView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function FiveDragonsBlessingMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function FiveDragonsBlessingMgr:getCurrId()
    local exchangeData = self:getCurDataMem('exchangeConfigs')
    return exchangeData and exchangeData[1] and exchangeData[1].rewardId or '36012201'
end

function FiveDragonsBlessingMgr:getTaskData()
    if not self.m_taskData then
        local taskData = luaXmlController:getGroupByKey('luaxml_five_dragons_task')
        self.m_taskData = {}
        for k,v in ipairs4ScatteredT(taskData) do
            table.insert(self.m_taskData,v)
        end
    end
    return self.m_taskData
end

return FiveDragonsBlessingMgr