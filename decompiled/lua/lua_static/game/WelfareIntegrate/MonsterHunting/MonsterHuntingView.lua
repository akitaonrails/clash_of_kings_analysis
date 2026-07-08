-- 怪物狩猎活动
local MonsterHuntingView = class("MonsterHuntingView", cc.Node)

function MonsterHuntingView:create(id, viewSize) 
    local view = MonsterHuntingView.new()
    Drequire("game.WelfareIntegrate.MonsterHunting.MonsterHuntingView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function MonsterHuntingView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "ClashSettlement_face")
    self.ctrl = require("game.WelfareIntegrate.MonsterHunting.MonsterHuntingController").getInstance()
    self.m_id = id
    self.actObj = ActivityController:call("getActObj", tostring(id))
	if not self.actObj then
		return false
	end
    self:setStageEndTime()
    return true
end

-- 周年庆11活动阶段状态
-- ANNI11_ACT_STATE = {
--     PREVIEW = 1,               -- 预览(预告期)
--     PREVIEW_REWARD = 2,        -- 灰度
--     RUNNING = 3,               -- 进行中
--     SHOW = 4,                  -- 结算
-- }

function MonsterHuntingView:refreshView(isForce)
 
    self.m_info = self.ctrl:getInfo()
    self.m_rewards = self.ctrl:getSortRewardsData()
    self.goData = {}
    local state = self.ctrl.m_state
    self.m_rank = state == ANNI11_ACT_STATE.RUNNING and self.m_rewards.rank or self.m_info.rank
    self.m_points = state == ANNI11_ACT_STATE.RUNNING and self.m_rewards.points or self.m_info.points
    self:setStageEndTime()

    self.ui.m_content:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    self.ui.m_centerNode:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    
    self.ui.m_contentEnd:setVisible(state == ANNI11_ACT_STATE.SHOW)
    self.ui.m_bg1:setVisible(state ~= ANNI11_ACT_STATE.RUNNING)
    -- self.ui.m_timeNode:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    
    if state == ANNI11_ACT_STATE.RUNNING then
        self:refreshViewRunning(state)
        self:refreshRankNode(state)
    elseif state == ANNI11_ACT_STATE.SHOW then -- 结算期
        local endDesc = CCCommonUtilsForLua:call("getPropById", self.m_id, "endDesc")
        self.ui.m_endDescLabel:setString(getLang("53119826"))

        local rank = atoi(self.m_rank)
        local rankStr = atoi(rank) <= 0 and getLang("150290") or rank
        self.ui.m_lbRank:setString(getLang("53119818")..rankStr)
        self.ui.m_lbScore:setString(getLang("53119825")..CC_CMDITOA(atoi(self.m_points)))
        self:checkRewardId()
    end
    self:updateActityTime()
end

function MonsterHuntingView:refreshViewRunning()
    self.goData = self.ctrl:getTasksGoList()
    self.ui.m_btnMethod:setVisible(#self.goData > 0)
    local cellListData = (self.m_rewards and self.m_rewards.rewardInfo) or {}
    self.ui:setTableViewDataSource("m_contentTable", cellListData)
end

function MonsterHuntingView:refreshRankNode(state)
    local rank = atoi(self.m_rank)
    local rankStr = atoi(rank) <= 0 and getLang("150290") or rank
    self.ui.m_rank:setString(rankStr)
    self.ui.m_sorce:setString(atoi(self.m_points))
    local lbTxtRankSize = self.ui.m_rankTxt:getContentSize()
    self.ui.m_rank:setPositionX(self.ui.m_rankTxt:getPositionX() + lbTxtRankSize.width + 5)
    local lbTxtScoreSize = self.ui.m_sorceDesc:getContentSize()
    self.ui.m_sorce:setPositionX(self.ui.m_sorceDesc:getPositionX() + lbTxtScoreSize.width + 5)

    if not self.originNameRef then
        self.originNameRef = self.ui.m_nameNode:getPositionY()
    end
    local posY = state == ANNI11_ACT_STATE.SHOW and self.ui.m_endNameRef:getPositionY() or self.originNameRef
    self.ui.m_nameNode:setPositionY(posY)
end

function MonsterHuntingView:refreshViewForce()
    self:refreshView(true)
end

function MonsterHuntingView:setStageEndTime()
    local endTime = self.ctrl.m_state == ANNI11_ACT_STATE.RUNNING and self.ctrl.m_showStartTime or self.ctrl.m_showEndTime
    self.v_endTime = GlobalDataCtr.changeTime(atoi(endTime)/1000)
end

function MonsterHuntingView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function MonsterHuntingView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = self.ctrl:getGameTimeStr(self.ctrl.m_state, self.v_endTime)
        self.ui.m_labelStamp:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
        end
        if self.ctrl.m_state == ANNI11_ACT_STATE.RUNNING then
            self.ctrl:reqData()-- 进入展示期，主动请求数据
        else
            CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView") --展示期结束活动关闭 刷新界面
        end
    end
end

function MonsterHuntingView:checkRewardId()
    local rId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_id, "para2")
    local reward = GlobalData:call("getCachedRewardData", rId)
    if reward == nil then
        GlobalData:call("requestRewardData", rId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if rId and rId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(rId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function MonsterHuntingView:refreshRewardView(rwdData)
    local rewardData = {}
    if rwdData then
        for k, v in pairs(rwdData) do
            rewardData[#rewardData + 1] = v
        end	
    end

    self.ui.m_layerReward:removeAllChildren()
    local width = #rewardData * 125
    local rewardBgWidth = #rewardData * 130
    if width > 535 then
        rewardBgWidth,width = 535,535
    end

    local tn = utils.getMultiRewardNode(rewardData,{width,"icon_kuang.png",
    94,110,0.8,{cc.c3b(255, 255, 255),18},5})
    self.ui.m_layerReward:addChild(tn)
    local height = self.ui.m_rewardBg:getContentSize().height
    self.ui.m_layerReward:setContentSize(cc.size(width,height))
end

function MonsterHuntingView:onClickTip()
    local params = {}
    params.title = getLang("53119801")
    params.info = getLang("53119959")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end 

function MonsterHuntingView:onClickMethod()
    local view = Drequire("game.WelfareIntegrate.MonsterHunting.MonsterHuntingMethodView"):create(self.goData)
    PopupViewController:addPopupView(view)
end

function MonsterHuntingView:onClickRank()
    self.ctrl:reqGetRank(0)
end

function MonsterHuntingView:rankBack()
    local rankInfo = self.ctrl.m_rankInfo
	local pageNum = tonumber(rankInfo.totalPage)
    if pageNum <= 0 then
        LuaController:flyHint("","",getLang("672872"))
        return
    end
    local view = Drequire("game.WelfareIntegrate.MonsterHunting.MonsterHuntingRankView"):create({rankRewards = self.ctrl.rankReward,ctrl=self.ctrl})
    PopupViewController:addPopupInView(view)
end

function MonsterHuntingView:onEnter()
    self.ctrl:reqData()
    self.ctrl:saveRedPoint()
    registerScriptObserver(self, self.refreshView, 'MSG_MonsterHunting_DATA')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_MonsterHunting_REWARD')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_MonsterHunting_TASK')
    registerScriptObserver(self, self.rankBack, 'MSG_MonsterHunting_RANK')
end

function MonsterHuntingView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
    unregisterScriptObserver(self,  "MSG_MonsterHunting_DATA")
    unregisterScriptObserver(self,  "MSG_MonsterHunting_REWARD")
    unregisterScriptObserver(self,  "MSG_MonsterHunting_TASK")
    unregisterScriptObserver(self,  "MSG_MonsterHunting_RANK")
end

return MonsterHuntingView