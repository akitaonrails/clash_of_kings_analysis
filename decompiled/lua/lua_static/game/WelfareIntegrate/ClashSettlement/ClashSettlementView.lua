-- 聚落之战活动
local ClashSettlementView = class("ClashSettlementView", cc.Node)

function ClashSettlementView:create(id, viewSize) 
    local view = ClashSettlementView.new()
    Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function ClashSettlementView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "ClashSettlement_face")
    self.ctrl = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
    self.m_id = id
    self.actObj = ActivityController:call("getActObj", tostring(id))
	if not self.actObj then
		return false
	end
    self:getEndTime()
    self:makeCdTime()

    return true
end

function ClashSettlementView:getEndTime()
    local time = self.ctrl.m_currentRoundRankRewardEndTime
    local state = self.ctrl:getStateByTime()
    if state == ANNI11_ACT_STATE.RUNNING then
        time = self.ctrl.m_nowStageNum == 1 and self.ctrl.m_guardKillEndTime or self.ctrl.m_famousCityEndTime
    end
    self.v_endTime = GlobalDataCtr.changeTime(atoi(time)/1000)
end

function ClashSettlementView:refreshView(isForce)
    -- state --1预告期 2灰度 3进行中 4结算
    self.m_info = self.ctrl:getInfo()
    self.goData = {}
    self:getEndTime()
    local state = self.ctrl:getStateByTime()
    if self.m_info.showSubReward == "1" then
        state = ANNI11_ACT_STATE.PREVIEW_REWARD
    end
    self.curState = state
    self.ui.m_content:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    self.ui.m_centerNode:setVisible(state >= ANNI11_ACT_STATE.RUNNING)
    local showPre = state <= ANNI11_ACT_STATE.PREVIEW_REWARD
    self.ui.m_preContentNode:setVisible(showPre)
    if not showPre then
        self.ui.m_preContentNode:removeAllChildren()
    end
    self.ui.m_contentEnd:setVisible(state == ANNI11_ACT_STATE.SHOW)
    self.ui.m_bg1:setVisible(state ~= ANNI11_ACT_STATE.RUNNING)
    self.ui.m_rankBtn:setVisible(state > ANNI11_ACT_STATE.PREVIEW_REWARD)
    self.ui.m_timeNode:setVisible(state == ANNI11_ACT_STATE.PREVIEW_REWARD or state == ANNI11_ACT_STATE.RUNNING)
    
    if state == ANNI11_ACT_STATE.RUNNING then
        self:refreshViewRunning(state)
    elseif (state == ANNI11_ACT_STATE.PREVIEW or state == ANNI11_ACT_STATE.PREVIEW_REWARD) then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function confirmFunc ()
            self.ctrl:reqSupplyReward()
        end
        local function reqDataFunc ()
            self.ctrl:reqData()
        end
        local rewardRuleStr = getLang("53119873",self.m_info.subMaxTimes,self.m_info.subTimeInterval)
        local preParams = {actId=self.m_id,ctrl=self.ctrl,rewardTitle=getLang("53119874"),rewardContent=getLang("53119875"),rewardRule=rewardRuleStr,confirmFunc=confirmFunc,msgKey="MSG_CLASHSETTLEMENT_SUPPLYREWARD",timeoffReqFunc=reqDataFunc}
        if not preNode then
            preNode = Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementPreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
        else
            preNode:refreshNode(preParams)
        end
    elseif state == ANNI11_ACT_STATE.SHOW then -- 结算期
        local endDesc = CCCommonUtilsForLua:call("getPropById", self.m_id, "endDesc")
        self.ui.m_endDescLabel:setString(getLang(endDesc))
        self:refreshRankNode(state)
        self:checkRewardId()
        self:makeCdTime()
    end
end

function ClashSettlementView:refreshRankNode(state)
    local rankStr = atoi(self.m_info.selfRanking)
    if rankStr <= 0 then
        rankStr = getLang("684622")
    end
    self.ui.m_rank:setString(rankStr)
    self.ui.m_sorce:setString(atoi(self.m_info.selfScore))
    local lbTxtRankSize = self.ui.m_rankTxt:getContentSize()
    self.ui.m_rank:setPositionX(self.ui.m_rankTxt:getPositionX() + lbTxtRankSize.width + 5)
    local lbTxtScoreSize = self.ui.m_sorceDesc:getContentSize()
    self.ui.m_sorce:setPositionX(self.ui.m_sorceDesc:getPositionX() + lbTxtScoreSize.width + 5)
    local str = self.m_info.openFamousCity == "1" and getLang("672854") or getLang("672853")
    if state == ANNI11_ACT_STATE.SHOW then
        str = getLang("672875")
    end
    self.ui.m_stageTxt:setString(str)

    if not self.originNameRef then
        self.originNameRef = self.ui.m_nameNode:getPositionY()
    end
    local posY = state == ANNI11_ACT_STATE.SHOW and self.ui.m_endNameRef:getPositionY() or self.originNameRef
    self.ui.m_nameNode:setPositionY(posY)
end

function ClashSettlementView:refreshViewRunning()
    self:refreshRankNode(state)
    self.goData = self.ctrl:getTasksGoList()
    self.ui.m_btnMethod:setVisible(#self.goData > 0)

    local cellListData = self.ctrl:getTasksData(true)
    self.ui:setTableViewDataSource("m_contentTable", cellListData)

    self:makeCdTime()
end

function ClashSettlementView:refreshViewForce()
    self:refreshView(true)
end

function ClashSettlementView:makeCdTime()
    local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time and _time  > 0 then
		utils.attachCDForLabel( self.ui.m_labelStamp, _time,nil,nil,nil,'681942' )
    end
end

function ClashSettlementView:checkRewardId()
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

function ClashSettlementView:refreshRewardView(rwdData)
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

function ClashSettlementView:onClickTip()
    local params = {}
    params.title = getLang("672870")
    params.info = getLang("672871")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ClashSettlementView:openMethodView(idx)
    local view = Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementMethodView"):create(self.goData)
    PopupViewController:addPopupView(view)
end

function ClashSettlementView:onClickMethod()
    self:openMethodView()
end

function ClashSettlementView:onClickRank()
    self.ctrl:reqGetRank(0)
end

function ClashSettlementView:rankBack()
    local rankInfo = self.ctrl.m_rankInfo
	local pageNum = tonumber(rankInfo.totalPage)
    if pageNum <= 0 then
        LuaController:flyHint("","",getLang("672872"))
        return
    end
    local view = Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementRankView"):create({rankRewards=self.actObj.rankRewards,ctrl=self.ctrl,title=getLang("52792203")})
    PopupViewController:addPopupInView(view)
end

function ClashSettlementView:updateEndTime()
    if self.curState ~= ANNI11_ACT_STATE.SHOW then
        return
    end
	local now = LuaController:call("getWorldTime")
	if now < self.v_endTime then
		local leftTime = self.v_endTime - now 
        self.ui.m_lbTime:setString(format_time(leftTime))
	else
        self.ui.m_lbTime:setString("00:00:00")
	end
end

function ClashSettlementView:onEnter()
    self.ctrl:reqData()
    registerScriptObserver(self, self.refreshView, 'MSG_CLASHSETTLEMENT_DATA')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_CLASHSETTLEMENT_REWARD')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_CLASHSETTLEMENT_TASK')
    registerScriptObserver(self, self.rankBack, 'MSG_CLASHSETTLEMENT_RANK')

    self.entry = scheduleLuaScriptFunc(self, self.updateEndTime)
end

function ClashSettlementView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self,  "MSG_STAGETASKNA_DATA")
    unregisterScriptObserver(self,  "MSG_STAGETASKNA_REWARD")
    unregisterScriptObserver(self,  "MSG_CLASHSETTLEMENT_TASK")
    unregisterScriptObserver(self,  "MSG_CLASHSETTLEMENT_RANK")
end

return ClashSettlementView