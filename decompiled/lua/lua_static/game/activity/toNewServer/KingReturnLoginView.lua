
local KingReturnLoginView = class("KingReturnLoginView", cc.Layer)

local exchangeData = {}

local GetGroupExchangeDataCmd = class("GetGroupExchangeDataCmd", LuaCommandBase)
function GetGroupExchangeDataCmd.create(show_type)
    local ret = GetGroupExchangeDataCmd.new()
    ret:initWithName("exchange.info.showtype")
    ret:putParam("showType", CCString:create(tostring(show_type)))
    return ret
end

function GetGroupExchangeDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    for _, data in pairs(tbl.exchange) do 
        LiBaoController.getInstance():itemDefaultValue(data)
        exchangeData[data.id] = data 
    end
    dump(exchangeData, "exchangeData")

    CCSafeNotificationCenter:postNotification("KingReturnLoginView:exchangeDataBack")
    return true
end

function KingReturnLoginView:create (viewSize)
    local view = KingReturnLoginView.new()
    Drequire("game.activity.toNewServer.KingReturnLoginView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnLoginView:ctor ()
	MyPrint('KingReturnLoginView:ctor')
	self.ctl = ToNewServerController.getInstance().loginCtl
	ToNewServerController.getInstance():getOfflineData()
end

function KingReturnLoginView:initView(viewSize)
    if #exchangeData == 0 then
        local cmd = GetGroupExchangeDataCmd.create(232)
        cmd:send()
    end
    -- dump(exchangeData, "exchangeData")
    self.exchangeDataReady = (#exchangeData > 0)
    self.offlineDataReady = false
    self.viewSize = viewSize

    return true
end

function KingReturnLoginView:exchangeDataBack()
    self.exchangeDataReady = true
    if self.offlineDataReady then self:setGiftData() end
end

function KingReturnLoginView:onEnter ()
    registerScriptObserver(self, self.exchangeDataBack, 'KingReturnLoginView:exchangeDataBack')
    registerScriptObserver(self, self.initData, 'kingReturnOfflineData')
end

function KingReturnLoginView:onExit ()
    unregisterScriptObserver(self, 'KingReturnLoginView:exchangeDataBack')
    unregisterScriptObserver(self, 'kingReturnOfflineData')
end

function KingReturnLoginView:pushUpdateTipCountMsg ()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnLogin"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function KingReturnLoginView:initData(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "KingReturnLevelView:initData~~")
    self.offlineDataReady = true
    self.offlineDays = tbl.offlineDays
    -- self.rewardId = tbl.rewardId

    self.showSmallExchangeId = tbl.showSmallExchangeId
    self.backSmallExchangeId = tbl.backSmallExchangeId
    
    self.showExchangeId = tbl.showExchangeId
    self.backExchangeId = tbl.backExchangeId
    -- self.alreadyReward = (tbl.alreadyReward == "1")
    -- if self.rewardId then GlobalData:call("checkAndRequestRewardData", self.rewardId) end

    self.ctl.tipsNum = 0

    if self.backSmallExchangeId == "" then self.ctl.tipsNum = self.ctl.tipsNum + 1 end
    if self.backExchangeId == "" then self.ctl.tipsNum = self.ctl.tipsNum + 1 end

    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    
    -- local loginData = {}
    -- loginData.rewardType = 1
    -- loginData.rewardId = self.rewardId
    -- loginData.hasGet = self.alreadyReward
    -- loginData.mainTitle = "4250149"
    -- loginData.desc = getLang("4250150", self.offlineDays)
    -- table.insert(self.showData, loginData)
    self:setGiftData()
end


function KingReturnLoginView:setGiftData()
    self.showData = {}
    
    local showSmallExchangeId = self.backSmallExchangeId ~= "" and self.backSmallExchangeId or self.showSmallExchangeId
    if self.exchangeDataReady and exchangeData[showSmallExchangeId] then
        local giftData = exchangeData[showSmallExchangeId]
        giftData.rewardType = 2
        giftData.exchangeId = showSmallExchangeId
        giftData.hasGet = (self.backSmallExchangeId ~= "")
        giftData.mainTitle = "176210"
        giftData.desc = getLang("176211", self.offlineDays)
        table.insert(self.showData, giftData)
    end


    local showExchangeId = self.backExchangeId ~= "" and self.backExchangeId or self.showExchangeId
    if self.exchangeDataReady and exchangeData[showExchangeId] then
        local giftData = exchangeData[showExchangeId]
        giftData.rewardType = 2
        giftData.exchangeId = showExchangeId
        giftData.hasGet = (self.backExchangeId ~= "")
        giftData.mainTitle = "4250151"
        giftData.desc = getLang("4250153")
        table.insert(self.showData, giftData)
    end

    -- dump(self.showData, "self.showData")
    self.ui:setTableViewDataSource("m_listTableView", self.showData)
    if self.viewSize.height >= 900 then self.ui.m_listTableView:setTouchEnabled(false) end
end

return KingReturnLoginView

