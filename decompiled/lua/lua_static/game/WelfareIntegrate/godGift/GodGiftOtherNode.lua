local GodGiftOtherNode = class("GodGiftOtherNode", cc.Node)

function GodGiftOtherNode:create(viewSize)
    local node = GodGiftOtherNode.new(viewSize)
    Drequire("game.WelfareIntegrate.godGift.GodGiftOtherNode_ui"):create(node, 0, viewSize)
    if node:initNode() then return node end
end

function GodGiftOtherNode:ctor(viewSize)
    self.ctrl = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance()
    self.playAnimation = false
    self.viewSize = viewSize
end

function GodGiftOtherNode:initNode()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_signBtn, getLang("681013"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_wishBtn, getLang("681017"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("107516"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_inviteBtn, getLang("681020"))

    --HD 适配
   
    local platForm = SysUtiliesInLua:call("getDevicePlatformInfo")   
    local winsize = cc.Director:getInstance():getIFWinSize()
    local rate = winsize.width/winsize.height
   
    if getIsLowView() == false and (CCCommonUtilsForLua:isIosAndroidPad()  or rate > 0.6) then
        self.ui.m_listNode:setPositionY(0)
        self.ui.m_listNode:setContentSize(self.viewSize)
        self.ui.m_numNode:setPosition(self.viewSize.width / 2, self.viewSize.height / 2)
        self.ui.m_hdBg:setVisible(true)

        local originSize = self.ui.m_bg:getContentSize()
        self.ui.m_bg:setContentSize(cc.size(originSize.width, self.viewSize.height))

        local size = self.ui.m_listNode:getContentSize()
        local numSize = self.ui.m_numNode:getContentSize()
        if numSize.height > size.height then
            local scale = size.height / numSize.height
            self.ui.m_numNode:setScale(scale)
        end
        self.ui.m_bottomNode:setPositionY(-243)
        self.ui.m_hideNode:setVisible(true)
        self.hide = true
    else
        self.ui.m_hideNode:setVisible(false)
    end


    self:initDefaultUI()
    self:showStaticNum()

    return true
end

function GodGiftOtherNode:initDefaultUI()
    self.ui.m_lowNode:removeAllChildren()

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for index = 1, 3 do
        local plistPath = rootPath .. "skinparticle/" .. "godGift_" .. index .. ".plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setContentSize(686,686)
            self.ui.m_lowNode:addChild(particle)
        end
    end

    local skin_file = rootPath .. "sk_godGift.atlas" 
    -- local skin_json = rootPath .. "sk_godGift_num.json"
    local skin_json = rootPath .. "sk_godGift_point.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        self.pointAnimationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if self.pointAnimationObj then
            local function eventCb(event) self:playExplode() end
            self.pointAnimationObj:registerSpineEventHandler(eventCb, spEventType.SP_ANIMATION_EVENT)
            self.pointAnimationObj:setAnimation(0, "zhen2", true)
            self.pointAnimationObj:setPositionX(5)
            self.ui.m_upNode:addChild(self.pointAnimationObj)
        end
    end
end

function GodGiftOtherNode:showStaticNum()
    local numT = self.ctrl:getAllNumTable()
   
    for index, num in ipairs(numT) do
        if self.ui["m_nLock" .. index] then
            self.ui["m_nLock" .. index]:setVisible(false)
        end

        if self.ui["m_nNode" .. index] then
            self.ui["m_nNode" .. index]:removeAllChildren()
            Dprint("num", num)
            local numSp = CCLoadSprite:createSprite(string.format("giftNum%s.png", num))
            self.ui["m_nNode" .. index]:addChild(numSp)
        end
    end

    for index = 1, 5 do
        if self.ui["m_nUnlock" .. index] then
            self.ui["m_nUnlock" .. index]:setVisible(false)
        end
    end

    self.playAnimation = false
    CCSafeNotificationCenter:postNotification("GodGift.AniFinish")
end

function GodGiftOtherNode:playExplode()
    local particles = 
    {
        "godGift_caihua.plist",
        "godGift_explode.plist",
    }

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for _, particle in ipairs(particles) do
        
        local plistPath = rootPath .. "skinparticle/" .. particle
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setContentSize(686,686)
            self.ui.m_upNode:addChild(particle)
        end
    end

    self.pointAnimationObj:setAnimation(0, "zhen2", true)
end

function GodGiftOtherNode:checkRandomAni()
    local numT = self.ctrl:getAllNumTable()
    if self.ctrl.playRandom == 1 and #numT > 1 then
        self:playRandomAni()
    else
        self:playAni(self.ctrl.aniPos)
    end
end

function GodGiftOtherNode:playRandomAni()
    self.playAnimation = true
    local numT = self.ctrl:getAllNumTable()
    local pos = {}

    for times = 1, 4 do
        for index = #numT, 1, -1 do
            if self.ui["m_nNode" .. index] then
                local x, y = self.ui["m_nNode" .. index]:getPosition()
                table.insert(pos, ccp(x, y))
                if times == 4 and index == self.ctrl.aniPos then 
                    break 
                end
            end
        end
    end

    local function blink()
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = rootPath .. "sk_godGift.atlas" 
        local skin_json = rootPath .. "sk_godGift_point.json"
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then
            local blinkSpine = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if blinkSpine then
                local function eventCb(event)
                    blinkSpine:removeFromParent()
                    self:playAni(self.ctrl.aniPos) 
                end
                blinkSpine:registerSpineEventHandler(eventCb, spEventType.SP_ANIMATION_COMPLETE)
                blinkSpine:setAnimation(0, "xuan", false)
                blinkSpine:setPosition(0, -5)
                self.ui["m_nNode" .. self.ctrl.aniPos]:addChild(blinkSpine)
            end
        else
            self:playAni(self.ctrl.aniPos) 
        end
    end

    local blinkSp = CCLoadSprite:createSprite("godGuang.png")
    local delayTime = cc.DelayTime:create(0.1)
    local index = 1
    local posCount = #pos
    local function move() 
        blinkSp:setVisible(true)
        blinkSp:setPosition(pos[index].x, pos[index].y - 5)
        index = index + 1
        if index > posCount then
            blinkSp:removeFromParent()
            blink()
        end
    end
    local callFunc = cc.CallFunc:create(move) 
    local seq = cc.Sequence:create(delayTime, callFunc)
    local forerver = cc.RepeatForever:create(seq)
    blinkSp:runAction(forerver)
    blinkSp:setScale(2)
    blinkSp:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE))
    blinkSp:setVisible(false)
    self.ui.m_numNode:addChild(blinkSp)
end

function GodGiftOtherNode:playAni(pos)
    self.playAnimation = true

    if self.ui["m_nUnlock" .. pos] then
        self.ui["m_nUnlock" .. pos]:setVisible(true)
    end

    if self.pointAnimationObj then
        self.pointAnimationObj:setAnimation(0, "zhen1", true)
    end

    if self.ui["m_nNode" .. pos] then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    
        local skin_file = rootPath .. "sk_godGift.atlas" 
        local skin_json = rootPath .. "sk_godGift_num.json"
        -- local skin_json = rootPath .. "sk_godGift_point.json"

        local numT = self.ctrl:getAllNumTable()
        local aniName = numT[pos]
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then

            local function completeCb(event) self:showStaticNum() end

            self.numAnimationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if self.numAnimationObj then
                self.numAnimationObj:setAnimation(0, aniName, false)
                self.numAnimationObj:registerSpineEventHandler(completeCb, spEventType.SP_ANIMATION_COMPLETE)
                self.ui["m_nNode" .. pos]:removeAllChildren()
                self.ui["m_nNode" .. pos]:addChild(self.numAnimationObj)
            end
        end
    end 
end

function GodGiftOtherNode:updateNode()
    self.ui.m_btnSignMore:setVisible(true)
    if self.ctrl:isSignState() then
        self.ui.m_signBtn:setVisible(true)
        self.ui.m_wishBtn:setVisible(false)
        self.ui.m_rewardBtn:setVisible(false)
       --dump(self.ctrl.addSignTimes,"self.ctrl.addSignTimes---")
        
        if self.ctrl.isSign and self.ctrl.addSignTimes == 0 then
            self.ui.m_signBtn:setEnabled(false)
            local continueDays = self.ctrl:getContinueDays()
            self.ui.m_unlockTitle1:setString(getLang("681015", tostring(continueDays)))
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signBtn, getLang("180190"))
        else
            self.ui.m_signBtn:setEnabled(true)
            self.ui.m_unlockTitle1:setString(getLang("681014"))
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_signBtn, getLang("681013"))
        end
        
        self.ui.m_unlockTitle2:setString(getLang("681016"))
    elseif self.ctrl:isPrayState() then
        
        self.ui.m_signBtn:setVisible(false)
        self.ui.m_wishBtn:setVisible(true)
        self.ui.m_rewardBtn:setVisible(false)

        if self.ctrl.canWish > 0 then
            self.ui.m_wishBtn:setEnabled(true)
        else
            self.ui.m_wishBtn:setEnabled(false)
        end
         self.ui.m_unlockTitle1:setVisible(true)
         self.ui.m_unlockTitle2:setVisible(true)
        local continueDays = self.ctrl:getContinueDays()
        self.ui.m_unlockTitle1:setString(getLang("681015", tostring(continueDays)))
        self.ui.m_unlockTitle2:setString(getLang("681018") .. self.ctrl.canWish .. "/" .. self.ctrl.wishMax)
    elseif self.ctrl:isRewardState() then
        self.ui.m_signBtn:setVisible(false)
        self.ui.m_wishBtn:setVisible(false)
        self.ui.m_rewardBtn:setVisible(true)

        self.ui.m_unlockTitle1:setVisible(false)
        self.ui.m_unlockTitle2:setVisible(false)
    elseif self.ctrl:isRewardGetState() then
        self.ui.m_signBtn:setVisible(false)
        self.ui.m_wishBtn:setVisible(false)
        self.ui.m_rewardBtn:setVisible(true)
        self.ui.m_rewardBtn:setEnabled(false)
        self.ui.m_btnSignMore:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("681012"))

        self.ui.m_unlockTitle1:setVisible(false)
        self.ui.m_unlockTitle2:setVisible(false)
    end

    if #self.ctrl.history > 0 then
        for index, data in ipairs(self.ctrl.history) do
            if self.ui["m_helpName" .. index] then
                self.ui["m_helpName" .. index]:setString(data.name)
            end

            if self.ui["m_helpNode" .. index] then
                local picName = data.pic .. ".png"
                local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
                CCCommonUtilsForLua:setSpriteMaxSize(pic, 64)
                self.ui["m_helpNode" .. index]:removeAllChildren()
                self.ui["m_helpNode" .. index]:addChild(pic)

                local picVer = atoi(data.picVer)
                if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
                    self.m_headImgNode = HFHeadImgNode:call("create")
                    self.m_headImgNode:call("initHeadImgUrl2", self.ui["m_helpNode" .. index], CCCommonUtilsForLua:call("getCustomPicUrl", data.uid, picVer), 1.0, 64, true)
                end
            end
        end
    end

    local inViteStr = getLang("681019")
    inViteStr = inViteStr .. " "
    inViteStr = inViteStr .. tostring(self.ctrl.help)
    inViteStr = inViteStr .. "/"
    inViteStr = inViteStr .. tostring(self.ctrl.helpMax) 
    self.ui.m_inviteTitle:setString(inViteStr)

    if self.ctrl.help >= self.ctrl.helpMax then
        self.ui.m_inviteBtn:setEnabled(false)
    end

    if self.ctrl.aniPos > 0 then self:checkRandomAni() end

    --补签显示
    local signNum = #self.ctrl:getAllNumTable()

    --self.ui.m_btnSignMore:setVisible( self.ctrl.openDay > signNum and signNum < 5)
    ---优先当天签到 漏签次数（1 ）
    self.ui.m_btnSignMore:setEnabled(self.ctrl.canAddSign)
    --检查能否分享
    self:checkCanShare()
end

--检查能否截图分享
function GodGiftOtherNode:checkCanShare()
    if isShieldShareBtn() then return end
    local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    local canShare = gameShareCtl:checkCanShareByKey("god_blessing")
    if not canShare then
        return
    end
    local posY = 90
    --没有补签按钮就居中吧
    if not self.ui.m_btnSignMore:isVisible() then
        posY=50
    end
    local params = {
        sceneKey = "god_blessing",
        spriteName = "gameSceneShare_BTN.png",
        buttonSize = cc.size(96,33),
        position = ccp(560,posY)
    }
    gameShareCtl:addShareButtonOnNode(self.ui.m_numNode,params)    
end

function GodGiftOtherNode:onEnter()
    registerScriptObserver(self, self.updateNode, "GodGift.DataChange")
    registerScriptObserver(self, self.buyAddsignSucess, PAYMENT_COMMAND_RETURN)
end

function GodGiftOtherNode:onExit()
    unregisterScriptObserver(self, "GodGift.DataChange")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function GodGiftOtherNode:buyAddsignSucess(ref)
     local id = ref and ref:getCString()
     if id and id == "764492" then
        ---
        self.ctrl:reqData()
     end
   
   
end

function GodGiftOtherNode:onClickInvite()
    if self.playAnimation then return end

    local cd = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k7")) or 300
    local now = GlobalData:call("getTimeStamp")
    local mineUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local lastShareTime = CCUserDefault:sharedUserDefault():getIntegerForKey("GodGiftShare" .. mineUid, 0)
    local remain = lastShareTime + cd - now
    if remain <= 0 then
        self.ctrl:sencCommonMessage()
        CCUserDefault:sharedUserDefault():setIntegerForKey("GodGiftShare" .. mineUid, now)
        CCUserDefault:sharedUserDefault():flush()
    else
        YesNoDialog:call("showTimeWithDes", getLang("173295"), getLang("108659"), remain)
    end
end

function GodGiftOtherNode:onClickSign()
    if self.playAnimation then return end
    if self.ctrl.addSignTimes > 0 then
         self.ctrl:reqAddsign()
    else
         self.ctrl:signToday()
    end
   
    self.ui.m_signBtn:setEnabled(false)
end

function GodGiftOtherNode:onClickWish()
    if self.playAnimation then return end
    self.ctrl:wish()
end

function GodGiftOtherNode:onClickReward()
    if self.playAnimation then return end

    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("god_blessing_popup")
    local threshold = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "god_blessing", "k8"))
    local function getReward()
        self.ctrl:getAward()
        self.ui.m_rewardBtn:setEnabled(false)
    end

    if funOpen and self.ctrl.itemNum >= threshold  and self.ctrl.canTwice == true then        
        local function confirm() 
            LiBaoController.getInstance():callPayment("764491") 
        end
        local function cancel() getReward() end
        YesNoDialog:call("showYesNoFun", getLang("681641", CC_CMDITOA(self.ctrl.itemNum)), cc.CallFunc:create(confirm), self.ctrl.doublePrice, cc.CallFunc:create(cancel), getLang("107516")) 
    else
        getReward()
    end
end

function GodGiftOtherNode:onClickHide()
    self.hide = not self.hide

    local dst = self.hide and ccp(0, -243) or ccp(0, 0)
    local rotation = self.hide and -90 or 90
    
    self.ui.m_hideSp:setRotation(rotation)

    local moveTo = cc.MoveTo:create(0.2, dst)
	self.ui.m_bottomNode:stopAllActions()
	self.ui.m_bottomNode:runAction(moveTo) 
end
function GodGiftOtherNode:onClickBuySignMore( ... )
    -- body
    self.ui.m_btnSignMore:setEnabled(false)
    self.ctrl:reqCheckPayCmd("godGift.checkAddSign",function ( tbl )
        
          self.ui.m_btnSignMore:setEnabled(true)
          if type(tbl) == "boolean"  then
             return
          end
          local function confirmFunc()
              LiBaoController.getInstance():callPayment("764492") 
              PopupViewController:call("removePopupView", self.dialog)
             self.dialog = nil 
          end
          
           self.dialog = YesNoDialog:call("show", getLang("681406"), cc.CallFunc:create(confirmFunc))
           self.dialog:call("setYesButtonTitle", self.ctrl.signPrice) 
          

    end)
   
end

return GodGiftOtherNode
