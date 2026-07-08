--小球游戏游戏界面
local SmallBallGameView = class('SmallBallGameView', PopupBaseView)
local BallGameConst = require("game.SmallGame.BallGame.SmallBallGameConst")
local BallGameCtl = require("game.SmallGame.BallGame.SmallBallGameCtl").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')
function SmallBallGameView:create()
    cc.SpriteFrameCache:getInstance():addSpriteFrames("smallGame/BallGame_face.plist")
    local view = SmallBallGameView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SmallBallGameView.ccbi",5,nil,true,{"onClickBtnRestart"})
    if view:initView() then
        return view
    end
end
function SmallBallGameView:ctor()
    self.gameConfig = BallGameCtl:getGameConfig()
    --移动次数
    self.movedNum = 0
    --剩余时间
    self.leftTime = 0
    --是否能展示重新开始
    self.isCanRestart = false
   
end
function SmallBallGameView:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRestart,getLang("52396232"))
    self.ui.m_lb1:setString(getLang("9711099"))
    self.ui.m_nodeTip:setPositionY(Cocos_iPhoneXBottomSpace)
    self:registerTouch()
    self:refreshUI()
    return true
end
function SmallBallGameView:refreshUI()
    self.movedNum = 0
    self.leftTime = 0
    local levelConfig = self.gameConfig:getLevelConfigByLv(BallGameCtl.curLevel)
    if not levelConfig then 
       return 
    end
    --背景展示
    local bgName = (levelConfig.bg or "ball_game_bg")..".png"
    self.ui.m_sprBG:setSpriteFrame( CCLoadSprite:call("getSF", bgName))
    --创建棋盘
    self.ui.m_nodeMap:removeAllChildren()
    self.gameConfig:resetMapConfigByLv(BallGameCtl.curLevel)
    self.mapView = Drequire("game.SmallGame.BallGame.SmallBallGameXmlMap"):create(self.ui.m_nodeMap:getContentSize())
    self.ui.m_nodeMap:addChild(self.mapView)
    --胜利条件描述
    local _,winData = self.gameConfig:getIsLevelWin(levelConfig)
    local winDesc = ""
    for k,v in pairs(winData) do
        winDesc = winDesc..v.desc.."\n"
    end
    self.ui.m_lbWinDesc:setString(winDesc)
   
    self.ui.m_lbTitle:setString(getLang(levelConfig.name))
    self:refreshUIUp(levelConfig)
    self.ui.m_btnRestart:setEnabled(true)
    self.ui.m_touchLayer:setTouchEnabled(true)
end

--步数限制
function SmallBallGameView:refreshUIUp2()
    local data = self.failedData[BallGameConst.FAILED.TYPE_2]
    if  not data then return end
    local leftNum = tonumber(data.para) - self.movedNum
    local desc = table.concat( { getLang("52396227"),":",leftNum})
    self.ui.m_lbDesc1:setString(desc)
    local color = leftNum <= 5 and ccc3(255,0,0) or ccc3(255,255,255)
    self.ui.m_lbDesc1:setColor(color)
    self.ui.m_sprDesc:setSpriteFrame(CCLoadSprite:call("getSF", "ball_game_02.png"))
    if  leftNum <= 5 then
        self:setAni()
    end
end
--倒计时限制
function SmallBallGameView:refreshUIUp3()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    local data = self.failedData[BallGameConst.FAILED.TYPE_3]
    if not data then return end
   
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
            end, 1, false))
    self.leftTime = tonumber( data.para)
    self.ui.m_lbDesc1:setString( table.concat( { getLang("182174"),":",self.leftTime} ))
   
end
function SmallBallGameView:refreshUIUp(levelConfig)
    local _,failedData = self.gameConfig:getIsLevelFailed(levelConfig)
    self.failedData = failedData
    self.ui.m_lbDesc1:setString("")
    self.ui.m_nodeDesc:setVisible(not table.isNilOrEmpty(failedData))
   
    for k,v in pairs(failedData) do
        self["refreshUIUp"..k](self)
    end
  
end
function SmallBallGameView:updateTime(dt)
    self.leftTime = self.leftTime - 1
	if self.leftTime > 0 then
        self.ui.m_lbDesc1:setString( table.concat( { getLang("182174"),":",self.leftTime} ))
	else
        self.ui.m_lbDesc1:setString( table.concat( { getLang("182174"),":",0} ))
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        --倒计时结束 游戏结束
        self:gameEnd(false)
	end
end
function SmallBallGameView:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x,y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)
end
function SmallBallGameView:onTouchBegan(x, y)
    if  touchInside( self.ui.m_touchLayer, x, y) then
        self.isMoved = false
        self.touchStartPT = ccp(x,y)
        return true
    end
    return false
end

function SmallBallGameView:onTouchMoved(x, y)
   if not self.isMoved and cc.pGetDistance(cc.p(x, y), self.touchStartPT) > BallGameConst.TOUCH_DIS then
        self:startMoved(self:getTouchDirect(x,y))
        self.isMoved = true
    end
end

function SmallBallGameView:onTouchEnded(x, y)
    if  not self.isMoved and touchInside( self.ui.m_touchLayer, x, y) and cc.pGetDistance(cc.p(x, y), self.touchStartPT) > BallGameConst.TOUCH_DIS then
        self:startMoved(self:getTouchDirect(x,y))
        self.isMoved = true
    end
end
function SmallBallGameView:getTouchDirect(touchX,touchY)
    local x = touchX - self.touchStartPT.x
    local y = touchY - self.touchStartPT.y
    local PI = math.pi
    local value = (math.atan2(y, x) *180/PI + 360) % 360
    local direct 
    local DIRECT = BallGameConst.DIRECT
    if (value >= 0 and value < 45)or (value >= 360-45 and value < 360) then
        --向右
        direct = DIRECT.RIGHT
    elseif value >= 45 and value < 180-45 then
        --向上
        direct = DIRECT.UP
    elseif value >= 180-45 and value < 180+45 then
        --向左
        direct = DIRECT.LEFT
    else
        --向下
        direct = DIRECT.DOWN
    end
    return direct
end
function SmallBallGameView:startMoved(direct)
    if self.isMoved then
        return
    end
    if not self.isCanRestart then
        self.isCanRestart = true
         --重新开始按钮
        self.ui.m_btnRestart:setVisible(self.isCanRestart)
    end
   
    --不能触摸
    self.ui.m_touchLayer:setTouchEnabled(false)
   
    local isMoved = self.mapView:startMove(direct,function ()
        self:moveEndCallBack()
    end)
    if not isMoved then
        self.ui.m_touchLayer:setTouchEnabled(true)
    end
end
function SmallBallGameView:moveEndCallBack()
    self.movedNum = self.movedNum + 1
    self.ui.m_touchLayer:setTouchEnabled(true)
    self:refreshUIUp2()
    self:judgeGameEnd()
end
--获得失败判断参数
function SmallBallGameView:getFailedPara()
   
    local para = {}
    para[BallGameConst.FAILED.TYPE_2] = self.movedNum 
    para[BallGameConst.FAILED.TYPE_3] = self.leftTime
    return para
end
function SmallBallGameView:judgeGameEnd(ref)
    if ref and ref:getCString()~="" then
        self:gameEnd(false)
        return
    end
    local levelConfig = self.gameConfig:getLevelConfigByLv(BallGameCtl.curLevel)
    --判断当前关卡是否胜利
    if self.gameConfig:getIsLevelWin(levelConfig) then
        self:gameEnd(true)
        return
    end
    --判断当前关卡是否失败
    if self.gameConfig:getIsLevelFailed(levelConfig,self:getFailedPara()) then
       self:gameEnd(false)
    end
end
function SmallBallGameView:gameEnd(isWin)
    --关闭触摸
    self.ui.m_touchLayer:setTouchEnabled(false)
    self.ui.m_btnRestart:setEnabled(false)
    --播放人物动画
    local resultani = isWin and "win" or "fali"
    self.mapView:setPlayerAni(resultani)
    --弹出结果界面(延时)
    local function popResult()
       
        LogController:sendBiEvent("miniBallGame", {uid=PlayerInfoController:getUid(),curId =  BallGameCtl.curLevel ,result = resultani })
        local view = Drequire("game.SmallGame.BallGame.SmallBallGameResultView"):create(isWin)
        PopupViewController:addPopupView(view)
    end
    runTimeDelayFunc(self,popResult,1)
end

function SmallBallGameView:onClickBtnRestart()
    --二次确认
    local text = getLang("52396233")
	local function confirmFunc()
        self:refreshUI()
        self.isCanRestart = false
    end
	local view = YesNoDialog:show(text, confirmFunc)
    YesNoDialog:showCancelButton(view)
end
function SmallBallGameView:onEnter()
    registerScriptObserver(self, self.refreshUI, "MSG_BALL_GAME_REFRESH")
    registerScriptObserver(self, self.closeUI, "MSG_BALL_GAME_CLOSE")
    registerScriptObserver(self, self.judgeGameEnd, "MSG_BALL_GAME_END")
end
function SmallBallGameView:closeUI()
    PopupViewController:call("goBackPopupView")
end

function SmallBallGameView:onExit()
    unregisterScriptObserver(self, "MSG_BALL_GAME_REFRESH")
    unregisterScriptObserver(self, "MSG_BALL_GAME_CLOSE")
    unregisterScriptObserver(self, "MSG_BALL_GAME_END")
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end
function SmallBallGameView:setAni()
    --播动画
    if not self.ani then
        local spine = Utils.createSpineLocal("Spine/smallGame/leftMoves", "animation","smallGame/sk_leftMoves")
        self.ani = utils.createSpine( "leftMoves","animation")
        if self.ani then
           self.ui.m_nodeDesc:addChild(self.ani)
           self.ani:setPosition(ccp(0,-10))
        end
    end
    if self.ani then
        self.ani:setAnimation(0, "animation", false)
    end
end

return SmallBallGameView
