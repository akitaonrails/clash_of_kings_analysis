local StrongestLordBonusPointCell = class("StrongestLordBonusPointCell", function()
    return cc.Layer:create()
end)

function StrongestLordBonusPointCell:create()
	local view = StrongestLordBonusPointCell.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordBonusPointCell_ui"):create(view)
    view:initView()
	return view
end

function StrongestLordBonusPointCell:ctor()
    
end

function StrongestLordBonusPointCell:onEnter()
    
end

function StrongestLordBonusPointCell:initView()
    self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()
end

function StrongestLordBonusPointCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function StrongestLordBonusPointCell:refreshCell(info, index)
    self.m_info = info
    self.m_index = index + 1
    self.ui.m_lbDes:setString(getLang("52792809", info.needPoints))

    self.rewardId = info.rewardId
    local reward = GlobalData:call("getCachedRewardData", self.rewardId)
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    -- self.ui:setTableViewDataSource("m_tableView", rewardData)
                    self:setList(rewardData)
                end
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            -- self.ui:setTableViewDataSource("m_tableView", rewardData)
            self:setList(rewardData)
        end
    end

    self.ui.m_spFinished:setVisible(info.state == "2")
    if info.state == "0" then
        self.ui.m_rewardBtn:setEnabled(false)
    elseif info.state == "1" then
        self.ui.m_rewardBtn:setEnabled(true)
    elseif info.state == "2" then
        self.ui.m_rewardBtn:setEnabled(false)
    end
    if self.ui.m_rewardBtn:isEnabled() then
        self.ui.m_lbBtn:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_lbBtn:setColor(cc.c3b(220, 220, 220))
    end
end

function StrongestLordBonusPointCell:setList(rewardData)
    self.ui.m_iconNode:removeAllChildren()
    local width = self.ui.m_iconNode:getContentSize().width
    local tn = utils.getMultiRewardNode(rewardData,{width,"icon_kuang.png",
    68,80,0.9,{cc.c3b(255, 255, 255),16},0})
    self.ui.m_iconNode:addChild(tn)
end

function StrongestLordBonusPointCell:onBtnRewardClick()
    local log = "bestlord_rewards_"..self.m_info.needPoints
    LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", log)
    self.ctrl:reqGetReward(self.m_info.id)
end

return StrongestLordBonusPointCell