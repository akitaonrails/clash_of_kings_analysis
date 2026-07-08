local FesActInviteNewPlayerRewardCell = class("FesActInviteNewPlayerRewardCell", cc.Node)

local default_max_title_witdh = 560
function FesActInviteNewPlayerRewardCell:create(bindRewardId)
	local node = FesActInviteNewPlayerRewardCell.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerRewardCell_ui"):create(node, 0)
	if node:initNode(bindRewardId)then
		return node
	end
end

function FesActInviteNewPlayerRewardCell:initNode(bindRewardId)
	dump(bindRewardId,"FesActInviteNewPlayerRewardCell:initNode~~~~")
	self.m_bindRewardId = bindRewardId
	local fontsize = 18 + 1
	repeat
		fontsize = fontsize - 1
		self.ui.m_titleLabel:setSystemFontSize(fontsize)
	until(self.ui.m_titleLabel:getContentSize().width <= default_max_title_witdh or fontsize <= 10)
	self:setReward(self.m_bindRewardId, true)
	return true
end

function FesActInviteNewPlayerRewardCell:setReward( rewardId, requestFromServer )
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listView", rewardData)
    elseif requestFromServer then
        GlobalData:call("requestRewardData", rewardId)
    end
end

function FesActInviteNewPlayerRewardCell:onEnter(  )
	local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.m_bindRewardId and self.m_bindRewardId == rewardId then
            self:setReward(rewardId, false)
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function FesActInviteNewPlayerRewardCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return FesActInviteNewPlayerRewardCell