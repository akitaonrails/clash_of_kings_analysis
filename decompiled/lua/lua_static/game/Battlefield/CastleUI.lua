local CastleUI = class("CastleUI", cc.Node)

function CastleUI:ctor(point, allianceId, uid)
    self.point = point
    self.allianceId = allianceId
    self.uid = uid
    self.deadTime = 0
    self.reviveTime = 0
    self.mySelf = false
    self.hpSet = {}
    self:initSelf()
end

function CastleUI:initSelf()
    self.batchNode = cc.Node:create()
    self.unBatchNode = cc.Node:create()

    local mineUid = PlayerInfoController:getUid()
    self.mySelf = (self.uid == mineUid)

    local alliUuid = PlayerInfoController:getAllianceId()
    self.isAlly = (self.allianceId == alliUuid)

    local bg = CCLoadSprite:call("createSprite", "pubg_pro_diban01.png")
    bg:setScaleX(51)
    bg:setAnchorPoint(ccp(0.5, 0.5))
    self.batchNode:addChild(bg)

    self.bloodNode = cc.Node:create()
    self.bloodNode:setPositionX(-98)
    self.batchNode:addChild(self.bloodNode)

    if self.mySelf or self.isAlly then
        self.proBar = CCLoadSprite:call("createScale9Sprite", "PRO_lvse.png")
    else
        self.proBar = CCLoadSprite:call("createScale9Sprite", "pubg_pro_hongse.png")
    end
    self.proBar:setPositionX(-100)
    self.proBar:setAnchorPoint(ccp(0, 0.5))
    self.proBar:setVisible(false)
    self.batchNode:addChild(self.proBar)

    local fadeout = cc.FadeTo:create(0.8, 128)
    local fadein = cc.FadeTo:create(0.8, 255)
    local seq = cc.Sequence:create(fadeout, fadein)
    local forever = cc.RepeatForever:create(seq)
    self.proBar:runAction(forever)

    local kBg = CCLoadSprite:call("createSprite", "pubg_kill_bg.png")
    kBg:setScale(0.4)
    kBg:setPositionY(88)
    self.batchNode:addChild(kBg)

    self.killText = cc.Label:createWithSystemFont("", "Helvetica", 22)
    self.killText:setColor(cc.c3b(255, 35, 35))
    self.killText:setPositionY(88)
    self.unBatchNode:addChild(self.killText)

    self.stateText = cc.Label:createWithSystemFont("", "Helvetica", 22)
    self.stateText:setColor(cc.c3b(255, 35, 35))
    self.stateText:setPositionY(-38)
    self.unBatchNode:addChild(self.stateText)

    -- local function callback() self:onClickSoilder() end
    -- local scale9Sprite = CCLoadSprite:call('createScale9Sprite', 'pubg_bnt_02.png')
    -- self.soilderBtn = CCControlButton:create(scale9Sprite)
    -- self.soilderBtn:setPreferredSize(cc.size(98, 100))
    -- self.soilderBtn:setPositionY(258)
    -- self.soilderBtn:setVisible(false)
    -- self.soilderBtn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    -- self.soilderBtn:setSwallowsTouches(true)
    -- self.batchNode:addChild(self.soilderBtn)

    -- local icon = CCLoadSprite:call("createSprite", "pubg_free_army.png")
    -- icon:setPosition(49, 50)
    -- self.soilderBtn:addChild(icon)

    if self.isAlly then
        local moveBy = cc.MoveBy:create(0.75, ccp(0, 15))
        local moveRBy = cc.MoveBy:create(0.75, ccp(0, -15))
        local seq = cc.Sequence:create(moveBy, moveRBy)
        local forever = cc.RepeatForever:create(seq)

        self.stateSp = CCLoadSprite:call("createSprite", "pubg_rescue.png")
        self.stateSp:setPositionY(258)
        self.stateSp:setVisible(false)
        self.stateSp:runAction(forever)
        self.batchNode:addChild(self.stateSp)
    else
        local function callback() self:onClickQuickAttack() end
        local scale9Sprite = CCLoadSprite:call('createScale9Sprite', 'pubg_bnt_02.png')
        self.quickBtn = CCControlButton:create(scale9Sprite)
        self.quickBtn:setPreferredSize(cc.size(98, 100))
        self.quickBtn:setAnchorPoint(ccp(0.5, 0.5))
        self.quickBtn:setPositionY(258)
        self.quickBtn:setVisible(false)
        self.quickBtn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        -- self.quickBtn:setSwallowsTouches(true)
        self.batchNode:addChild(self.quickBtn)

        local icon = CCLoadSprite:call("createSprite", "pubg_pop_attack.png")
        icon:setPosition(49, 50)
        self.quickBtn:addChild(icon)
    end

    self:refreshQuick()

    registerNodeEventHandler(self)
end

function CastleUI:refreshHp(hp)
    for _, hpSp in pairs(self.hpSet) do
        hpSp:setVisible(false)
    end

    for i = 1, atoi(hp) do
        if not self.hpSet[i] then
            local blood
            if self.mySelf or self.isAlly then
                blood = CCLoadSprite:call("createSprite", "PRO_lvse.png")
            else
                blood = CCLoadSprite:call("createSprite", "PRO_hongse.png")
            end
            blood:setPositionX((i - 1) * 20)
            blood:setScale(4, 3)
            blood:setAnchorPoint(ccp(0, 0.5))
            self.bloodNode:addChild(blood)

            self.hpSet[i] = blood
        end

        self.hpSet[i]:setVisible(true)
    end

    if atoi(hp) > 0 then
        self.proBar:setVisible(false)
    end
end

function CastleUI:refreshKill(kill)
    self.killText:setString(kill)
end

function CastleUI:refreshState(deadTime, reviveTime)
    self.deadTime = atoi(deadTime) / 1000
    self.reviveTime = atoi(reviveTime) / 1000
end

function CastleUI:onEnterFrame(dt)
    self.stateText:setString("")
    
    local now = getTimeStamp()
    local which = ""   
    if now <= self.deadTime then
        self.stateText:setString(getLang("52098322", format_time(self.deadTime - now))) --52098322=剩余可复活时间:{0}
        self.stateText:setColor(cc.c3b(255, 35, 35))

        local duration = BattlefieldController.getInstance().v_ancestralDeadDuation
        local remain = self.deadTime - now
        local width = 200 * (remain / duration)
        if width > 200 then width = 200 end
        if width < 0 then width = 0 end
        self.proBar:setContentSize(cc.size(width, 18))
        self.proBar:setVisible(true)

        which = "sos"
    end

    if now < self.reviveTime then
        self.stateText:setColor(cc.c3b(132, 233, 170))
        self.stateText:setString(getLang("52098323", format_time(self.reviveTime - now))) --52098323=复活中:{0}
        which = "resuce"
    end

    if self.stateSp then
        if which ~= "" then
            local path = string.format("pubg_%s.png", which)
            local sf = CCLoadSprite:call("loadResource", path)
            if sf then
                self.stateSp:setSpriteFrame(sf)
                self.stateSp:setVisible(true)
            end
        else
            self.stateSp:setVisible(false)
        end
    end

    -- if self.mySelf then
    --     local reinforceTime = BattlefieldController.getInstance().v_ancestralReinforceTime
    --     if now < reinforceTime and showReinforce then
    --         local remain = reinforceTime - now
    --         self.stateText:setColor(cc.c3b(132, 233, 170))
    --         self.stateText:setString(getLang("52098356", format_time(remain)))
    --     elseif now >= reinforceTime and reinforceTime ~= 0 then
    --         self:onClickSoilder()
    --     end
    -- end
end

function CastleUI:onEnter()
    self:onEnterFrame()
    -- local function update(dt) self:onEnterFrame(dt) end
    -- self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)

    BattlefieldController.getInstance():bindUI(self.point, self)

    registerScriptObserver(self, self.refreshQuick, MessageType.MSG_WORLD_MARCH_CALLBACK_CLOSE)
end

function CastleUI:onExit()
    unregisterScriptObserver(self, MessageType.MSG_WORLD_MARCH_CALLBACK_CLOSE)
    -- self:getScheduler():unscheduleScriptEntry(self.entry)
    BattlefieldController.getInstance():unbindUI(self.point)
end

function CastleUI:showSoilderBtn()
    -- if self.soilderBtn:isVisible() then return end

    -- self.soilderBtn:setVisible(true)

    -- local rt0 = cc.RotateTo:create(0.01, 0)
    -- local rt1 = cc.RotateTo:create(0.1, 15)
    -- local rt2 = cc.RotateTo:create(0.1, -30)
    -- local rt3 = cc.RotateTo:create(0.1, 22)
    -- local rt4 = cc.RotateTo:create(0.1, -14)
    -- local rt5 = cc.RotateTo:create(0.1, 7)
    -- local delay = cc.DelayTime:create(2)

    -- local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, delay)
    -- local forever = cc.RepeatForever:create(seq)
    -- self.soilderBtn:stopAllActions()
    -- self.soilderBtn:runAction(forever)
end

function CastleUI:hideSoilderBtn()
    -- self.soilderBtn:setVisible(false)
end

function CastleUI:onClickSoilder()
    -- self.soilderBtn:setVisible(false)
    -- self.soilderBtn:stopAllActions()

    -- BattlefieldController.getInstance():getFreeArmy()
end

function CastleUI:refreshQuick()
    if self.waitInterface then
        self.waitInterface:call("remove")
		self.waitInterface = nil
    end

    if BattlefieldController.getInstance():isQuickDataExist(self.uid) then
        if self.quickBtn then self.quickBtn:setVisible(true) end
    end
end

function CastleUI:onClickQuickAttack()
    local showWaitInterface = BattlefieldController.getInstance():quickAttack(self.uid, self.point)
    if showWaitInterface then
        self.waitInterface = GameController:call("showWaitInterface1", self.quickBtn)
    end
end

return CastleUI