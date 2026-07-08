-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 邀请函信封页

local GiantDragonView = class("GiantDragonView", PopupBaseView)

function GiantDragonView:ctor(fromPos)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonView.ccbi",0,nil,true,
    {"onOkBtnClick"})
    self:initView(fromPos)
end

function GiantDragonView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonView:initView(fromPos)
    self:registerTouchFuncs()
    self:initLetterBg()
    self:initAnimAndParNode(fromPos)

    self.ui.m_mailSpr:setVisible(false)
    self.ui.m_mailBg:setVisible(false)
    if fromPos then
        self.ui.m_baseNode:setVisible(false)
        self.ui.m_mailSpr:setVisible(true)
        local toX,toY = self.ui.m_baseNode:getPosition()
        self.ui.m_mailSpr:setPosition(fromPos)

        local useTime = 1.2
        local beziercofig = {}
        beziercofig[1] = cc.p(toX + 1000,toY*5/3)
        beziercofig[2] = cc.p(toX - 1000,toY*4/3)
	    beziercofig[3] = cc.p(toX,toY)
	    local bezier = cc.BezierTo:create(useTime, beziercofig)
	    bezier = tolua.cast(bezier, "cc.ActionInterval")
	    local ease = cc.EaseSineIn:create(bezier) 
        local s2 = cc.Sequence:create(cc.ScaleTo:create(useTime, 1))
        local spawn = cc.Spawn:create(ease,s2)

	    local function callback()
            self.ui.m_baseNode:setVisible(true)
            self.ui.m_mailBg:setVisible(true)
            self.ui.m_mailSpr:setVisible(false)
	    end
	    local func = cc.CallFunc:create(callback)
	   	local seq = cc.Sequence:create(spawn, func)
	   	self.ui.m_mailSpr:runAction(seq)
    else
        self:runAction(utils.getDelayAction( 0.01, function (  )
            self.ui.m_mailBg:setVisible(true)
        end ))
    end
    self:refreshView()
end

function GiantDragonView:initLetterBg()
    local isHigh = self:getMgrIns():checkHightLetter()
    if isHigh then
        self.ui.m_timeActTxt:setColor(cc.c3b(246, 255, 0))
    end
    local sprName = isHigh and 'GiantDragon_letterH.png' or 'GiantDragon_letterL.png'
    local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
    if picFrame then
        self.ui.m_mailSpr:setSpriteFrame(picFrame)
        self.ui.m_mailBg:setSpriteFrame(picFrame)
    end
end

function GiantDragonView:refreshView()
    local canOpenView = self:getMgrIns():isCanOpenView()
    self.ui.m_timeNode:setVisible(not canOpenView)
    self.ui.m_parNode:setVisible(canOpenView)
end

--特殊特效动画在这里添加
function GiantDragonView:initAnimAndParNode(fromPos)
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle = ParticleController:call("createParticle", resName)
        if particle then
            self.ui.m_parNode:addChild(particle)
            self.ui.m_parNode:setVisible(false)
        end
    end

    local animaObj = utils.createSpine( 'GiantDragonOpenLetter_face' )
    if animaObj then
        self.ui.m_animNode:addChild(animaObj)
        self.ui.m_animNode:setVisible(false)
        local function callback(event)
            if event.type == "event" then 
                local view = Drequire("game.activity.GiantDragon.GiantDragonLetterView"):create()
                PopupViewController:addPopupView(view)
                self:closeSelf()
            end
        end
        animaObj:registerSpineEventHandler(callback, spEventType.SP_ANIMATION_EVENT)
    end
    self.m_animaObj = animaObj
end

function GiantDragonView:closeSelf( )
    PopupViewController:call('removePopupView', self)
end

function GiantDragonView:onEnter()
    self:updateTimer()
end

function GiantDragonView:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GiantDragonView:onCleanup()
end

function GiantDragonView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) and not self.m_playingAnim then
        self.touchType = 1
    end
    return true
end

function GiantDragonView:onTouchMoved(x, y)
end

function GiantDragonView:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_bg, x, y) then
        self:closeSelf()
    end
end

function GiantDragonView:onOkBtnClick(pSender )
    if utils.delayClickBtn( pSender, 0.5 ) or self.m_playingAnim then
        return
    end
    if not self:getMgrIns():isCanOpenView() then
        local openTime = atoi(self:getMgrIns():getCurDataMem("openTime")) / 1000
        local last = openTime - getTimeStamp()
        local remainingDay = math.ceil(last / Seconds_Per_Day)
        LuaController:flyHint("", "", getLang('52246972', remainingDay))
        return
    end
    local isRead = self:getMgrIns():getCurDataMem("isRead")
    local goldEnvelop = self:getMgrIns():getCurDataMem("goldEnvelop")
    if isRead == '0' then
        local type = goldEnvelop == '0' and 1 or 2
        self:getMgrIns():reqMarkEnvelop(type)
    end

    if self.m_animaObj then
        self.ui.m_parNode:setVisible(false)
        self.ui.m_mailBg:setVisible(false)
        self.ui.m_animNode:setVisible(true)
        self.m_playingAnim = true
        local animName = goldEnvelop == '1' and 'gao' or 'di'
        self.m_animaObj:setAnimation(0, animName, false)
    else
        local view = Drequire("game.activity.GiantDragon.GiantDragonLetterView"):create()
        PopupViewController:addPopupView(view)
        self:closeSelf()
    end
end

function GiantDragonView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 9711726={0}后开启
    local openTime = atoi(self:getMgrIns():getCurDataMem("openTime")) / 1000
    self.timerId = XEvtTimer:createCounterTimer(openTime, function(last)
        local strTmp = getLang('101464')
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
                self:refreshView()
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            local remainingDay = math.ceil(last / Seconds_Per_Day)
            self.ui.m_timeActTxt:setString(getLang('52246972', remainingDay))
        end
    end)
end

return GiantDragonView