

local KingdomMilepostTaskRewardRankCell = class("KingdomMilepostTaskRewardRankCell", function ()
	return cc.Layer:create()
end)

function KingdomMilepostTaskRewardRankCell:create()
	local view = KingdomMilepostTaskRewardRankCell.new()
	Drequire("game.KingdomMilepost.details.KingdomMilepostTaskRewardRankCell_ui"):create(view, 0)
	return view
end

--本地是rankRewards [ {}, {index="1-1", rewardId="222222"} ]
function KingdomMilepostTaskRewardRankCell:refreshCell(info, idx)
    self.data = info
    self.ui.m_index:setString(info.index)
    registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
    self:justUpdateRewardIcon()
end

function KingdomMilepostTaskRewardRankCell:justUpdateRewardIcon()
    if self.data == nil then 
        return
    end
    local  rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardId))
    if  table.isNilOrEmpty(rewards) then
        unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
        registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardId)
    else
        self.ui:setTableViewDataSource("m_list", rewards)
        unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    end
end

function KingdomMilepostTaskRewardRankCell:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

return KingdomMilepostTaskRewardRankCell