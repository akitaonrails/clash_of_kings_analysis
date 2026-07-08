-- 周年庆预告时间node
local Anniversary11PreNode = class("Anniversary11PreNode", cc.Node)
local default_ccb_ui = "game.anniversary11.Anniversary11PreNode_ui"
function Anniversary11PreNode:ctor(params)
    ccb_ui = params and params.ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = params.actId
end

function Anniversary11PreNode:create(params)
	local node = Anniversary11PreNode.new(params)
	if node:initNode(params) then return node end
end

function Anniversary11PreNode:initNode(params)
    self.params = params
    local actId = params.actId
    self.reqLeftTime = 0
    local m_info = self.params.ctrl:getInfo()
    self.previewEndTime = m_info and atoi(m_info.endTime)/1000 or 0
    if params.previewEndTime then
        self.previewEndTime = params.previewEndTime
    end
    if m_info and tonumber(m_info.state) == ANNI11_ACT_STATE.PREVIEW_REWARD then
        self.previewEndTime = 0
    end
    local preItem = CCCommonUtilsForLua:call("getPropById", actId, "preItem")
    local showReward = not string.isNilOrEmpty(preItem) 
    if showReward then
        local rewardData = {}
        local arr = string.split(preItem, ";")
        for i,v in ipairs(arr) do
            local oneData = {}
            oneData.type = 7
            oneData.value = {}
            oneData.value.id = v
            table.insert(rewardData, oneData)
        end
        self.m_rewards = rewardData
        self:refreshRewardView()
    end
    if self.ui.m_rewardNode then
        self.ui.m_rewardNode:setVisible(showReward)
    end
    local preDesc = CCCommonUtilsForLua:call("getPropById", actId, "preDesc")
    if not string.isNilOrEmpty(preDesc) then
        self.ui.m_descLabel:setString(getLang(preDesc))
    end
    
    self:refreshNode(params)
    self:addParAni()
    return true
end

function Anniversary11PreNode:refreshNode(params)
    if params then
        self.params = params
    end
    local m_info = self.params.ctrl:getInfo()
    if m_info.subGetTimes then
        local subRunningOpen = CCCommonUtilsForLua:isFunOpenByKey(self.params.ctrl:getActRunningOpenKey())
        self.ui.m_btnReward:setVisible(not subRunningOpen)
        if atoi(m_info.subGetTimes) >= atoi(m_info.subMaxTimes) then
            self:stopTipAni(self.ui.m_btnReward)
        else
            self:showTipAni(self.ui.m_btnReward)
        end
    end
end

function Anniversary11PreNode:onEnter()
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    registerScriptObserver(self, self.refreshNode, 'MSG_UPDATE_PRENODE_A')
end

function Anniversary11PreNode:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, 'MSG_UPDATE_PRENODE_A')
end

function Anniversary11PreNode:refreshRewardView(rwdData)
    if rwdData then
        self.m_rewards = {}
        for k, v in pairs(rwdData) do
            self.m_rewards[#self.m_rewards + 1] = v
        end	
    end

    self.ui.m_layerReward:removeAllChildren()
    local width = #self.m_rewards * 125
    local rewardBgWidth = #self.m_rewards * 130
    if width > 535 then
        rewardBgWidth,width = 535,535
    end

    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    94,130,1,{cc.c3b(255, 255, 255),18},8})
    self.ui.m_layerReward:addChild(tn)
    local height = self.ui.m_rewardBg:getContentSize().height
    self.ui.m_layerReward:setContentSize(cc.size(width,height))
    self.ui.m_rewardBg:setContentSize(cc.size(rewardBgWidth,height))
end

function Anniversary11PreNode:updateTime()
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

function Anniversary11PreNode:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local m_info = self.params.ctrl and self.params.ctrl:getInfo() or {}
    local view = Drequire('game.anniversary11.Anniversary11PreTipView').create(
        self.params.rewardTitle, 
        self.params.rewardContent, 
        self.params.confirmFunc, 
        {
            ccbi=self.params.ccbi,
            rewardId=m_info.subRewardId,
            rewardRule=self.params.rewardRule,
            beUpdate=true,
            nextRewardTime=m_info.subRewardTime,
            curTimes=m_info.subGetTimes,
            maxTimes=m_info.subMaxTimes,
            msgKey=self.params.msgKey})
    self.tipview = view
	PopupViewController:addPopupView(view)
end

function Anniversary11PreNode:stopTipAni(tipNode)
    tipNode:stopAllActions()
    tipNode:setPosition(self.ui.m_btnRewardRef:getPosition())
end

function Anniversary11PreNode:showTipAni(tipNode)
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

function Anniversary11PreNode:addParAni()
    if not self.ui.m_aniNode then return end
    if not self.anim then
        local anim = utils.createSpineAnimation("sk_Anni11stagelizi.atlas", "skinparticle/sk_Anni11stagelizi.json")
        if anim then
            self.ui.m_aniNode:addChild(anim)
            anim:setAnimation(0, "animation1", true)
            self.anim = anim
        end
    end
end

return Anniversary11PreNode