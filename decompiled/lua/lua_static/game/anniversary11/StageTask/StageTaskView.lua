-- 周年庆阶段活动
local StageTaskView = class("StageTaskView", cc.Node)

function StageTaskView:create(id, viewSize) 
    local view = StageTaskView.new()
    Drequire("game.anniversary11.StageTask.StageTaskView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function StageTaskView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11_bg_face")
    self.ctrl = require("game.anniversary11.StageTask.StageTaskController").getInstance()
    self.m_id = id
    local actObj = ActivityController:call("getActObj", tostring(id))
	if not actObj then
		return false
	end
    self.actObj = actObj
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    self.curSel = -1
    self.m_currentStage = -1

    return true
end

function StageTaskView:refreshView(isForce)
    -- state --1预告期 2灰度 3进行中 4结算
    self.m_info = self.ctrl:getInfo()
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    local state = self.ctrl.m_state
    self.ui.m_content:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    local showPre = state <= ANNI11_ACT_STATE.PREVIEW_REWARD
    self.ui.m_preContentNode:setVisible(showPre)
    if not showPre then
        self.ui.m_preContentNode:removeAllChildren()
    end
    self.ui.m_contentEnd:setVisible(state == ANNI11_ACT_STATE.SHOW)
    self.ui.m_bg:setVisible(state ~= ANNI11_ACT_STATE.RUNNING)
    self.ui.m_rankBtn:setVisible(state > ANNI11_ACT_STATE.PREVIEW_REWARD)
    self.ui.m_timeNode:setVisible(state > ANNI11_ACT_STATE.PREVIEW_REWARD)
    local scaleNum = state == ANNI11_ACT_STATE.SHOW and 2.5 or 2.2
    local screenSize = cc.Director:getInstance():getVisibleSize()
    scaleNum = (screenSize.width/640) * scaleNum
    for index = 1, 2 do
        self.ui["m_time_bg"..index]:setScaleX(scaleNum)
    end
    self:updateActityTime()

    if state == ANNI11_ACT_STATE.RUNNING then
        self.stageList = self.ctrl:getStageList()
        if not self.tabNode and #self.stageList > 1 then
            local params = {
                ccbi = "StageTaskVBTabBtn.ccbi",
                tabList = self.stageList,
                m_tabNode = self.ui.m_tabNode,
                changeTabSelect = function(idx)
                    self:changeTabSelect(idx)
                end
            }
            self.tabNode = Drequire("game.anniversary11.Anniversary11TabNode"):create(params)
            self.ui.m_tabNode:addChild(self.tabNode)
        end
        self.m_currentStage = self.ctrl.m_currentStage~=-1 and self.ctrl.m_currentStage or 1
        self:changeTabSelect(self.m_currentStage, isForce)
        if not isForce and self.tabNode then
            self.tabNode:setOffsetByIdx(self.m_currentStage)
        end
    elseif (state == ANNI11_ACT_STATE.PREVIEW or state == ANNI11_ACT_STATE.PREVIEW_REWARD) then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function confirmFunc ()
            self.ctrl.cmd:reqSupplyReward()
        end
        local function reqDataFunc ()
            self.ctrl.cmd:reqData()
        end
        local rewardRuleStr = getLang("53119873",self.m_info.subMaxTimes,self.m_info.subTimeInterval)
        local preParams = {actId=self.m_id,ctrl=self.ctrl,rewardTitle=getLang("53119874"),rewardContent=getLang("53119875"),rewardRule=rewardRuleStr,confirmFunc=confirmFunc,msgKey="MSG_STAGETASK_SUPPLYREWARD",timeoffReqFunc=reqDataFunc}
        if not preNode then
            preNode = Drequire("game.anniversary11.Anniversary11PreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
        else
            preNode:refreshNode(preParams)
        end
    elseif state == ANNI11_ACT_STATE.SHOW then -- 结算期
        local endDesc = CCCommonUtilsForLua:call("getPropById", self.m_id, "endDesc")
        self.ui.m_endDescLabel:setString(getLang(endDesc))
        local rank = self.m_info.rank
        local rankStr = atoi(rank) <= 0 and getLang("150290") or rank
        self.ui.m_lbRank:setString(getLang("53119818")..rankStr)
        self.ui.m_lbScore:setString(getLang("53119825")..CC_CMDITOA(atoi(self.m_info.points)))
    end
end

function StageTaskView:changeTabSelect(idx, isForce)
    if self.curSel == idx and not isForce then
        return
    end
    if not isForce then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    if idx ~= self.m_currentStage then
        self:openMethodView(idx)
        return
    end
    self.curSel = idx
    local topTableView = self.tabNode and self.tabNode.topTableView or {}
    for i=1,#topTableView do
        topTableView[i]:updateSelect(self.curSel == i)
        local state = self:getStageState(i)
        topTableView[i]:setUnSelectGray(state==4)
    end

    local rewards = self.ctrl:getSortRewardsData()
    local rankStr = atoi(rewards.rank)
    if rewards.rank == "-1" then
        rankStr = getLang("150290")
    end
    self.ui.m_rank:setString(rankStr)
    self.ui.m_sorce:setString(atoi(rewards.points))
    local lbTxtRankSize = self.ui.m_rankTxt:getContentSize()
    self.ui.m_rank:setPositionX(self.ui.m_rankTxt:getPositionX() + lbTxtRankSize.width + 5)
    local lbTxtScoreSize = self.ui.m_sorceDesc:getContentSize()
    self.ui.m_sorce:setPositionX(self.ui.m_sorceDesc:getPositionX() + lbTxtScoreSize.width + 5)
    local name = self.stageList[self.m_currentStage] and getLang(self.stageList[self.m_currentStage].name) or ""
    local str = string.format("%s%s", getLang("53119817",self.m_currentStage), name)
    self.ui.m_stageTxt:setString(str)
    local lbTxtTimeSize = self.ui.m_timeTxt:getContentSize()
    self.ui.m_time:setPositionX(self.ui.m_timeTxt:getPositionX() + lbTxtTimeSize.width + 5)
    self:addParAni()

    local cellListData = (rewards and rewards.rewardInfo) or {}
	self.ui:setTableViewDataSource("m_contentTable", cellListData)
end


function StageTaskView:addParAni()
    if not self.ui.m_aniNode then return end
    if not self.anim then
        local anim = utils.createSpineAnimation("sk_Anni11stagelizi.atlas", "skinparticle/sk_Anni11stagelizi.json")
        if anim then
            self.ui.m_aniNode:addChild(anim)
            anim:setAnimation(0, "animation2", true)
            self.anim = anim
        end
    end
end

function StageTaskView:getStageState(idx)
    local stageData = self.stageList[idx]
    local state = -1
    local nowTime = GlobalData:call("getWorldTime")
    local startTime = atoi(stageData.startTime)/1000
    if stageData and (nowTime < startTime) then
        state = 4
    end
    return state
end

function StageTaskView:refreshViewForce()
    self:refreshView(true)
end

function StageTaskView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function StageTaskView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = self.ctrl:getGameTimeStr(self.ctrl.m_state, self.v_endTime)
        self.ui.m_labelStamp:setString(str)

        if self.stageList and self.stageList[self.m_currentStage] then
            local endTime = atoi(self.stageList[self.m_currentStage].endTime)/1000
            local _stageLeftTime = endTime - _stamp
            self.ui.m_time:setString(format_time(_stageLeftTime))
            if _stageLeftTime == 0 then
                self.ctrl.cmd:reqData()
            end
        end
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function StageTaskView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(self.ctrl:getActDesc(),{title = getLang("53119801")})
    -- PopupViewController:addPopupView(view)
    local tbl = {}
    tbl.info = self.ctrl:getActDesc()
    tbl.title = getLang("53119801")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function StageTaskView:openMethodView(idx)
    local stageData = self.stageList and self.stageList[idx] or nil
    local view = Drequire("game.anniversary11.StageTask.StageTaskMethodView"):create(stageData)
    PopupViewController:addPopupView(view)
end

function StageTaskView:onClickMethod()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:openMethodView(self.curSel)
end

function StageTaskView:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.StageTask.StageTaskRewardView"):create()
    PopupViewController:addPopupView(view)
end

function StageTaskView:onClickRank()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.anniversary11.StageTask.StageTaskRankView"):create()
    PopupViewController:addPopupInView(view)
end

function StageTaskView:onEnter()
    self.ctrl.cmd:reqData()
    registerScriptObserver(self, self.refreshView, 'MSG_STAGETASK_DATA')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_STAGETASK_REWARD')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_FESTIVAL_DAILY_TASK')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_STAGETASK_SUPPLYREWARD')

    self:refreshView(true)
    self:updateActityTime()
    self.ctrl:saveRedPoint()
end

function StageTaskView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "MSG_STAGETASK_DATA")
    unregisterScriptObserver(self,  "MSG_STAGETASK_REWARD")
    unregisterScriptObserver(self,  "MSG_FESTIVAL_DAILY_TASK")
    unregisterScriptObserver(self,  "MSG_STAGETASK_SUPPLYREWARD")
end

return StageTaskView