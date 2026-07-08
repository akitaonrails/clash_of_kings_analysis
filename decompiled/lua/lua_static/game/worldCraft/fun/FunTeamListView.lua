local FunTeamListView = class("FunTeamListView", Drequire("game.worldCraft.match.TeamListView"))

function FunTeamListView:create()
    return FunTeamListView.new()
end

function FunTeamListView:reqData()
    self.ctrl:reqTeamList(true)
end

function FunTeamListView:applyTeam(uuid)
    self.ctrl:applyTeam(uuid, true)
end

function FunTeamListView:cancelApply(uuid)
    self.ctrl:cancelApply(uuid, true)
end

function FunTeamListView:initUI()
    local addHeight = 50
    local bgSize = self.ui.m_bottomBg:getContentSize()
    self.ui.m_bottomBg:setContentSize(cc.size(bgSize.width, bgSize.height + addHeight))

    local x, y = self.ui.m_listView:getPosition()
    local size = self.ui.m_listView:getViewSize()
    self.ui.m_listView:setPosition(x, y + addHeight)
    self.ui.m_listView:setViewSize(cc.size(size.width, size.height - addHeight))

    local textAddHeight = 75
    self.ui.m_pLabelTTF65:setPositionY(self.ui.m_pLabelTTF65:getPositionY() + textAddHeight)
    self.ui.m_timeLabel:setPositionY(self.ui.m_timeLabel:getPositionY() + textAddHeight)

    self.ui.m_pLabelTTF65:setDimensions(0, 0)
    self.ui.m_timeLabel:setDimensions(0, 0)

    self.ui.m_rankBtn:setVisible(false)    
    self.ui.m_createBtn:setPositionX(320)
    self.ui.m_titleTxt:setString(getLang("671071"))
end

function FunTeamListView:createTeamHandler()
    self:call("closeSelf")

    local view = Drequire("game.worldCraft.fun.FunMyTeamView"):create()
    PopupViewController:addPopupInView(view)
end

function FunTeamListView:onEnterFrame()
    local matchData = self.ctrl:getDataByKey("fun")

    local startTime = atoi(matchData.battleSt) / 1000
    local endTime = atoi(matchData.battleEt) / 1000
    local now = GlobalData:call("getTimeStamp")
    local applySt = atoi(matchData.applySt) / 1000
    local applyEt = atoi(matchData.applyEt) / 1000

    self.ui.m_pLabelTTF65:setVisible(true)
    self.ui.m_timeLabel:setVisible(true)

    if applySt <= now and now < applyEt then
        local remain = applyEt - now
        self.ui.m_pLabelTTF65:setString(getLang("45000840", format_time(remain)))
        self.ui.m_timeLabel:setString(getLang("45000843"))

        self.ui.m_createBtn:setEnabled(true)
    elseif applyEt <= now and now < startTime then
        local remain = startTime - now
        self.ui.m_pLabelTTF65:setString(getLang("45000841", format_time(remain)))
        self.ui.m_timeLabel:setString(getLang("45000844"))

        self.ui.m_createBtn:setEnabled(false)
    elseif startTime <= now and now < endTime then
        local remain = endTime - now
        self.ui.m_pLabelTTF65:setString(getLang("45000842", format_time(remain)))  
        self.ui.m_timeLabel:setString(getLang("45000845"))

        self.ui.m_createBtn:setEnabled(false)
    else
        self.ui.m_pLabelTTF65:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
    end
end

function FunTeamListView:createTeamHandler()
    self:call("closeSelf")

    local view = Drequire("game.worldCraft.fun.FunMatchMainView"):create()
    PopupViewController:addPopupInView(view)
end

function FunTeamListView:onClickSearch()
    local view = Drequire("game.worldCraft.fun.FunSearchTeamView"):create()
    PopupViewController:addPopupView(view)
end

function FunTeamListView:onClickCreate()
    self.ctrl:createTeam(true)
    self.ui.m_createBtn:setEnabled(false)
end

return FunTeamListView