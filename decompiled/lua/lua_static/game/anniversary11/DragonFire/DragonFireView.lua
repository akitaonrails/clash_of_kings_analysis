-- 龙焰启礼
local DragonFireView = class("DragonFireView", cc.Node)

-- 服务端活动状态：1 预览，2 灰度/预览领奖，3 进行。
local DragonFireState = {
    Preview = "1",
    PreviewReward = "2",
    Running = "3",
}

local DragonFireRewardState = {
    Cannot = "0",
    OK = "1",
    Reviced = "2",
}

local BtnTextNormalColor = cc.c3b(255, 254, 254)
local BtnTextNotEnoughColor = cc.c3b(255, 0, 0)
local SkipAniSaveKey = "DragonFireView_skipAni_"
local WaitAniCount = 5

-- 创建主界面并预加载本界面需要的动态图集。
function DragonFireView:create(id, viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonFireBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonFire_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11_face")
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceBoxReward_face")

    local view = DragonFireView.new()
    Drequire("game.anniversary11.DragonFire.DragonFireView_ui"):create(view, 1, viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

-- 初始化主界面基础数据和固定子节点。
function DragonFireView:initView(id)
    self.m_id = id
    self.m_activityEndTime = nil
    self.m_reqLeftTime = 0
    self.m_requestedRefreshTime = nil
    self.ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()
    self.m_skipAniSaveKey = SkipAniSaveKey .. PlayerInfoController:getUid()
    self.m_skipAni = cc.UserDefault:getInstance():getBoolForKey(self.m_skipAniSaveKey, false)

    self:setBaseUI()
    self:createPrepareNode()
    self:initDefaultDrawAni()
    return true
end

-- 注册服务端回调事件，并拉取活动主数据。
function DragonFireView:onEnter()
    registerScriptObserver(self, self.reqActivityInforCallback, "DragonFireController_reqActivityInfor_callback")
    registerScriptObserver(self, self.reqActivityInforCallback, "DragonFireController_reqSupplyReward_callback")
    registerScriptObserver(self, self.reqActivityInforCallback, "DragonFireController_reqGetDailyReward_callback")
    registerScriptObserver(self, self.reqAttackCallback, "DragonFireController_reqAttack_callback")
    registerScriptObserver(self, self.refreshAllianceSupportCallback, "DragonFireController_reqAllianceSupport_callback")
    registerScriptObserver(self, self.refreshAllianceSupportCallback, "DragonFireController_reqGetAllianceSupport_callback")
    registerScriptObserver(self, self.refreshCostCallback, MSG_TOOL_CHANGE)

    self.ctrl:reqActivityInfor()
    if self.ctrl:isInAlliance() and not self.ctrl.m_allianceSupportData then
        self.ctrl:reqAllianceSupport()
    end
    self.m_scheduleEntry = scheduleLuaScriptFunc(self, self.updateTime)
end

-- 释放定时器和事件监听，避免界面关闭后继续回调。
function DragonFireView:onExit()
    self:clearAutoPlay()
    self:clearDrawAni()

    if self.m_scheduleEntry then
        unscheduleLuaScriptFunc(self.m_scheduleEntry)
        self.m_scheduleEntry = nil
    end

    unregisterScriptObserver(self, "DragonFireController_reqActivityInfor_callback")
    unregisterScriptObserver(self, "DragonFireController_reqSupplyReward_callback")
    unregisterScriptObserver(self, "DragonFireController_reqGetDailyReward_callback")
    unregisterScriptObserver(self, "DragonFireController_reqAttack_callback")
    unregisterScriptObserver(self, "DragonFireController_reqAllianceSupport_callback")
    unregisterScriptObserver(self, "DragonFireController_reqGetAllianceSupport_callback")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

-- 统一重置阶段节点显示，后续由具体阶段刷新函数打开目标节点。
function DragonFireView:setBaseUI()
    if self.ui.m_nodePrepare then
        self.ui.m_nodePrepare:setVisible(false)
    end
    if self.ui.m_nodeGame then
        self.ui.m_nodeGame:setVisible(false)
    end

    self.ui.m_lblProgressDesc:setString(getLang("53120003"));
    self.ui.m_lblSkipAni:setString(getLang("176871"));
    self.ui.m_lblProgress:setString("0/0");
    if self.ui.m_spr9Progress then
        self.ui.m_spr9Progress:setScaleX(0)
    end
    if self.ui.m_nodeAllianceSupportTips then
        self.ui.m_nodeAllianceSupportTips:setVisible(false)
    end
    if self.ui.m_nodeAllianceSupport and not self:isInAlliance() then
        self.ui.m_nodeAllianceSupport:setVisible(false)
    end
    self.ui.m_lblBtnOneText:setString(_lang_1("53120004", "1"));
    self.ui.m_lblBtnTenText:setString(_lang_1("53120004", "10"));
    self.ui.m_lblOneCost:setString("x1");
    self.ui.m_lblTenCost:setString("x10");
    self.ui.m_lblOwnNum:setString("0");
    self:refreshSkipAniNode()
end

-- 活动主数据回调：缓存数据后按 state 刷新对应阶段。
function DragonFireView:reqActivityInforCallback()
    self.m_activityEndTime = nil
    self.m_data = self.ctrl.m_activityData
    if not self.m_data then
        self:setBaseUI()
        return
    end

    self.ctrl:saveRedPoint()
    self:refreshStage()
    self:updateTime()
end

-- 根据服务端状态切换预告阶段或进行阶段。
function DragonFireView:refreshStage()
    self:setBaseUI()

    local state = tostring(self.m_data.state or "")
    if state == DragonFireState.Preview or state == DragonFireState.PreviewReward then
        self:refreshPrepareStage()
    elseif state == DragonFireState.Running then
        self:refreshGameStage()
    end
end

-- 准备阶段：显示预告节点、切换预告背景并刷新进度信息。
function DragonFireView:refreshPrepareStage()
    if self.ui.m_nodePrepare then
        self.ui.m_nodePrepare:setVisible(true)
    end
    self:showDefaultDrawAni(false)
    self:refreshPrepareNode()
    self:setBgSpriteFrame("DragonFireBg_yugao.png")
    self:refreshProgress()
end

-- 组装预告节点参数，供初始创建和后续刷新复用。
function DragonFireView:getPrepareNodeParams()
    local function confirmFunc()
        self.ctrl:reqSupplyReward()
    end
    local function reqDataFunc()
        self.ctrl:reqActivityInfor()
    end
    return {
        actId = self.m_id,
        ctrl = self.ctrl,
        rewardTitle = getLang("53119874"),
        rewardContent = getLang("53119875"),
        rewardRule = self.m_data and getLang("53119873", self.m_data.subMaxTimes, self.m_data.subTimeInterval) or "",
        confirmFunc = confirmFunc,
        msgKey = "DragonFireController_reqSupplyReward_callback",
        timeoffReqFunc = reqDataFunc
    }
end

-- 初始化时只创建一次预告节点，后续刷新只更新节点内容。
function DragonFireView:createPrepareNode()
    if self.m_prepareNode or not self.ui.m_nodePrepare then
        return
    end

    self.m_prepareNode = Drequire("game.anniversary11.DragonFire.DragonFirePrepareNode"):create(self:getPrepareNodeParams())
    if self.m_prepareNode then
        self.ui.m_nodePrepare:addChild(self.m_prepareNode)
    end
end

-- 准备阶段数据变化时刷新已创建的预告节点。
function DragonFireView:refreshPrepareNode()
    if not self.m_prepareNode then
        return
    end

    if self.m_prepareNode.refreshNode then
        self.m_prepareNode:refreshNode(self:getPrepareNodeParams())
    end
end

-- 进行阶段：显示玩法节点、切换正式背景并刷新消耗/进度。
function DragonFireView:refreshGameStage()
    if self.ui.m_nodeGame then
        self.ui.m_nodeGame:setVisible(true)
    end
    self:setBgSpriteFrame("DragonFireBg.png")
    self:refreshCost()
    self:refreshProgress()
    self:refreshSkipAniNode()
    self:refreshAllianceSupportTips()
    self:showDefaultDrawAni(true)
end

-- 刷新跳过动画勾选状态。
function DragonFireView:refreshSkipAniNode()
    if self.ui.m_sprSkipAni then
        self.ui.m_sprSkipAni:setVisible(self.m_skipAni)
    end
end

-- 从已加载的 DragonFire 图集中切换主背景。
function DragonFireView:setBgSpriteFrame(frameName)
    if not self.ui.m_sprBg then
        return
    end
    local frame = CCLoadSprite:call("getSF", frameName)
    if frame then
        self.ui.m_sprBg:setSpriteFrame(frame)
    end
end

-- 刷新道具拥有数量和单次/十连消耗。
function DragonFireView:refreshCost()
    local needItemId = tostring(self.m_data.needItemId or "")
    local playConfigList = self.ctrl:getNeedItemCountConfigList(self.m_data)
    local config1 = playConfigList[1] or {times = 1, cost = 0}
    local config2 = playConfigList[2] or {times = 10, cost = 0}

    self:refreshNeedItemIcon(needItemId)

    if self.ui.m_lblOwnNum then
        self.ui.m_lblOwnNum:setString(tostring(self.ctrl:getCostNum()))
    end
    local ownNum = self.ctrl:getCostNum()
    if self.ui.m_lblBtnOneText then
        self.ui.m_lblBtnOneText:setString(_lang_1("53120004", tostring(config1.times)))
        local color = ownNum >= (tonumber(config1.cost) or 0) and BtnTextNormalColor or BtnTextNotEnoughColor
        self.ui.m_lblBtnOneText:setColor(color)
    end
    if self.ui.m_lblBtnTenText then
        self.ui.m_lblBtnTenText:setString(_lang_1("53120004", tostring(config2.times)))
        local color = ownNum >= (tonumber(config2.cost) or 0) and BtnTextNormalColor or BtnTextNotEnoughColor
        self.ui.m_lblBtnTenText:setColor(color)
    end
    if self.ui.m_lblOneCost then
        self.ui.m_lblOneCost:setString("x" .. tostring(config1.cost))
    end
    if self.ui.m_lblTenCost then
        self.ui.m_lblTenCost:setString("x" .. tostring(config2.cost))
    end
end

function DragonFireView:refreshCostCallback()
    if not self.m_data then
        return
    end
    self:refreshCost()
    self.ctrl:updataTipsNum()
    self.ctrl:pushUpdateTipCountMsg(true)
end

-- 联盟援助数据变化后，刷新拥有数量和主界面可领取提示。
function DragonFireView:refreshAllianceSupportCallback()
    if not self.m_data then
        return
    end

    self:refreshCost()
    self:refreshAllianceSupportTips()
end

function DragonFireView:refreshAllianceSupportTips()
    local isInAlliance = self:isInAlliance()
    if self.ui.m_nodeAllianceSupport then
        self.ui.m_nodeAllianceSupport:setVisible(isInAlliance)
    end
    if not isInAlliance then
        if self.ui.m_lblAllianceSupportNum then
            self.ui.m_lblAllianceSupportNum:setVisible(false)
        end
        if self.ui.m_nodeAllianceSupportTips then
            self.ui.m_nodeAllianceSupportTips:setVisible(false)
        end
        return
    end

    local supportData = self.ctrl.m_allianceSupportData
    local unclaimedCount = 0
    if supportData and supportData.userList then
        for _, info in ipairs(supportData.userList) do
            if info.isReceive == "0" then
                unclaimedCount = unclaimedCount + 1
            end
        end
    end

    if self.ui.m_lblAllianceSupportNum then
        self.ui.m_lblAllianceSupportNum:setVisible(false)
        self.ui.m_lblAllianceSupportNum:setString(tostring(unclaimedCount))
    end
    if self.ui.m_nodeAllianceSupportTips then
        self.ui.m_nodeAllianceSupportTips:setVisible(self.ctrl:isCanGetAllianceHelp() and unclaimedCount > 0)
    end
end

function DragonFireView:isInAlliance()
    local playerInfo = GlobalData:call("getPlayerInfo")
    return playerInfo and playerInfo:call("isInAlliance") == true
end

-- 使用服务端下发的 needItemId 刷新单抽、十连和拥有数量旁边的道具图标。
function DragonFireView:refreshNeedItemIcon(needItemId)
    if string.isNilOrEmpty(needItemId) then
        return
    end

    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", needItemId, "icon")
    if string.isNilOrEmpty(iconName) then
        return
    end

    local frame = CCLoadSprite:call("getSF", iconName .. ".png")
    if not frame then
        return
    end

    local sprites = {
        self.ui.m_sprNeedItem1,
        self.ui.m_sprNeedItem2,
        self.ui.m_sprMyItem,
    }
    for _, sprite in ipairs(sprites) do
        if sprite then
            sprite:setSpriteFrame(frame)
        end
    end
end

-- 刷新当前活动积分/进度展示。
function DragonFireView:refreshProgress()
    local cur = tonumber(self.m_data.myTimes or self.m_data.points) or 0
    local need = tonumber(self.m_data.need_times) or 0
    local showCur = need > 0 and math.min(cur, need) or cur
    local percent = need > 0 and math.min(cur / need, 1) or 0

    if self.ui.m_lblProgress then
        if need > 0 and cur >= need then
            self.ui.m_lblProgress:setString("Max")
        else
            self.ui.m_lblProgress:setString(tostring(showCur) .. "/" .. tostring(need))
        end
    end
    if self.ui.m_spr9Progress then
        self.ui.m_spr9Progress:setScaleX(percent)
    end
    self:refreshProgressRewardBox(cur, need)
end

-- 根据每日奖励状态刷新进度宝箱图标。
function DragonFireView:refreshProgressRewardBox(cur, need)
    if not self.ui.m_sprProgressRewardBox then
        return
    end

    local state = DragonFireRewardState.Cannot
    local frameName = "DragonFire_box_0.png"
    if tostring(self.m_data.myDailyReward or "") == "1" then
        frameName = "DragonFire_box_2.png"
        state = DragonFireRewardState.Reviced
    elseif need > 0 and cur >= need then
        frameName = "DragonFire_box_1.png"
        state = DragonFireRewardState.OK
    end

    local frame = CCLoadSprite:call("getSF", frameName)
    if frame then
        self.ui.m_sprProgressRewardBox:setSpriteFrame(frame)
    end

    self:showRewardBoxAni(state)
end

-- 刷新阶段倒计时；倒计时结束后节流请求一次最新数据。
function DragonFireView:updateTime()
    if not self.m_data then
        return
    end

    self:checkRefreshTime()

    if not self.m_activityEndTime then
        local state = tostring(self.m_data.state or "")
        if state == DragonFireState.Preview or state == DragonFireState.PreviewReward then
            local obj = ActivityController:call("getInstance"):call("getActObj", self.ctrl.activityId)
            if obj and obj.showStartTime then
                self.m_activityEndTime = obj.showStartTime
            end
        elseif self.m_data.endTime then
            self.m_activityEndTime = (tonumber(self.m_data.endTime) or 2199990000000) / 1000
        end
    end

    if not self.m_activityEndTime then
        return
    end

    local leftTime = self.m_activityEndTime - GlobalData:call("getTimeStamp")
    if leftTime >= 0 then
        if self.ui.m_lblTime then
            self.ui.m_lblTime:setString(getLang("9461722")..format_time(leftTime))
        end
    else
        if self.ui.m_lblTime then
            self.ui.m_lblTime:setString(getLang("9461722").."00:00:00")
        end
        if self.m_reqLeftTime == 0 then
            self.m_reqLeftTime = 3
            self.ctrl:reqActivityInfor()
        end
        self.m_reqLeftTime = self.m_reqLeftTime - 1
    end
end

-- refreshTime 到点后重新拉取主数据；同一个 refreshTime 只触发一次，避免重复请求。
function DragonFireView:checkRefreshTime()
    local refreshTime = tonumber(self.m_data.refreshTime)
    if not refreshTime or refreshTime <= 0 then
        return
    end

    if refreshTime > 10000000000 then
        refreshTime = refreshTime / 1000
    end

    if GlobalData:call("getTimeStamp") >= refreshTime and self.m_requestedRefreshTime ~= refreshTime then
        self.m_requestedRefreshTime = refreshTime
        self.ctrl:reqActivityInfor()
    end
end

-- 打开活动规则说明。
function DragonFireView:onBtnTipsClick()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.DragonFire.DragonFireRewardRateView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function DragonFireView:onBtnAllianceSupportClick()
    if self:isDrawBusy() then
        return
    end
    if not self:isInAlliance() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.DragonFire.DragonFireAllianceSupportView"):create()
    PopupViewController:addPopupView(view)
end

-- 切换跳过动画选项。
function DragonFireView:onBtnSkipAniClick()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_skipAni = not self.m_skipAni
    if self.m_skipAni then
        self.m_skipAniRequesting = false
    end
    cc.UserDefault:getInstance():setBoolForKey(self.m_skipAniSaveKey, self.m_skipAni)
    cc.UserDefault:getInstance():flush()
    self:refreshSkipAniNode()
end

-- 打开准备阶段奖励领取弹窗。
function DragonFireView:onBtnRewardClick()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if not self.m_data then
        return
    end
    local view = Drequire("game.anniversary11.DragonFire.DragonFirePreTipView").create(
        getLang("53119874"),
        getLang("53119875"),
        function()
            self.ctrl:reqSupplyReward()
        end,
        {
            rewardId = self.m_data.subRewardId,
            rewardRule = getLang("53119873", self.m_data.subMaxTimes, self.m_data.subTimeInterval),
            beUpdate = true,
            nextRewardTime = self.m_data.subRewardTime,
            curTimes = self.m_data.subGetTimes,
            maxTimes = self.m_data.subMaxTimes,
            msgKey = "DragonFireController_reqSupplyReward_callback"
        })
    PopupViewController:addPopupView(view)
end

-- 进度奖励入口：打开概率预览界面。
function DragonFireView:onBtnProgressRewardClick()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.m_data then
        local myTimes = tonumber(self.m_data.myTimes) or 0
        local need_times = tonumber(self.m_data.need_times) or 0
        local canGetReward = self.m_data.myDailyReward ~= "1" and need_times > 0 and myTimes >= need_times
        if canGetReward then
            self.ctrl:reqGetDailyReward()
        else
            local params = {rewardId=self.m_data.daily_rewardId}
            local view = Drequire("game.anniversary11.Anniversary11BoxInfoView"):create(params)
            PopupViewController:addPopupView(view)
        end
    end
end

-- 打开活动消耗道具获取途径。
function DragonFireView:onClickAddBtn()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:openGift()
end

-- 单次玩法入口。
function DragonFireView:onBtnOneClick()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:reqPlayByIndex(1)
end

-- 十连玩法入口。
function DragonFireView:onBtnTenClick()
    if self:isDrawBusy() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:reqPlayByIndex(2)
end

function DragonFireView:reqPlayByIndex(index)
    if self:isDrawBusy() then
        return
    end

    local configList = self.ctrl:getNeedItemCountConfigList(self.m_data)
    local config = configList[index]
    if not config then
        return
    end

    if self.m_skipAni or index == 1 then
        self:reqPlay(config.times, config.cost)
    else
        self:startAutoPlay(config)
    end
end

-- 发起玩法请求前做本地道具数量校验。
function DragonFireView:reqPlay(times, cost)
    if not self.m_data then
        return
    end
    local playTimes = times or 1
    local needCount = tonumber(cost) or self.ctrl:getNeedItemCostByTimes(playTimes, self.m_data)
    if not self:checkNeedItemEnough(needCount) then
        return
    end
    if self.m_skipAni then
        self.m_skipAniRequesting = true
    end
    self.ctrl:reqAttack(playTimes)
end

function DragonFireView:checkNeedItemEnough(needCount)
    needCount = tonumber(needCount) or 0
    if needCount <= 0 then
        return false
    end

    if self.ctrl:getCostNum() < needCount then
        self.ctrl:openGift()
        return false
    end
    return true
end

-- 非跳过动画时，第二个按钮拆成多次单抽请求。
function DragonFireView:startAutoPlay(config)
    local totalTimes = tonumber(config.times) or 0
    local totalCost = tonumber(config.cost) or 0
    if totalTimes <= 0 then
        return
    end

    if not self:checkNeedItemEnough(totalCost) then
        return
    end

    self.m_autoPlaying = true
    self.m_autoPlayRemain = totalTimes
    self.m_autoPlayRewards = {}
    self.m_autoPlaySingleCost = self.ctrl:getNeedItemCostByTimes(1, self.m_data)
    if self.m_autoPlaySingleCost <= 0 then
        self.m_autoPlaySingleCost = math.ceil(totalCost / totalTimes)
    end
    self:requestNextAutoPlay()
end

function DragonFireView:requestNextAutoPlay()
    if not self.m_autoPlaying then
        return
    end

    if (self.m_autoPlayRemain or 0) <= 0 then
        self:clearAutoPlay()
        return
    end

    if not self:checkNeedItemEnough(self.m_autoPlaySingleCost) then
        self:clearAutoPlay()
        return
    end

    self.m_autoPlayRemain = self.m_autoPlayRemain - 1
    self.ctrl:reqAttack(1)
end

function DragonFireView:clearAutoPlay()
    self.m_autoPlaying = false
    self.m_autoPlayRemain = nil
    self.m_autoPlaySingleCost = nil
    self.m_autoPlayRewards = nil
end

-- 玩法请求回调成功后刷新进行阶段界面。
function DragonFireView:reqAttackCallback(ref)
    self:clearSkipAniRequestingDelay()
    local success = ref and ref:getValue()
    if not success then
        self:clearAutoPlay()
        return
    end
    self.m_data = self.ctrl.m_activityData
    self:refreshGameStage()
    if self.m_autoPlaying then
        self:appendAutoPlayRewards(self.ctrl.m_drawRewardArr)
        if self.m_skipAni then
            if (self.m_autoPlayRemain or 0) > 0 then
                self:requestNextAutoPlay()
            else
                local rewards = self.m_autoPlayRewards
                self:clearAutoPlay()
                self:showDrawRewardResult(rewards)
            end
        else
            self:playDrawAni(self.ctrl.m_drawRewardArr, function()
                if (self.m_autoPlayRemain or 0) > 0 then
                    self:requestNextAutoPlay()
                else
                    local rewards = self.m_autoPlayRewards
                    self:clearAutoPlay()
                    self:showDrawRewardResult(rewards)
                end
            end)
        end
    else
        if self.m_skipAni then
            self:showDrawRewardResult(self.ctrl.m_drawRewardArr)
        else
            self:playDrawAni(self.ctrl.m_drawRewardArr, function()
                self:showDrawRewardResult(self.ctrl.m_drawRewardArr)
            end)
        end
    end
end

function DragonFireView:appendAutoPlayRewards(rewards)
    if table.isNilOrEmpty(rewards) then
        return
    end

    self.m_autoPlayRewards = self.m_autoPlayRewards or {}
    for _, reward in ipairs(rewards) do
        table.insert(self.m_autoPlayRewards, reward)
    end
end

function DragonFireView:showDrawRewardResult(rewards)
    rewards = rewards or self.ctrl.m_drawRewardArr
    if table.isNilOrEmpty(rewards) then
        return
    end

    local view = Drequire("game.anniversary11.DragonFire.DragonFireRewardResult"):create(rewards)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function DragonFireView:initDefaultDrawAni()
    self.m_waitAniList = self.m_waitAniList or {}
    for index = 1, WaitAniCount do
        local node = self.ui["m_nodeFireAni" .. index]
        if node and not self.m_waitAniList[index] then
            local ani = self:createAnimation("sk_DragonFireWait_face.atlas", "DragonFireWait_face.json")
            if ani then
                node:addChild(ani)
                ani:setAnimation(0, "animation" .. index, true)
                self.m_waitAniList[index] = ani
            end
        end
    end
    self:showDefaultDrawAni(true)
end

function DragonFireView:showDefaultDrawAni(visible, restart)
    for index = 1, WaitAniCount do
        local node = self.ui["m_nodeFireAni" .. index]
        if node then
            node:setVisible(visible)
        end
        local ani = self.m_waitAniList and self.m_waitAniList[index] or nil
        if visible and restart and ani then
            ani:setToSetupPose()
            ani:setAnimation(0, "animation" .. index, true)
        end
    end
    if self.ui.m_nodeFireAni then
        self.ui.m_nodeFireAni:setVisible(visible)
    end
end

function DragonFireView:clearDrawAni()
    self.m_drawAniToken = (self.m_drawAniToken or 0) + 1
    self.m_drawAniPlaying = false
    if self.m_flashAni then
        self.m_flashAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    end
    if self.m_selectAniList then
        for _, selectAni in pairs(self.m_selectAniList) do
            selectAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        end
    end
    if self.ui.m_nodeFlashAni then
        self.ui.m_nodeFlashAni:removeAllChildren()
        self.ui.m_nodeFlashAni:setVisible(false)
    end
    self.m_flashAni = nil
    self.m_selectAniList = nil
end

function DragonFireView:isDrawBusy()
    return self.m_skipAniRequesting or self.m_autoPlaying or self.m_drawAniPlaying
end

function DragonFireView:clearSkipAniRequestingDelay()
    if not self.m_skipAniRequesting then
        return
    end
    performWithDelay(self, function()
        self.m_skipAniRequesting = false
    end, 0.5)
end

function DragonFireView:playDrawAni(rewards, finishCallback)
    if self.m_skipAni then
        if finishCallback then finishCallback() end
        return
    end

    self.m_drawAniPlaying = true
    self.m_drawAniToken = (self.m_drawAniToken or 0) + 1
    local token = self.m_drawAniToken
    if self.ui.m_nodeFlashAni then
        self.ui.m_nodeFlashAni:setVisible(true)
    end
    self:playFlashAni(1, rewards, finishCallback, token)
end

function DragonFireView:playFlashAni(playTimes, rewards, finishCallback, token)
    local flashAni = self:getFlashAni()
    if not flashAni then
        self:playSelectAni(rewards, finishCallback, token)
        return
    end

    flashAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    local finished = false
    local function onFlashComplete()
        if finished or token ~= self.m_drawAniToken then
            return
        end
        finished = true
        flashAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        if playTimes < 2 then
            self:playFlashAni(playTimes + 1, rewards, finishCallback, token)
        else
            flashAni:setVisible(false)
            self:playSelectAni(rewards, finishCallback, token)
        end
    end
    flashAni:registerSpineEventHandler(function(event)
        onFlashComplete()
    end, spEventType.SP_ANIMATION_COMPLETE)
    flashAni:setVisible(true)
    flashAni:setToSetupPose()
    flashAni:setAnimation(0, "animation", false)
    self:runDrawAniFallback(flashAni, "animation", onFlashComplete)
end

function DragonFireView:playSelectAni(rewards, finishCallback, token)
    local fireAniIndex = self:getSelectFireAniIndex(rewards)
    local selectAni = self:getSelectAni(fireAniIndex)
    local aniName = self:getSelectAniName(rewards)
    if not selectAni then
        self:finishDrawAni(finishCallback)
        return
    end

    selectAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    self:setDefaultDrawAniVisibleByIndex(fireAniIndex, false)
    local finished = false
    local function onSelectComplete()
        if finished or token ~= self.m_drawAniToken then
            return
        end
        finished = true
        selectAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        selectAni:setVisible(false)
        self:setDefaultDrawAniVisibleByIndex(fireAniIndex, true)
        self:finishDrawAni(finishCallback)
    end
    selectAni:registerSpineEventHandler(function(event)
        onSelectComplete()
    end, spEventType.SP_ANIMATION_COMPLETE)
    selectAni:setVisible(true)
    selectAni:setToSetupPose()
    selectAni:setAnimation(0, aniName, false)
    self:runDrawAniFallback(selectAni, aniName, onSelectComplete)
end

function DragonFireView:runDrawAniFallback(ani, aniName, callback)
    local duration = 0
    if ani and ani.call then
        duration = tonumber(ani:call("getAnimationDuration", aniName)) or 0
    end
    if duration <= 0 then
        duration = 1
    end
    self:runAction(cc.Sequence:create(
        cc.DelayTime:create(duration + 0.05),
        cc.CallFunc:create(function()
            if callback then
                callback()
            end
        end)
    ))
end

function DragonFireView:finishDrawAni(finishCallback)
    if self.ui.m_nodeFlashAni then
        self.ui.m_nodeFlashAni:setVisible(false)
    end
    self:hideSelectAni()
    self:showDefaultDrawAni(true)
    self.m_drawAniPlaying = false
    if finishCallback then
        self:runAction(cc.Sequence:create(
            cc.DelayTime:create(0.1),
            cc.CallFunc:create(function()
                finishCallback()
            end)
        ))
    end
end

function DragonFireView:getFlashAni()
    if not self.ui.m_nodeFlashAni then
        return nil
    end
    if not self.m_flashAni then
        self.m_flashAni = self:createAnimation("sk_DragonFireFlash_face.atlas", "DragonFireFlash_face.json")
        if self.m_flashAni then
            self.m_flashAni:setPosition(ccp(320, 670))
            self.ui.m_nodeFlashAni:addChild(self.m_flashAni)
            self.m_flashAni:setVisible(false)
        end
    end
    return self.m_flashAni
end

function DragonFireView:getSelectAni(index)
    local node = index and self.ui["m_nodeFireAni" .. index] or nil
    if not node then
        return nil
    end
    self.m_selectAniList = self.m_selectAniList or {}
    if not self.m_selectAniList[index] then
        local selectAni = self:createAnimation("sk_DragonFireSelect_face.atlas", "DragonFireSelect_face.json")
        if selectAni then
            node:addChild(selectAni)
            selectAni:setVisible(false)
            if index == 3 then
                selectAni:setPositionY(-35)
            else
                selectAni:setPositionY(-28)
            end
            self.m_selectAniList[index] = selectAni
        end
    end
    return self.m_selectAniList[index]
end

function DragonFireView:hideSelectAni()
    if not self.m_selectAniList then
        return
    end

    for _, selectAni in pairs(self.m_selectAniList) do
        selectAni:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        selectAni:setVisible(false)
    end
end

function DragonFireView:getSelectAniName(rewards)
    local reward = rewards and rewards[1] or nil
    local multiple = tonumber(reward and reward.value and reward.value.multiple) or 1
    return "x" .. tostring(multiple)
end

function DragonFireView:getSelectFireAniIndex(rewards)
    local reward = rewards and rewards[1] or nil
    local multiple = tostring(tonumber(reward and reward.value and reward.value.multiple) or 1)
    local indexMap = {
        ["2"] = 1,
        ["3"] = 2,
        ["10"] = 3,
        ["5"] = 4,
        ["1"] = 5,
    }
    return indexMap[multiple]
end

function DragonFireView:setDefaultDrawAniVisibleByIndex(index, visible)
    if not index then
        return
    end

    local node = self.ui["m_nodeFireAni" .. index]
    if node then
        node:setVisible(true)
    end
    local ani = self.m_waitAniList and self.m_waitAniList[index] or nil
    if ani then
        ani:setVisible(visible)
        if visible then
            ani:setToSetupPose()
            ani:setAnimation(0, "animation" .. index, true)
        end
    end
end

function DragonFireView:createAnimation(fileName, jsonName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName

    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            return animationObj
        end
    end
    return nil
end

--显示宝箱动画
function DragonFireView:showRewardBoxAni(rewardState)
    if self.m_floatAct and rewardState ~= DragonFireRewardState.OK then
        self.ui.m_btnProgressReward:stopAction(self.m_floatAct)
        self.m_floatAct = nil
    end
    if rewardState == DragonFireRewardState.OK and not self.m_floatAct then
        self.m_floatAct = self.ui.m_btnProgressReward:runAction(self:playShake(0.1, 5))
    end
end

function DragonFireView:playShake(sdt, dtShake)
    local delay = cc.DelayTime:create(dtShake)
    local rotateLeft = cc.RotateTo:create(sdt, -10)
    local rotateRight = cc.RotateTo:create(sdt, 10)
    local rotateReset = cc.RotateTo:create(sdt, 0)
    return CCRepeatForever:create(cc.Sequence:create(rotateLeft, rotateRight, rotateReset, delay))
end

return DragonFireView
