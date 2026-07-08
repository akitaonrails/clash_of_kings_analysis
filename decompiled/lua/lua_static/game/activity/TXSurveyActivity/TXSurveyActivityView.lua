--腾讯问卷活动主界面
local TXSurveyActivityCtl = require("game.activity.TXSurveyActivity.TXSurveyActivityCtl")

local TXSurveyActivityView = class("TXSurveyActivityView", PopupBaseView)
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

function TXSurveyActivityView:create()
    local view = TXSurveyActivityView.new()
    Drequire("game.activity.TXSurveyActivity.TXSurveyActivityView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return nil
end

function TXSurveyActivityView:ctor()
    self.m_ctl = TXSurveyActivityCtl.getInstance()
    self.m_isWaitingSurveyCommit = false
end

function TXSurveyActivityView:initView()
    self:setHDPanelFlag(true)
     registerTouchHandler(self)
	 self:setTouchEnabled(true)
    self.ui.m_pLabelTittle:setString(getLang("53152901"))
    self.ui.m_pLabelReward:setString(getLang("53152903"))
    ButtonSmoker:setText(self.ui.m_pButtonNoGo, getLang("53152908"))
    -- 已有本地存档：暂不参与按钮置灰不可点
    if self.m_ctl:isNeverShow() and self.ui.m_pButtonNoGo then
        self.ui.m_pButtonNoGo:setEnabled(false)
    end

    -- 按 isGetReward 初始化前往按钮的可点击状态 + 多语言
    self:updateButtonView()

    -- 活动结束时间（秒）
    self.endTime = nil
    local actObj = ActivityController:call("getActObj", self.m_ctl.activityId)
    if actObj then
        self.endTime = tonumber(actObj:getProperty("endTime"))
    end

    -- 奖励展示
    self:refreshRewardView()
    self:setDesLable()
    return true
end

function TXSurveyActivityView:setDesLable()
    local label = self.ui.m_Des
    local container = self.ui.m_pNodeContext
    if not label or not container then
        return
    end

    if self.m_descScroll then
        self.m_descScroll:removeFromParent()
        self.m_descScroll = nil
        self.m_descLabel = nil
    end

    local viewSize = container:getContentSize()
    local viewW = viewSize.width
    local viewH = viewSize.height
    if viewW < 1 or viewH < 1 then
        return
    end

    local text = getLang(self.m_ctl:getActDesc())
    if not text or text == "" then
        text = label:getString() or ""
    end

    local fontName = label.getFontName and label:getFontName() or "Helvetica"
    local fontSize = label.getFontSize and label:getFontSize() or 18
    local color = label.getColor and label:getColor() or cc.c3b(78, 50, 19)
    local zOrder = label:getLocalZOrder()

    -- CCB 里的 m_Des 仅作样式占位，实际文本放到 ScrollView 内的新 Label（参考 NeuralActivityRewardView）
    label:setString("")
    label:setVisible(false)

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:setAnchorPoint(cc.p(0, 0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0, 0))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    container:addChild(scrollView, zOrder)

    local descLabel = cc.Label:createWithSystemFont(text, fontName, fontSize, cc.size(viewW, 0))
    descLabel:setColor(color)
    descLabel:setAnchorPoint(cc.p(0, 0))
    descLabel:setPosition(cc.p(0, 0))
    scrollView:addChild(descLabel)

    local labelH = descLabel:getContentSize().height
    scrollView:setContentSize(cc.size(viewW, labelH))
    scrollView:setContentOffset(cc.p(0, viewH - labelH))
    scrollView:setTouchEnabled(labelH > viewH)
    if scrollView.updateInset then
        scrollView:updateInset()
    end

    self.m_descScroll = scrollView
    self.m_descLabel = descLabel
end


function TXSurveyActivityView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function TXSurveyActivityView:onButtonInfo(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    -- 打开问卷；提交成功后向服务器发领奖协议
   local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("53152907"),{title = getLang("53152908")})
   PopupViewController:addPopupView(view)
end

function TXSurveyActivityView:onButtonClose(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    self:call("closeSelf")
end

function TXSurveyActivityView:onButtonNoGo(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()
    self.m_ctl:showNoGoConfirmDialog()
end

function TXSurveyActivityView:onButtonGo(pSender, event)
    if CCControlEventTouchUpInside and event ~= CCControlEventTouchUpInside then
        return
    end
    self:playClickSound()

    local surveyId = self.m_ctl:getConfigData().survey_id or ""
    if surveyId == "" then
        dump("TXSurveyActivityView:onButtonGo missing SurveyId", "survey")
        return
    end
    self.m_isWaitingSurveyCommit = true
    self.ui.m_pButtonGo:setEnabled(false)
    local TXSurveyManager = require("game.TXSurvey.TXSurveyManager")
    TXSurveyManager.openSurvey(surveyId)
end
function TXSurveyActivityView:updateButtonView()
    if self.ui.m_pButtonGo then
        ButtonSmoker:setText(self.ui.m_pButtonGo, getLang("53152905"))
        local canGo = self.m_ctl.isGetReward == true and not self.m_isWaitingSurveyCommit
        self.ui.m_pButtonGo:setEnabled(canGo)
    end
end

function TXSurveyActivityView:onEnter()
    gNotifierCenter:listen("msg_TXSurveyActivity_refresh", self.refreshFromProtocol, self)
    self.m_surveyHandler = self:registerHandler(function(ref)
        self:onSurveyCommit(ref)
    end)
    CCSafeNotificationCenter:registerScriptObserver(self, self.m_surveyHandler, "msg_tengxun_wenjuan_commit")
    self:startTimer()
end

function TXSurveyActivityView:onExit()
    gNotifierCenter:ignore("msg_TXSurveyActivity_refresh", self.refreshFromProtocol, self)
    self:unregisterSurveyObserver()
    self:stopTimer()
    self:unregisterRewardObserver()
end

function TXSurveyActivityView:unregisterSurveyObserver()
    if self.m_surveyHandler then
        CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_tengxun_wenjuan_commit")
        self.m_surveyHandler = nil
    end
end

function TXSurveyActivityView:onSurveyCommit(ref)
    local params = dictToLuaTable(ref)
    if not params then return end

    local configSurveyId = tostring(self.m_ctl:getConfigData().survey_id or "")
    local commitSurveyId = tostring(params.surveyId or "")
    if configSurveyId ~= "" and commitSurveyId ~= "" and commitSurveyId ~= configSurveyId then
        return
    end

    self.m_isWaitingSurveyCommit = false
    local status = tonumber(params.status) or 0
    if status == 1 then
        -- 提交成功：禁用按钮并发起领奖，领奖成功后由 refreshFromProtocol 关闭界面
        if self.ui.m_pButtonGo then
            self.ui.m_pButtonGo:setEnabled(false)
        end
        self.m_ctl:reqSurveyReward(self.m_ctl:getConfigData().survey_id)
    else
        -- 未提交/取消：立即恢复按钮，不发领奖协议
        self:updateButtonView()
    end
end

function TXSurveyActivityView:refreshFromProtocol()
    if self.m_ctl.isGetReward == false then
        self.m_isWaitingSurveyCommit = false
        self:call("closeSelf")
        self.m_ctl:hideIcon()
        return
    end
    if not self.m_isWaitingSurveyCommit then
        self:updateButtonView()
    end
end

-- ================= 倒计时 =================
function TXSurveyActivityView:startTimer()
    self:stopTimer()
    if not self.endTime then return end
    self:updateCountdown()
    self.m_timerEntry = tonumber(self:getScheduler():scheduleScriptFunc(
        function(dt) self:updateCountdown() end, 1, false))
end

function TXSurveyActivityView:stopTimer()
    if self.m_timerEntry then
        self:getScheduler():unscheduleScriptEntry(self.m_timerEntry)
        self.m_timerEntry = nil
    end
end

function TXSurveyActivityView:updateCountdown()
    if not self.endTime then return end
    local offTime = self.endTime - getTimeStamp()
    if offTime <= 0 then
        if self.ui.m_lbTime then
            self.ui.m_lbTime:setString("00:00:00")
        end
        self:stopTimer()
        self:call("closeSelf")
        return
    end
    if self.ui.m_lbTime then
        self.ui.m_lbTime:setString(format_time(offTime))
    end
end

-- ================= 奖励展示 =================
local ITEM_SIZE = 90

function TXSurveyActivityView:refreshRewardView()
    local rewardId = self.m_ctl:getActReward()
    if not rewardId or rewardId == "" then return end

    -- 1) 先查缓存
    local cache = GlobalData:call("getCachedRewardData", tostring(rewardId))
    if cache then
        local rwdData = arrayToLuaTable(cache) or {}
        self:buildRewardData(rwdData)
        self:initRewardTableView()
        return
    end

    -- 2) 缓存未命中：请求 + 监听一次性回调
    GlobalData:call("requestRewardData", rewardId)
    self:unregisterRewardObserver()
    local function onGetRewardDetailBack(ref)
        local backId = ""
        if ref then
            ref = tolua.cast(ref, "CCString")
            backId = ref:getCString()
        end
        if tostring(rewardId) == tostring(backId) then
            self:unregisterRewardObserver()
            local newCache = GlobalData:call("getCachedRewardData", tostring(rewardId))
            local rwdData = arrayToLuaTable(newCache) or {}
            self:buildRewardData(rwdData)
            self:initRewardTableView()
        end
    end
    self.m_rewardHandler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, self.m_rewardHandler, "MSG_GET_REWARD_DETAIL_BACK")
end

function TXSurveyActivityView:unregisterRewardObserver()
    if self.m_rewardHandler then
        CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
        self.m_rewardHandler = nil
    end
end

function TXSurveyActivityView:buildRewardData(rwdData)
    self.m_rewards = {}
    for _, v in ipairs(rwdData or {}) do
        self.m_rewards[#self.m_rewards + 1] = v
    end
end

function TXSurveyActivityView:initRewardTableView()
    local container = self.ui.m_pNodeList
    if not container then return end
    if not self.m_rewards or #self.m_rewards == 0 then return end

    local viewSize = container:getContentSize()
    local viewW = viewSize.width
    local count = #self.m_rewards

    -- 少物品：每个槽位 = viewW/N，物品居中 → 整体视觉居中
    -- 多物品：每个槽位 = ITEM_SIZE，正常横向滚动
    self.m_rewardCellW = math.max(ITEM_SIZE, math.floor(viewW / count))
    local overflow = count * self.m_rewardCellW > viewW

    if not self.m_tableRewardView then
        self.m_tableRewardView = cc.TableView:create(viewSize)
        self.m_tableRewardView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableRewardView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableRewardView:setDelegate()
        self.m_tableRewardView:registerScriptHandler(function(tab, idx)
            return self:cellSizeForTable(tab, idx)
        end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableRewardView:registerScriptHandler(function(tab, idx)
            return self:tableCellAtIndex(tab, idx)
        end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableRewardView:registerScriptHandler(function(tab)
            return self:numberOfCellsInTableView(tab)
        end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        container:addChild(self.m_tableRewardView)
    end

    self.m_tableRewardView:setBounceable(overflow)
    self.m_tableRewardView:reloadData()
    if not overflow then
        self.m_tableRewardView:setContentOffset(cc.p(0, 0), false)
    end
end

-- ================= TableView 委托 =================
function TXSurveyActivityView:numberOfCellsInTableView()
    return self.m_rewards and #self.m_rewards or 0
end

function TXSurveyActivityView:cellSizeForTable(tab, idx)
    local slotW = self.m_rewardCellW or ITEM_SIZE
    local slotH = self.ui.m_pNodeList and self.ui.m_pNodeList:getContentSize().height or ITEM_SIZE
    return slotW, slotH
end

function TXSurveyActivityView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    local item = nil
    if not cell then
        cell = cc.TableViewCell:new()
        local FestivalActivitiesRewardCell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell")
        item = FestivalActivitiesRewardCell:create()
        item:setTag(123)
        cell:addChild(item)
    else
        item = cell:getChildByTag(123)
    end
    if item and self.m_rewards then
        item:refreshCell(self.m_rewards[idx + 1], idx + 1)
        -- 物品在 slot 内居中：少物品时整体视觉居中，多物品时正常
        local slotW = self.m_rewardCellW or ITEM_SIZE
        local slotH = self.ui.m_pNodeList and self.ui.m_pNodeList:getContentSize().height or ITEM_SIZE
        local itemW = item:getContentSize().width or ITEM_SIZE
        local itemH = item:getContentSize().height or ITEM_SIZE
        item:setPosition(cc.p((slotW - itemW) * 0.5, (slotH - itemH) * 0.5))
    end
    return cell
end

return TXSurveyActivityView
