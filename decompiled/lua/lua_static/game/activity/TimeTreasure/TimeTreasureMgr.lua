local TimeTreasureMgr = class("TimeTreasureMgr")

local GemIndex = utils.toNumberEnum({
    {"White",1},
    {"Green"},
    {"Blue"},
    {"Purple"},
    {"Orange"},
    {"Golden"}
})

local mergeKeys = {"energyValue","nowState","resetTime"}

local _instance = nil
function TimeTreasureMgr.getInstance()
    if _instance == nil then
        _instance = TimeTreasureMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function TimeTreasureMgr:ctor()
    self.m_onEnergyEvent =      utils.getEventClass():new()
    self.m_actId = "57445"
    self:reset()
end

function TimeTreasureMgr:getEnergyEvent(  )
    return self.m_onEnergyEvent
end

function TimeTreasureMgr:reset(  )
    self.m_curData = nil
end

function TimeTreasureMgr:purge()
    self:reset()

    if self.m_noticer then
        self.m_noticer:reset()
    end
end

function TimeTreasureMgr:requestInfo(  )
    utils.requestServer("timeandspace.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:adjustLibaoData(tbl)
        self:showMainView(self.m_curData)
    end)
end

function TimeTreasureMgr:adjustLibaoData( tbl )
    if not table.isNilOrEmpty(tbl.exchangeDataArray) then
        local libao_ins = LiBaoController.getInstance()
        local now_buytimes = require("game.LiBao.ModifyLibaoMgrV1").getInstance():accessNowBuyTimes()
        for _,v in ipairs(tbl.exchangeDataArray) do
            local origin_libao = libao_ins:getGoldExchangeItemById(v.exchangeId)
            if not table.isNilOrEmpty(origin_libao) then
                origin_libao.buyLimit = v.buyNumLimit
                origin_libao.nowBuyTimes = v.myBuyNum
                now_buytimes[v.exchangeId] = tonumber(v.myBuyNum)
            end
        end
    end
end

function TimeTreasureMgr:requestEnergy(  )
    utils.requestServer("timeandspace.lottery",nil,nil,function ( tbl )
        -- createTableFlyReward(tbl.rewardArray)
        for _,v in ipairs(mergeKeys) do
            if tbl[v] then
                self.m_curData[v] = tbl[v]
            end
        end
        self.m_onEnergyEvent:emit(self.m_curData,tbl.rewardArray)
    end)
end

function TimeTreasureMgr:requestReset(  )
    utils.requestServer("timeandspace.reset",nil,nil,function ( tbl )
        for _,v in ipairs(mergeKeys) do
            if tbl[v] then
                self.m_curData[v] = tbl[v]
            end
        end
        self.m_onEnergyEvent:emit(self.m_curData)
    end)
end

function TimeTreasureMgr:getResNoticer(  )
    local noticer = self.m_noticer
    if not noticer then
        noticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_noticer = noticer
    end
    return noticer
end

function TimeTreasureMgr:showMainView( data )
    if not isCrossServerNow() then
        local skinname = "TimeTTrAnima_face"
        if utils.isSpineResReady(skinname) and CCLoadSprite:call("loadDynamicResourceByName", "TimeTTr_face") then
            data = data or self.m_curData
            local view = Drequire("game.activity.TimeTreasure.TimeTreasureView"):create(data)
            PopupViewController:addPopupInView(view)
        else
            -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("5530050",50))
            self:getResNoticer():showNotice()
        end
    end
end

function TimeTreasureMgr:showRewardPreView(  )
    local view = Drequire("game.activity.TimeTreasure.TimeTreasurePreview"):create(data)
    PopupViewController:addPopupView(view)
end


function TimeTreasureMgr:getTicketId(  )
    return self.m_curData and 
    self.m_curData.timeAndSpaceTreasureArray and 
    tonumber(self.m_curData.timeAndSpaceTreasureArray[1].currId) or 36001624
end

function TimeTreasureMgr:getData(  )
    return self.m_curData
end

function TimeTreasureMgr:getBoxPng( gemIndex )
    gemIndex = gemIndex or GemIndex.White
    local activePng = BoxClass.m_activePng
    if not activePng then
        activePng = {
            [GemIndex.White] = "icon_ttr_box2.png",
            [GemIndex.Green] = "icon_ttr_box4.png",
            [GemIndex.Blue] = "icon_ttr_box5.png",
            [GemIndex.Purple] = "icon_ttr_box3.png",
            [GemIndex.Orange] = "icon_ttr_box1.png",
            [GemIndex.Golden] = "icon_ttr_box6.png",
        }
        BoxClass.m_activePng = activePng
    end
    return activePng[gemIndex]
end

function TimeTreasureMgr:getBoxName( gemIndex )
    gemIndex = gemIndex or GemIndex.White
    local boxName = BoxClass.m_boxName
    if not boxName then
        boxName = {
            [GemIndex.White]    = getLang("9461165"),
            [GemIndex.Green]    = getLang("9461166"),
            [GemIndex.Blue]     = getLang("9461167"),
            [GemIndex.Purple]   = getLang("9461168"),
            [GemIndex.Orange]   = getLang("9461169"),
            [GemIndex.Golden]   = getLang("9461170"),
        }
        BoxClass.m_boxName = boxName
    end
    return boxName[gemIndex]
end

function TimeTreasureMgr:getGemIndex(  )
    return GemIndex
end

function TimeTreasureMgr:showItemGetMethodView(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local viewIns = ItemGetMethodView:create(self:getTicketId())
    PopupViewController:call("addPopupView", viewIns)
    viewIns:handleEmpty(getLang("50000000"))
end

function TimeTreasureMgr:makeResReadyById( id )
    if string.isNilOrEmpty(id) or self.m_hadLoadedRes then
        return
    end
    local res = self.m_activityPage
    if not res then
        res = CCCommonUtilsForLua:getGroupByKey("activity_page")
        self.m_activityPage = res
    end
    local pageInfo = res[id]
    if not pageInfo then
        return
    end

    local actId = pageInfo.call_activity
    if not string.isNilOrEmpty(actId) and actId == self.m_actId then
        self.m_hadLoadedRes = true
        CCLoadSprite:call("loadDynamicResourceByName", "TimeTTr_face")
        return true
    end

end

return TimeTreasureMgr