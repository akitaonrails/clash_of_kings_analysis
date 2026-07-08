--@Description: 组队邀请界面（步骑弓车四个活动共用界面）
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-02 10:51:07

local TeamInviteView = class("TeamInviteView",PopupBaseView)
local PlayerItemNode = Drequire("game.knightActivity.teamBattle.PlayerItemNode")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local playerNum = 3 --3V3

--@description: 
--@param : controller:活动数据类
--@return: view
function TeamInviteView:create(controller)
    local view = TeamInviteView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KnightTeamInviteView.ccbi",5,nil,true,{"onClickClose","onClickFaqBtn","onClickMessageBtn","onClickCountryBtn","onClickMatchBtn"})
    if view:initView(controller) then
        return view
    end
end

function TeamInviteView:initView(controller)
    self.controller = controller
    self:initLayout()
    self.controller:reqInviteTeamData()
    self.timeCount = 2 --2s自动切换匹配界面
    self.ui.m_titleTxt:setString(getLang("682024"))--682024=组队PK
    self.ui.m_actTitleLbl:setString(self.controller:getObjName())   
    if string.isNilOrEmpty(self.controller:getFaqId()) then
        self.ui.m_faqBtn:setVisible(false)
    end
    return true
end

--添加界面元素，子活动，进度条
function TeamInviteView:initLayout( )
    --682029=开始匹配 682030=组队邀请 682028=世界召集
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_countryBtn, getLang("682028"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_matchBtn, getLang("682029"))
    local time = getTimeStamp()
    local uid = PlayerInfoController:getUid()
    local key = uid.."_KnightAct_inviteCD"
    self._cdTime = atoi(cc.UserDefault:getInstance():getStringForKey(key, ""))

    local viewSize = self.ui.m_nodeList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(scrollView)
    self.scrollView = scrollView
    if viewSize.height > 800 then
        self.scrollView:setTouchEnabled(false)
    end
    self:addPlayerList()
end

function TeamInviteView:onEnter( )
    self:registerUpdate()
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.updateInviteView)
    registerScriptObserver(self,self.teamKicked,KnightActConstData.NOTIFI.teamKicked)
end

function TeamInviteView:onExit( )
    self:unregisterUpdate()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateInviteView)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.teamKicked)
end

function TeamInviteView:refreshView( )
    self.ui.m_tipsLabel:setString("")
    self.ui.m_matchBtn:setEnabled(true)
    self.autoOpenMatchView = false
    self.ui.m_buttonNode:setVisible(true)
    self.m_playerData = self.controller:getGroupPlayerData()
    local leaderUid = self.controller:getTeamLeaderUid()
    self.isLeader = PlayerInfoController:getUid() == leaderUid
    --清空
    for i=1, playerNum do
        self.m_playerItemList[i]:clearPlayerInfo()
    end
    for k,v in pairs(self.m_playerData) do
        v.isLeader = self.isLeader
        self.m_playerItemList[k]:setPlayerData(v)
    end
    if not self.isLeader then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_matchBtn, getLang("682038"))--682038=退出
    end
    if self.controller:isMatching() then        
        self.autoOpenMatchView = true
        self:registerUpdate()
        self.ui.m_buttonNode:setVisible(false)
    else        
        self:cheackIsTimeInvald()
    end
end

function TeamInviteView:cheackIsTimeInvald()
    --最后十分钟不能进入匹配
    if (self.controller:getEndTime() - getTimeStamp()) <= 10*60 then
        self.ui.m_tipsLabel2:setVisible(true)
        self.ui.m_tipsLabel2:setString(getLang("682106"))
        if self.isLeader then
            self.ui.m_matchBtn:setEnabled(false)
        end
        return false
    else
        self.ui.m_tipsLabel2:setVisible(false)
        return true
    end
end

function TeamInviteView:addPlayerList( )
    self.m_playerItemList = {}
    local x = 100
    local y = self.ui.m_nodeList:getContentSize().height/2 + 30
    local offset_y = 150    
    local center = (playerNum+1)/2    
    for i=1,playerNum do
        local itemNode = PlayerItemNode:create({type=1,removeFuncall = function(playerInfo)
            self:removeFuncall(playerInfo)
        end
        ,inviteFuncall=function(  )
            self:inviteFuncall()
        end})
        itemNode:setTag(i)
        table.insert(self.m_playerItemList,itemNode)
        itemNode:setPosition(ccp(x,y + (center-i)*offset_y ))
        self.scrollView:addChild(itemNode)
    end
end

--@desc:队长踢人操作
function TeamInviteView:removeFuncall(playerInfo)
    local uid = playerInfo.uid
    if self.isLeader then
        self.controller:reqQuitTeam(uid)
    end
end

function TeamInviteView:inviteFuncall( )    
    self.controller:openInvitePlayerListView()
end

function TeamInviteView:onClickClose( )
    local t = self.controller:getGroupPlayerData()
    if self.isLeader and #t <= 1 then
        self.controller:reqQuitTeam()
    end
    PopupViewController:call("goBackPopupView")
end

function TeamInviteView:teamKicked( )
    PopupViewController:call("goBackPopupView")
end

--FAQ
function TeamInviteView:onClickFaqBtn( )
    local id = self.controller:getFaqId()
    FaqHelper:call("getInstance"):call("showSingleFAQ", id)
end

--打开国家聊天频道
function TeamInviteView:onClickMessageBtn()
	ChatController:call("openChatViewUI")
end

function TeamInviteView:onClickCountryBtn()
    local time = getTimeStamp()
    local uid = PlayerInfoController:getUid()
    local key = uid.."_KnightAct_inviteCD"
    cc.UserDefault:getInstance():setStringForKey(key, time)
    cc.UserDefault:getInstance():flush()
    self._cdTime = time
    local allianceId = PlayerInfoController:getAllianceId()
    self.controller:sendInviteMessageToChat(self.controller:getObjId(),{channelType=1,channelId=allianceId})
    self:registerUpdate()
end

--@desc:请求开始匹配
function TeamInviteView:onClickMatchBtn()
    self.ui.m_matchBtn:setEnabled(false)
    if not self:cheackIsTimeInvald() then
        return
    end
    if self.isLeader then
        self.controller:reqBeginMatching()
    else
        self.controller:reqQuitTeam()
    end
end

--注册定时器
function TeamInviteView:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0) 
end

--销毁定时器
function TeamInviteView:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function TeamInviteView:update(dt)
    local lessTime = 5*60 - (getTimeStamp() - self._cdTime)
    if lessTime < 0 then
        self.ui.m_countryBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_countryBtn, getLang("682028"))
        if not self.autoOpenMatchView then
            self:unregisterUpdate()
        end
    else
        self.ui.m_countryBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_countryBtn, CC_SECTOA(lessTime))
    end
    if self.autoOpenMatchView then
        self.timeCount  = self.timeCount - 1
        self.ui.m_tipsLabel:setString(getLang("682026",tostring(self.timeCount))) --682026={0}秒后进入
        if self.timeCount <= 0 then
            self:unregisterUpdate()
            self.controller:openMatchView()
        end
    end
end

return TeamInviteView