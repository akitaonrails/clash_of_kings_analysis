--@Description: 战斗界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-03 15:37:34

local TeamBattleView = class("TeamBattleView",PopupBaseView)
local PlayerItemNode = Drequire("game.knightActivity.teamBattle.PlayerItemNode")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local DynamicSoldier = Drequire("CommonLib.DynamicSoldierAni")
local KnightTeamBattleInfoPanel = Drequire("game.knightActivity.teamBattle.KnightTeamBattleInfoPanel")

local gird_width = 52
local grid_height = 52

local GROUP = {
    Mine = 1,   --我方阵营
    Army = 2    --敌方阵营
}

local TIP_TYPE = {
    Ready = 1, --准备
    Victory = 2, --获胜
    Defeat = 3, --失败
}

--index = x*10000 + y
local function changePosOnMap(index)
    local y,x = (index-index%10000) / 10000, index%10000
    return ccp(x*gird_width - gird_width/2, ((y-1)*grid_height - grid_height/2)*-1)
end

local s_battle_show = false

--static isBattleShow
function TeamBattleView.isBattleShow()
    return s_battle_show
end

--@param : controller:活动数据类
function TeamBattleView:create(controller)
    local view = TeamBattleView.new()
    CCLoadSprite:call("loadDynamicResourceByName", KnightActConstData.dynamicRes.battleMap)
    utils.getExtendClass( "Template_ui" ):create(view,"KnightTeamBattleView.ccbi",5,nil,true,{"onClickClose","onClickFaqBtn","onClickMessageBtn","onClickBeginBtn","onClickHistoryBtn"})
    if view:initView(controller) then
        return view
    end
end

function TeamBattleView:ctor()
    --读取随机提示配置
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "knight_3v3_npc", "k1")
    local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "knight_3v3_npc", "k2")
    local k3 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "knight_3v3_npc", "k3")
    --准备阶段随机提示
    self.readyRandom = splitString(k1, ";")
    --获胜随机提示
    self.victoryRandom = splitString(k2, ";")
    --失败随机提示
    self.defeatRandom = splitString(k3, ";")
end

function TeamBattleView:initView(controller)
    self.controller = controller
    --每一轮开始前k4秒不能点击准备,走配置
    self.prop_k4 = {0,0,0}
    local k4_sets = string.split(self.controller:getk4(),";")
    for k,v in ipairs(k4_sets) do
        self.prop_k4[k] = atoi(v)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyBtn, getLang("682069"))
    self.ui.m_historyBtn:setVisible(false)
    self.ui.m_titleTxt:setString(getLang("682024"))--682024=组队PK
    self.ui.m_stateLbl:setString(getLang("682047")) --682047=正在准备
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_beginBtn, getLang("138658"))
    if string.isNilOrEmpty(self.controller:getFaqId()) then
        self.ui.m_faqBtn:setVisible(false)
    end 
    self.ui.m_actTitleLbl:setString(self.controller:getObjName())
    self.curRound = 0
    self.maxRound = 0
    self.ui.m_transitionNode:setVisible(false)
    self.ui.m_transitionLbl:setString(getLang("2000312"))
    self.ui.m_prepareInfoNode:setVisible(true)
    self.ui.m_scoreInfoNode:setVisible(false)
    self.attTeamList = clone(self.controller._attTeamPlayerList) --我方阵营数据
    self.defTeamList = clone(self.controller._defTeamPlayerList) --敌方阵营数据
    self.attItemNodes = {} --我方阵营Node
    self.defItemNodes = {} --敌方阵营Node
    self:initSoldierModels()
    self:initPlayerNodes()    
    self.battleIndex = 0 --每次战斗第几个人
    self:refreshView()
    -- self:hideRightPlayerNode()
    self:initMap()
    self:setBattleScore()
    self.ui.m_newMessageNode:setVisible(false)
    self.ui.m_beginBtn:setEnabled(false)
    registerTouchHandler(self)
    return true
end

function TeamBattleView:hideRightPlayerNode( )
    local _x = self.ui.m_rightPlayerNode:getPositionX()
    local _y = self.ui.m_rightPlayerNode:getPositionY()
    local targetPos = ccp(_x + 300, _y)
    local move_to = cc.MoveTo:create(2,targetPos)
    self.ui.m_rightPlayerNode:runAction(move_to)
end

--更新战场地图信息
function TeamBattleView:initMap( )
    self.ui.m_groundNode:removeAllChildren()
    local groundName = self.controller:getk3()
    if string.isNilOrEmpty(groundName) then
        groundName = "knight_activity_battle1"
    end
    local battleBG = CCLoadSprite:createSprite(groundName..".png")
    self.ui.m_groundNode:addChild(battleBG)
    local pngName = self.controller
    local function createMineral(pos,isSpecial)
        CCLoadSprite:call("doResourceByCommonIndex", 5, true)
        local iconPrepare = isSpecial and "science_res_a_11.png" or "science_res_a_4.png"
        local iconName = isSpecial and "knightAct_mineral_2.png" or "knightAct_mineral_1.png"
        local spr = utils.getSafeSprite(iconName,iconPrepare)
        spr:setAnchorPoint(ccp(0.5,0.5))
        spr:setPosition(pos)
        CCCommonUtilsForLua:setSpriteMaxSize(spr, 74, true)
        --创建button
        local touchBtn = cc.ControlButton:create()
        touchBtn:setPreferredSize(cc.size(50,50))
        touchBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"), CCControlStateNormal)
        touchBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"), CCControlStateHighlighted)
        touchBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"), CCControlStateDisabled)
        touchBtn:setAnchorPoint(ccp(0.5,0.5))
        touchBtn:setPosition(pos)
        --682012=普通矿 682013=高级矿。攻打高级矿，胜方可获得额外荣誉
        local text = isSpecial and getLang("682013") or getLang("682012")
        touchBtn:addHandleOfControlEvent(function(eventName, sender)
            CCCommonUtilsForLua:call("flyHint","","",text)
        end, CCControlEventTouchUpInside)
        self.ui.m_mineralNode:addChild(touchBtn)
        self.ui.m_mineralNode:addChild(spr)
    end
    local pointStr = self.controller:getk2()
    if not string.isNilOrEmpty(pointStr) then
        local specialIndex = self.controller._specialIndex + 1
        self.ui.m_mineralNode:removeAllChildren()
        if specialIndex > 0 then
            local pointArr = string.splitNSep(pointStr,";|")
            for k,v in ipairs(pointArr) do
                local index = math.random(1,2)
                local pos = changePosOnMap(atoi(v[index]))
                if k == specialIndex then
                    createMineral(pos,true)
                else
                    createMineral(pos)
                end            
            end
        end
    end  
end

--生成士兵模型
function TeamBattleView:initSoldierModels( )
    self.m_soldierModel = {
        [GROUP.Mine]={}, --我方阵营
        [GROUP.Army]={}  --敌方阵营
    }
    local leftData = self.controller:getLeftSoldierIds()
    local rightData = self.controller:getRightSoldierIds()
    self.ui.m_soldierBatchNode:removeAllChildren()
   
    for k,v in ipairs(leftData) do
        local posInfo = self.controller:getSoldierPositionById(v)
        local soldier = self:createSoldiers(posInfo)
        table.insert( self.m_soldierModel[GROUP.Mine], soldier)
        self.ui.m_soldierBatchNode:addChild(soldier)
    end

    for k,v in ipairs(rightData) do
        local posInfo = self.controller:getSoldierPositionById(v)
        local soldier = self:createSoldiers(posInfo)
        table.insert( self.m_soldierModel[GROUP.Army], soldier)
        self.ui.m_soldierBatchNode:addChild(soldier)
    end
    -- self.ui.m_soldierBatchNode:setVisible(false) --需求更改：士兵常显示
end

--获取士兵模型
function TeamBattleView:getSoldierModelByGroupAndIndex(group,index)
    if self.m_soldierModel[group] then
        return self.m_soldierModel[group][index]
    end
end

--初始化列表和玩家node
function TeamBattleView:initPlayerNodes( )
    local offset_y = 180
    local function addPlayerHead(group,type,num)
        local height = -30
        local center = (num+1)/2
        for i=1, num do            
            local node = PlayerItemNode:create({type=type,
            exchangeFuncall = function ( pInfo )
                if group == GROUP.Mine then
                    self:reqExchangePosition(pInfo)
                end
            end,
            --我方阵营加此参数
            shwoInfoFuncall = function ( pInfo )
                if group == GROUP.Mine then
                    self:shwoInfoFuncall(pInfo)
                end
            end })
            node:setPositionY(height + (1-i)*offset_y)
            node:setTag(i)
            if group == GROUP.Mine then
                table.insert(self.attItemNodes,node)
            else
                node:setExchangeNodeVisible(false)
                table.insert(self.defItemNodes,node)                
            end
            local pNode = group == GROUP.Mine and self.ui.m_leftListNode or self.ui.m_rightListNode
            pNode:addChild(node)
        end
    end
    local groupNum = #self.attTeamList
    addPlayerHead(GROUP.Mine,4,groupNum)
    addPlayerHead(GROUP.Army,4,groupNum)
    -- self.ui.m_leftPlayerNodeBG:setPreferredSize(cc.size(130,offset_y*groupNum + 40))
    -- self.ui.m_rightPlayerNodeBG:setPreferredSize(cc.size(130,offset_y*groupNum + 40))
    self:updatePlayerList()
end

--id(配置唯一id) type（兵种类型）, initPos(出生点), startPos（行军开始点）, endPos（行军结束点）,scale（缩放）
function TeamBattleView:createSoldiers(info)
    local start_pos = changePosOnMap(info.startPos)
    local end_pos = changePosOnMap(info.endPos)
    local init_pos = changePosOnMap(info.initPos)
    local soldierSpr = DynamicSoldier.new(info.type,start_pos,end_pos)
    soldierSpr:setModelScale(info.scale)
    soldierSpr:setPosition(init_pos)
    return soldierSpr
end

--更新玩家队伍头像信息
function TeamBattleView:updatePlayerList( )
    local oldAttTeamList = self.attTeamList --交换位置之前的数据
    
    self.attTeamList = clone(self.controller._attTeamPlayerList) --我方阵营数据
    self.defTeamList = clone(self.controller._defTeamPlayerList) --敌方阵营数据
    local MVPIndex = -1 --本局比赛获胜方MVP位置
    local hasAttWin = false --我方是否胜利
    if self.curRound > 0 and self.curRound <= 3 then
        MVPIndex = self.controller:getWinMVPIndex(self.curRound)
        local attWinTimes = self.controller:getTotalWinTimes()
        local defWinTimes = math.max(self.curRound - attWinTimes,0)
        hasAttWin = attWinTimes > defWinTimes
    end
    local attReadyNum = 0 --攻击方准备人数
    local defReadyNum = 0 --防守方准备人数

    --设置攻击方头像信息和士兵模型信息
    local function updatePlayerNode(index)
        local pNode = self.attItemNodes[index]
        local pInfo = self.attTeamList[index]
        if pNode then
            pNode:setPlayerData(pInfo)
            if pInfo.uid == PlayerInfoController:getUid() then
                pNode:setExchangeNodeVisible(false)
            else
                pNode:setExchangeNodeVisible(true)
            end
        end
        --士兵信息
        local soldier = self:getSoldierModelByGroupAndIndex(GROUP.Mine,index)        
        if soldier then
            local name = pInfo.name == "" and "???" or pInfo.name
            soldier:createPlayerName(name,cc.c3b(255,255,255),"Bg_knight_5v5_namer.png",ccp(1,0.5))
        end
    end

    --获取交换前位置
    local function getOldPosition(uid)
        for k,v in pairs(oldAttTeamList) do
            if v.uid == uid then
                return v.index
            end
        end        
    end
    local offset_y = 180
    local height = -30
    --移动头像
    local function movePlayerNode(oldIndex,newIndex)
        local node = self.attItemNodes[oldIndex]
        if not node then
            return
        end
        node:initCDTimeNode()
        local _y = height + (1-newIndex)*offset_y
        local mv = cc.MoveTo:create(0.75,ccp(0,_y))
        local func = cc.CallFunc:create(function()
            _y = height + (1-oldIndex)*offset_y
            node:setPositionY(_y)
            updatePlayerNode(oldIndex)
        end)
        node:runAction(cc.Sequence:create(mv,func))
    end

    --处理攻击方的交换位置
    for index,pInfo in ipairs(self.attTeamList) do
        if hasAttWin and index == MVPIndex then
            pInfo.isCurMVP = true
        else
            pInfo.isCurMVP = false
        end
        local st = self.controller:getPlayerReadyState(pInfo.uid)
        pInfo.isReady = st
        if st then
            attReadyNum  = attReadyNum + 1
        end
        local oldIndex = getOldPosition(pInfo.uid)
        --位置有变化
        if oldIndex ~= index then
            movePlayerNode(oldIndex,index)
        else
            updatePlayerNode(index)
        end
    end

    for index,pInfo in ipairs(self.defTeamList) do
        if not hasAttWin and index == MVPIndex then
            pInfo.isCurMVP = true
        else
            pInfo.isCurMVP = false
        end
        local pNode = self.defItemNodes[index]
        if pNode then
            local st = self.controller:getPlayerReadyState(pInfo.uid)
            pInfo.isReady = st
            if st then
                defReadyNum  = defReadyNum + 1
            end            
            pNode:setPlayerData(pInfo)
            --敌方非MVP的信息暂时不能显示
            if not pInfo.isCurMVP then
                pNode:clearPlayerInfo()
            end
                    
        end
        local soldier = self:getSoldierModelByGroupAndIndex(GROUP.Army,index)
        if soldier then    
            local armyName = pInfo.isCurMVP and pInfo.name or "???"      
            soldier:createPlayerName(armyName,cc.c3b(255,255,255),"Bg_knight_5v5_nameb.png",ccp(0,0.5))
        end       
    end
    self.ui.m_teamNumLbl1:setString(table.concat({attReadyNum,"/",#self.attTeamList}))
    self.ui.m_teamNumLbl2:setString(table.concat({defReadyNum,"/",#self.defTeamList}))

    if self.controller.hasPreparedBattle then
        --已准备
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_beginBtn, getLang("138656"))
        self.ui.m_beginBtn:setEnabled(false)
    else
        self.ui.m_beginBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_beginBtn, getLang("138658")) 
    end
end

function TeamBattleView:onEnter( )
    s_battle_show = true
    self:refreshView()
    self.ui.m_chatArrowSpr:setVisible(false)
    CCCommonUtilsForLua:closeSmallWindowChatView()
    CCCommonUtilsForLua:call("settingIsNeedNotifChatMessage",true)
    self.ui.m_infoPanelNode:removeAllChildren()
    registerScriptObserver(self,self.updatePlayerList,KnightActConstData.NOTIFI.battlePlayerUpdate)
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.battleViewUpdate)
    registerScriptObserver(self,self.getNewChatMessage,SMALLCHAT_NEW_MESSAGE)
    registerScriptObserver(self,self.showReqExchangeLayer,KnightActConstData.NOTIFI.showExchangeLayer)
end

function TeamBattleView:onExit( )
    s_battle_show = false
    CCCommonUtilsForLua:call("settingIsNeedNotifChatMessage",false)
    CCCommonUtilsForLua:closeSmallWindowChatView()
    self:unregisterBattleUpdate()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.battlePlayerUpdate)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.battleViewUpdate)
    unregisterScriptObserver(self,SMALLCHAT_NEW_MESSAGE)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.showExchangeLayer)
end

function TeamBattleView:onTouchBegan(x, y)
    if touchInside(self.ui.m_chatTouchLayer, x, y) then
        return false
    end
    return self.hasShowChat
end

function TeamBattleView:onTouchMoved(x, y)
end

function TeamBattleView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_chatTouchLayer, x, y) then
        self.hasShowChat = false
        self.ui.m_chatArrowSpr:setVisible(false)
        CCCommonUtilsForLua:closeSmallWindowChatView()
    end
end

function TeamBattleView:checkReadyAndTip()
    if self.nextBattleTime and 
        self.nextBattleTime - getTimeStamp() > 10 then 
        self:showBubble(TIP_TYPE.Ready) 
    end
end

--更新界面，每轮战斗结果出来后更新
function TeamBattleView:refreshView( )
    self:clearLastBattleData()
    self:updatePlayerList()
    self:checkReadyAndTip()
    self.ui.m_prepareInfoNode:setVisible(true)
    self.ui.m_scoreInfoNode:setVisible(false)
    self.ui.m_adjustNode:setVisible(true)
    self.ui.m_leftPlayerNode:setVisible(true)
    self.ui.m_rightPlayerNode:setVisible(true)
    self.curRound = self.controller:getBattleCurRound()
    self.maxRound = self.controller:getBattleTotalRound()
    local cur = self.curRound == 0 and 1 or self.curRound
    self.ui.m_roundLbl:setString(getLang("682046",tostring(cur),tostring(self.maxRound))) --682046=第{0}/{1}局  
    --当前轮次小于最大轮次，则获取下一轮开始时间
    if self.curRound < self.maxRound then
        self.nextBattleTime = self.controller._roundNeedMills[self.curRound+1]
    else
        --当前是第三轮,只播放战斗，播放完弹出结算界面
        self.nextBattleTime = getTimeStamp() + 15
    end
    if self.curRound > 0 and self.curRound <= 3 then
        local timeCount = self.controller._roundNeedMills[self.curRound]
        self.RoundOneTime = timeCount + 2
        self.RoundTwoTime = timeCount + 7
        self.RoundThreeTime = timeCount + 12
        self.RoundResultTime = timeCount + 17
        self:parseBattleResult()
        self.ui.m_historyBtn:setVisible(true)
        --如果在结算时间内，表示还没有看完战斗过程
        if getTimeStamp() < self.RoundResultTime then
            self:showTransitionLayer()
        else
            self:setBattleScore()
        end
    else
        self.RoundOneTime = 2^32-1
        self.RoundTwoTime = 2^32-1
        self.RoundThreeTime = 2^32-1
        self.RoundResultTime = 2^32-1   
    end
    self:registerBattleUpdate()
end

--战斗积分面板
function TeamBattleView:setBattleScore()
    local sprName = "Num_knight_5v5_"
    local attWinTimes = self.controller:getTotalWinTimes()
    local defWinTimes = math.max(self.controller:getBattleCurRound() - attWinTimes,0)
    local sf = CCLoadSprite:call("getSF",sprName..attWinTimes..".png")
    if sf then
        self.ui.m_attScoreLbl:setSpriteFrame(sf)
    end
    sf = CCLoadSprite:call("getSF",sprName..defWinTimes..".png")
    if sf then
        self.ui.m_defScoreLbl:setSpriteFrame(sf)
    end
end

--申请交换位置
--@toUid:和谁换
--@index:本人位置
--@toIndex:换到什么位置
function TeamBattleView:reqExchangePosition(pInfo)
    if self.controller.hasPreparedBattle then 
        -- CCCommonUtilsForLua:call("flyHint","","",getLang("138656"))--138656=已准备
        return
    end
    if self.nextBattleTime - getTimeStamp() > 10 then
        local mUid = PlayerInfoController:getUid()
        local nowIndex = self.controller:getPlayerIndexByUid(mUid)
        local function confirmFunc()        
            self.controller:reqExchangePos(pInfo.uid, nowIndex,pInfo.index,function() 
                local pNode = self.attItemNodes[pInfo.index]
                if pNode then
                    pNode:showCDTimeAni(10)
                end
            end)            
        end
        --682056=你的目标：{1}\n对方目标：{1}\n是否申请交换？
        YesNoDialog:call("show", getLang("682056",nowIndex,pInfo.index), cc.CallFunc:create(confirmFunc))        
    end
end

--点击玩家头像回调函数：展示属性面板
function TeamBattleView:shwoInfoFuncall(pInfo)
    --我方阵营
    if not self.m_panelIndex then
        self.m_panelIndex = -1
    end
    local panel = self.ui.m_infoPanelNode:getChildByName("panel")
    if not panel then
        panel = KnightTeamBattleInfoPanel.new(self)
        panel:setName("panel")
        self.ui.m_infoPanelNode:addChild(panel)
    end
    self.m_panelIndex = pInfo.index
    panel:setVisible(true)
    panel:setInfo(pInfo)
end

function TeamBattleView:onClickClose( )
    --如果最后一场的战斗过程未播放完点击退出，直接播放战斗结果
    if getTimeStamp() < self.RoundResultTime and self.curRound == 3 then
        --682108=领主大人，战斗正在进行中，建议您留下来与小伙伴一起完成战斗。\n仍要退出？
        local function confirmFunc()
            PopupViewController:call("goBackPopupView")
        end
        YesNoDialog:show(getLang("682108"), confirmFunc)        
    else
        PopupViewController:call("goBackPopupView")
    end
end

--FAQ
function TeamBattleView:onClickFaqBtn( )
    local id = self.controller:getFaqId()
    FaqHelper:call("getInstance"):call("showSingleFAQ", id)
end

--展开/关闭小聊天
function TeamBattleView:onClickMessageBtn()
    local teamId = self.controller:getFightUuid()
    if string.isNilOrEmpty(teamId) then
        return
    end
    self.ui.m_infoPanelNode:removeAllChildren()
    --接入悬浮聊天
    local function addChat()
        self.ui.m_newMessageNode:setVisible(false)
        local _realSize = cc.Director:getInstance():getOpenGLView():getFrameSize()
        local _winSize = cc.Director:getInstance():getIFWinSize()
        local _scale = _realSize.width / _winSize.width
        local _x = self.ui.m_nodeVideo:getPositionX()
        local _y = self.ui.m_nodeVideo:getPositionY()
        local _w = self.ui.m_nodeVideo:getContentSize().width * _scale
        local _h = self.ui.m_nodeVideo:getContentSize().height * _scale
        local _p = self.ui.m_nodeVideo:getParent():convertToWorldSpace(cc.p(_x, _y))
        local _frameX = _p.x * _scale
        local _frameY = _realSize.height  - _p.y * _scale
        local rect = cc.rect(_frameX,_frameY,_w,_h)
        CCCommonUtilsForLua:openSmallWindowChatView(teamId,rect)        
    end
    if not self.hasShowChat then
        self.hasShowChat = true
        self.ui.m_chatArrowSpr:setVisible(true)
        addChat()        
    else
        self.ui.m_chatArrowSpr:setVisible(false)
        self.hasShowChat = false
        CCCommonUtilsForLua:closeSmallWindowChatView()        
    end
    
end

--关闭小聊天下，监听到新的聊天信息到达
function TeamBattleView:getNewChatMessage(dict)
    if nil == dict then
        return
    end
    local data = dictToLuaTable(dict)
    -- dump(data,"hxq getNewChatMessage data is ")
    --init
    self.ui.m_newMessageNode:stopAllActions()
    self.ui.m_newMessageNode:setPosition(ccp(20,90))
    self.ui.m_newMessageNode:setVisible(true)
    self.ui.m_newMessageNode:setScaleY(0)

    local text = table.concat({"<s 18> <c ffffffff>",data.userName, ":","<c ecdcaaff>",data.messageContent})
    local horizonRightAlign = false
    if CCCommonUtilsForLua:call("isFlip") then
        text = table.concat({"<s 18> <c ecdcaaff>",data.messageContent, ":","<c ffffffff>", data.userName})
        horizonRightAlign = true
    end
    local len = LuaController:call("getStringLength", text)
    if len > 60 then
        text = CCCommonUtilsForLua:call("subStrByUtf8", text, 0, 60)
        text = text.."..."
    end
    local m_messageText = IFHyperlinkText:call("create", text, cc.size(390, 0),false,horizonRightAlign)
    m_messageText:setAnchorPoint(ccp(0, 0.5))
    m_messageText:setPosition(8, 0)
    
    self.ui.m_richLblNode:removeAllChildren()
    self.ui.m_richLblNode:addChild(m_messageText)

    local function showAni()
        local scale_to = cc.EaseSineIn:create(cc.ScaleTo:create(0.5,1,1))
        local delay = cc.DelayTime:create(2.0)
        local scale_back = cc.ScaleTo:create(0.5,1,0)
        local func = cc.CallFunc:create(function()
            self.ui.m_newMessageNode:setVisible(false)
        end)
        local seq = cc.Sequence:create(scale_to, delay, scale_back,func)

        self.ui.m_newMessageNode:runAction(seq)
    end
    showAni()

    --聊天气泡
    for index, playerInfo in ipairs(self.attTeamList or {}) do
        if playerInfo.name == data.userName then 
            local pNode = self.attItemNodes[index]
            if pNode then
                pNode:showBubble(data.messageContent)
            end
            break
        end
    end
end

--请求进入准备状态
function TeamBattleView:onClickBeginBtn()    
    if not self.controller.hasPreparedBattle then
        local k4 = self.prop_k4[self.curRound + 1] or 0
        local beginTime = self.controller:getBattleStartTime()
        if self.curRound > 0 and self.curRound < self.maxRound then
            beginTime = self.controller._roundNeedMills[self.curRound] + 17 + k4
        else
            beginTime = beginTime + k4
        end
        --添加时间拦截
        local passTime = getTimeStamp() - beginTime
        if passTime < 0 then
            CCCommonUtilsForLua:call("flyHint","","",getLang("108732"))
            return
        end
        self.ui.m_beginBtn:setEnabled(false)            
        self.controller:doReadyForFight()
    end
end

--打开历史界面
function TeamBattleView:onClickHistoryBtn( )
    self.controller:openBattleMailView()
end

--解析当前轮战斗结果
function TeamBattleView:parseBattleResult( )
    --战斗记录
    self.battleData = {}
    local data = self.controller._battleResult[self.curRound]
    for index, info in ipairs(data.rowInfos or {}) do
        local hasWin = atoi(info.isAtkWin) == 1 
        local damage = hasWin and tonumber(info.attDmg) or tonumber(info.defDmg)
        if not self.controller._isSelfAtt then
            hasWin = not hasWin
            -- damage = tonumber(info.defDmg)
        end
        self.battleData[index] = {
            win = hasWin,
            damage = damage,
            killSpecialPoint = tonumber(info.killSpecialPoint),
            specialPoint = tonumber(info.specialPoint)
        }
    end
end

--注册战斗定时器
function TeamBattleView:registerBattleUpdate( )
    if self.m_entryId then
        self:unregisterBattleUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.5, false)
    self:update(0) 
end

--销毁战斗定时器
function TeamBattleView:unregisterBattleUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function TeamBattleView:update(dt)
    local nowTime = getTimeStamp()
    --调整期倒计时
    local lessTime = self.nextBattleTime - nowTime
    if lessTime >= 10 then
        self.ui.m_timeNode:setVisible(true)
        self.ui.m_pLabelTTF144:setString(getLang("682055")..":"..CC_SECTOA(lessTime-10)) --=换位
    elseif lessTime >= 0 then
        self.ui.m_timeNode:setVisible(true)
        self.ui.m_pLabelTTF144:setString(getLang("682065")..":"..CC_SECTOA(lessTime)) --682065=战斗开始
    end
    local k4 = self.prop_k4[self.curRound + 1] or 0
    local beginTime = self.controller:getBattleStartTime()
    if self.curRound > 0 and self.curRound < self.maxRound then
        beginTime = self.controller._roundNeedMills[self.curRound] + 17 + k4
    else
        beginTime = beginTime + k4
    end
    --准备时间限制：配置k4秒之前不能点击准备
    local lessPrepareTime =  math.ceil(beginTime - getTimeStamp())
    if lessPrepareTime > 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_beginBtn, table.concat({getLang("138658"),":",lessPrepareTime}))
        self.ui.m_beginBtn:setEnabled(false)
    else
        local text = self.controller.hasPreparedBattle and getLang("138656") or getLang("138658")
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_beginBtn, text)
        self.ui.m_beginBtn:setEnabled(not self.controller.hasPreparedBattle)
    end
end

--展示战斗结果界面
function TeamBattleView:showResultView()
    --更新下计分
    self:setBattleScore()
    if self.curRound == self.maxRound then
        --退出战场        
        PopupViewController:call("goBackPopupView")
        --弹出结算界面
        self.controller:openResultView(true)
        return
    else
        self.ui.m_adjustNode:setVisible(true)
        -- self.ui.m_soldierBatchNode:setVisible(false)
        self.ui.m_leftPlayerNode:setVisible(true)
        self.ui.m_rightPlayerNode:setVisible(true)
        self:clearLastBattleData()
        self:unregisterBattleUpdate()
        --弹出轮次结算界面
        self.controller:openResultView(false)
        return
    end
end

--开始士兵模型战斗动画，roundTime--第几排
function TeamBattleView:beginBattleRound(roundTime)
    if self.battleIndex == roundTime or roundTime > 3 then
        return
    end
    local aniEndTime = 0
    if roundTime == 1 then        
        aniEndTime = self.RoundTwoTime
    elseif roundTime == 2 then
        aniEndTime = self.RoundThreeTime
    elseif roundTime == 3 then
        aniEndTime = self.RoundResultTime
    end
    local sp = math.max(aniEndTime-getTimeStamp(),1) --如果错过了，1秒播完
    local speed = aniEndTime == 0 and 1 or 5/sp
    -- dump({speed=speed, roundTime=roundTime},"hxq speed and roundTime is ")
    -- CCCommonUtilsForLua:closeSmallWindowChatView()
    self.ui.m_infoPanelNode:removeAllChildren()
    self.battleIndex = roundTime    
    self.ui.m_soldierBatchNode:setVisible(true)
    self.ui.m_leftPlayerNode:setVisible(false)
    self.ui.m_rightPlayerNode:setVisible(false)

    local hasWin = self.battleData[self.battleIndex].win
    local damage = self.battleData[self.battleIndex].damage
    local leftSoldier = self:getSoldierModelByGroupAndIndex(GROUP.Mine,self.battleIndex)
    local rightSoldier = self:getSoldierModelByGroupAndIndex(GROUP.Army,self.battleIndex)
    leftSoldier:setAniSpeed(speed)
    rightSoldier:setAniSpeed(speed)
    local func = cc.CallFunc:create(function()
        if self.battleIndex == 3 then
            self:showResultView()
            return
        end
        self:setBattleRoundScore(self.curRound,self.battleIndex)
        local _index = self.battleIndex + 1        
        self:beginBattleRound(_index)

        if hasWin then
            self:showBubble(TIP_TYPE.Victory)
        else
            self:showBubble(TIP_TYPE.Defeat)
        end
    end)
    if leftSoldier and rightSoldier then
        if hasWin then            
            rightSoldier:goToBattleAndDie(damage,func)
            leftSoldier:goToBattleAndWin()
        else
            leftSoldier:goToBattleAndDie(damage,func)
            rightSoldier:goToBattleAndWin()
        end
        
    end
end

--某轮次，排数的士兵战斗结束后更新积分
function TeamBattleView:setBattleRoundScore(roundIndex,rowIndex)
    self.ui.m_prepareInfoNode:setVisible(false)
    self.ui.m_scoreInfoNode:setVisible(true)
    self.ui.m_attKillNumLbl:setString("X0")
    self.ui.m_attDamageLbl:setString("X0")
    self.ui.m_defKillNumLbl:setString("X0")
    self.ui.m_defDamageLbl:setString("X0")
    if not (roundIndex > 0 and roundIndex <= 3 and rowIndex > 0 and rowIndex <= 3) then
        return
    end
    -- dump(roundIndex,"hxq roundIndex is ")
    -- dump(rowIndex,"hxq rowIndex is ")
    if self.controller._battleResult and self.controller._battleResult[roundIndex] then
        local battleData = self.controller._battleResult[roundIndex].rowInfos or {}
        if not next(battleData) then
            return
        end
        local attKill ,attTotalDmg = 0,0
        local defKill, defTotalDmg = 0,0
        for index=1, rowIndex do
            -- dump(battleData,"hxq battleData is ")
            attTotalDmg = attTotalDmg + tonumber(battleData[index].attDmg)
            defTotalDmg = defTotalDmg + tonumber(battleData[index].defDmg)
            if battleData[index].isAtkWin == "1" then
                attKill = attKill + 1
            else
                defKill = defKill + 1
            end
        end
        if self.controller._isSelfAtt then
            self.ui.m_attKillNumLbl:setString("X"..attKill)
            self.ui.m_attDamageLbl:setString("X"..attTotalDmg)
            self.ui.m_defKillNumLbl:setString("X"..defKill)
            self.ui.m_defDamageLbl:setString("X"..defTotalDmg)
        else
            self.ui.m_attKillNumLbl:setString("X"..defKill)
            self.ui.m_attDamageLbl:setString("X"..defTotalDmg)
            self.ui.m_defKillNumLbl:setString("X"..attKill)
            self.ui.m_defDamageLbl:setString("X"..attTotalDmg)
        end
    end
end

--清理战场数据
function TeamBattleView:clearLastBattleData( )
    self.m_isPlayBattling = false
    self.RoundOneTime = 0
    self.RoundTwoTime = 0
    self.RoundThreeTime = 0
    self.RoundResultTime = 0
    self.battleIndex = -1     
    self:initSoldierModels()
end

--显示转场动画
function TeamBattleView:showTransitionLayer()
    self:removeChildByName("exchangeLayer")
    --关闭可能打开的弹窗
    local flag = PopupViewController:call("isLastLevel4PopupView")
    if flag then
        PopupViewController:call("removeLevel4PopupView")
    end
    --显示敌方姓名信息
    local function showArmyInfo()
        for index,pInfo in ipairs(self.defTeamList) do
            local pNode = self.defItemNodes[index]
            if pNode then
                pNode:setPlayerData(pInfo,true)                    
            end
            local soldier = self:getSoldierModelByGroupAndIndex(GROUP.Army,index)
            if soldier then
                --name,color,anchorPoint
                local name = pInfo.name == "" and "???" or pInfo.name
                soldier:createPlayerName(name,cc.c3b(255,255,255),"Bg_knight_5v5_nameb.png",ccp(0,0.5))
            end
        end        
    end
    showArmyInfo()
    self.ui.m_adjustNode:setVisible(false)
    self:setBattleRoundScore(0,0)
    self.ui.m_transitionNode:stopAllActions()
    self.ui.m_transitionNode:setVisible(true)
    
    --没有过场spine下，走旧的过场
    local function showOldTransition()
        local y = self.ui.m_transitionNode:getPositionY()
        local start_pos = ccp(-400,y)
        self.ui.m_transitionNode:setPosition(start_pos)
        local pos1 = ccp(340,y)
        local pos2 = ccp(300,y)
        local end_pos = ccp(640+300,y)
        local function createMoveAct(time,pos)
            local move = cc.MoveTo:create(time,pos)
            return cc.EaseSineIn:create(move) 
        end
        --2s过渡动画
        local move_in = createMoveAct(0.75,pos1)
        local move_back = createMoveAct(0.5,pos2)
        local move_out = createMoveAct(0.75,end_pos)
        local func = cc.CallFunc:create(
            function()
                self.ui.m_transitionNode:setVisible(false)
                self:beginBattleRound(1)
            end
        )
        self.ui.m_transitionNode:runAction(cc.Sequence:create(move_in,move_back,move_out,func))
    end


    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_KnightActTransition.atlas" 
    local skin_json = rootPath .. "sk_KnightActTransition.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
    and cc.FileUtils:getInstance():isFileExist(skin_json) then
        self.ui.m_transitionNode:removeAllChildren()
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setPosition(0,-70)
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", false)
            animationObj:registerSpineEventHandler(
                function(event) 
                    self.ui.m_transitionNode:setVisible(false)
                    self:beginBattleRound(1)
                end, 
                spEventType.SP_ANIMATION_COMPLETE)         
                self.ui.m_transitionNode:addChild(animationObj)       
            self.ui.m_transitionNode:addChild(animationObj)
        end
    else
        showOldTransition()
    end
end

--处理位置交换的请求
function TeamBattleView:showReqExchangeLayer()
    local data = self.controller.m_reqExchangeRecordData
    -- dump(data,"hxq data is ")
    if data == nil or not next(data) then        
        return
    end
    self:removeChildByName("exchangeLayer")
    local layer = Drequire("game.knightActivity.teamBattle.KnightTeamExchangeLayer").new(self.controller)
    if layer then
        self:addChild(layer)
        layer:setName("exchangeLayer")
    end
end

--随机提示
function TeamBattleView:showBubble(tipType)
    local dialog = ""
    local time = 5.0
    if tipType == TIP_TYPE.Ready then
        dialog = self.readyRandom[math.random(1, table.getn(self.readyRandom))]
    elseif tipType == TIP_TYPE.Victory then
        time = 3
        dialog = self.victoryRandom[math.random(1, table.getn(self.victoryRandom))]
    elseif tipType == TIP_TYPE.Defeat then
        time = 3
        dialog = self.defeatRandom[math.random(1, table.getn(self.defeatRandom))]
    end

    if not dialog then return end
    if dialog == "" then return end

    self.ui.m_npcNode:setVisible(true)
    self.ui.m_messageText:setString(getLang(dialog))

    local delay = cc.DelayTime:create(time)
    local function callback() 
        self.ui.m_npcNode:setVisible(false) 
    end
    local func = cc.CallFunc:create(callback)
    local seq = cc.Sequence:create(delay, func)
    self.ui.m_npcNode:stopAllActions()
    self.ui.m_npcNode:runAction(seq)
end

return TeamBattleView