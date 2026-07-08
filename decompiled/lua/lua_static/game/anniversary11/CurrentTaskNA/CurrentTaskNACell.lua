-- 周年庆本期任务新兵种cell
local CurrentTaskNACell = class("CurrentTaskNACell", cc.TableViewCell)

function CurrentTaskNACell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"CurrentTaskNACell.ccbi",0,nil,true,{'onClickReward','onClickGo'})
    self.ctrl = require("game.anniversary11.CurrentTaskNA.CurrentTaskNAController").getInstance()
    self:initCell()
end

function CurrentTaskNACell:initCell()
end

-- state: 0未达到领取条件 1可领奖 2已领取
function CurrentTaskNACell:refreshCell( info, idx )
    self.m_data = info
    local cfg = info.cfg
    local str = cfg and getLang(cfg.desc,info.target) or ""
    local targetNum = atoi(info.target)
    local curNum = atoi(info.curNum)
    curNum = math.min(curNum,targetNum)
    self.ui.m_lbDesc:setString(str)
    local lbWidth = self.ui.m_lbDesc:getContentSize().width
    local curPosX = self.ui.m_lbDesc:getPositionX() + lbWidth + 5
    self.ui.m_lbCurNum:setPositionX(curPosX)
    self.ui.m_lbCurNum:setString(curNum)
    self.ui.m_lbTargetNum:setString("/"..targetNum)
    local targetPosX = self.ui.m_lbCurNum:getContentSize().width + curPosX
    self.ui.m_lbTargetNum:setPositionX(targetPosX)
    local color = curNum >= targetNum and cc.c3b(251, 235, 187) or cc.c3b(199, 54, 41)
    self.ui.m_lbCurNum:setColor(color)
    local scoreStr = info.pointsReward and "x"..info.pointsReward or ""
    self.ui.m_lbScoreNum:setString(scoreStr)
    local btnStr = info.state == '2' and '' or getLang('138029')
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, btnStr)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))
    self.ui.m_yesSpr:setVisible(info.state == '2')
    self.ui.m_getBtn:setVisible(info.state ~= '0')
    self.ui.m_getBtn:setEnabled(info.state == '1')
    self.ui.m_goBtn:setVisible(info.state == '0')

    --奖励物品
    self.rewardId = info.rewardId
    self:checkRewardId()
end

function CurrentTaskNACell:checkRewardId()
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

function CurrentTaskNACell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{390,"icon_kuang.png",
    80,83,0.8,{cc.c3b(255, 255, 255),18},-5})
    self.ui.m_iconNode:addChild(tn)
end

function CurrentTaskNACell:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    
    self.ui.m_getBtn:setEnabled(false)
    self.ctrl:reqGetTaskReward(self.m_data.taskId)
end

function CurrentTaskNACell:onClickGo()
    local cfg = self.m_data and self.m_data.cfg or nil
    if not cfg then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    local goType = cfg.go_type
    local goItemId = cfg.task_go
    if cfg.isJumpUI == "1" then
    else
        PopupViewController:call("removeAllPopupView")
    end
    CCCommonUtilsForLua.jumpToTarget(cfg.go_type, cfg.task_go)
    LogController:postEventLog("BI_ANNIVERSARYCURRENTTASK_GO",{actId = cfg.activityId, uid = PlayerInfoController:getUid(), time=getTimeStamp(),task_go = cfg.task_go, task_go_type = cfg.go_type})
end

return CurrentTaskNACell