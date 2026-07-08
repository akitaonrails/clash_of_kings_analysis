local MyTeamView = class("MyTeamView", PopupBaseView)

function MyTeamView:create()
    return MyTeamView.new()
end

function MyTeamView:ctor(teamUid)
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.nowCnt = 0
    self.maxCnt = 0
    self.power = 0
    --自己是否是队长
    self.captain = false

    --查看别人队伍成员
    self.teamUid = teamUid

    Drequire("game.worldCraft.match.MyTeamView_ui"):create(self, 1)
    self:initView()
end

function MyTeamView:initView()
    self:reReqData()
    self:initRankNode()
    self.ui.m_listView._saveOriginOffset = true
    return true
end

function MyTeamView:initRankNode()
    self.ui.m_rankBtn:setVisible(true)

    local x = self.ui.m_text1:getPositionX()
    local size = self.ui.m_text1:getContentSize()

    self.ui.m_rankBtn:setPositionX(x + size.width / 2 + 28)
end

local function sort(m1, m2)
    if m1.captain == m2.captain then
        return atoi(m2.power) < atoi(m1.power)
    else
        return atoi(m2.captain) < atoi(m1.captain)
    end
end

function MyTeamView:refreshView(param)   
    local data = dictToLuaTable(param)
    -- dump(data, "refreshView")
    
    if data.max then self.maxCnt = atoi(data.max) end
    if data.now then self.nowCnt = atoi(data.now) end
    if data.power then self.power = atoi(data.power) end

    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")

    if data.members then
        local function expireCallback(uid) self:expireMember(uid) end 
        local function leaveCallback() self:onClickLeave() end
        
        table.sort(data.members, sort)
        self.members = data.members
        self.captain = (self.members[1].uid == mineUid and self.members[1].captain == "1")

        for _, member in ipairs(self.members) do
            member.expireCb = expireCallback
            member.leaveCb = leaveCallback
            member.expire = self.captain
        end

        self.ui:setTableViewDataSource("m_listView", self.members)
    end

    self.ui.m_memberCntLabel:setString(getLang("45000322", self.nowCnt, self.maxCnt))
    self.ui.m_powerLabel:setString(getLang("45000263", CC_CMDITOA(self.power)))

    if self.captain then
        self.ui.m_dimissBtn:setVisible(true)
        self.ui.m_checkApplyBtn:setVisible(true)
        self.ui.m_applyTipSp:setVisible(data.apply == "1")
        self.ui.m_leaveBtn:setVisible(false)
    else
        self.ui.m_dimissBtn:setVisible(false)
        self.ui.m_checkApplyBtn:setVisible(false)
        self.ui.m_leaveBtn:setVisible(true)
    end
end

function MyTeamView:expireMember(uid)
    self.ctrl:expireMember(uid)
end

function MyTeamView:expireHandler(param)
    local data = dictToLuaTable(param)
    
    local rmIdx = 0
    local expireUid = data.infoDic.uid
    
    for index, member in ipairs(self.members) do
        if member.uid == expireUid then
            rmIdx = index
            break
        end
    end

    table.remove(self.members, rmIdx)
    self.ui:setTableViewDataSource("m_listView", self.members)

    if data.now then self.nowCnt = atoi(data.now) end
    self.ui.m_memberCntLabel:setString(getLang("45000322", self.nowCnt, self.maxCnt))
end

function MyTeamView:dismissHandler()
    self:call("closeSelf")

    local view = Drequire("game.worldCraft.match.TeamListView"):create()
    PopupViewController:addPopupInView(view)
end

function MyTeamView:leaveTeamHandler()
    self:call("closeSelf")

    local view = Drequire("game.worldCraft.match.TeamListView"):create()
    PopupViewController:addPopupInView(view)
end

function MyTeamView:reReqData()
    self.ctrl:reqMyTeam()
end

function MyTeamView:onEnterFrame()
    local organize = self.ctrl:getDataByKey("organize")
    if organize and organize.endTime then
        local now = GlobalData:call("getTimeStamp")
        local endTime = atoi(organize.endTime) / 1000
        local remain = endTime - now
        if remain < 0 then remain = 0 end

        self.ui.m_timeLabel:setString(format_time(remain))
    end
end

function MyTeamView:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refreshView, "msg.craft.myTeam")
    registerScriptObserver(self, self.expireHandler, "msg.craft.expireMember")
    registerScriptObserver(self, self.dismissHandler, "msg.craft.dismissTeam")
    registerScriptObserver(self, self.leaveTeamHandler, "msg.craft.leaveTeam")
    registerScriptObserver(self, self.reReqData, "msg.craft.checkApplyExit")
end

function MyTeamView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.myTeam")
    unregisterScriptObserver(self, "msg.craft.expireMember")
    unregisterScriptObserver(self, "msg.craft.dismissTeam")
    unregisterScriptObserver(self, "msg.craft.leaveTeam")
    unregisterScriptObserver(self, "msg.craft.checkApplyExit")
end

function MyTeamView:onClickCheck()
    local view = Drequire("game.worldCraft.match.CheckApplyView"):create()
    PopupViewController:addPopupView(view)
end

function MyTeamView:onClickDismiss()
    local function confirm() self:doDissMiss() end
    YesNoDialog:call("showYesNoFun", getLang("45000332"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function MyTeamView:doDissMiss()
    self.ctrl:dismissTeam()
end

function MyTeamView:onClickLeave()
    self.ctrl:leaveTeam()
end

function MyTeamView:onClickRank()
    local title, config = self.ctrl:getRankData()

    local function rankCreator(size)
        return Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                    config.id, config.name, size
                )        
    end
    
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):addCommonRankPopupView(title, rankCreator)
    if rankView then
        PopupViewController:addPopupInView(rankView)
    end
end

return MyTeamView