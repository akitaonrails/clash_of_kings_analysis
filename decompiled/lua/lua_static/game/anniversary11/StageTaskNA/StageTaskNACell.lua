-- 周年庆阶段任务cell
local StageTaskNACell = class("StageTaskNACell", cc.TableViewCell)

function StageTaskNACell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"StageTaskNACell.ccbi",0,nil,true,{'onClickReward'})
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
    self:initCell()
end

function StageTaskNACell:initCell()
end

-- state: 0未达到领取条件 1可领奖 2已领取
function StageTaskNACell:refreshCell( info, idx )
    self.m_data = info
    local rewards = self.ctrl:getRewardsData()
    local targetNum = atoi(info.needPoint)
    local curNum = rewards and atoi(rewards.points) or 0
    curNum = math.min(curNum,targetNum)
    self.ui.m_lbDesc:setString(getLang("53119804"))
    local lbWidth = self.ui.m_lbDesc:getContentSize().width
    local curPosX = self.ui.m_lbDesc:getPositionX() + lbWidth + 5
    self.ui.m_lbCurNum:setPositionX(curPosX)
    self.ui.m_lbCurNum:setString(curNum)
    self.ui.m_lbTargetNum:setString("/"..targetNum)
    local targetPosX = self.ui.m_lbCurNum:getContentSize().width + curPosX
    self.ui.m_lbTargetNum:setPositionX(targetPosX)
    local color = curNum >= targetNum and cc.c3b(251, 235, 187) or cc.c3b(199, 54, 41)
    self.ui.m_lbCurNum:setColor(color)
    local btnStr = info.state == '2' and '' or getLang('138029')
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, btnStr)
    self.ui.m_yesSpr:setVisible(info.state == '2')
    self.ui.m_getBtn:setEnabled(info.state == '1')
    --奖励物品
    self.rewardId = info.reward
    self:checkRewardId()
end

function StageTaskNACell:checkRewardId()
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

function StageTaskNACell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{390,"icon_kuang.png",
    68,80,0.9,{cc.c3b(255, 255, 255),16},0})
    self.ui.m_iconNode:addChild(tn)
end

function StageTaskNACell:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_getBtn:setEnabled(false)
    if self.ctrl.m_currentStage == -1 then return end
    self.ctrl.cmd:reqReward(self.ctrl.m_currentStage,self.m_data.id)
end

return StageTaskNACell