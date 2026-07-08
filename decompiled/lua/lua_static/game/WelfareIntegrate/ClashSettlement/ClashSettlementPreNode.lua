-- 预告时间node
local ClashSettlementPreNode = class("ClashSettlementPreNode", cc.Node)
local default_ccb_ui = "game.WelfareIntegrate.ClashSettlement.ClashSettlementPreNode_ui"
function ClashSettlementPreNode:ctor(params)
    ccb_ui = params and params.ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = params.actId
end

function ClashSettlementPreNode:create(params)
	local node = ClashSettlementPreNode.new(params)
	if node:initNode(params) then return node end
end

function ClashSettlementPreNode:initNode(params)
    self.params = params
    local actId = params.actId
    self.reqLeftTime = 0
    local m_info = self.params.ctrl:getInfo()
    self.previewEndTime = m_info and GlobalDataCtr.changeTime(atoi(m_info.previewEndTime)/1000) or 0
    if m_info and m_info.showSubReward == "1" then
        self.previewEndTime = 0
    end
    self.ui.m_lblReward:setString(getLang("9700358"))
    self.ui.m_lblRewardRank:setString(getLang("52575164"))
    self:refreshNode()

    return true
end

function ClashSettlementPreNode:getRewardBack()
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    local rewardIds = { para1,para2 }
    local list = {}
    for index = 1, #rewardIds do
        local rewardId = rewardIds[index]
        local rewards1 = GlobalData:call("getCachedRewardData", rewardId)
        if not rewards1 then
            table.insert(list,rewardId)
        else
            local rwdData = arrayToLuaTable(rewards1)
            self:refreshRewardView(rwdData,index)
        end
    end
    
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

function ClashSettlementPreNode:refreshNode(params)
    if params then
        self.params = params
    end
    self:getRewardBack()
    local m_info = self.params.ctrl:getInfo()
    if m_info.showSubReward == "1" and m_info.subGetTimes then
        local subRunningOpen = CCCommonUtilsForLua:isFunOpenByKey(self.params.ctrl:getActRunningOpenKey())
        self.ui.m_btnReward:setVisible(not subRunningOpen)
        if atoi(m_info.subGetTimes) >= atoi(m_info.subMaxTimes) then
            self:stopTipAni(self.ui.m_btnReward)
        else
            self:showTipAni(self.ui.m_btnReward)
        end
    end
end

function ClashSettlementPreNode:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function ClashSettlementPreNode:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function ClashSettlementPreNode:refreshRewardView(rwdData,rewardIdx)
    local rewardData = {}
    if rwdData then
        for k, v in pairs(rwdData) do
            rewardData[#rewardData + 1] = v
        end	
    end

    self.ui["m_layerReward"..rewardIdx]:removeAllChildren()
    local width = #rewardData * 125
    local rewardBgWidth = #rewardData * 130
    if width > 535 then
        rewardBgWidth,width = 535,535
    end

    local tn = utils.getMultiRewardNode(rewardData,{width,"icon_kuang.png",
    94,110,0.8,{cc.c3b(255, 255, 255),18},5})
    local rewardBg = self.ui["m_rewardBg"..rewardIdx]
    self.ui["m_layerReward"..rewardIdx]:addChild(tn)
    local height = rewardBg:getContentSize().height
    self.ui["m_layerReward"..rewardIdx]:setContentSize(cc.size(width,height))
end

function ClashSettlementPreNode:updateTime()
	local now = LuaController:call("getWorldTime")
	if now < self.previewEndTime then
		local leftTime = self.previewEndTime - now 
        self.ui.m_lbTime:setString(format_time(leftTime))
	else
        self.ui.m_lbTime:setString("00:00:00")
        if self.params.timeoffReqFunc and self.reqLeftTime == 0  then
            self.reqLeftTime = 3
            self.params.timeoffReqFunc()
        end
        self.reqLeftTime = self.reqLeftTime - 1
	end
end

function ClashSettlementPreNode:onClickReward()
    local m_info = self.params.ctrl and self.params.ctrl:getInfo() or {}
    local view = Drequire('game.anniversary11.Anniversary11PreTipView').create(self.params.rewardTitle, self.params.rewardContent, self.params.confirmFunc, {rewardId=m_info.subRewardId,rewardRule=self.params.rewardRule,beUpdate=true,nextRewardTime=m_info.subRewardTime,curTimes=m_info.subGetTimes,maxTimes=m_info.subMaxTimes,msgKey=self.params.msgKey})
    self.tipview = view
	PopupViewController:addPopupView(view)
end

function ClashSettlementPreNode:stopTipAni(tipNode)
    tipNode:stopAllActions()
    tipNode:setPosition(self.ui.m_btnRewardRef:getPosition())
end

function ClashSettlementPreNode:showTipAni(tipNode)
    self:stopTipAni(tipNode)

    local easeInAction1 = cc.EaseExponentialIn:create(cc.MoveBy:create(0.2, ccp(0, 10)));
    local easeInAction1Revers = cc.MoveBy:create(0.2, ccp(0, -10));
    
    local easeInAction2 = cc.EaseExponentialIn:create(cc.MoveBy:create(0.2, ccp(0, -10)));
    local easeInAction2Revers = cc.MoveBy:create(0.2, ccp(0, 10));

    local repeatAction = cc.Repeat:create(cc.Sequence:create(easeInAction1, easeInAction1Revers, easeInAction2, easeInAction2Revers, nil), 3);
    tipNode:runAction(
        cc.Sequence:create(repeatAction, 
        cc.DelayTime:create(5.0), 
        cc.CallFunc:create(function(tipNode)
                self:showTipAni(tipNode)
            end), 
        nil))
end

return ClashSettlementPreNode