-- 周年庆阶段任务奖励cell
local StageTaskNARewardCell = class("StageTaskNARewardCell", cc.TableViewCell)

function StageTaskNARewardCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"StageTaskNARewardCell.ccbi",0,nil,true,{'onClickReward'})
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
    self:initCell()
end

function StageTaskNARewardCell:initCell()
end

function StageTaskNARewardCell:refreshCell( info, idx )
    self.m_data = info
    self.m_index = idx+1
    local key = 0
    local str = ""
    if not string.isNilOrEmpty(info.rankStr) then
        local keyTmp = string.split(info.rankStr, "-")
        key = keyTmp and atoi(keyTmp[1]) or 0
        if key > 3 then 
            str = info.rankStr
        end
    end
    local rankNum = atoi(info.index)
    for i=1,3 do
        self.ui["m_numspr"..i]:setVisible(rankNum == i and key == i)
    end
    self.ui.m_numText:setString(str)

    self.rewardId = info.rewardId
    self:checkRewardId()
end

function StageTaskNARewardCell:checkRewardId()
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

function StageTaskNARewardCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{410.0,"icon_kuang.png",
    80,75,0.68,{cc.c3b(255, 255, 255),18},-5})
    self.ui.m_iconNode:addChild(tn)
end

return StageTaskNARewardCell