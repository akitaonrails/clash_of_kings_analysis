-- 周年庆阶段任务奖励cell
local ArmsDrillRankRewardCell = class("ArmsDrillRankRewardCell", function()
    return cc.Layer:create()
end)

function ArmsDrillRankRewardCell:create()
	local view = ArmsDrillRankRewardCell.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankRewardCell_ui"):create(view)
    view:initView()
	return view
end

function ArmsDrillRankRewardCell:ctor()
end

function ArmsDrillRankRewardCell:initView()
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
end

function ArmsDrillRankRewardCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function ArmsDrillRankRewardCell:refreshCell( info, idx )
    self.ui.m_sprBG0:setSpriteFrame(CCLoadSprite:call("loadResource", 'anni11NA_frame_bg_cell.png'))
    self.m_data = info
    self.m_index = idx+1
    for i=1,3 do
        self.ui["m_numspr"..i]:setVisible(self.m_index == i)
    end
    self.ui.m_numText:setVisible(self.m_index > 3)  
    if self.m_index > 3 then
        self.ui.m_numText:setString(info.rankStr)
    end

    self.rewardId = info.rewardId
    self:checkRewardId()
end

function ArmsDrillRankRewardCell:checkRewardId()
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

function ArmsDrillRankRewardCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{410.0,"icon_kuang.png",
    80,75,0.68,{cc.c3b(255, 255, 255),18},-5})
    self.ui.m_iconNode:addChild(tn)
end

return ArmsDrillRankRewardCell