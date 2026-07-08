--对战棋  对战界面
local GameChessView = class("GameChessView", PopupBaseView)


function GameChessView:create()
    local view = GameChessView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "GameChess_face")
    Drequire("game.GameChess.GameChessView_ui"):create(view, 5)
    if view:initView() then return view end
end

function GameChessView:ctor()
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    self.chessPiece = {}--播放战斗结果棋子
    self.curSelectChess = 0--当前选择出阵的棋子
    self.pkChess = {}--选择出阵棋子
    self.isGameOver = false
   
end

function GameChessView:initView()
    self.ui.m_nodeTest:setVisible( false)
    self:createScrollView()
    --游戏等待时间
    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.ctrl.actId, "para4")
    self.waitEndTime = para4 == "" and "60" or tonumber(para4) 
    self:registerTouch()
    --初始化绳子
    self:initShengzi()
  
    --创建下部分 选择出站棋子，查看棋子战报
    local that =  self
    local downNode = Drequire("game.GameChess.GameChessDownView"):create(function (selectChessType)
        that.curSelectChess = selectChessType
    end)
    self.ui.m_nodeDown:addChild(downNode)
    --双方角色信息
    self:initPlayers()
    --等待开始
    self:waitStart()
  
    return true
end
function GameChessView:createScrollView()
    self.scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	self.scrollView:setViewSize(viewSize)
	self.scrollView:setPosition(CCPoint(0,0))
	self.scrollView:setScale(1.0)
	self.scrollView:ignoreAnchorPointForPosition(true)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setClippingToBounds(true)
	self.scrollView:setBounceable(false)
	self.ui.m_nodeScroll:addChild(self.scrollView)  
    self.ui.m_node:removeFromParent()
    self.scrollView:addChild(self.ui.m_node)
    local contentSize = self.ui.m_node:getContentSize()
    self.scrollView:setContentSize(contentSize)
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
    self.scrollView:setTouchEnabled(contentSize.height > viewSize.height)	
end

function GameChessView:initShengzi()
    --创建绳子末端帧动画
    local function createPar()
        local node = cc.Node:create()
        local index = 0
        local sprite = CCLoadSprite:createSprite("ActTrailsAtkFire_2.png")
        node:addChild(sprite)
        local action1  = cc.DelayTime:create(0.1)
        local callBack = cc.CallFunc:create(function()
            index =  index% 3 
            local sf = CCLoadSprite:call("getSF",  "ActTrailsAtkFire_"..(index + 2)..".png")
             sprite:setSpriteFrame(sf)
             index = index + 1
        end)
        local sequenence = cc.Sequence:create(action1,callBack)
        local repeatA = cc.RepeatForever:create(sequenence)
        node:runAction(repeatA)
        return node
    end
    --初始化倒计时绳子
    self.clipSize = self.ui.m_nodeShengzi:getContentSize()
    self.clipNode = CCClipNode:call("create",  self.clipSize.width,   self.clipSize.height)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0))
    self.ui.m_nodeShengzi:addChild(self.clipNode)
    local pro = CCLoadSprite:call("createSprite",  "shengzi.png")
    pro:setAnchorPoint(0,0)
    self.clipNode:addChild(pro)
    
    self.firePar = createPar()
    self.ui.m_nodeShengzi:addChild( self.firePar)
    self.firePar:setPosition(ccp(self.clipSize.width-20,   self.clipSize.height-20))
end

--注册我方棋盘触摸
function GameChessView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_myChessLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_myChessLayer:setTouchEnabled(true)
     self.ui.m_myChessLayer:setSwallowsTouches(true)
  
end

function GameChessView:onTouchBegan( x,y )
    if self.ui.m_myChessLayer:isVisible(true) and  touchInside( self.ui.m_myChessLayer, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false

end

function GameChessView:onTouchEnded(x,y)
    if not  touchInside( self.ui.m_myChessLayer, x, y) then
      return
    end
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
    
    for i= 1,3 do
        for j= 1,3 do
            local pos = "1"..i .. j
            if self.ui["m_node"..pos] and touchInside(self.ui["m_node"..pos], x, y) then
                if   not  self.pkChess[pos]then
                    if self.curSelectChess > 0 then
                        local chessXml=self.ctrl.chessPieceXml[self.curSelectChess]
                        self.pkChess[pos] = Drequire("game.GameChess.GameChessPieceCell"):create( chessXml)
                        self.pkChess[pos]:setScale(1.14)
                        self.ui["m_node"..pos]:addChild( self.pkChess[pos])
                    end
                else
                    self.pkChess[pos]:removeFromParent()
                    self.pkChess[pos] = nil
                end
                self:refreshMyAttack()
               
                break
            end
        end
    end
    
end
--摆阵等待阶段倒计时
function GameChessView:updateTime(dt)
    self.leftTime =  self.leftTime  - dt
    local pro =  self.leftTime /self.waitEndTime 
    self.clipNode:setContentSize(cc.size(pro*self.clipSize.width,   self.clipSize.height))
    self.firePar:setPosition(ccp(pro*self.clipSize.width,   self.clipSize.height))
    if self.leftTime > 0 then
        self.ui.m_lbCountDown:setString(math.ceil(self.leftTime))
    else
        self.ui.m_lbCountDown:setString(0)
        --移除倒计时
        if self.entry1 then
            self:getScheduler():unscheduleScriptEntry(self.entry1)
            self.entry1 = nil
        end
    end
end


--摆阵等待阶段
function GameChessView:waitStart()
    self.ctrl:reqWait()
    --刷新中心胜负场次
    self:refreshCenterWinIcon()
    --第几局
    self.ctrl.round = self.ctrl.round + 1
    --出阵按钮亮 我方棋盘可触摸
    self.ui.m_myChessLayer:setTouchEnabled(true)
    self.ui.m_btnStartFight:setVisible(true)
    self.ui.m_btnStartFight:setEnabled(true)
    self.ui.m_btnDelete:setVisible(true)
    --摆阵倒计时开始
    self.ui.m_nodeTime:setVisible(true)
    self.leftTime = self.waitEndTime
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end   
    self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
        end, 0.1, false))
    self:updateTime(0)
    --绳子初始位置
    self.clipNode:setContentSize(cc.size( self.clipSize.width,   self.clipSize.height))
    self.firePar:setPosition(ccp(self.clipSize.width-20,   self.clipSize.height-20))
    --第几局图片
    local sf = CCLoadSprite:call("getSF",  "round".. self.ctrl.round..".png")
    self.ui.m_sprRound:setSpriteFrame(sf)
    --摆阵阶段文字
    self.ui.m_lbState:setVisible(true)
    --self.ui.m_lbState:setPosition(ccp(0,-21))
    --清空我方棋盘
    self:clearMyPKChess()
    --先手攻击图片隐藏
    self.ui.m_firstAttack1:setVisible(false)
    self.ui.m_firstAttack2:setVisible(false)
end
--摆阵阶段刷新我的攻击血量
function GameChessView:refreshMyAttack()
    local attack = 0
    local hp = 0
    if not table.isNilOrEmpty(self.pkChess) then
        for k,v in pairs(self.pkChess) do
            local chessXml=self.ctrl.chessPieceXml[v.chessType]
            if chessXml then
                attack= attack + tonumber(chessXml.maxAttack)
                hp = hp + tonumber(chessXml.maxHp)
            end

        end
    end
    self.ui["m_lbBlood1"]:setString(hp)
    self.ui["m_lbAttack1"]:setString(attack)

end
--开始战斗阶段
function GameChessView:startFight()
    self.ui.m_btnDelete:setVisible(false)
    self.ui.m_btnStartFight:setVisible(false)
    self.ui.m_myChessLayer:setTouchEnabled(false)
    self.ui.m_lbState:setVisible(false)
    self.ui.m_nodeTime:setVisible(false)
    --初始化双方棋盘
    self:initChessBoard()
    --战斗动作播放开始
    self.index = 0
    if not  self.testSlow then
        if not self.entry then
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updatePlayVideo(dt)
                end, 2, false))
        end
    end

    
end
--战斗阶段 初始初始化棋盘
function GameChessView:initChessBoard()
    local myUid = PlayerInfoController:getUid()	
    dump(self.ctrl.fightPlayerData,"self.ctrl.fightPlayerData-----",10)
    local maxAttack = {0,0}
    local maxHp = {0,0}
    for k,v in pairs(self.ctrl.fightChessData) do
        local index = v.posIndex
      
        local info = v
        if not  self.chessPiece[info.chessId] then
            local row = tonumber(info.row) + 1
            local col = tonumber(info.col) + 1
            local pos = table.concat({index,row,col})
            if self.ui["m_node"..pos] then
                
                local size = self.ui["m_node"..pos]:getContentSize()
                --self.ui["m_node"..pos]:removeAllChildren()
                local chessPiece = Drequire("game.GameChess.GameChessPiece"):create()
                chessPiece:setPosition(ccp(size.width/2,size.height/2))
                chessPiece:setScale(0.94)
                self.ui["m_node"..pos]:addChild(chessPiece)
                self.chessPiece[info.chessId] = chessPiece
                maxAttack[index] = maxAttack[index] + info.maxAttack
                maxHp[index] = maxHp[index] + info.maxHp
            end
        end
        if  self.chessPiece[info.chessId] then
            info.skinId = tostring(self.ctrl.fightPlayerData[index].skin)
            self.chessPiece[info.chessId]:refreshCell(info)
        end
    end
    for i= 1,2 do
        self.ui["m_lbBlood"..i]:setString(maxHp[i])
        self.ui["m_lbAttack"..i]:setString(maxAttack[i])
        
    end
    self.ui.m_firstAttack1:setVisible(self.ctrl.firstAtk == true)
    self.ui.m_firstAttack2:setVisible(self.ctrl.firstAtk ~= true)

end
 --播放录像结束
function GameChessView:playVideoEnd()
    --移除录像倒计时
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    --判断本次比赛是否结束
    if not self.ctrl:isGameEnd() then
        self:waitStart()
    else
        --比赛结束 弹出胜负界面
        local dialogId = self.ctrl.fightPlayerWinCount[1] >=2 and "52045217" or"52045218"
        self.ctrl:resetData()
        self.isGameOver = true
        YesNoDialog:show(getLang(dialogId), function ()
            self.ctrl:reqData()
            self:closeUI()
        end)
    end
end

--战斗动作播放
function GameChessView:updatePlayVideo(dt)
    self:refreshFightAttack()
    self.index = self.index + 1
    local actionInfo =  self.ctrl.fightActionData[self.index]
    if actionInfo.fightActionType == 5 then
        --该局战斗结束
        self:playVideoEnd()
        return
    end
    local chessPiece = self.chessPiece
    local attackP = chessPiece[actionInfo.chessId]
    if attackP then
        attackP:playAttackAct(actionInfo,function()
            CCSafeNotificationCenter:postNotification("GameChess_playWarNews",CCString:create(self.index))
            if table.isNilOrEmpty(actionInfo.targets) then
                return
            end
            for i,v in ipairs(actionInfo.targets) do
                 v.skillId = v.skillId or (actionInfo.skillId or "0")
                local beattackP = chessPiece[v.chessId]
                if beattackP then
                    beattackP:playBeAttackedAct(v)
                end
            end
         end)
    end
    --是不是攻击飞的动画
    local skillId = actionInfo.skillId or "0"
    local skillXml = self.ctrl.chessSkillXml[skillId]
    if skillXml.flyFlag then
        for i,v in ipairs(actionInfo.targets) do
            local beattackP = self.chessPiece[v.chessId]
            local pic =  skillXml.effect..".png"
            self:palyFlyAction(attackP,beattackP,pic)
        end
    end 
end

--战斗阶段 飞动画
function GameChessView:palyFlyAction(startNode,endNode,flyPic)
    local function getAngleByPos(p1,p2)
        local x = p2.x - p1.x
        local y = p2.y - p1.y
        local angle = math.atan2(y, x) * 180 / math.pi
        return 360 - angle + 90
    end
    local flyPic = CCLoadSprite:call("createSprite", flyPic)
    self:addChild(flyPic)
    local size = startNode:getContentSize()
    local startPos =  self:convertToNodeSpace(startNode:convertToWorldSpace(cc.p(0,0))) 
    local endPos =  self:convertToNodeSpace(endNode:convertToWorldSpace(cc.p(0,0))) 
    startPos = ccp(startPos.x + size.width/2,startPos.y + size.height/2)
    endPos = ccp(endPos.x + size.width/2,endPos.y + size.height/2)
    flyPic:setPosition(startPos)
    local angel = getAngleByPos(startPos,endPos)
    flyPic:setRotation(angel)
    local moveto = cc.MoveTo:create(0.3, endPos)
     	local callFunc = cc.CallFunc:create(function ( ... )
     		-- body
             flyPic:removeFromParent()
     	end)
     	flyPic:runAction(cc.Sequence:create(moveto,callFunc))
end

--战斗阶段 初始化玩家
function GameChessView:initPlayers()
    local myUid = PlayerInfoController:getUid()	   
    for i,v in ipairs(self.ctrl.fightPlayerData) do
       -- local index = myUid == v.uid and 1 or 2
        local  playerInfo = v 

        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(playerInfo.country)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui["m_sprBanner"..i]:setSpriteFrame(sf)
        end

        local pic = playerInfo.pic ~= "" and playerInfo.pic or "g044.png"
        local picVer = tonumber( playerInfo.picVer or 0)
        local uid = playerInfo.uid
        local picfraId =  playerInfo.picfraId or ""
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
        self.ui["m_headNode"..i]:addChild(headIcon)

        self.ui["m_lbName"..i]:setString(playerInfo.name)
        local skinId = tostring(playerInfo.skin)
        local skindata =  self.ctrl.skinData[skinId] or {}
        local bg = i == 1 and skindata.bgMy or skindata.bgEnemy
        local default = {"myBgSkin0","enBgSkin0"}
        local sf2 = CCLoadSprite:call("getSF", ( bg or default[i])..".png")
        self.ui["m_sprChessbg"..i]:setSpriteFrame(sf2)

        self.ui["m_lbBlood"..i]:setString(0)
        self.ui["m_lbAttack"..i]:setString(0)
    end
end

--战斗阶段 刷新中心胜负图标
function GameChessView:refreshCenterWinIcon()
    --棋盘中心图片
    for i,v in ipairs(self.ctrl.fightPlayerWinCount) do
        local playerInfo = self.ctrl.fightPlayerData[i]
        local skinId = tostring(playerInfo.skin)
        local skindata =  self.ctrl.skinData[skinId] or {}
       
        local pic1 = v >= 1 and skindata.centerIconL or skindata.centerIconL_g
        local sf1 = CCLoadSprite:call("getSF",  (pic1 or "center0_1")..".png")
        self.ui["m_sprL"..i]:setSpriteFrame(sf1)

        local pic = v >= 2 and skindata.centerIconR or skindata.centerIconR_g
        local sf = CCLoadSprite:call("getSF", ( pic or "center0_2")..".png")
        self.ui["m_sprR"..i]:setSpriteFrame(sf)
    end
    
   
end

--战斗阶段刷新双方 攻击力血量
function GameChessView:refreshFightAttack()
    local attack = {0,0}
    local hp = {0,0}
    if not table.isNilOrEmpty(self.chessPiece) then
        for k,v in pairs(self.chessPiece) do
            local i = v.pieceInfo.posIndex
            hp[i] = hp[i] + v.curBlood
            attack[i] = attack[i] + v.curAttack
        end
    end
    for i=1,2 do
        self.ui["m_lbBlood"..i]:setString(hp[i])
        self.ui["m_lbAttack"..i]:setString(attack[i])
    end
end
--清除我方棋盘
function GameChessView:clearMyPKChess()
    if not table.isNilOrEmpty(self.pkChess) then
        for k,v in pairs(self.pkChess) do
            v:removeFromParent()
            self.pkChess[k] = nil
        end
    end
    if not table.isNilOrEmpty(self.chessPiece) then
        for k,v in pairs(self.chessPiece) do
            if v.pieceInfo.posIndex == 1 then
                v:removeFromParent()
                self.chessPiece[k]= nil
            end
        end
     
    end
 
end
--清除选择上阵棋子按钮
function GameChessView:onClickDelete()
     self:clearMyPKChess()
end

--返回按钮
function GameChessView:onClickBack()
   if  self.isGameOver then
       --游戏结束
       self:closeUI()
       return
   end
    YesNoDialog:show(getLang("52045216"), function ()
        self.ctrl:reqQuit()
        self:closeUI()
    end)
   

   
end
--帮助按钮
function GameChessView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52045221"))
	PopupViewController:addPopupView(view)
end
--出阵按钮
function GameChessView:onClickStartFight()
    --出阵请求
    self.ui.m_btnStartFight:setEnabled(false)
    self.ui.m_btnDelete:setVisible(false)
    local type = {}
    for i= 1,3 do
        for j= 1,3 do
            local pos = "1"..i .. j
            if self.pkChess[pos] then
                table.insert(type,self.pkChess[pos].chessType)
            else
                table.insert(type,-1)
            end
        end
    end
    self.ctrl:reqStartGame(type)
end
function GameChessView:gameEnd(ref)
    if  ref then
        --关闭界面
        self:closeUI()
        return
    end
    --游戏结束但没有关闭界面
    self.isGameOver = true
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1= nil
    end
  

end
function GameChessView:onEnter()
    registerScriptObserver(self, self.onEnterBackGround, "app.enter.background")
    self.ui.m_titleTxt:setString(getLang("52045222"))
    registerScriptObserver(self, self.startFight, "GameChess_palyFight")
    registerScriptObserver(self, self.gameEnd, "GameChess_gameEnd")
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end
function GameChessView:onEnterBackGround()
    --切到后台算断线
    self:closeUI()
    self.ctrl:reqQuit()
    YesNoDialog:show(getLang("52045367"))
end

function GameChessView:closeUI()
    PopupViewController:call("removePopupView", self)
end

function GameChessView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1= nil
    end
    self.ctrl:resetData()
    unregisterScriptObserver(self, "GameChess_palyFight")
    unregisterScriptObserver(self, "GameChess_gameEnd")
    unregisterScriptObserver(self, "app.enter.background")
end
-------------测试用---------------
function GameChessView:onBtnRight()
    self.index = math.min(self.index + 1,#self.ctrl.fightActionData-1)
    self:updatePlayVideo(0)
end
function GameChessView:onBtnLeft()
    self.index = math.max(self.index - 2,0)

    self:updatePlayVideo(0)
end
function GameChessView:onBtnNow()
    self.index = math.max(self.index - 1,0)

    self:updatePlayVideo(0)

end
function GameChessView:onClickkaiqi()
    self.testSlow = true
    self.ui.m_btntest:setEnabled(false)
end

return GameChessView
