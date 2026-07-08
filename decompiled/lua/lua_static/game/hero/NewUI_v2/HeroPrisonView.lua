local HeroManager = require("game.hero.HeroManager")

local scrollHeroList = {} -- HeadCell数据列表
local isMoving = false
local touchBeganX = 0
local touchStartX = 1
local nowIndex = 0
local heroPosXDelta = 0
local HeroPrisonView = class("HeroPrisonView",
    function()
        return PopupBaseView:create()
    end
)
HeroPrisonView.__index = HeroPrisonView

function HeroPrisonView:create(heroId,datalist)
    local view = HeroPrisonView.new()
    if view:initView(heroId,datalist) == false then
        return nil
    end
    return view
end

function HeroPrisonView:initView(heroId,datalist)
    if self:init(true, 0) == false then
        return false    
    end

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 306, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 305, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 503, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 518, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    self:setHDPanelFlag(true)
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/HeroPrisonView.ccbi"
    self.m_scaleBase = 1
    heroPosXDelta = cc.Director:getInstance():getIFWinSize().width
    if self.m_bIsPad then
        self.m_scaleBase = 0.7
        heroPosXDelta = heroPosXDelta / 2.4
        ccbiURL = "hdccbi/HeroPrisonView.ccbi"
    end
    
    self.nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
    if self.nodeccb == nil then
        print("HeroPrisonView loadccb error")
        return false
    end
    self:addChild(self.nodeccb)

    --适配
    self:setContentSize(self.nodeccb:getContentSize())

    local addHeight = self:call("getExtendHeight")
    self.m_bg:setContentSize(CCSize(self.m_bg:getContentSize().width, self.m_bg:getContentSize().height + addHeight))
    self.m_bottumNode:setPositionY(self.m_bottumNode:getPositionY() - addHeight)
    
    scrollHeroList = datalist
    self.m_heroId = heroId
    local m_heroTable = HeroManager.getPrisonerInfo()
    if nil == m_heroTable then
        return
    end
    self.m_heroInfo = m_heroTable[self.m_heroId]
    if self.m_heroInfo == nil then
        return
    end
    -- 标题
    self.m_freeLabel:setString(getLang("164876"))
    self.m_killLabel:setString(getLang("164877"))
    self.m_hitNode3:setVisible(false) --侮辱3暂未开放
    self.m_hitNode2:setVisible(false) --侮辱2暂未开放
    self.m_timeNode:setVisible(false)
    --事件
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.nodeccb:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end
    self = tolua.cast(self,"PopupBaseView")

    self.node_particle:removeAllChildren()
    --英雄粒子
    if self.node_particle then
        for i = 0, 1 do
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/HeroJail_"..i)
            if particle1 then
                self.node_particle:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function HeroPrisonView:setTimeInfo()
    if self.m_heroInfo == nil then
        return
    end
    --侮辱按钮
    local insultTime = self.m_heroInfo.insultTime
    local str = ""
    local now = LuaController:call("getTimeStamp")
    local left = 0

    str = getLang("164874") --侮辱1
    self.m_insultLabel1:setColor(cc.c3b(234, 211, 148))
    CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr1, false)
    self.m_insultBtn1:setEnabled(true)
    if insultTime[HeroInsultType.Lash] > now then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr1, true)
        left = insultTime[HeroInsultType.Lash] - now
        str = format_time(left)
        self.m_insultLabel1:setColor(cc.c3b(161, 161, 161))
        self.m_insultBtn1:setEnabled(false)
    end
    self.m_insultLabel1:setString(str) --侮辱1

    str = getLang("") --侮辱2
    self.m_insultLabel2:setColor(cc.c3b(234, 211, 148))
    self.m_insultBtn2:setEnabled(true)
    CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr2, false)
    if insultTime[HeroInsultType.Enslave] > now then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr2, true)
        left = insultTime[HeroInsultType.Enslave] - now
        str = format_time(left)
        self.m_insultLabel2:setColor(cc.c3b(161, 161, 161))
        self.m_insultBtn2:setEnabled(false)
    end
    self.m_insultLabel2:setString(str) --侮辱2

    str = getLang("") --侮辱3
    self.m_insultLabel3:setColor(cc.c3b(234, 211, 148))
    CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr3, false)
    self.m_insultBtn3:setEnabled(true)
    if insultTime[HeroInsultType.Abuse] > now then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr3, true)
        left = insultTime[HeroInsultType.Abuse] - now
        str = format_time(left)
        self.m_insultLabel3:setColor(cc.c3b(161, 161, 161))
        self.m_insultBtn3:setEnabled(false)
    end
    self.m_insultLabel3:setString(str) --侮辱3

    str = getLang("164875") --侮辱4
    self.m_insultLabel4:setColor(cc.c3b(234, 211, 148))
    CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr4, false)
    self.m_insultBtn4:setEnabled(true)
    if insultTime[HeroInsultType.ForcedConfession] > now then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_hitSpr4, true)
        left = insultTime[HeroInsultType.ForcedConfession] - now
        str = format_time(left)
        self.m_insultLabel4:setColor(cc.c3b(161, 161, 161))
        self.m_insultBtn4:setEnabled(false)
    end
    self.m_insultLabel4:setString(str) --侮辱4

    --处决时间
    if self.m_heroInfo.killTime > now then
        self.m_timeNode:setVisible(true)
        left = self.m_heroInfo.killTime - now
        local total = self.m_heroInfo.killTime - self.m_heroInfo.robTime
        total = math.max(total, 0)
        local pro = 0
        if total > 0 then
            pro = left / total
        end
        pro = math.min(pro, 1)
        MyPrint("HeroPrisonView:setTimeInfo pro is ",pro)
        self.m_progress:setScaleX(1 - pro)
        local str = getLang("164880")
        str = str..format_time(left)
        self.m_progressTxt:setString(str)
        self.m_killBtn:setEnabled(false)
    else
        self.m_timeNode:setVisible(false)
        self.m_killBtn:setEnabled(true)
    end
end

function HeroPrisonView:refreshView(fadeAni)
    local function onEnterFrame( dt )
        self:setTimeInfo()
    end
    local scheduler = cc.Director:getInstance():getScheduler()
    if self.entry ~= nil then
        scheduler:unscheduleScriptEntry(self.entry)
    end
    if scheduler ~= nil then
        self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
    end

    if self.m_heroInfo == nil then
        self.m_insultLabel1:setString("")
        self.m_insultLabel2:setString("")
        self.m_insultLabel3:setString("")
        self.m_insultLabel4:setString("")
        self.m_timeNode:setVisible(false)
        self.m_freeBtn:setEnabled(false)
        self.m_killBtn:setEnabled(false)
        self.img_heroBody:removeAllChildren()
        self.m_insultBtn1:setEnabled(false)
        self.m_insultBtn2:setEnabled(false)
        self.m_insultBtn3:setEnabled(false)
        self.m_insultBtn4:setEnabled(false)
        return
    end

    local name
    if string.isNilOrEmpty(self.m_heroInfo.ownerAlliance) then
        name = self.m_heroInfo.ownerName
    else
        name = string.format("(%s)%s", self.m_heroInfo.ownerAlliance, self.m_heroInfo.ownerName)
    end
    local heroName = CCCommonUtilsForLua:call("getPropByIdGroup","general_base", self.m_heroInfo.generalId, "title")
    local hyperText = string.format("<s 24><c 00ff00ff><h %s@1><c ca965dff>:%s", name, getLang(heroName))
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),true)
    dateLabel:setAnchorPoint(cc.p(0.5, 1))
    self.m_hyperLinkNode:removeAllChildren()
    self.m_hyperLinkNode:addChild(dateLabel)
    local function onRegisterHyper()
        self:onClickInfo()
    end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    dateLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)

    self.m_freeBtn:setEnabled(true)
    --英雄半身像
    local m_heroTable = HeroManager.getPrisonerInfo()
    self.img_heroBody:removeAllChildren()
    local winSizeHeight = self.m_bg:getContentSize().height
    if self.m_bIsPad then
        winSizeHeight = winSizeHeight/2.4
    end
    self.img_heroBody:setPositionY(0)
    self.totalHero = 0
    for i,v in ipairs(scrollHeroList) do
        if v ~= "lock" and v ~= "empty" then
            local spriteHero = HeroManager.createHeroBody(m_heroTable[v].generalId, winSizeHeight, true, true)
            spriteHero:setPositionX((i - 1) * heroPosXDelta )

            self.img_heroBody:addChild(spriteHero)
            spriteHero:setVisible(false)
            if v == self.m_heroId then
                spriteHero:setVisible(true)
                self.heroImage = spriteHero
                nowIndex = i
            end
            self.totalHero = self.totalHero + 1
        end
    end
    self.img_heroBody:setPositionX(heroPosXDelta / 2 - (nowIndex - 1) * heroPosXDelta)

    --英雄头像
    self.img_heroBg:removeAllChildren()
    local heroBg = "hero_prison_bg.png"
    local spriteBg = CCLoadSprite:createSprite(heroBg)
    spriteBg:setAnchorPoint(cc.p(0.5, 1))
    spriteBg:setScale(2.65)
    if self.m_bIsPad then
        spriteBg:setScale(4)
    end
    self.img_heroBg:addChild(spriteBg)
    
    --英雄动画
    if fadeAni then
        self.heroImage:setOpacity(0)
        self.heroImage:runAction(cc.FadeIn:create(0.5))
    end
    self:setTimeInfo()
end

function HeroPrisonView:onEnter()
    self:setTitleName(getLang("164864"))
    local function onRefresh( ref )
        self.m_heroInfo = HeroManager.getPrisonerInfo()[self.m_heroId]
        self:refreshView(false)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_prisoner_info_refresh")
    self = tolua.cast(self, "PopupBaseView")
    self:refreshView(true)
end

function HeroPrisonView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_prisoner_info_refresh")
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
    end
end

--释放
function HeroPrisonView:onClickFreeBtn()
    --heroinfo
    if self.m_heroInfo == nil then
        return
    end

    local ownerUid = self.m_heroInfo.ownerUid
    local generalId = self.m_heroInfo.generalId
    HeroManager.freeHero(ownerUid,generalId)
    PopupViewController:call("removeAllPopupView")
end 

--处决
function HeroPrisonView:onClickKillBtn()
    if self.m_heroInfo == nil then
        return
    end

    local ownerUid = self.m_heroInfo.ownerUid
    local generalId = self.m_heroInfo.generalId
    HeroManager.killHero(ownerUid,generalId)
    PopupViewController:call("removeAllPopupView")
end 

--侮辱
function HeroPrisonView:onClickInsultByType(index)
    if self.m_heroInfo == nil then
        return
    end

    local ownerUid = self.m_heroInfo.ownerUid
    local generalId = self.m_heroInfo.generalId
    HeroManager.insultHero(ownerUid,generalId,tostring(index))

    local insultAni = getHeroInsultAnimation(index)
    if insultAni == nil then
        return
    end

    self.img_heroBody:addChild(insultAni)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        insultAni:setPositionY(insultAni:getPositionY() + 500)
    else
        insultAni:setPositionY(insultAni:getPositionY() + heroPosXDelta)
    end

    local dt = 1.0
    if index == 1 then
        dt = 0.1
    end
    self.nodeccb:stopAllActions();
    local shake = CCShake:call("create", 1.0, 20.0)
    local delay = cc.DelayTime:create(dt)
    local animation = cc.Sequence:create(delay,shake)
    self.nodeccb:runAction(animation)
end

function HeroPrisonView:onClickInsult1()
    self:onClickInsultByType(1)
end

function HeroPrisonView:onClickInsult2()
    self:onClickInsultByType(2)
end

function HeroPrisonView:onClickInsult3()
    self:onClickInsultByType(3)
end

function HeroPrisonView:onClickInsult4()
    self:onClickInsultByType(4)
end

--信息
function HeroPrisonView:onClickInfo()
    if self.m_heroInfo == nil then
        return
    end

    local ownerUid = self.m_heroInfo.ownerUid
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(ownerUid), "uid")
    LuaController:call("openPopViewInLua", dict)
end


function HeroPrisonView:onTipBtnClick()
    LuaController:call("showFAQ","45248")
end


function HeroPrisonView:onTouchBegan(x, y)
    if atoi(self.totalHero) < 2 then
        return false
    end

    if isTouchInside(self.m_bg, x ,y) then
        touchBeganX = x
        touchStartX = x
    end
    return true
end

function HeroPrisonView:onTouchMoved(x, y)
    if (isTouchInside(self.m_bg, x, y)) then
        local dx = x - touchBeganX;
        isMoving = false;
        if self.m_bIsPad then
            if (dx > 24 or dx < -24) then
                isMoving = true;
            end
        else 
            if (dx > 15 or dx < -15) then
                isMoving = true;
            end
        end
        if isMoving then
            self.img_heroBody:setPositionX(self.img_heroBody:getPositionX() + dx / 5)
        end
        touchBeganX = x
    end
end

function HeroPrisonView:onTouchEnded(x, y)
    isMoving = false
    local dx = x - touchStartX;
    if dx > heroPosXDelta / 2 and nowIndex > 1 then -- 右
        nowIndex = nowIndex - 1
        self.m_heroId = scrollHeroList[nowIndex]
        self.m_heroInfo = HeroManager.getPrisonerInfo()[self.m_heroId]
        CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
    elseif dx < -heroPosXDelta / 2 and nowIndex + 1 <= #scrollHeroList 
        and scrollHeroList[nowIndex + 1] ~= "lock"
        and scrollHeroList[nowIndex + 1] ~= "empty"
    then -- 左
        nowIndex = nowIndex + 1
        self.m_heroId = scrollHeroList[nowIndex]
        self.m_heroInfo = HeroManager.getPrisonerInfo()[self.m_heroId]
        CCSafeNotificationCenter:call("postNotification", "hero_prisoner_info_refresh")
    else
        self.img_heroBody:setPositionX(heroPosXDelta / 2 - (nowIndex - 1) * heroPosXDelta)
    end
end

return HeroPrisonView