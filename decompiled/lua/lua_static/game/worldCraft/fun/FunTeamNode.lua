local FunTeamNode = class("FunTeamNode", Drequire("game.worldCraft.match.TeamNode"))

function FunTeamNode:reqData()
    self.matchCtrl:reqMyTeam(true)
end

function FunTeamNode:adjustNode() 
    self.ui.m_pointNode:setVisible(false)
    self.ui.m_textNode:setPositionY(self.ui.m_textNode:getPositionY() + 40)
    self.ui.m_rewardNode:setPositionY(self.ui.m_rewardNode:getPositionY() + 40)
    self.ui.m_ruleNode:setPositionY(self.ui.m_ruleNode:getPositionY() + 40)
    self.ui.m_ruleNode:setVisible(true)
    -- self.ui.m_rewardNode:setVisible(false)

    local size = self.ui.m_listBg:getContentSize()
    self.ui.m_listBg:setContentSize(cc.size(size.width, size.height + 40))
    self.ui.m_listNode:setContentSize(cc.size(size.width, size.height + 40))
end

function FunTeamNode:onEnterFrame(dt)
    local matchData = self.matchCtrl:getDataByKey("fun")

    local startTime = atoi(matchData.battleSt) / 1000
    local endTime = atoi(matchData.battleEt) / 1000
    local now = GlobalData:call("getTimeStamp")
    local applySt = atoi(matchData.applySt) / 1000
    local applyEt = atoi(matchData.applyEt) / 1000

    if applySt <= now and now < applyEt then
        self.ui.m_unOpenNode:setVisible(true)
        self.ui.m_openNode:setVisible(false)  

        local remain = applyEt - now
        self.ui.m_funLabel:setString(getLang("45000840", format_time(remain)))
        self.ui.m_funTipText:setString(getLang("45000843"))
    elseif applyEt <= now and now < startTime then
        self.ui.m_unOpenNode:setVisible(false)
        self.ui.m_openNode:setVisible(true)
        self.ui.m_battleBtn:setVisible(false)

        local remain = startTime - now
        self.ui.m_funLabel:setString(getLang("45000841", format_time(remain)))
        self.ui.m_timeLabel:setString(getLang("45000844"))
    elseif startTime <= now and now < endTime then
        self.ui.m_unOpenNode:setVisible(false)
        self.ui.m_openNode:setVisible(true)

        if matchData.applyState == "1" then
            self.ui.m_battleBtn:setVisible(true)
            self.ui.m_timeLabel:setString(getLang("45000845"))
            self.ui.m_timeLabel1:setString(getLang("690101"))
        else
            self.ui.m_battleBtn:setVisible(false)
            self.ui.m_timeLabel:setString(getLang("45000315"))
        end

        local remain = endTime - now
        self.ui.m_funLabel:setString(getLang("45000842", format_time(remain)))  
    else
        self.ui.m_funLabel:setVisible(false)
        self.ui.m_timeLabel:setString(getLang("660802"))
        self.ui.m_battleBtn:setEnabled(false)
    end

    -- if now < startTime then
    --     self.ui.m_funLabel:setString(getLang("45000304", format_time(startTime - now)))
    -- elseif startTime < now and now < endTime then
    --     self.ui.m_funLabel:setString(getLang("45000304", getLang("400000")))
    -- else
    --     self.ui.m_funLabel:setString(getLang("45000304", getLang("660802")))
    -- end

    if self.matchCtrl:isFunByeNow() then
        self.ui.m_unOpenNode:setVisible(false)
        self.ui.m_openNode:setVisible(true)

        self.ui.m_battleBtn:setEnabled(false)
        self.ui.m_timeLabel:setString(getLang("45000796"))
    end
end

function FunTeamNode:refreshApply()
    local matchData = self.matchCtrl:getDataByKey("fun")

    if matchData.applyState == "1" then
        self.ui.m_applyBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_applyBtn, getLang("45000290"))
        -- self.ui.m_cancalBtn:setVisible(true)
    else
        self.ui.m_applyBtn:setEnabled(true)
        -- self.ui.m_cancalBtn:setVisible(false)
    end
end

-- function FunTeamNode:refereshNode(param)
--     self.super.refereshNode(self, param)

--     self.ui.m_applyBtn:setEnabled(self.captain)
--     self.ui.m_cancalBtn:setEnabled(self.captain)
-- end

function FunTeamNode:signName()
    local captainName = self:getCaptainName()
    self.ui.m_nameLabel:setString(getLang("45000268", captainName))
end

function FunTeamNode:onEnter()
    self.super.onEnter(self)
    self:refreshApply()
    registerScriptObserver(self, self.refreshApply, "msg.craft.funApply")
end

function FunTeamNode:onExit()
    self.super.onExit(self)
    unregisterScriptObserver(self, "msg.craft.funApply")
end

function FunTeamNode:onClickBattle()
    self.battleCtrl:enterBattle(true)
end

function FunTeamNode:onClickManage()
    local view = Drequire("game.worldCraft.fun.FunMyTeamView"):create()
    PopupViewController:addPopupInView(view)
end

function FunTeamNode:onClickApply()
    self.matchCtrl:funApply(true)
end

function FunTeamNode:onClickCancel()
    self.matchCtrl:funApply(false)
end

return FunTeamNode