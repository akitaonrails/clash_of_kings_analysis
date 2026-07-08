local TradeCaravanDetailCarView = class("TradeCaravanDetailCarView", PopupBaseView)

function TradeCaravanDetailCarView:create(data, isSelf, noReq) 
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face3")
    local view = TradeCaravanDetailCarView.new()
    Drequire("game.TradeCaravan.TradeCaravanDetailCarView_ui"):create(view, 0)
    if view:initView(data, isSelf, noReq) == false then
        return nil
    end
    return view
end

function TradeCaravanDetailCarView:initView(data, isSelf, noReq)
    self.m_isSelf = isSelf
    self.m_data = data
    self.m_noReq = noReq
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()

    self:addTroopNode(data)
    self:addRewardNode(data)
    self:refreshCaravanUI(data)
    self:refreshPlayerNode(data, isSelf)
    self:setTitleName(getLang("53109936"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnAttack, getLang("53109914"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnGoto, getLang("53109911"))
    self.ui.m_btnAttack:setVisible(not isSelf)
    self.ui.m_btnAttack:setEnabled(false)
    self.ui.m_btnGoto:setVisible(isSelf)

    self:initIntercepted(data)

    return true
end

function TradeCaravanDetailCarView:initIntercepted(data)
    self.m_ctrl:setInterceptedSprite(data.interceptedTimes, self.ui.m_nodeRob, -35)
end

function TradeCaravanDetailCarView:refreshCaravanUI(data)
    self.m_endTime = (atoi(data.marchStartTime) + atoi(data.marchNeedTime)) / 1000
    local car_config = self.m_ctrl:getCaravanConfigById(data.configId)
    local config = self.m_ctrl:getCaravanTextureConfig()[tonumber(car_config.cart_resource_index)]
    self.ui.m_spIcon:setSpriteFrame(CCLoadSprite:call("getSF", config.icon))
    self.ui.m_spPeople:setSpriteFrame(CCLoadSprite:call("getSF", config.people))
    self.ui.m_spBgLine:setSpriteFrame(CCLoadSprite:call("getSF", config.bg1))
    self.ui.m_lbSparName:setString(getLang(car_config.name))
    local color = self.m_ctrl:getColorByCarType(atoi(car_config.cart_resource_index))
    self.ui.m_lbSparName:setColor(color)
end

function TradeCaravanDetailCarView:addTroopNode(data)
    if self.m_troopNode then
        return
    end
    local node = Drequire("game.TradeCaravan.TradeCaravanTroopNode3"):create(data, self.m_isSelf)
    self.ui.m_nodeTroop:addChild(node)
    self.m_troopNode = node
end

function TradeCaravanDetailCarView:addRewardNode(data)
    local y = math.abs(self.ui.m_nodeReward:getPositionY())
    local y2 = math.abs(self.ui.m_nodeLog:getPositionY())
    local size = self:getContentSize()
    local height = size.height - y - y2 - 10
    local temp = {}
    temp.callBack = function(rewardData)
        self.m_rewardData = rewardData
        CCSafeNotificationCenter:postNotification("TradeCaravanAtkHistoryCell_refreshReward")
    end
    local rewardNode = Drequire("game.TradeCaravan.TradeCaravanTroopRewardNode"):create(temp)
    self.ui.m_nodeReward:addChild(rewardNode)
    self.ui.m_nodeReward:setContentSize(cc.size(self.ui.m_nodeReward:getContentSize().width, height))
    local sizeData = {
        width = 96.6,
        height = 100,
        cellScale = 0.9
    }
    rewardNode:setNodeContentSize(cc.size(self.ui.m_nodeReward:getContentSize().width, height), true, sizeData)
    self.m_rewardNode = rewardNode
    self.m_rewardNode:setRewardData(data)
end

function TradeCaravanDetailCarView:refreshPlayerNode(data, isSelf)
    if isSelf then
        self.ui.m_nodePlayerBg:setVisible(false)
        self.ui.m_nodePlayer:setVisible(false)
        return
    end
    local info = {}
    info.uid = data.ownerId
    info.name = data.ownerName
    info.sid = data.ownerServerId
    info.abbr = data.abbr
    info.pic = data.pic
    info.picfraId = data.picfraId
    info.picVer = data.picVer
    self.m_ctrl:setPlayerIcon(info, self.ui.m_text1, self.ui.m_headNode)
end

function TradeCaravanDetailCarView:onEnter()
    registerScriptObserver(self, self.getCaravanRobHistoryCallback, "TradeCaravanView_getCaravanRobHistory_callback")
    registerScriptObserver(self, self.getCaravanDetailCallback, "TradeCaravanView_getCaravanDetailCmd_callback")

    self.m_ctrl:reqGetCaravanRobHistory(self.m_data.uuid)

    if not self.m_noReq then
        local array = {}
        table.insert(array, self.m_data.uuid)
        self.m_ctrl:reqGetCaravanDetail(array)
    else
        self.ui.m_btnGoto:setEnabled(false)
        local size = self.ui.m_spHistroyBg:getContentSize()
        size.height = 410
        self.ui.m_spHistroyBg:setPreferredSize(size)
        size = self.ui.m_spHistroyBg2:getContentSize()
        size.height = 330
        self.ui.m_spHistroyBg2:setContentSize(size)
        size = self.ui.m_nodeTableBg:getContentSize()
        size.height = 327
        self.ui.m_nodeTableBg:setContentSize(size)
        self.ui.m_tableView:setViewSize(size)
        self.ui.m_tableView:setContentSize(size)
        self.ui.m_btnGoto:setVisible(false)
    end

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
end

function TradeCaravanDetailCarView:onExit()
    unregisterScriptObserver(self, "TradeCaravanView_getCaravanRobHistory_callback")
    unregisterScriptObserver(self, "TradeCaravanView_getCaravanDetailCmd_callback")

    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function TradeCaravanDetailCarView:getCaravanDetailCallback()
    self:initIntercepted(self.m_data)
    if self.m_isSelf then
        self.m_rewardNode:setRewardData(self.m_data)
    else
        if self.m_data.invalid then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
        else
            self.ui.m_btnAttack:setEnabled(true)
            self.m_rewardNode:setRewardData(self.m_data)
        end
    end
end

function TradeCaravanDetailCarView:update(dt)
    if not self.m_data then
        return
    end

    if self.m_endTime then
        local nowTime = GlobalData:call("getTimeStamp")
        if self.m_endTime > nowTime then
            local lastTime = format_time(self.m_endTime - nowTime)
            self.ui.m_lbTradeTime:setString(getLang("53109909", lastTime))
        else
            self.ui.m_lbTradeTime:setString("已到达")
        end
    end
end

function TradeCaravanDetailCarView:getCaravanRobHistoryCallback()
    local history = self.m_ctrl:getCaravanRobHistory() or {}
    self.m_history = {}
    for index, value in ipairs(history) do
        table.insert(self.m_history, {
            view = self,
            isSelf = self.m_isSelf,
            data = value
        })
    end
    if #self.m_history > 0 then
        self.ui.m_lbEmptyHistory:setVisible(false)
        self.ui:setTableViewDataSource("m_tableView", self.m_history)
    else
        self.ui.m_lbEmptyHistory:setVisible(true)
    end
end

function TradeCaravanDetailCarView:getRewardData()
	return self.m_rewardData
end

function TradeCaravanDetailCarView:onCloseBtnClick()
	self:call("closeSelf")
end

function TradeCaravanDetailCarView:onClickAttack()
    self.m_ctrl:addEscortQueue(self.m_data)
    self.m_ctrl:gotoCaravan(self.m_data.uuid)
    self:call("closeSelf")
end

function TradeCaravanDetailCarView:onClickGoto()
    self.m_ctrl:gotoCaravan(self.m_data.uuid)
end

return TradeCaravanDetailCarView