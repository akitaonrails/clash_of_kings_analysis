ActivityTYController = class("ActivityTYController")

local _instance = nil

function ActivityTYController.getInstance()
    if _instance == nil then
        _instance = ActivityTYController.new();
    end
    return _instance;
end

function ActivityTYController:ctor()
	self.m_rewarditem_list = {}--福袋奖励列表
	self.m_reward_list = {}

end

function ActivityTYController:praseHappyBag( tbl)
	self.m_rewarditem_list = {}
	self.m_reward_list = {}
	self.m_rewarditem_list = tbl.params.itemid
	self.end_Time = tbl.params.endtime
	self.rate = tbl.params.rate
	self.rategold = tbl.params.rategold
	self.refreshgold = tbl.params.refreshgold
	self.cost = tbl.params.cost
end

function ActivityTYController:setRateScale( rate )
	self.rate = tbl.params.rate
end

function ActivityTYController:addRewardData( value )
	if value == nil then 
		return
	end
	local index = #self.m_reward_list + 1
	table.insert(self.m_reward_list,index,value)
end

function ActivityTYController:openActivityThreeYearPopupView()
	local view = require("game.ThreeYearsActivity.HappyBag.ActivityThreeYearPopupView"):create()
	PopupViewController:call("addPopupView", view)
end

function ActivityTYController:addReward( )
	if self.m_reward_list ~= nil then
		dump(self.m_reward_list,"addReward self.m_reward_list")
		local rwdArr = luaToArray(self.m_reward_list)
        PortActController:call("flyReward", rwdArr, true)
        RewardController:call("retReward", rwdArr)
        CCSafeNotificationCenter:postNotification("msg_refreash_tool_data")
    end
end

return ActivityTYController
