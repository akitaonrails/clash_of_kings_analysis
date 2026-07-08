local OneRechargeView = class("OneRechargeView",
    function()
        return PopupBaseView:create()
    end
)
OneRechargeView.__index = OneRechargeView

--------------------------- 获取物品数据 Start ---------------------------
local singlePayCmdKey = "singlePay.info"
local ItemDataInfo = class("ItemDataInfo", LuaCommandBase)
function ItemDataInfo.create(callBack)
    dump("ItemDataInfo ~~~~~~~")
    local ret = ItemDataInfo.new()
    ret._callBack = callBack
    ret:initWithName(singlePayCmdKey)
    return ret
end

function ItemDataInfo:handleReceive(dict)
    dump("~ ItemDataInfo handleReceive")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "ItemDataInfo:handleReceive ")
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end
--------------------------- 获取物品数据 End ---------------------------
--------------------------- 获取物品数据 Start ---------------------------
local ItemGetRewardInfo = class("ItemGetRewardInfo", LuaCommandBase)
function ItemGetRewardInfo.create(productId, callBack)
    dump("ItemGetRewardInfo ~~~~~~~")
    local ret = ItemGetRewardInfo.new()
    ret._callBack = callBack
    ret:initWithName("singlePay.receive")
    ret:putParam("productId", CCString:create(productId))
    return ret
end

function ItemGetRewardInfo:handleReceive(dict)
    dump("~ ItemGetRewardInfo handleReceive")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "ItemGetRewardInfo:handleReceive ")
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end
--------------------------- 获取物品数据 End ---------------------------

function OneRechargeView:create(params)
    local view = OneRechargeView.new()

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.OneRecharge.OneRechargeView_ui"
    local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")
  --  Drequire("game.activity.OneRecharge.OneRechargeView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    end
end

function OneRechargeView:initView(params)
    -- dump(params, "OneRechargeView:initView params is: ")
    self.activityId = "57190"
    singlePayCmdKey = "singlePay.info"
    self.helpTipDailog = "9440132"
    if params then
        singlePayCmdKey = params.cmdName
        self.activityId = params.activityId
        self.helpTipDailog = params.helpTipDailog
    end
    if not self.helpTipDailog or self.helpTipDailog == "" then
        self.ui.m_helpButton:setVisible(true)
    end

    self:registerTouchFuncs()

    local clipSize = self.ui.m_picNode:getContentSize()
    self.m_clipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
    self.ui.m_picNode:addChild(self.m_clipNode)

    local desc_info = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "desc_info")
    self.ui.m_tipsLabel:setString(getLang(desc_info))
    local act = ActivityController:call("getActObj", self.activityId)
    -- 活动图
    if act then
        local sf = act:getAdFrame()
        if sf ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        spr:setPosition(cc.p(clipSize.width*0.5, clipSize.height*0.5))
        self.m_clipNode:addChild(spr)
    end

    utils.attachBackFrom(self,"57190")
    return true
end

function OneRechargeView:onEnter()
    local act = ActivityController:call("getActObj", self.activityId)
    if act then
        self.ui.m_titleTxt:setString(act:getProperty("name"))
    end
    UIComponent:call("showPopupView", 1)
    
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
    local function callBack(data)
        if self.getDataBack then
            self:getDataBack(data)
        end
    end

    local cmd = ItemDataInfo.create(callBack)
    cmd:send()
end

function OneRechargeView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function OneRechargeView:update(dt)
    local act = ActivityController:call("getActObj", self.activityId)
    self.m_leftTime = 0
    if act then
        local endTime = tonumber(act:getProperty("endTime"))
        local offTime = endTime - getWorldTime()
        if offTime > 0 then
            self.ui.m_timeLeftLbl:setString(format_time(offTime))
            self.m_leftTime = offTime
        else
            if endTime == 0 then
                self.m_leftTime = 1
            else
                self.m_leftTime = 0
            end
            self.ui.m_timeLeftLbl:setString(format_time(0))-- PopupViewController:call("removeLastPopupView")
        end
    end
end

function OneRechargeView:onTouchBegan(x, y)
    return true
end

function OneRechargeView:onTouchMoved(x, y)

end

function OneRechargeView:onTouchEnded(x, y)
end

function OneRechargeView:refreshData(ref)
    if nil == ref then 
        dump("OneRechargeView:getRewardDetailBack ref is nil")
        return 
    end
    local rwdId = ref:getCString()
    dump(rwdId, "getRewardDetailBack rwdId is:")

    local beFresh = false
    for i, data in pairs(self.m_data) do
        if rwdId == data.info.reward then
            beFresh = true
            local rwd = GlobalData:call("getCachedRewardData", data.info.reward)
            data.info.rwdData = arrayToLuaTable(rwd)
            dump(data.info.rwdData, "rwdData is: ")
            break
        end
    end

    if beFresh then
        self.ui:setTableViewDataSource("m_listTableView", self.m_data)
        self.listTableOffset = self.ui.m_listTableView:getContentOffset()
    end
end

function OneRechargeView:getDataBack(actData)

    self.m_repayData = actData.singlePays
    self.m_endTime = tonumber(actData.endTime)
    dump(self.m_repayData, "getDataBack is: ")

    local function getReward(info)
        self:getReward(info)
    end

    local tbl = {}
    for i, info in pairs(self.m_repayData) do
        info.totalRecNum = tonumber(info.totalRecNum)
        info.canRecNum = tonumber(info.canRecNum)
        info.hasRecNum = tonumber(info.hasRecNum) or info.canRecNum
        tbl[i] = {}
        tbl[i].info = info
        tbl[i].parent = self.ui.m_ListNode
        tbl[i].endTime = self.m_endTime
        tbl[i].getReward = getReward
        local rwd = GlobalData:call("getCachedRewardData", info.reward)
        info.rwdData = arrayToLuaTable(rwd)
        -- dump(info.rwdData, "rwdData is: ")
        if #info.rwdData == 0 then
            GlobalData:call("checkAndRequestRewardData", info.reward)
        end
    end
    self.m_data = tbl
    self.ui:setTableViewDataSource("m_listTableView", tbl)
    self.listTableOffset = self.ui.m_listTableView:getContentOffset()
end

function OneRechargeView:cellSizeForTable(tab, idx)
        -- 根据数量进行判断
    local rewardNum = #self.m_data[idx+1].info.rwdData
    local width = 640
    local height = 150
    if rewardNum > 1 then
        height = 150 + math.floor((rewardNum-1)/5) * 84
    end
    return width, height
end

function OneRechargeView:getReward(data)
    dump(data, "OneRechargeView:getReward")
    local function getDataBack(data)
        if self.getRewardBack then
            self:getRewardBack(data)
        end
    end
    local cmd = ItemGetRewardInfo.create(data.productId, getDataBack)
    cmd:send()
end

function OneRechargeView:getRewardBack(data)
    dump(data, "OneRechargeView:getRewardBack is: ")
    
    if data.reward then
        createTableFlyReward(data.reward)
    end

    if data.infoDic.productId ~= "" then
        for i, payData in pairs(self.m_data) do
            if payData.info.productId == data.infoDic.productId then
                payData.info.hasRecNum = payData.info.hasRecNum + 1
                local offset = self.ui.m_listTableView:getContentOffset()
                self.ui:setTableViewDataSource("m_listTableView", self.m_data)
                self.ui.m_listTableView:setContentOffset(offset)
                break
            end
        end
    end

end

function OneRechargeView:onHelpButtonClick()
    YesNoDialog:show(getLang(self.helpTipDailog)) 
end

return OneRechargeView



