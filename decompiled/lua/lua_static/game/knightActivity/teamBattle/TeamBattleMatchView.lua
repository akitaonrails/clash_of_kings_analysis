--@Description: 匹配界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-03 11:19:54

local TeamBattleMatchView = class("TeamBattleMatchView",PopupBaseView)
local PlayerItemNode = Drequire("game.knightActivity.teamBattle.PlayerItemNode")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

local HeadNodeTag = {
    left = 1,
    right = 2
}

--@param : controller:活动数据类
--@return: view
function TeamBattleMatchView:create(controller)
    local view = TeamBattleMatchView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KnightTeamBattleMatchView.ccbi",5,nil,true,{"onClickClose","onClickFaqBtn","onClickCancelBtn"})
    if view:initView(controller) then
        return view
    end
end

function TeamBattleMatchView:initView(controller)
    self.controller = controller
    self:initLayout()
    self.ui.m_titleTxt:setString(getLang("682024"))--682024=组队PK
    self.ui.m_btnLbl:setString(getLang("682043"))--682043=取消
    self.ui.m_peopleNumLbl:setString("1/6")
    self.ui.m_actTitleLbl:setString(self.controller:getObjName())
    self.ui.m_matchStateLbl:setString(getLang("682041"))--682041=匹配中…
    if string.isNilOrEmpty(self.controller:getFaqId()) then
        self.ui.m_faqBtn:setVisible(false)
    end
    self.matchTimeCount = -1
    return true
end

--添加界面元素，子活动，进度条
function TeamBattleMatchView:initLayout( )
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
    if viewSize.height > 780 then
        self.scrollView:setTouchEnabled(false)
    end
    self:initPlayerNodes()

    --动画
    self.ui.m_spineNode:removeAllChildren()
    --plist
    local params = {}
    params.parNode = self.ui.m_spineNode    
    params.tblParticles = {"knightActMatching_star_blue.plist","knightActMatching_star_red.plist"}
    params.tblPositions = {ccp(300,0),ccp(-300,0)}   
    createParticlesNode(params)
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_KnightActMatching.atlas" 
    local skin_json = rootPath .. "sk_KnightActMatching.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if cktx then
        	cktx:setToSetupPose()
        	--blue_red
            cktx:setAnimation(0, "all", true)            
            self.ui.m_spineNode:addChild(cktx)
        end
    end    
end

--初始化列表和玩家node
function TeamBattleMatchView:initPlayerNodes( )
    self.m_myTeamItems = {}
    self.m_armyTeamItems = {}
    self.scrollView:getContainer():removeAllChildren()
    self.m_leftNode = cc.Node:create()
    self.m_leftNode:setTag(HeadNodeTag.left)
    self.m_rightNode = cc.Node:create()
    self.m_rightNode:setTag(HeadNodeTag.right)
    self.scrollView:addChild(self.m_leftNode)
    self.scrollView:addChild(self.m_rightNode)
    local y = self.ui.m_nodeList:getContentSize().height/2
    self.m_leftNode:setPosition(ccp(100,y))
    self.m_rightNode:setPosition(ccp(540,y))
    
    local offset_y = 150    
    local function addPlayerHead(pNode,type,num)
        local center = (num+1)/2
        for i=1, num do            
            local node = PlayerItemNode:create({type=type})
            node:setPositionY((center-i)*offset_y)
            node:setTag(i)
            if type == 2 then
                table.insert(self.m_myTeamItems,node)    
            else
                table.insert(self.m_armyTeamItems,node)                
            end
            pNode:addChild(node)
        end
    end
    local groupNum = 3 --3V3
    addPlayerHead(self.m_leftNode,2,groupNum)
    addPlayerHead(self.m_rightNode,3,groupNum)
    self.scrollView:setContentSize(cc.size(640,offset_y*groupNum))
end

--更新我方阵营信息
function TeamBattleMatchView:updatePlayerInfo( )
    local teamData = self.controller:getGroupPlayerData()
    local peopelNum = 0
    for i=1,3 do
        local node = self.m_myTeamItems[i]
        if node then
            local pInfo = teamData[i] or {}
            if next(pInfo) then
                peopelNum  = peopelNum + 1
            end
            node:setPlayerData(pInfo)
        end
    end
    self.ui.m_peopleNumLbl:setString(peopelNum.."/6")
end

function TeamBattleMatchView:onEnter( )
    self:updatePlayerInfo()
    self:registerUpdate() 
    --如果打开界面之前已经匹配到，直接进战斗
    if self.controller:isFighting() then        
        self:matchResult()      
    end
    registerScriptObserver(self,self.closeView,KnightActConstData.NOTIFI.closeMatchingView)
    registerScriptObserver(self,self.matchResult,KnightActConstData.NOTIFI.matchResult)
    registerScriptObserver(self,self.updatePlayerInfo,KnightActConstData.NOTIFI.updateInviteView)
end

function TeamBattleMatchView:onExit( )
    self:unregisterUpdate()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.closeMatchingView)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.matchResult)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateInviteView)
end

function TeamBattleMatchView:closeView( )
    PopupViewController:call("goBackPopupView")
end

--@description: 根据阵营，索引和信息更新一个玩家Node
function TeamBattleMatchView:updatePlayerNodes(groupType,index,pInfo,useAni)
    if tonumber(groupType) == HeadNodeTag.left then
        local node = self.m_leftNode:getChildByTag(index)
        if node then
            node:setPlayerData(pInfo,useAni)
        end
    else
        local node = self.m_rightNode:getChildByTag(index)
        if node then
            node:setPlayerData(pInfo,useAni)
        end
    end
end

function TeamBattleMatchView:matchResult( )
    self.ui.m_cancelBtnNode:setVisible(false)
    local leftTeam = self.controller._attTeamPlayerList
    local rightTeam = self.controller._defTeamPlayerList
    for index, playerInfo in ipairs(leftTeam) do
        self:updatePlayerNodes(HeadNodeTag.left,index,playerInfo,false)
    end
    for index, playerInfo in ipairs(rightTeam) do
        self:updatePlayerNodes(HeadNodeTag.right,index,playerInfo,true)
    end
    local peopleNum = #leftTeam + #rightTeam
    self.ui.m_peopleNumLbl:setString(peopleNum.."/6")
    self.ui.m_matchStateLbl:setString(getLang("682045"))--682045=匹配成功
    self.hasMatch = true
    self.matchTimeCount = 3
    self:registerUpdate()
end

function TeamBattleMatchView:onClickClose( )
    self:onClickCancelBtn()
end

function TeamBattleMatchView:onClickCancelBtn( )
    --防止脚本快速重复匹配/取消操作
    if getTimeStamp() - self.controller:getMatchStartTime() < 1 then
        return
    end
    self.ui.m_cancelBtn:setEnabled(false)
    if PlayerInfoController:getUid() == self.controller:getTeamLeaderUid() then   
        self.controller:reqCancelMatch()        
    else
        self.controller:reqQuitTeam()
    end
end

--FAQ
function TeamBattleMatchView:onClickFaqBtn( )
    local id = self.controller:getFaqId()
    FaqHelper:call("getInstance"):call("showSingleFAQ", id)
end

--注册定时器
function TeamBattleMatchView:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0) 
end

--销毁定时器
function TeamBattleMatchView:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function TeamBattleMatchView:update(dt)    
    local passTime = getTimeStamp() - self.controller:getMatchStartTime()
    if passTime >= 0 and passTime < 24*60*60 then
        self.ui.m_timeLbl:setString(CC_SECTOA(math.max(passTime,0)))
    end
    if self.matchTimeCount >= 0 then
        if self.matchTimeCount <= 1 then
            self.controller:clearAndOpenBattleView()
        end
        self.matchTimeCount  = self.matchTimeCount - 1
        self.ui.m_timeLbl:setString(getLang("682042",self.matchTimeCount))--682042=已匹配：{0}
    end
end

return TeamBattleMatchView