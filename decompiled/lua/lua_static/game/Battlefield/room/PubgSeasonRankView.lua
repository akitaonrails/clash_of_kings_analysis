local PubgSeasonRankView = class("PubgSeasonRankView", PopupBaseView)

function PubgSeasonRankView:ctor(config)
    Drequire("game.Battlefield.room.PubgSeasonRankView_ui"):create(self, 0)
    self:initView(config)
end

function PubgSeasonRankView:initView(config)
    local winSize = self.ui.m_listNode:getContentSize()
    local params = {
        protocol  = "pubgV2.team_rank_info",
        pageProtocol = "pubgV2.team_rank_page",
        type = "PubgPhaseRank",
        xmlId = "52098818",
        viewType = 2,
        viewSize = winSize,
        selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid"),
    }
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
    self.m_rankViewNode = rankView:create(params)
    self.m_rankViewNode.ui.m_serchNode:setVisible(false)
    self.m_rankViewNode:setPhaseButtonVisible(false)
    self.m_rankViewNode:setPosition(cc.p(0, winSize.height - self.m_rankViewNode:getContentSize().height))
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(self.m_rankViewNode)

    if config.seasonState then
        self.ui.m_nodeSeason:setVisible(true)
        self.seasonState = config.seasonState
        self.startTime = config.startTime
        self.duration = config.duration
        self.endTime = config.endTime
        if self.scheduler then
            self:getScheduler():unscheduleScriptEntry(self.scheduler)
            self.scheduler = nil
        end
        self:updateView()
        self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateView() end, 1, false)
    else
        self.ui.m_nodeSeason:setVisible(false)
    end
end

function PubgSeasonRankView:updateView()
    local stamp = getTimeStamp()
    if self.seasonState == "FIGHT" then
        if stamp < self.duration then
            self.ui.m_labelSeasonTip:setString(getLang("52145801", format_time(self.duration - stamp))) --52145801=赛季结束时间：{0}
        else
            self.ui.m_labelSeasonTip:setString(getLang("52145802", format_time(self.endTime - stamp))) --52145802=休赛期
        end
    elseif stamp < self.endTime then
        self.ui.m_labelSeasonTip:setString(getLang("52145802", format_time(self.endTime - stamp))) --52145802=休赛期
    end
end

function PubgSeasonRankView:onEnter()
    self:setTitleName(getLang("45000316"))  --45000316=排行榜
end

function PubgSeasonRankView:onExit()
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
        self.scheduler = nil
    end
end

function PubgSeasonRankView:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    local phaseNode = Drequire("game.Battlefield.room.PhaseRankNode").new(self.size)
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(phaseNode)
end

function PubgSeasonRankView:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    local winNode = Drequire("game.Battlefield.room.WinRankNode").new(self.size)
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(winNode)
end

function PubgSeasonRankView:onClickPage3()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    local killNode = Drequire("game.Battlefield.room.KillRankNode").new(self.size)
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(killNode)
end

return PubgSeasonRankView