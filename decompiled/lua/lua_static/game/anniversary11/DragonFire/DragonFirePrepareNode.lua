-- 龙焰启礼预告时间node
local DragonFirePrepareNode = class("DragonFirePrepareNode", cc.Node)
local default_ccb_ui = "game.anniversary11.DragonFire.DragonFirePrepareNode_ui"
local DragonFirePreviewState = 1
local DragonFirePreviewRewardState = 2

-- 构造预告节点并加载默认 CCB。
function DragonFirePrepareNode:ctor(params)
    local ccb_ui = params and params.ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = params.actId
end

-- 创建并初始化预告节点。
function DragonFirePrepareNode:create(params)
	local node = DragonFirePrepareNode.new(params)
	if node:initNode(params) then return node end
end

-- 初始化预告奖励、描述、倒计时和粒子表现。
function DragonFirePrepareNode:initNode(params)
    self.params = params
    local actId = params.actId
    self.reqLeftTime = 0
    self.m_hasTimeoffReq = false
    self.previewEndTime = 0
    self:refreshPreviewEndTime(params)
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

-- 刷新预告奖励按钮状态和可领取提示动画。
function DragonFirePrepareNode:refreshNode(params)
    if params then
        self.params = params
    end
    self:refreshPreviewEndTime(params)

    local m_info = self.params.ctrl:getInfo()
    if m_info and m_info.subGetTimes then
        local subRunningOpen = CCCommonUtilsForLua:isFunOpenByKey(self.params.ctrl:getActRunningOpenKey())
        self.ui.m_btnReward:setVisible(not subRunningOpen)
        if atoi(m_info.subGetTimes) >= atoi(m_info.subMaxTimes) then
            self:stopTipAni(self.ui.m_btnReward)
        else
            self:showTipAni(self.ui.m_btnReward)
        end
    end
end

-- 同步预告节点倒计时；灰度领奖阶段直接置为 0，预览阶段使用服务端 endTime。
function DragonFirePrepareNode:refreshPreviewEndTime(params)
    local m_info = self.params and self.params.ctrl and self.params.ctrl:getInfo() or nil
    if params and params.previewEndTime then
        self.previewEndTime = params.previewEndTime
        return
    end

    if not m_info then
        self.previewEndTime = 0
        return
    end

    local state = tonumber(m_info.state)
    if state == DragonFirePreviewRewardState then
        self.previewEndTime = 0
    elseif state == DragonFirePreviewState then
        self.previewEndTime = m_info.endTime and atoi(m_info.endTime) / 1000 or 0
    end
end

-- 启动预告倒计时刷新。
function DragonFirePrepareNode:onEnter()
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    registerScriptObserver(self, self.refreshNode, 'MSG_UPDATE_DRAGON_FIRE_PRENODE_A')
end

-- 停止倒计时刷新并移除预告节点监听。
function DragonFirePrepareNode:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, 'MSG_UPDATE_DRAGON_FIRE_PRENODE_A')
end

-- 按配置奖励刷新预告奖励展示区域。
function DragonFirePrepareNode:refreshRewardView(rwdData)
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

-- 更新预告倒计时；时间到后只请求一次主数据切换阶段。
function DragonFirePrepareNode:updateTime()
	local now = LuaController:call("getWorldTime")
	if now < self.previewEndTime then
		local leftTime = self.previewEndTime - now 
        self.ui.m_lbTime:setString(format_time(leftTime))
	else
        self.ui.m_lbTime:setString("00:00:00")

        if self.params.timeoffReqFunc and not self.m_hasTimeoffReq then
            self.m_hasTimeoffReq = true
            self.params.timeoffReqFunc()
        end
	end
end

-- 打开准备阶段奖励领取弹窗。
function DragonFirePrepareNode:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local m_info = self.params.ctrl and self.params.ctrl:getInfo() or {}
    local view = Drequire('game.anniversary11.DragonFire.DragonFirePreTipView').create(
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
	PopupViewController:addPopupView(view)
end

-- 停止奖励按钮提示动画并还原位置。
function DragonFirePrepareNode:stopTipAni(tipNode)
    tipNode:stopAllActions()
    tipNode:setPosition(self.ui.m_btnRewardRef:getPosition())
end

-- 播放奖励按钮的循环提示动画。
function DragonFirePrepareNode:showTipAni(tipNode)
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

-- 添加预告阶段背景粒子动画。
function DragonFirePrepareNode:addParAni()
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

return DragonFirePrepareNode