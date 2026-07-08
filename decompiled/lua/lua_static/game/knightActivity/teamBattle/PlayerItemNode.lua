--@Description: 玩家头像（组队，战斗等界面中）
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-02 11:07:49

local PlayerItemNode = class("PlayerItemNode",cc.Node)

local ViewType = {
    Invite = 1,
    Match_left = 2,
    Match_right = 3,
    Battle = 4,
    Result_left = 5,
    Result_Right = 6,
}

--@param : {
--      type:1-组队界面头像 2,3-匹配, 4-战斗   必传参数
--      removeFuncall,inviteFuncall,exchangeFuncall,shwoInfoFuncall 按钮点击回调
--     }
--@return: node
function PlayerItemNode:create(params)
    local node = PlayerItemNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"KnightActivityPlayerNode.ccbi",0,nil,true,{"onClickRemove","onClickInviteBtn","onClickChangeBtn","onClickShowInfoBtn"})    
    if node:initNode(params) then
        return node
    end
end
--根据不同类型不同初始化
function PlayerItemNode:initNode(params)
    self.ui.m_headIconNode:removeAllChildren()
    self.m_type = params.type
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    self.ui.m_selectSpr:setVisible(false)
    self.ui.m_winSpriteBG:setVisible(false)
    self.ui.m_cdTimeNode:setVisible(false)
    for i=1,ViewType.Result_Right do
        self.ui["m_typeNode"..i]:setVisible(false)
    end
    self.nodeList = {
        nameLbl = self.ui["m_type"..self.m_type.."Name"],
        titleLbl = self.ui["m_type"..self.m_type.."Title"],
        waitNode = self.ui["m_type"..self.m_type.."WaitNode"],
        winTimesLbl = self.ui["m_type"..self.m_type.."WinTimesLbl"],
        scoreLbl = self.ui["m_type"..self.m_type.."ScoreLbl"],
        damageNumLbl = self.ui["m_type"..self.m_type.."DamageNumLbl"],
        positionLbl = self.ui["m_type"..self.m_type.."positionLbl"],
        rankIcon = self.ui["m_type"..self.m_type.."RankIcon"],
        rankSpr = self.ui["m_type"..self.m_type.."RankSpr"],
        mvpNode = self.ui["m_type"..self.m_type.."MVPNode"],
        readyNode = self.ui["m_type"..self.m_type.."ReadyNode"],
    }
    if self.m_type == ViewType.Invite then
        self:initType1(params)
    elseif self.m_type == ViewType.Match_left then
        self:initType2(params)
    elseif self.m_type == ViewType.Match_right then
        self:initType3(params)
    elseif self.m_type == ViewType.Battle then
        self:initType4(params)
    elseif self.m_type == ViewType.Result_left then
        self:initType5(params)
    elseif self.m_type == ViewType.Result_Right then
        self:initType6(params)
    end    
    return true
end

function PlayerItemNode:initType1(params )
    self.ui.m_typeNode1:setVisible(true)
    self.removeFuncall = params.removeFuncall
    self.inviteFuncall = params.inviteFuncall
    self.ui.m_removeNode:setVisible(false)
end

function PlayerItemNode:initType2(params)
    self.ui.m_typeNode2:setVisible(true)
end

function PlayerItemNode:initType3(params)
    self.ui.m_typeNode3:setVisible(true)
end

function PlayerItemNode:initType4(params)
    self.ui.m_typeNode4:setVisible(true) 
    if self.nodeList.mvpNode then
        self.nodeList.mvpNode:setVisible(false)
    end
    if self.nodeList.readyNode then
        self.nodeList.readyNode:setVisible(false)
    end   
    self.exchangeFuncall = params.exchangeFuncall
    self.shwoInfoFuncall = params.shwoInfoFuncall
end

function PlayerItemNode:initType5(params)
    self.ui.m_typeNode5:setVisible(true)
    --TODO
end

function PlayerItemNode:initType6(params)
    self.ui.m_typeNode6:setVisible(true)
    --TODO
end

--@desc: 设置玩家信息
--@useAni：true-播放过程动画
function PlayerItemNode:setPlayerData(playerInfo,useAni)
    if nil == playerInfo then
        return
    end
    self._playerInfo = playerInfo
    if string.isNilOrEmpty(playerInfo.uid) or playerInfo.uid == PlayerInfoController:getUid() then
        self.ui.m_removeNode:setVisible(false)
    else
        self.ui.m_removeNode:setVisible(playerInfo.isLeader)
    end
    self.ui.m_headIconNode:removeAllChildren()
    
    if self.nodeList.nameLbl then
        self.nodeList.nameLbl:setString("")
    end
    if self.nodeList.titleLbl then
        self.nodeList.titleLbl:setString("")
    end
    if self.nodeList.waitNode then
        self.nodeList.waitNode:setVisible(true)
    end
    if self.nodeList.positionLbl then
        self.nodeList.positionLbl:setString("")
    end
    if self.nodeList.rankIcon then
        self.nodeList.rankIcon:setSpriteFrame(CCLoadSprite:call('loadResource', 'blankFrame.png'))
    end
    if self.nodeList.rankSpr then
        self.nodeList.rankSpr:setSpriteFrame(CCLoadSprite:call('loadResource', 'blankFrame.png'))
    end
   
    
    local function setData(  )        
        if not next(playerInfo) then
            return
        end
        if self.nodeList.waitNode then
            self.nodeList.waitNode:setVisible(false)
        end
        local head = playerInfo.pic
        if playerInfo.pic == "" then
            head = "g044"
        end
        local picVer = tonumber(playerInfo.picVer)
        local picfraId = playerInfo.picfraId or ""
        local headSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", playerInfo.uid, head, picfraId, picVer, 95)
        -- local headSpr = CCLoadSprite:call("createSprite", head, CCLoadSpriteType_HEAD_ICON)    
        -- CCCommonUtilsForLua:setSpriteMaxSize(headSpr, 95, false)
        self.ui.m_headIconNode:addChild(headSpr)
        if self.nodeList.nameLbl then
            local name = table.concat({playerInfo.name,"#",playerInfo.sid})
            self.nodeList.nameLbl:setString(name)
        end
        if self.nodeList.titleLbl then
            self.nodeList.titleLbl:setString(playerInfo.title)
        end

        if self.nodeList.positionLbl then
            self.nodeList.positionLbl:setString(playerInfo.index)
        end

        if self.nodeList.rankIcon and not string.isNilOrEmpty(playerInfo.rankIconName) then
            self.nodeList.rankIcon:setSpriteFrame(CCLoadSprite:call('loadResource', playerInfo.rankIconName))
            CCCommonUtilsForLua:setSpriteMaxSize(self.nodeList.rankIcon, 40, true)
        end

        if self.nodeList.scoreLbl and not string.isNilOrEmpty(playerInfo.winScore) then
            local totalScore = atoi(playerInfo.winScore) + atoi(playerInfo.killScore) 
                + atoi(playerInfo.specialScore) + atoi(playerInfo.rankScore)
            if totalScore > 0 then
                self.nodeList.scoreLbl:setString("+"..totalScore)
            end
        end

        if self.nodeList.rankSpr and playerInfo.rank then
            local rank = tonumber(playerInfo.rank)
            if rank < 1 or rank > 3 then
                return
            end
            local rankTopSprName = table.concat({"Icon_knight_5v5_top",rank,".png"})
            self.nodeList.rankSpr:setSpriteFrame(CCLoadSprite:call('loadResource', rankTopSprName))
        end
        
        if self.m_type ~= ViewType.Battle and self.nodeList.waitNode then
            self.nodeList.waitNode:setVisible(false)
        end  
        
        if self.nodeList.readyNode then
            local show = playerInfo.isReady and true or false
            self.nodeList.readyNode:setVisible(show)
        end
        if playerInfo.isReady then
            self.ui.m_changeBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, getLang("138656"))--138656=已准备
            self.ui.m_selectSpr:setVisible(true)
        else
            self.ui.m_changeBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, getLang("682055"))--682055=换位
            self.ui.m_selectSpr:setVisible(false)
        end

        if self.nodeList.mvpNode then
            self.nodeList.mvpNode:setVisible(false)
            if playerInfo.isCurMVP then
                self.nodeList.mvpNode:setVisible(true)
                self.ui.m_changeBtn:setVisible(false)
            else
                self.ui.m_changeBtn:setVisible(true)
            end
        end
    end

    if not useAni then
        setData()
        return
    end

    --翻转动画
    local scale_to = cc.ScaleTo:create(0.5,-1,1)
    local func = cc.CallFunc:create(setData)
    self.nodeList.waitNode:stopAllActions()
    self.nodeList.waitNode:runAction(cc.Sequence:create(scale_to,func))
end 

--清空个人信息
function PlayerItemNode:clearPlayerInfo( )
    self._playerInfo = nil
    self.ui.m_removeNode:setVisible(false)
    self.ui.m_headIconNode:removeAllChildren()
    if self.nodeList.nameLbl then
        self.nodeList.nameLbl:setString("")
    end
    if self.nodeList.titleLbl then
        self.nodeList.titleLbl:setString("")
    end
    if self.nodeList.waitNode then
        self.nodeList.waitNode:setVisible(true)
    end
end

--踢出小队
function PlayerItemNode:onClickRemove( )
    if self.removeFuncall then
        self.removeFuncall(self._playerInfo)
    end
end

--点击邀请
function PlayerItemNode:onClickInviteBtn( )
    if self.inviteFuncall then
        self.inviteFuncall()
    end
end

--邀请交换位置
function PlayerItemNode:onClickChangeBtn( )
    if self.exchangeFuncall then
        self.exchangeFuncall(self._playerInfo)
    end
end
--点击
function PlayerItemNode:onClickShowInfoBtn( )
    if self.shwoInfoFuncall then
        self.shwoInfoFuncall(self._playerInfo)
    end
end

function PlayerItemNode:setExchangeNodeVisible(visible)
    self.ui.m_changeNode:setVisible(visible)
end

function PlayerItemNode:getPlayerUid( )
    if self._playerInfo then
        return self._playerInfo.uid
    else
        return ""
    end
end

function PlayerItemNode:setBattleResultData(data,showWin)
    if data.kill then
        if self.nodeList.winTimesLbl then
            self.nodeList.winTimesLbl:setString(data.kill)
        end
        if showWin and self.nodeList.rankSpr then      
            self.ui.m_winSpriteBG:setVisible(atoi(data.kill) > 0)                  
            local rankTopSprName = atoi(data.kill) > 0 and "Icon_knight_5v5_win.png" or "blankFrame.png"
            self.nodeList.rankSpr:setSpriteFrame(CCLoadSprite:call('loadResource', rankTopSprName))
        end
    end    
    if data.damage then
        if self.nodeList.damageNumLbl then
            self.nodeList.damageNumLbl:setString(data.damage)
        end        
    end
    if data.isMVP then
        if self.nodeList.damageNumLbl then
            self.nodeList.damageNumLbl:setColor(cc.c3b(252,1,7))
        end
        if self.nodeList.mvpNode then
            self.nodeList.mvpNode:setVisible(true)
        end
    else
        if self.nodeList.mvpNode then
            self.nodeList.mvpNode:setVisible(false)
        end
        if self.nodeList.damageNumLbl then
            self.nodeList.damageNumLbl:setColor(cc.c3b(218,199,147))
        end
    end
 
end

function PlayerItemNode:initCDTimeNode()
    self.ui.m_cdTimeNode:setVisible(false)
    for i=1,4 do
        self.ui["m_cdSprLine"..i]:stopAllActions()
        self.ui["m_cdSprLine"..i]:setScaleX(1)
    end
end

function PlayerItemNode:showCDTimeAni(totalTime)
    self:initCDTimeNode()
    self.ui.m_cdTimeNode:setVisible(true)
    self.ui.m_changeBtn:setEnabled(false)
    if totalTime == nil then
        totalTime = 5
    end
    local delay_time = totalTime/4
    local function scaleAni(index)
        local node = self.ui["m_cdSprLine"..index]
        --终止条件
        if node == nil then
            self.ui.m_changeBtn:setEnabled(true)
            self.ui.m_cdTimeNode:setVisible(false)
            return
        end
        local scale_to = cc.ScaleTo:create(delay_time,0,1)
        local call = cc.CallFunc:create(function()
            scaleAni(index+1)
        end) 
        node:runAction(cc.Sequence:create(scale_to,call))
    end
    scaleAni(1)
end

function PlayerItemNode:showBubble(message)
    self.ui.m_bubbleNode:setVisible(true)
    self.ui.m_messageText:setString(message)

    local delay = cc.DelayTime:create(3.0)
    local function callback() 
        self.ui.m_bubbleNode:setVisible(false) 
    end
    local func = cc.CallFunc:create(callback)
    local seq = cc.Sequence:create(delay, func)
    self.ui.m_bubbleNode:stopAllActions()
    self.ui.m_bubbleNode:runAction(seq)
end

return PlayerItemNode