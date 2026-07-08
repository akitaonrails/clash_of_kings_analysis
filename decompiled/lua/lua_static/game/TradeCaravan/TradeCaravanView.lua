local TradeCaravanView = class("TradeCaravanView", cc.Node)

function TradeCaravanView:create(id, viewSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face3")
    local view = TradeCaravanView.new()
    Drequire("game.TradeCaravan.TradeCaravanView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end
function TradeCaravanView:initView(id)
    self.m_id = id
    self.m_curShowIndex = -1
    self.m_sendRefreshCount = 3
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
    self.m_activityData = self.m_ctrl:getActivityData()
    if self.m_activityData then
        self:refreshActivityUI()
    end
    return true
end
function TradeCaravanView:onEnter()
    registerScriptObserver(self, self.refreshActivityUI, "TradeCaravanView_getActivityData_callback")
    registerScriptObserver(self, self.getTargetsCallback, "TradeCaravanView_getTargets_callback")
    registerScriptObserver(self, self.refreshSelfCar, "TradeCaravanView_refreshSelfCar")
    registerScriptObserver(self, self.checkTargetRunning, "TradeCaravanView_checkTargetRunning")
    registerScriptObserver(self, self.getTargetsCallback, "TradeCaravanView_resetTargetList")
    registerScriptObserver(self, self.getArrivalRewardCallback, "TradeCaravanView_getArrivalReward_callback")
    registerScriptObserver(self, self.refreshSelfCar, "TradeCaravanView_getConvoyData_callback")
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    self.m_ctrl:reqActivityData()
    if self.m_activityData.currentStage == "2" then
        self:setState2Button()
    end
end
function TradeCaravanView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "TradeCaravanView_getActivityData_callback")
    unregisterScriptObserver(self, "TradeCaravanView_getTargets_callback")
    unregisterScriptObserver(self, "TradeCaravanView_refreshSelfCar")
    unregisterScriptObserver(self, "TradeCaravanView_checkTargetRunning")
    unregisterScriptObserver(self, "TradeCaravanView_resetTargetList")
    unregisterScriptObserver(self, "TradeCaravanView_getArrivalReward_callback")
    unregisterScriptObserver(self, "TradeCaravanView_getConvoyData_callback")
end
function TradeCaravanView:refreshActivityUI()
    self.m_activityData = self.m_ctrl:getActivityData()
    if self.m_activityData and self.m_activityData.currentStageEndTime then
        self.m_currentStageEndTime = atoi(self.m_activityData.currentStageEndTime) / 1000
        self:updataCurrentStageEndTime()
    end
    self.ui.m_nodeState1:setVisible(false)
    self.ui.m_nodeState2:setVisible(false)
    self.ui.m_nodeState3:setVisible(false)
    if self.m_activityData.currentStage == "2" or self.m_activityData.currentStage == "3" then
        local isOver = true
        if self.m_activityData.currentStage == "2" then
            isOver = false
        elseif self.m_activityData.currentStage == "3" then
            for i = 1, 2 do
                if self.m_ctrl:isSelfCaravanOver(i) then
                    isOver = false
                end
            end
        end
        if isOver then
            self.ui.m_nodeState3:setVisible(true)
        else
            self:initState2()
            self.ui.m_nodeState2:setVisible(true)
            self:setState2Button()
        end
    elseif self.m_activityData.currentStage == "0" or self.m_activityData.currentStage == "1" then
        self.ui.m_nodeState1:setVisible(true)
        local offset = 105
        
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function confirmFunc ()
            self.m_ctrl:reqCompensationReward()
        end
        local function reqDataFunc ()
            self.m_ctrl:reqActivityData()
        end
        local info = self.m_ctrl:getInfo()
        local preParams = {
            actId = self.m_id,
            ctrl = self.m_ctrl,
            rewardTitle = getLang("53119874"),
            rewardContent = getLang("53119875"),
            rewardRule = getLang("53119873", info.subMaxTimes, info.refreshTime),
            confirmFunc = confirmFunc,
            msgKey = "TradeCaravanView_refreshPreTipView",
            timeoffReqFunc = reqDataFunc,
            ccb_ui = "game.TradeCaravan.TradeCaravanPreNode_ui",
            offsetY = offset,
            ccbi = "TradeCaravanPreTipView.ccbi",
        }
        if not preNode then
            preNode = Drequire("game.TradeCaravan.TradeCaravanPreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
            self.ui.m_spStateBg = self.ui.m_spStateBg:setPositionY(self.ui.m_spStateBg:getPositionY() + offset)
        else
            preNode:refreshNode(preParams)
        end
    end
end

-- 初始化 state 2
function TradeCaravanView:setState2Button()
    if self.m_curShowIndex == -1 then
        self:onLeftClick()
    else
        self:refreshState2(self.m_curShowIndex)
    end
end
function TradeCaravanView:initState2()
    if not self.m_selfCars then
        self:initTradeCaravanUI()
        self:initBg()
        self:initSelfCar()
        self:initOtherCar()
    end
end
function TradeCaravanView:initTradeCaravanUI()
    self.m_convoyData = self.m_ctrl:getConvoyData()
    self.m_nextResetTime = atoi(self.m_convoyData.nextResetTime) / 1000
end
function TradeCaravanView:initBg()
    self.m_roadIndex = 1
    local winsize = cc.Director:getInstance():getIFWinSize()
    local size = self.ui.m_spRoad1:getContentSize()
    size.height = size.height - 1
    local action1 = cc.MoveBy:create(58, cc.p(0, -size.height))
    local action2 = cc.CallFunc:create(
        function()
            local y = self.ui["m_spRoad"..self.m_roadIndex]:getPositionY()
            self.ui["m_spRoad"..self.m_roadIndex]:setPositionY(y + size.height * 2)
            self.m_roadIndex = self.m_roadIndex + 1
            if self.m_roadIndex > 2 then
                self.m_roadIndex = 1
            end
        end
    )
    local action3 = cc.Sequence:create(action1, action2)
    self.ui.m_nodeBg:runAction(cc.RepeatForever:create(action3))
end
function TradeCaravanView:initSelfCar()
    self.m_selfCars = {}
    for i=1,2 do
        local data = {
            index = i,
            isSelf = true,
            callback = function (data)
                self:onClickSelf(data)
            end
        }
        local node = Drequire("game.TradeCaravan.TradeCaravanSpineNode"):create(data)
        self.ui["m_nodeSelf" .. i]:addChild(node)
        table.insert(self.m_selfCars, node)
    end
end
function TradeCaravanView:initOtherCar()
    local height = 1097
    local currentHeight = self:getContentSize().height
    if currentHeight < height then
        self.ui.m_nodeOthers:setScale(currentHeight / height)
    end

    local count = self.m_ctrl:getTargetCount()
    self.m_otherCars = {}
    for i=1,count do
        local data = {
            index = i,
            isSelf = false,
            callback = function (data)
                self:onClickOther(data)
            end
        }
        local node = Drequire("game.TradeCaravan.TradeCaravanSpineNode"):create(data)
        self.ui["m_nodeOther" .. i]:addChild(node)
        table.insert(self.m_otherCars, node)
    end
end
-- 刷新界面
function TradeCaravanView:onLeftClick()
    self:switchGroup(1)
end
function TradeCaravanView:onRightClick()
    if self.m_activityData and self.m_activityData.currentStage == "3" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53109901"))
        return
    end
    self:switchGroup(2)
end
function TradeCaravanView:switchGroup(showIndex)
    if self.m_curShowIndex ~= nil and self.m_curShowIndex == showIndex then 
        return
    end
    self:refreshState2(showIndex)
end
function TradeCaravanView:refreshState2(showIndex)
    self.m_curShowIndex = showIndex
    self.ui.m_btnLeft:setEnabled(self.m_curShowIndex == 2)
    self.ui.m_btnRight:setEnabled(self.m_curShowIndex == 1)
    self.ui.m_nodeContent1:setVisible(self.m_curShowIndex == 1)
    self.ui.m_nodeContent2:setVisible(self.m_curShowIndex == 2)
    if showIndex == 1 then
        self.ui.m_lbRight:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbLeft:setColor(cc.c3b(251, 235, 187))
        -- self.m_ctrl:syncQueueData()
        self:refreshSelfCar()
    else
        self.ui.m_lbLeft:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbRight:setColor(cc.c3b(251, 235, 187))
        self:setOtherCarVisible(false)
        if self.m_ctrl:targetsCanAtk() then
            self:getTargetsCallback()
        else
            self.m_ctrl:reqGetTargets(1)
        end
        self:refreshHideLabel()
    end
    self:setBottomUI()
end
function TradeCaravanView:refreshSelfCar()
    for i=1,2 do
        self.m_selfCars[i]:setCarData(self.m_ctrl:getSelfCarData(i))
    end
    self:setBottomUI()
end
function TradeCaravanView:setOtherCarVisible(isVisible)
    local count = self.m_ctrl:getTargetCount()
    for i=1,count do
        self.ui["m_nodeOther" .. i]:setVisible(isVisible)
    end
end
function TradeCaravanView:setRefreshButton()
    local data = self.m_ctrl:getTargetCaravan()
    if not data then
        -- self.ui.m_lbRfresh:setString(getLang("104932"))
        return
    end
    if not data.caravans then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53110057"))
        return
    end
    self.m_refreshTime = self.m_ctrl:getRefreshCDTime()
end
function TradeCaravanView:setBottomUI()
    if self.m_curShowIndex == 1 then
        self.ui.m_lbTrainNum:setString(getLang("53109905", self.m_ctrl:getMaxConvoyCount() - self.m_convoyData.escortTimes, self.m_ctrl:getMaxConvoyCount()))
    elseif self.m_curShowIndex == 2 then
        self.ui.m_lbTrainNum:setString(getLang("53109907", self.m_ctrl:getMaxRobCount() - self.m_convoyData.robTimes, self.m_ctrl:getMaxRobCount()))
    else
        self.ui.m_lbTrainNum:setString("")
    end
end
function TradeCaravanView:refreshHideLabel(showHit)
    self.ui.m_lbHide:setString(self.m_ctrl:getOtherServerIsHide() and getLang("683505") or getLang("173317"))
    if self.m_ctrl:getOtherServerIsHide() then
        self.ui.m_spHindBtn:setSpriteFrame(CCLoadSprite:call("loadResource", "TradeCaravan_yabiao_icon_0002.png"))
    else
        self.ui.m_spHindBtn:setSpriteFrame(CCLoadSprite:call("loadResource", "TradeCaravan_yabiao_icon_002.png"))
    end
    if showHit then
        if self.m_ctrl:getOtherServerIsHide() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("53109929"))
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("53109930"))
        end
    end
end
-- 刷新其他镖车
function TradeCaravanView:getTargetsCallback()
    local targets = self.m_ctrl:getTargets()
    for index, value in ipairs(targets) do
        if value.uuid ~= "-1" then
            self.ui["m_nodeOther"..index]:setVisible(true)
            self.m_otherCars[index]:setCarData(value.data)
        else
            self.ui["m_nodeOther"..index]:setVisible(false)
        end
    end
    self:setRefreshButton()
    self:resetHide()
end
function TradeCaravanView:checkTargetRunning()
    if not self.m_ctrl:targetsCanAtk() then
        self.m_ctrl:reqGetTargets(1)
    end
end
-- 按钮
function TradeCaravanView:onClickSelf(data)
    local index = data.index
    if self.m_ctrl:isSelfCaravanOver(index) then
        local data = self.m_ctrl:getSelfCarData(index)
        self.m_ctrl:reqGetArrivalReward(data.uuid)
        self.m_rewardCarData = data
    else
        if self.m_activityData.currentStage == "3" then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("53109900"))
            return
        end
        local data = self.m_ctrl:getSelfCarData(index)
        if data and self.m_ctrl:isRunningData(data) then
            local view = Drequire("game.TradeCaravan.TradeCaravanDetailCarView"):create(data, true)
            PopupViewController:addPopupInView(view)
        else
            if self.m_ctrl:getMaxConvoyCount() - self.m_convoyData.escortTimes <= 0 then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("53110060"))
            else
                local view = Drequire("game.TradeCaravan.TradeCaravanTrainSetView"):create(index)
                PopupViewController:addPopupInView(view)
            end
        end
    end
end
function TradeCaravanView:getArrivalRewardCallback()
    if self.m_rewardCarData then
        local view = Drequire("game.TradeCaravan.TradeCaravanTroopResultView"):create(self.m_rewardCarData)
        PopupViewController:addPopupView(view)
        self.m_rewardCarData = nil
    end
    if self.m_activityData and self.m_activityData.currentStage == "3" then
        self:refreshActivityUI()
    end
    -- local data = {
    --     reward2 = "45054649",
    --     uuid = "b4246cd667ab4e6a9f1f91d4a2483a38",
    --     marchNeedTime = "962000",
    --     power = "0",
    --     color = "1",
    --     robbedGridIdx = "",
    --     marchStartTime = "1758770241580",
    --     routeId = "59879710",
    --     ownerId = "666796204002155",
    --     startX = "258",
    --     startY = "565",
    --     interceptedTimes = "0",
    --     configId = "59879123",
    --     reward3 = "45054725",
    --     refreshTimes = "0",
    --     reward1 = ""
    -- }
    -- local view = Drequire("game.TradeCaravan.TradeCaravanTroopResultView"):create(data)
    -- PopupViewController:addPopupView(view)
end
function TradeCaravanView:onClickOther(data)
    local targets = self.m_ctrl:getTargets()
    self.m_ctrl:showMapView(targets[data.index].data, false)
end
function TradeCaravanView:onClickRefresh()
    if self.m_ctrl:isInRefreshCD() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53110058"))
        return
    end
    self.m_ctrl:reqGetTargets(0)
end
function TradeCaravanView:onClickHide()
    self.m_ctrl:setOtherServerIsHide(not self.m_ctrl:getOtherServerIsHide())
    self:refreshHideLabel(true)
end
function TradeCaravanView:resetHide()
    self.m_ctrl:setOtherServerIsHide(false)
    self:refreshHideLabel()
end

-- 刷新时间
function TradeCaravanView:updateTime()
    self:updateNextResetTime()
    self:updateRefreshTime()
    self:updataCurrentStageEndTime()

    local count = self.m_ctrl:getRedPintNumber()
    self.ui.m_lbRedPoint:setString(count)
    self.ui.m_nodeRedPoint:setVisible(count > 0)
end
function TradeCaravanView:updateNextResetTime()
    if self.m_nextResetTime then
        local nowTime = GlobalData:call("getTimeStamp")
        local time = self.m_nextResetTime - nowTime
        if time >= 0 then
            self.ui.m_lbRefreshTime:setString(getLang("53109906", format_time(time)))
        else
            self.ui.m_lbRefreshTime:setString(getLang("53109906", "00:00:00"))
            if self.m_sendRefreshCount > 0 then
                self.m_sendRefreshCount = self.m_sendRefreshCount - 1
                self.m_ctrl:syncQueueData()
            end
        end
    end
end
function TradeCaravanView:updateRefreshTime()
    if self.m_refreshTime then
        local nowTime = GlobalData:call("getTimeStamp")
        local time = self.m_refreshTime - nowTime
        if time >= 0 then
            self.ui.m_lbRfresh:setString(format_time(time))
        else
            self.ui.m_lbRfresh:setString(getLang("104932"))
        end
    end
end
function TradeCaravanView:updataCurrentStageEndTime()
    if self.m_currentStageEndTime then
        local nowTime = GlobalData:call("getTimeStamp")
        local time = self.m_currentStageEndTime - nowTime
        for i=1,2 do
            if time >= 0 then
                self.ui["m_labelStamp"..i]:setString(getLang("671104")..format_time(time))
                if self.m_activityData and self.m_activityData.currentStage == "2" then
                    self.ui["m_labelStamp"..i]:setString(getLang("53109964", format_time(time)))
                elseif self.m_activityData and self.m_activityData.currentStage == "3" then
                    self.ui["m_labelStamp"..i]:setString(getLang("53109965", format_time(time)))
                end
            else
                self.ui["m_labelStamp"..i]:setString(getLang("671104").."00:00:00")
            end
        end
    end
end

-- 按钮逻辑
function TradeCaravanView:onClickTip( )
    local view = Drequire("game.TradeCaravan.TradeCaravanExplainView"):create()
    PopupViewController:addPopupView(view)
end
function TradeCaravanView:onClickHistory( )
    local view = Drequire("game.TradeCaravan.TradeCaravanHistoryView"):create()
    PopupViewController:addPopupView(view)
    -- local tbl = {
    --     success = "1"
    -- }
    -- tbl.rewards = {}
    -- for i=1,20 do
    --     local temp = {
    --         itemId = "36013571",
    --         count = "99999",
    --     }
    --     table.insert(tbl.rewards, temp)
    -- end
    -- local view = Drequire("game.TradeCaravan.TradeCaravanAttackResultView"):create(tbl)
    -- PopupViewController:addPopupView(view)
end

return TradeCaravanView