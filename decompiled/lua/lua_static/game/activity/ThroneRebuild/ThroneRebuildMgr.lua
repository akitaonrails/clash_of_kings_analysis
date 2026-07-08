-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local ThroneRebuildMgr = class("ThroneRebuildMgr",superClass)

local _instance = nil
function ThroneRebuildMgr.getInstance()
    if _instance == nil then
        _instance = ThroneRebuildMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ThroneRebuildMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_donateItems = {}
    self.m_initIcon = nil
end

function ThroneRebuildMgr:ctor()
    superClass.ctor(self,"57683","ThroneRebuild_face","kingdom_rebuild")
end

-- 处理C++调用
function ThroneRebuildMgr:fireEventRef( key, dict)
    if key == "checkOpen" then
        local isStartAndOpen = self:checkOpen()
        dict:setObject(CCBool:create(isStartAndOpen), "isStartAndOpen")
    elseif key == "openView" then
        self:showView()
    elseif key == "isDonateStart" then
        local isDonateStart = self:isDonateStart()
        dict:setObject(CCBool:create(isDonateStart), "isDonateStart")
    elseif key == "getThroneUI" then
        local ui = Drequire("game.activity.ThroneRebuild.ThroneRebuildUI"):create()
        dict:setObject(ui, "node")
    end
end

function ThroneRebuildMgr:checkOpen()
    if not self:isOpen() or isCrossServerNow() or not self:isResReady() then
        return false
    end
    return ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
    -- return true
end

function ThroneRebuildMgr:isDonateStart()
    if not self:checkOpen() then
        return false
    end
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    local donateStartTime = atoi(self.m_curData.donateStartTime) / 1000
    local curTime = getTimeStamp()
    return donateStartTime <= curTime
end

function ThroneRebuildMgr:isDonateEnd()
    if not self:checkOpen() then
        return false
    end
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    local donateEndTime = atoi(self.m_curData.donateEndTime) / 1000
    local curTime = getTimeStamp()
    return donateEndTime <= curTime, donateEndTime - curTime
    -- return true
end

function ThroneRebuildMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function ThroneRebuildMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function ThroneRebuildMgr:tryReqData()
    if not self:checkOpen() then
        return
    end
    self:reqData()
end

function ThroneRebuildMgr:reqData( )
    utils.requestServer("kingdom_rebuild.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        if not self.m_initIcon then
            self.m_initIcon = true
            self:tryCreateIcon()
        end
        self:getEvent('refreshViewEvent'):emit()
    end)
end

--捐献界面
function ThroneRebuildMgr:reqDonateInfo()
    utils.requestServer( 'kingdom_rebuild.getDonateView', nil, nil, function ( tbl )
        self.m_donateItems = {}
        if tbl.itemArray then
            for i,v in ipairs(tbl.itemArray) do
                local item = {itemId = v.itemId,num = tonumber(v.perNum),score = tonumber(v.score)}
                table.insert( self.m_donateItems,item)
            end
        end
        self:getEvent('refreshDonateViewEvent'):emit(tbl)
    end ,nil)
end

function ThroneRebuildMgr:getDonateItems()
    return self.m_donateItems or {}
end

--捐献
function ThroneRebuildMgr:reqDonate(itemId,itemNum)
    utils.requestServer( 'kingdom_rebuild.donate', 
    {{"itemId",CCString:create(itemId)},
    {"itemNum",CCInteger:create(itemNum)}}, nil, function ( tbl )
        if tbl.score then
            self.m_curData.score = tonumber(tbl.score)
        end
        if tbl.kingScore then
            self.m_curData.kingScore = tonumber(tbl.kingScore)
        end
        LuaController:flyHint("", "", getLang("164116")) 
        local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
        if info then
            local num = math.max(info:call("getCNT") - itemNum,0)
            info:call("setCNT",num)
        end
        self:getEvent('refreshViewEvent'):emit()
        self:getEvent('refreshDonateViewEvent'):emit(tbl)
    end ,nil)
end

function ThroneRebuildMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function ThroneRebuildMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady() then
        local view = Drequire("game.activity.ThroneRebuild.ThroneRebuildView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function ThroneRebuildMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.score,function ( boxInfo )
        utils.requestServer("kingdom_rebuild.acceptboxreward",
        {{"boxIndex",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            if tbl.infoDic and tbl.infoDic.boxIndex then
                self.m_curData = self.m_curData or {}
                if string.isNilOrEmpty(self.m_curData.processBoxStr) then
                    self.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
                else
                    self.m_curData.processBoxStr = string.format("%s;%s",self.m_curData.processBoxStr,tbl.infoDic.boxIndex)
                end
            end
            createTableFlyReward(tbl.rewardArr)
        end)
    end,"index2Score","index2Reward","processBoxStr")
end

function ThroneRebuildMgr:getKingdomProgressData()
    if not self.m_curData then
        return
    end
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.kingScore,nil,"kingIndex2Score","kingIndex2Reward")
end

function ThroneRebuildMgr:getIconConfig()
    return {iconName = "game.activity.ThroneRebuild.ThroneRebuildIcon", iconType = 6, order = 2.15}
end

function ThroneRebuildMgr:tryCreateIcon()
    if not self:isDonateStart() then
        return
    end
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function ThroneRebuildMgr:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function ThroneRebuildMgr:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

return ThroneRebuildMgr
