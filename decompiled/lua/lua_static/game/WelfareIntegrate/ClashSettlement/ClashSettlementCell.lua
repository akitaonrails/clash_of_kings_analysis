-- 任务cell
local ClashSettlementCell = class("ClashSettlementCell", cc.TableViewCell)

function ClashSettlementCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ClashSettlementCell.ccbi",0,nil,true,{'onClickReward'})
    self.ctrl = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
    self:initCell()
end

function ClashSettlementCell:initCell()
end

-- state: 0未达到领取条件 1可领奖 2已领取
function ClashSettlementCell:refreshCell( info, idx )
    self.m_data = info
    local targetNum = atoi(info.target)
    local curNum = atoi(info.curNum)
    curNum = math.min(curNum,targetNum)
    self.ui.m_lbDesc:setString(getLang(info.desc))
    local lbWidth = self.ui.m_lbDesc:getContentSize().width
    local curPosX = self.ui.m_lbDesc:getPositionX() + lbWidth + 5
    self.ui.m_lbCurNum:setPositionX(curPosX)
    self.ui.m_lbCurNum:setString(curNum)
    self.ui.m_lbTargetNum:setString("/"..targetNum)
    local targetPosX = self.ui.m_lbCurNum:getContentSize().width + curPosX
    self.ui.m_lbTargetNum:setPositionX(targetPosX)
    local color = curNum >= targetNum and cc.c3b(251, 235, 187) or cc.c3b(199, 54, 41)
    self.ui.m_lbCurNum:setColor(color)
    local btnStr = info.state == '2' and '140238' or '138029'
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang(btnStr))
    self.ui.m_yesSpr:setVisible(info.state == '2')
    self.ui.m_getBtn:setVisible(info.state ~= '2')
    self.ui.m_getBtn:setEnabled(info.state == '1')
    --奖励物品
    self.rewardId = info.rewardId
    self:checkRewardId()

    self:addLightAni()
end

function ClashSettlementCell:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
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

function ClashSettlementCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local width = self.ui.m_iconNode:getContentSize().width
    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    68,80,0.9,{cc.c3b(255, 255, 255),16},0})
    self.ui.m_iconNode:addChild(tn)
end

function ClashSettlementCell:onClickReward()
    self.ui.m_getBtn:setEnabled(false)
    self.ctrl:reqGetTaskReward(self.m_data.taskId)
end

function ClashSettlementCell:addLightAni()
    local showState = self:checkShowLight()
    if not showState then return end
    if not self.ui.m_aniNode then return end
    if not self.anim then
        local anim = utils.createSpineAnimation("sk_ClashSettlement_kuang.atlas", "skinparticle/sk_ClashSettlement_kuang.json")
        if anim then
            self:checkShowLight(false)
            self.ui.m_aniNode:addChild(anim)
            local function animationCallBack(event)
                self.anim:removeFromParent()
                self.anim = nil
            end
            anim:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
            anim:setAnimation(0, "animation", false)
            self.anim = anim
        end
    end
end

function ClashSettlementCell:checkShowLight(state)
    if self.m_data.stage ~= self.ctrl.m_nowStageNum then
        return false
    end
    local curRoundEndTime = self.ctrl.m_currentRoundEndTime
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
    local taskId = self.m_data.taskId
	local key = "CLASHSETTLEMENT_" .._playerUid.."_".. curRoundEndTime .. "_" .. taskId
    if state ~= nil then
        CCUserDefault:sharedUserDefault():setBoolForKey(key, state)
        return state
    end
    local showState = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return showState
end

return ClashSettlementCell