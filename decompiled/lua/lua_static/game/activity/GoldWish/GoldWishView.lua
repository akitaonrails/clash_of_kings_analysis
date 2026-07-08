local GoldWishView = class("GoldWishView", 
    function() 
        return PopupBaseView:create()
    end
)
GoldWishView.__index = GoldWishView

function GoldWishView.create()
    local view = GoldWishView.new()
    Drequire("game.activity.GoldWish.GoldWishView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
end

function GoldWishView:ctor ()
    Drequire('game.activity.GoldWish.GoldWishController')
    self.ctl = GoldWishController.getInstance()

    self.wishGoldInitialized = false
end

function GoldWishView:initView()
    -- 初始化数据
    self:registerTouchFuncs()
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_investButton, getLang('102328')) -- 许愿

    local descLabel = IFHyperlinkText:call("create", getLang('9200226'), cc.size(500, 0), false, false)
    descLabel:setPosition(self.ui.m_desclLabel:getPosition())
    self.ui.m_descNode:addChild(descLabel)
    
    CCLoadSprite:call("loadDynamicResourceByName", "manual")

    self.ui.m_numRemainGold:setString(getLang('9401144')) -- 全服剩余金币

    local icon = "gold_vow_bg.png"
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)
    local scaleY = 1
    if not sf then
        sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("daily_activity_1.png")
        scaleY = 2.5
    end
    if sf then
        self.ui.m_picSprite:setSpriteFrame(sf)
        self.ui.m_picSprite:setScaleY(scaleY)
    end

    self.ui.m_timeLabel:setString(getLang("9200225", '-:-:-')) -- 许愿剩余时间

    local editSize = self.ui.m_editNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "text01.png")
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(1)
    editpic:setInsetTop(1)
    editpic:setInsetRight(1)
    editpic:setInsetLeft(1)
    self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setText("0")
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode:addChild(self.m_editBox)

    self.ui.m_investButton:setEnabled(false)
    self.m_editBox:setVisible(false)

    if self.ctl:isCrossServer() then
        self.ui.m_recordLabel:setString(getLang('164891')) -- 您处于跨服中，不能执行此操作
    end

    self:refreshFromData()

    return true
end

function GoldWishView:refreshFromData ()
    MyPrint('GoldWishView:refreshFromData')
    if not self.ctl.hasReceivedData then
        return
    end
    MyPrint('GoldWishView:refreshFromData 1')

    self.ui.m_investButton:setEnabled(self.ctl.wishGold <= 0 and (self.ctl.remainGold > 0 or -1 == self.ctl.remainGold))
    self.ui.m_numRemainGold:setVisible(self.ctl.remainGold >= 0)

    if self.ctl.wishGold > 0 then
        self.ui.m_recordLabel:setString(getLang('9200228', self.ctl.wishGold, self.ctl.getGold)) -- 许愿{0}金币，获利{1}金币
        self.m_editBox:setVisible(false)
        self.ui.m_hintLabel:setString('')
        self.ui.m_investButton:setVisible(false)
    else
        self.ui.m_recordLabel:setString('') -- 许愿{0}金币，获利{1}金币
        self.m_editBox:setVisible(true)
        if not self.wishGoldInitialized then
            self.wishGoldInitialized = true -- 新数据到达时不自动刷新
            self.m_editBox:setText(self.ctl.maxGold)
        end
        self.ui.m_hintLabel:setString(getLang('9200227', self.ctl.maxGoldCfg)) -- 输入金币数量：（许愿上限为{0}金币)
    end

    if self.ctl.remainGold >= 0 then
        self.ui.m_remainGoldLabel:setString(tostring(self.ctl.remainGold))
    else
        self.ui.m_remainGoldLabel:setString('')
    end
end

function GoldWishView:onEnter()
    self:setTitleName(getLang("9200224"))   -- 新年金币许愿
    UIComponent:call("getInstance"):call("showPopupView", 8)
    
    GoldWishController.getInstance():sendInfoCmd()

    local function funcInfoRet(ref)
        self:onInfoRet(ref)
    end
    local handlerInfoRet = self:registerHandler(funcInfoRet)
    CCSafeNotificationCenter:registerScriptObserver(self, handlerInfoRet, "GoldWish:onInfoRet")

    local function funcClaimRet(ref)
        self:onClaimRet(ref)
    end
    local handlerClaimRet = self:registerHandler(funcClaimRet)
    CCSafeNotificationCenter:registerScriptObserver(self, handlerClaimRet, "GoldWish:onClaimRet")

    self:scheduleLogic(0)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:scheduleLogic(dt) end, 1, false)
end

function GoldWishView:onExit()
    -- dump("GoldWishView:onExit() ~~~~~~~~~~~~~~~~ ")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GoldWish:onInfoRet")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GoldWish:onClaimRet")

    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function GoldWishView:onTouchBegan(x, y)
    -- dump("GoldWishView:onTouchBegan ~~~~~~~~~~")
    return true
end

function GoldWishView:onTouchMoved(x, y)
    -- dump("GoldWishView:onTouchMoved ~~~~~~~~~~")
end

function GoldWishView:onTouchEnded(x, y)
    -- dump("GoldWishView:onTouchEnded ~~~~~~~~~~")
end

function GoldWishView:onInfoRet (ref)
    self:refreshFromData()
end

function GoldWishView:onClaimRet (ref)
    self:refreshFromData()
    
    local info = ref
    local wishGold = info:valueForKey("wishGold"):intValue()
    local getGold = info:valueForKey("getGold"):intValue()

    self.ui.m_animNode:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath.."sk_GoldWish_anim.atlas"--"LiBao_sh_test.lua"--
    local skin_json = rootPath.."skinparticle/GoldWish_anim.json"
    -- dump("dVowView:onGetWishResult is: ")
    if cc.FileUtils:getInstance():isFileExist(skin_json) then
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            self.ui.m_animNode:addChild(animationObj)
            animationObj:setAnimation(0, "animation", false)
            animationObj:setContentSize(cc.size(99999, 99999))
            -- animationObj:setPosition(cc.p(320, 100))
            local function CallBack(event)
                local sc = cc.ScaleTo:create(0.2, 0.05)
                local moveTo2 = cc.MoveBy:create(0.2, cc.p(320, 560))
                local spawn = cc.Spawn:create(sc, moveTo2)
                local rmv = cc.RemoveSelf:create()
                self.animationObj:runAction(cc.Sequence:create(spawn, rmv))
                self.ui.m_investButton:setEnabled(true)
            end
            animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
            self.animationObj = animationObj
            self.ui.m_investButton:setEnabled(false)
        end
    end

    local addLabel = cc.LabelBMFont:create("+" .. getGold, "pve_fnt_boss.fnt")
    if (addLabel ~= nil) then
        self.ui.m_animNode:addChild(addLabel)
        addLabel:setPositionY(250)
        addLabel:setOpacity(0)
        local delatTime1 = cc.DelayTime:create(0.25)
        local function laFunc()
            self:EndHintAnim1()
        end
        local funcall1= cc.CallFunc:create(laFunc)
        addLabel:setScale(5)
        addLabel:runAction(cc.Sequence:create(delatTime1,funcall1))
        self.m_HintSpr = addLabel
    end
end

function GoldWishView:EndHintAnim1()
    if(self.m_HintSpr) then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:setOpacity(255)
        local function laFunc()
            self:EndHintAnim() 
        end
        local funcall1= cc.CallFunc:create(laFunc)
        local delatTime1 = cc.DelayTime:create(1.1) --CCActionInterval
        local iconRotate1 = cc.ScaleTo:create(0.2, 2)
        self.m_HintSpr:runAction(cc.Sequence:create(iconRotate1,delatTime1,funcall1))
    end
end

function GoldWishView:EndHintAnim()
    local delatTime1 = cc.DelayTime:create(0.05)
    local function laFunc()
        -- self:addShakeAnim()
    end
    local funcall1= cc.CallFunc:create(laFunc)
    if (self.m_HintSpr ~= nil) then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:runAction(cc.Sequence:create(delatTime1,funcall1,cc.FadeOut:create(0.1)))
    end
end

function GoldWishView:scheduleLogic (dt)
    local curTime = getWorldTime()
    MyPrint('curTime', curTime)
    
    if not self.ctl.hasReceivedData then
        return
    end

    if 0 == curTime % 10 then -- refresh info every 10 seconds
        GoldWishController.getInstance():sendInfoCmd()
    end

    if self.ctl.endTime > curTime then
        self.ui.m_timeLabel:setString(getLang("9200225", format_time(self.ctl.endTime - curTime))) -- 许愿剩余时间:-:-:-
    else
        self.ui.m_timeLabel:setString(getLang("133083")) -- 活动结束
    end
end

function GoldWishView:onInvestButtonClick ()
    if tonumber(self.m_editBox:getText()) <= 0 then
        -- tip
        return
    end
    if tonumber(self.m_editBox:getText()) > self.ctl.maxGold then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200235"))
        return
    end

    local function confirmFunc ()
        local cmd = Drequire("game.activity.GoldWish.GoldWishCmd")("cmdGoldWishClaim", self.m_editBox:getText()):send()
        self.ui.m_investButton:setEnabled(false)
    end
    YesNoDialog:show(getLang('9200231'), confirmFunc) -- 每人只有1次许愿机会，投入金币越多，获得额外回报越多，您是否确定开始金币许愿？
end

function GoldWishView:onClickHelp ()
    local text = getLang('9200229')
    local view = TipsView:call("create", text, 0)
    PopupViewController:addPopupView(view)
end

return GoldWishView
