local DonateRankView = class("DonateRankView",
function ( )
    -- return PopupBaseView:create()
    return cc.Layer:create()
end)

DonateRankView.__index = DonateRankView

function DonateRankView:create(viewSize)
    local view = DonateRankView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "57153_face_5")
    Drequire("game.activity.DonateRank.DonateRankView_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function DonateRankView:ctor()
    self.ctl = Drequire("game.activity.DonateRank.DonateRankController").new()
end

function DonateRankView:initView()
    
    self.ui.m_picBg:setSpriteFrame(CCLoadSprite:call("loadResource", "57153_ad_5.png"))
    -- self.rankType = "all"
    -- -- self.topShowType = "face"
    -- self:onBtnSwitchLeft()
    
    -- self.ui.m_btnAll:setEnabled(false)
    -- self.ui.m_btnLocal:setEnabled(true)

    -- self:refreshRankList()
    -- self:onClickBtnAll()
    return true
end

function DonateRankView:onEnter()
    -- registerScriptObserver(self,self.updateRankListData,"msg.CommonRankView.getLocalPlayerRank")
    
    -- if self.timerId then
    --     XEvtTimer:cancelTimer(self.timerId)
    -- end
    -- self.timerId = XEvtTimer:delayTimer(0.5, function()
    --     self:refreshTimerView()
    -- end)
    -- self:refreshTimerView()
end

function DonateRankView:onExit()
    -- unregisterScriptObserver(self,"msg.CommonRankView.getLocalPlayerRank")
    -- if self.timerId then
    --     XEvtTimer:cancelTimer(self.timerId)
    -- end
end

function DonateRankView:refreshPicView()
    local node
    if self.topShowType == "face" then
        node = self:createSkinNode()
    else
        node = self:createHeadNode()
    end

    self.ui.m_picNode:removeAllChildren()
    if node then
        self.ui.m_picNode:addChild(node)
    end
end

function DonateRankView:refreshRankList()
    self.ui.m_listNode:removeAllChildren()

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local selfId = playerInfo:getProperty("uid")

    local viewType = 1
    if self.rankType == "all" then
        viewType = 2
    end
    local params = {
        type = "kingdom_task",
        viewType = viewType,
        viewSize = self.ui.m_listNode:getContentSize(),
        pageSize = 100,
        selfId = selfId,
    }
    self.rankListView = Drequire("game.CommonPopup.commonRank.CommonRankView"):create(params)
    self.ui.m_listNode:addChild(self.rankListView)

    self:refreshPicView()

    -- 650271=本王国捐献积分排名第一的玩家，将代表王国开启传送门，获得本王国唯一的奖励
    -- 650272=全王国捐献积分排名第一的玩家，是王国的守护神，将获得全王国唯一的奖励与无上的荣耀。
    if self.rankType == "all" then
        self.ui.m_descLabel:setString(getLang("650272"))
    else
        self.ui.m_descLabel:setString(getLang("650271"))
    end
end

-- function DonateRankView:refreshTimerView()
--     local endAt = self.ctl:getActivityEndAt()
--     local now = getWorldTime()
    
--     if endAt and now < endAt then
--         self.ui.m_timeLabel:setString(getLang("105805", format_time(endAt - now)))
--     else
--         self.ui.m_timeLabel:setString(getLang("4249604"))
--     end
-- end

function DonateRankView:onClickBtnAll()
    self.rankType = "all"
    -- self.topShowType = "face"
    self:onBtnSwitchLeft()

    -- self.ui.m_btnAll:setEnabled(false)
    -- self.ui.m_btnLocal:setEnabled(true)

    self:refreshRankList()
end

function DonateRankView:onClickBtnLocal()
    self.rankType = "local"
    -- self.topShowType = "face"
    self:onBtnSwitchLeft()

    -- self.ui.m_btnAll:setEnabled(true)
    -- self.ui.m_btnLocal:setEnabled(false)
    
    self:refreshRankList()
end

function DonateRankView:onBtnSwitchLeft()
    self.topShowType = "face"
    self.ui.m_btnSwtichLeft:setVisible(false)
    self.ui.m_btnSwtichRight:setVisible(true)
    self:refreshPicView()
end

function DonateRankView:onBtnSwitchRight()
    self.topShowType = "head"
    self.ui.m_btnSwtichLeft:setVisible(true)
    self.ui.m_btnSwtichRight:setVisible(false)
    self:refreshPicView()
end

function DonateRankView:onClickSwitchSp()
    if self.topShowType == "face" then
        self:onBtnSwitchRight()
    else
        self:onBtnSwitchLeft()
    end
end

-- function DonateRankView:onClickBtnFaq()
-- 	local params = {}
--     params.title = getLang("650269") --102271=详情
--     params.info = getLang("650270")
--     local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
--     PopupViewController:addPopupView(view)
-- end

function DonateRankView:createHeadNode()
    local viewSize = self:getContentSize()
    -- local info = self.ctl:getTopPlayerInfo()
    if self.rankListView then
        local type =  self.rankType == "all" and "group" or "local"
        local info = self.rankListView.ctl:getTopPlayerData(type)
        -- dump(info, "DonateRankView:createHeadNode")
        if info then
            local params = {
                playerUid = info.u_info.uid,
                playerName = info.u_info.name,
                allianceName = info.u_info.allianceName,
                -- tipLabel = getLang("182219"),
                head_pic = info.u_info.pic,
                head_picVer = info.u_info.picVer,
                picfraId = info.u_info.picfraId,
            }
            -- dump(params, "DonateRankView:params")
            local node = Drequire("game.CommonPopup.RankActComponent.RankActKingHeadCell"):create(viewSize, params)
            -- node:setAnchorPoint(ccp(0.5, 0.5))
            node:setPosition(ccp(-320, 100))
            return node
        end
    end
end

function DonateRankView:createSkinNode()
    local faceName = self.ctl:getTopFaceName(self.rankType)
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(faceName)
    avatarShow:setScale(0.6)
    return avatarShow
end

return DonateRankView