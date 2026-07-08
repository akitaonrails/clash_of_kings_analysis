-- 佣兵小队主node
local FestivalActivitiesMercenarySquadNode = class("FestivalActivitiesMercenarySquadNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadNode_ui"

function FestivalActivitiesMercenarySquadNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
    self:initBase()
end

function FestivalActivitiesMercenarySquadNode:create(actId, ccb_ui)
	local node = FestivalActivitiesMercenarySquadNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesMercenarySquadNode:initNode( )
	return true
end

function FestivalActivitiesMercenarySquadNode:initBase()
    self.m_tab = 0
    self.nodeViewFileTbl = {
        "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamNode",
        "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadBountyGiftNode",
        "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadCircleTaskNode"
    }
    self.nodeStatusFile = "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamStatusNode"
    -- self.nodeViewTbl = {}

    self.listSize = self.ui.m_subListNode:getContentSize()
    self.isDataBack = false
    self:reqData()
end

function FestivalActivitiesMercenarySquadNode:reqData()
    self.msCtrl:requestData("msInfo")
end

function FestivalActivitiesMercenarySquadNode:onEnter()
    registerScriptObserver(self, self.getActInfo, "MsgMercenarySquadInfoCommand")
    registerScriptObserver(self, self.getTeamInfo, "MsgCommonTeamInfoCommand")
    registerScriptObserver(self, self.getInvitedTeamInfo, "MsgCommonTeamMyinvitedCommand")
    registerScriptObserver(self, self.refreshView, "MsgCommonTeamCreateCommand")
    registerScriptObserver(self, self.refreshView, "MsgCommonTeamInviteYesCommand")
    registerScriptObserver(self, self.refreshView, "MsgCommonTeamQuitCommand")
    registerScriptObserver(self, self.refreshView, "MsgCommonTeamRemoveCommand")
    registerScriptObserver(self, self.dismissTeam, "MsgCommonTeamDismissCommand")
end

function FestivalActivitiesMercenarySquadNode:onExit()
    unregisterScriptObserver(self, "MsgMercenarySquadInfoCommand")
    unregisterScriptObserver(self, "MsgCommonTeamInfoCommand")
    unregisterScriptObserver(self, "MsgCommonTeamMyinvitedCommand")
    unregisterScriptObserver(self, "MsgCommonTeamCreateCommand")
    unregisterScriptObserver(self, "MsgCommonTeamInviteYesCommand")
    unregisterScriptObserver(self, "MsgCommonTeamQuitCommand")
    unregisterScriptObserver(self, "MsgCommonTeamRemoveCommand")
    unregisterScriptObserver(self, "MsgCommonTeamDismissCommand")
end

function FestivalActivitiesMercenarySquadNode:onClickMemberManager()
	local view = Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamView"):create({type=1})
    PopupViewController:call("addPopupView", view)
end

function FestivalActivitiesMercenarySquadNode:onClickInvite()
	local view = Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamView"):create({type=2})
    PopupViewController:call("addPopupView", view)
end

function FestivalActivitiesMercenarySquadNode:onClickCreateTeam()
    local view = Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadCreateTeamView"):create()
    PopupViewController:call("addPopupView", view)
end

function FestivalActivitiesMercenarySquadNode:onClickQuitTeam()
	self.msCtrl:requestData("quit", {tp="sworn", teamUUID=self.msCtrl.myTeamUUID})
end

function FestivalActivitiesMercenarySquadNode:onClickTaskList()
	local view = Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTaskListView"):create()
    PopupViewController:call("addPopupView", view)
end

function FestivalActivitiesMercenarySquadNode:onBtnTeamClick()
	self:setViewByTab(1)
end

function FestivalActivitiesMercenarySquadNode:onBtnTaskGiftClick()
	self:setViewByTab(2)
end

function FestivalActivitiesMercenarySquadNode:onBtnCircleTaskClick()
	self:setViewByTab(3)
end

function FestivalActivitiesMercenarySquadNode:setViewByTab(tab)
    if tab == self.m_tab and self.isDataBack == false then
        return 
    end
    self.m_tab = tab
    self.ui.m_btnTeam:setEnabled(tab ~= 1)
    self.ui.m_btnTaskGift:setEnabled(tab ~= 2)
    self.ui.m_btnCircleTask:setEnabled(tab ~= 3)

    self.ui.m_btnMemberManager:setVisible(false)
    self.ui.m_btnInvite:setVisible(false)
    self.ui.m_btnInvite:setEnabled(true)
    self.ui.m_btnCreateTeam:setVisible(false)
    self.ui.m_btnQuitTeam:setVisible(false)
    self.ui.m_btnTaskList:setVisible(false)

    self.ui.m_subListNode:removeAllChildren()
    local now = WorldController:call("getInstance"):call("getTime")
    local view = nil
    if now/1000 < self.msCtrl.taskOpen then 
        if tab == 2 or tab == 3 then -- 任务未开始
            view = Drequire(self.nodeStatusFile):create({type=1})
        else
            view = Drequire(self.nodeViewFileTbl[tab]):create(self.listSize)
            if self.msCtrl.hasTeam then
                if self.msCtrl.isLeader then
                    self.ui.m_btnMemberManager:setVisible(true)
                    self.ui.m_btnInvite:setVisible(true)
                    if self.msCtrl:getTeamMemMaxNum() <= #self.msCtrl.myTeamInfo then
                        self.ui.m_btnInvite:setEnabled(false)
                    end
                else
                    self.ui.m_btnQuitTeam:setVisible(true)
                end
            else
                self.ui.m_btnCreateTeam:setVisible(true)
            end
        end
    else
        if table.isNilOrEmpty(self.msCtrl.myTeamInfo) 
        or  #self.msCtrl.myTeamInfo < self.msCtrl:getTaskActTeamMemNum() then -- 任务开始了未组队或者人数未达到要求
            view = Drequire(self.nodeStatusFile):create({type=2})
        else
            if tab == 1 then -- 任务开始无法组队
                view = Drequire(self.nodeStatusFile):create({type=3})
            else
                view = Drequire(self.nodeViewFileTbl[tab]):create(self.listSize)
                if tab == 3 then 
                    self.ui.m_btnTaskList:setVisible(true)
                end
            end
        end
    end 

    self.ui.m_subListNode:addChild(view)
end

function FestivalActivitiesMercenarySquadNode:getActInfo(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "FestivalActivitiesMercenarySquadNode:getActInfo", 10)
    local now = WorldController:call("getInstance"):call("getTime")
    self.msCtrl.theRegistTime = tonumber(tbl.theRegistTime) or 0
    self.msCtrl.theSwornTime = tonumber(tbl.theSwornTime) or 0
    if now/1000 >= atoi(tbl.activityOpen) and now/1000 < atoi(tbl.activityClose) then
        self.msCtrl:setTaskOpen(tbl.taskOpen)
        self.msCtrl:requestData("info", {tp="sworn"})
    else
        self.isDataBack = true
        self:setViewByTab(1)
    end
end

function FestivalActivitiesMercenarySquadNode:getTeamInfo(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "FestivalActivitiesMercenarySquadNode:getTeamInfo", 10)
    self.msCtrl:setAllTeamInfo(tbl)
    if table.isNilOrEmpty(self.msCtrl.myTeamInfo) then -- 未组队时请求被邀请的信息
        self.msCtrl:requestData("myinvite", {tp="sworn"})
    else
        self:setViewByTab(1)
        self.isDataBack = true
    end
end

function FestivalActivitiesMercenarySquadNode:getInvitedTeamInfo(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "FestivalActivitiesMercenarySquadNode:getInvitedTeamInfo", 10)
    self.msCtrl:setMyInvitedTeamInfo(tbl)
    self.isDataBack = true
    self:setViewByTab(1)
end

function FestivalActivitiesMercenarySquadNode:refreshView()
    self.m_tab = 0
    self:reqData()
end

function FestivalActivitiesMercenarySquadNode:dismissTeam()
    self.m_tab = 0
    self.msCtrl:dismissTeam()
    self.isDataBack = true
    self:setViewByTab(1)
end

function FestivalActivitiesMercenarySquadNode:onClickTip()
    local text = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text))
    PopupViewController:addPopupView(view)
end

return FestivalActivitiesMercenarySquadNode