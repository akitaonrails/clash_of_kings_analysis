local TeamListView = class("TeamListView", PopupBaseView)

function TeamListView:create()
    return TeamListView.new()
end

function TeamListView:ctor()
    self.nowApply = 0
    self.maxApply = 0
    self.showSearchTip = false
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()

    Drequire("game.worldCraft.match.TeamListView_ui"):create(self, 1)
    self:initView()
end

function TeamListView:initView()
    self:initUI()
    self:reqData()
    self.ui.m_listView._saveOriginOffset = true

    return true
end

function TeamListView:reqData()
    self.ctrl:reqTeamList()
end

function TeamListView:initUI()
    
end

local function sort(team1, team2)
    if team1.state == team2.state then
        return atoi(team2.power) < atoi(team1.power)
    else
        return atoi(team2.state) < atoi(team1.state)
    end
end

function TeamListView:refreshView(params)
    local data = dictToLuaTable(params)

    if data.nowApply then self.nowApply = atoi(data.nowApply) end
    if data.maxApply then self.maxApply = atoi(data.maxApply) end

    local function applyCallback(uuid)
        if self.nowApply < self.maxApply then
            self:applyTeam(uuid)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000330", tostring(self.maxApply)))
        end
    end

    local function cancelCallback(uuid) self:cancelApply(uuid) end

    if data.teams then
        table.sort(data.teams, sort)

        for _, team in ipairs(data.teams) do
            team.applyCb = applyCallback
            team.cancelCb = cancelCallback
        end

        self.teams = data.teams
        self.ui:setTableViewDataSource("m_listView", self.teams)
    end

    if self.showSearchTip and table.getn(data.teams) == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000785"))
    end

    self.showSearchTip = true
end

function TeamListView:applyTeam(uuid)
    self.ctrl:applyTeam(uuid)
end

function TeamListView:cancelApply(uuid)
    self.ctrl:cancelApply(uuid)
end

function TeamListView:applyHandler(params)
    local data = dictToLuaTable(params)

    if data.nowApply then self.nowApply = atoi(data.nowApply) end
    if data.maxApply then self.maxApply = atoi(data.maxApply) end

    local applyUuid = data.infoDic.uuid

    for _, team in ipairs(self.teams) do
        if team.uuid == applyUuid then
            team.state = "1"
            break
        end
    end

    table.sort(self.teams, sort)
    self.ui:setTableViewDataSource("m_listView", self.teams)
end

function TeamListView:cancelHandler(params)
    local data = dictToLuaTable(params)

    if data.nowApply then self.nowApply = atoi(data.nowApply) end
    if data.maxApply then self.maxApply = atoi(data.maxApply) end

    local applyUuid = data.infoDic.uuid

    for _, team in ipairs(self.teams) do
        if team.uuid == applyUuid then
            team.state = "0"
            break
        end
    end

    table.sort(self.teams, sort)
    self.ui:setTableViewDataSource("m_listView", self.teams)
end

function TeamListView:createTeamHandler()
    self:call("closeSelf")

    local view = Drequire("game.worldCraft.match.MyTeamView"):create()
    PopupViewController:addPopupInView(view)
end

function TeamListView:onEnterFrame()
    local organize = self.ctrl:getDataByKey("organize")
    if organize and organize.endTime then
        local now = GlobalData:call("getTimeStamp")
        local endTime = atoi(organize.endTime) / 1000
        local remain = endTime - now
        if remain < 0 then remain = 0 end

        self.ui.m_timeLabel:setString(format_time(remain))
    end
end

function TeamListView:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refreshView, "msg.craft.teamList")
    registerScriptObserver(self, self.applyHandler, "msg.craft.applySuccess")
    registerScriptObserver(self, self.cancelHandler, "msg.craft.cancelSuccess")
    registerScriptObserver(self, self.createTeamHandler, "msg.craft.createTeam")
end

function TeamListView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.teamList")
    unregisterScriptObserver(self, "msg.craft.applySuccess")
    unregisterScriptObserver(self, "msg.craft.cancelSuccess")
    unregisterScriptObserver(self, "msg.craft.createTeam")
end

function TeamListView:onClickCreate()
    -- self.ctrl:createTeam()
    self.ui.m_createBtn:setEnabled(false)
    local view = Drequire("game.worldCraft.match.WorldCraftChooseTimeView"):create()
    PopupViewController:addPopupView(view)
end

function TeamListView:onClickRank()
    -- local title, config = self.ctrl:getRankData()

    -- local function rankCreator(size)
    --     return Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
    --                 config.id, config.name, size
    --             )        
    -- end
    
    -- local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):addCommonRankPopupView(title, rankCreator)
    -- if rankView then
    --     PopupViewController:addPopupInView(rankView)
    -- end

    -- 世界榜
    local view = Drequire("game.worldCraft.match.WorldCraftRankView"):create()
    PopupViewController:addPopupInView(view)
end

function TeamListView:onClickSearch()
    local view = Drequire("game.worldCraft.match.SearchTeamView"):create()
    PopupViewController:addPopupView(view)
end

function TeamListView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

return TeamListView