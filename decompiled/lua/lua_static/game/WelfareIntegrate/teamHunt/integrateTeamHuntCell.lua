--[[ 
    怪物猎人奖励单元格
    2020.4.27   Awen
 ]]
local integrateTeamHuntCell = class("integrateTeamHuntCell", function() return cc.Layer:create() end)

function integrateTeamHuntCell:create()
    local view = integrateTeamHuntCell.new()
    Drequire("game.WelfareIntegrate.teamHunt.integrateTeamHuntCell_ui"):create(view)
    return view
end

function integrateTeamHuntCell:refreshCell(info, idx)
    self.data = info
    -- 标题
    self.ui.m_labelTitle:setString(getLang(info.title, info.max))
    -- 进度
    self.ui.m_labelProcess:setString(getLang("133266", tostring(info.cur or "0"), info.max))--133266=进度:{0}/{1}

    local status = atoi(info.status)
    if status == 0 then      -- 未完成
        self.ui.m_btnGo:setVisible(true)
        self.ui.m_btnReward:setVisible(false)
    elseif status == 1 then  -- 可领取
        self.ui.m_btnGo:setVisible(false)
        self.ui.m_btnReward:setVisible(true)
        self.ui.m_btnReward:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward, getLang("101313"))    --101313=领取
    elseif status == 2 then  -- 已领取
        self.ui.m_btnGo:setVisible(false)
        self.ui.m_btnReward:setVisible(true)
        self.ui.m_btnReward:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward, getLang("101312"))    --101312=已领取
    end

    self.rewardId = info.rewardId
    self.rewardTable = false
    self:setReward()
end

function integrateTeamHuntCell:setReward()
    if self.rewardId and not self.rewardTable then
        local rewards = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
        rewards = arrayToLuaTable(rewards)
        if rewards and #rewards > 0 then
            self.rewardTable = true
            self.ui:setTableViewDataSource("m_tableView", rewards)
        else
            GlobalData:call("requestRewardData", self.rewardId)
        end
    end
end

function integrateTeamHuntCell:onEnter(  )
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.rewardId and self.rewardId == rewardId then
            self:setReward()
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

end

function integrateTeamHuntCell:onExit(  )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function integrateTeamHuntCell:onClickBtnGo()
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.data.goType,self.data.go)
end

function integrateTeamHuntCell:onClickBtnReward()
    require("game.WelfareIntegrate.teamHunt.integrateTeamHuntController").getInstance():reqTaskReward(self.data.taskId)
end

return integrateTeamHuntCell