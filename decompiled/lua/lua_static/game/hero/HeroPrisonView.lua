local HeroManager = require("game.hero.HeroManager")

HeroPrisonView = class("HeroPrisonView",
    function()
        return PopupBaseView:create()
    end
)
HeroPrisonView.__index = HeroPrisonView

function HeroPrisonView:create()
    local view = HeroPrisonView.new()
    if view:initView() == false then
        return false
    end

    PopupViewController:addPopupInView(view, true)


    return true
end

function HeroPrisonView:initView()

    --init
    if self:init(true, 1) == false then
        return false    
    end
    MyPrint("HeroPrisonView:initView : " )

    --resource    
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 306, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 305, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 503, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 518, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")

    --ccb
    self:setHDPanelFlag(true)
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/YingXiongPrisonView.ccbi"
    if self.m_bIsPad then
        ccbiURL = "hdccbi/YingXiongPrisonView.ccbi"
    end
    
    self.nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
    if self.nodeccb == nil then
        return false
    end
    self:addChild(self.nodeccb)

    --适配
    self:setContentSize(self.nodeccb:getContentSize())

    local addHeight = self:call("getExtendHeight")
    MyPrint("HeroPrisonView: addHeight is "..tostring(addHeight))

    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
    
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setPositionY(layer:getPositionY() - addHeight)
    self:addChild(layer,-999)

    -- 标题
    self.m_titleTxt:setString(getLang("164864"))
    CCCommonUtilsForLua:setButtonTitle(self.m_freeBtn, getLang("164876")) --释放
    CCCommonUtilsForLua:setButtonTitle(self.m_killBtn, getLang("164877")) --处决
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
    
    --scrollview
    if self.m_infoList:getContentSize().height < self.node_scroll:getContentSize().height then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.m_infoList:getContentSize())
            scrollView:setContentSize(self.node_scroll:getContentSize())
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            scrollView:ignoreAnchorPointForPosition(true)
            self.node_scroll:removeFromParent()
            self.node_scroll:setPosition(cc.p(0, 0))
            scrollView:addChild(self.node_scroll)
            scrollView:setContentOffset(CCPoint(0, self.m_infoList:getContentSize().height - self.node_scroll:getContentSize().height))
            self.m_infoList:addChild(scrollView)
        end
    end 

    self.m_heroKey = ""
    self.node_particle:removeAllChildren()
    --英雄粒子
    for i=0,1 do
        if nil~= self.node_particle then
           local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/HeroJail_"..i)
           if nil ~= particle1 then
                -- particle1:setScale(0.5)
               self.node_particle:addChild(particle1)
               particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function HeroPrisonView:initListNode()
    --add herolist
    local function heroListCB(heroKey)
        -- dump(heroId,"cjy heroid: ")
        self:refreshView(heroKey)
    end

    local buildId = FunBuildController:call("getMaxLvBuildByType", 434000)
    MyPrint("HeroPrisonView:initListNode buildId is "..buildId)
    local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
    local prisonerNum = 1 --
    if buildInfo ~= nil then
        prisonerNum = buildInfo:getProperty("para1")
    end
    local dataList = HeroManager.getPrisonerInfo()
    if dataList == nil then
        return
    end

    local data = {}
    for k,v in pairs(dataList) do
        data[#data + 1] = k
    end

    if #data < prisonerNum then
        for i=#data + 1,prisonerNum do
            data[i] = ""
        end
    end
    
    local listNodePath = "game.hero.HeroPrisonListNode"
    package.loaded[listNodePath] = nil
    local list = require(listNodePath):create(150,heroListCB,data,self.m_heroKey)
    self.listNode = list
    self.node_heroList:removeAllChildren()
    self.node_heroList:addChild(list)
end

function HeroPrisonView:setTimeInfo()
    MyPrint("HeroPrisonView:setTimeInfo")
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

function HeroPrisonView:refreshView(heroKey)
    local fadeAni = false
    if heroKey ~= self.m_heroKey then
        fadeAni = true
    end
    self.m_heroKey = heroKey
    MyPrint("HeroPrisonView:refreshView self.m_heroKey is "..self.m_heroKey)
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

    if self.m_heroKey == "" then
        MyPrint("HeroPrisonView:refreshView self.m_heroKey is empty")
        self.m_insultLabel1:setString("")
        self.m_insultLabel2:setString("")
        self.m_insultLabel3:setString("")
        self.m_insultLabel4:setString("")
        self.m_timeNode:setVisible(false)
        self.m_freeBtn:setEnabled(false)
        self.m_killBtn:setEnabled(false)
        self.img_heroBody:removeAllChildren()
        self.m_nameTxt:setString("")
        self.m_insultBtn1:setEnabled(false)
        self.m_insultBtn2:setEnabled(false)
        self.m_insultBtn3:setEnabled(false)
        self.m_insultBtn4:setEnabled(false)
    end

    --heroinfo
    local m_heroTable = HeroManager.getPrisonerInfo()
    dump(m_heroTable,"HeroPrisonView:heroinfo dump "..heroKey)
    if nil == m_heroTable then
        MyPrint("HeroPrisonView:refreshView m_heroTable is nil")
        return
    end
    self.m_heroInfo = m_heroTable[heroKey]
    if self.m_heroInfo == nil then
        MyPrint("HeroPrisonView:refreshView self.m_heroInfo is nil")
        return
    end
    
    --标题
    local heroId = self.m_heroInfo.generalId

    local name = ""
    if self.m_heroInfo.ownerAlliance ~= "" then
        name = "("..self.m_heroInfo.ownerAlliance..")"
    end
    name = name..self.m_heroInfo.ownerName
    self.m_nameTxt:setString(name)

    self.m_freeBtn:setEnabled(true)
    --英雄半身像
    self.img_heroBody:removeAllChildren()
    local spriteHero = HeroManager.createHeroBody(heroId)
    self.img_heroBody:addChild(spriteHero)

    --英雄头像
    self.img_heroBg:removeAllChildren()
    local heroBg = "hero_prison_bg.png"
    local spriteBg = CCLoadSprite:createSprite(heroBg)
    spriteBg:setScale(2)
    self.img_heroBg:addChild(spriteBg)
    
    --英雄动画
    if fadeAni then
        spriteHero:setOpacity(0)
        spriteHero:runAction(cc.FadeIn:create(0.5))
    end
end

function HeroPrisonView:onEnter()
    self.m_titleTxt:setString(getLang("164864"))
    UIComponent:call("showPopupView",1)
    local function onRefresh( ref )
        MyPrint("HeroPrisonView:onRefresh")
        self:initListNode()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_prisoner_info_refresh")
    self = tolua.cast(self, "PopupBaseView")
    MyPrint("HeroPrisonView:onEnter registerScriptObserver")
    -- HeroManager.requestPrisonerInfo()
    self:initListNode()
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
        MyPrint("HeroPrisonView:refreshView self.m_heroInfo is nil")
        return
    end

    local ownerUid = self.m_heroInfo.ownerUid
    local generalId = self.m_heroInfo.generalId
    HeroManager.freeHero(ownerUid,generalId)
end 

--处决
function HeroPrisonView:onClickKillBtn()
    --heroinfo
    if self.m_heroInfo == nil then
        MyPrint("HeroPrisonView:refreshView self.m_heroInfo is nil")
        return
    end

    local ownerUid = self.m_heroInfo.ownerUid
    local generalId = self.m_heroInfo.generalId
    HeroManager.killHero(ownerUid,generalId)
end 

--侮辱
function HeroPrisonView:onClickInsultByType(index)
    --heroinfo
    if self.m_heroInfo == nil then
        MyPrint("HeroPrisonView:refreshView self.m_heroInfo is nil")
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
    return true
end

function HeroPrisonView:onTouchMoved(x, y)
    
end

function HeroPrisonView:onTouchEnded(x, y)
    
end

