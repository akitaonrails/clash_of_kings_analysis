local HeroList = require("game.hero.HeroListNode")
local HeroManager = require("game.hero.HeroManager")
local HeroUseItemView = require("game.hero.HeroUseItemView")

HeroGraveView = class("HeroGraveView",
    function()
        return PopupBaseView:create()
    end
)
HeroGraveView.__index = HeroGraveView

function HeroGraveView:create()
    local view = HeroGraveView.new()
    if view:initView() == false then
        return false
    end
    PopupViewController:addPopupInView(view, true)
    return true
end

function HeroGraveView:initView()
    --init
    if self:init(true, 1) == false then
        MyPrint("HeroGraveView init error")
        return false    
    end
    MyPrint("HeroGraveView:initView : " )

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
    ccbiURL = "ccbi/YingXiongGraveView.ccbi"
    if self.m_bIsPad then
        ccbiURL = "hdccbi/YingXiongGraveView.ccbi"
    end    
    self.nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
    if self.nodeccb == nil then
        MyPrint("HeroGraveView loadccb error")
        return false
    end
    self:addChild(self.nodeccb)

    --适配
    self:setContentSize(self.nodeccb:getContentSize())
    local addHeight = self:call("getExtendHeight")
    MyPrint("HeroGraveView: addHeight is "..tostring(addHeight))

    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
    
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setPositionY(layer:getPositionY() - addHeight)
    self:addChild(layer,-999)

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
        
        MyPrint("HeroGraveView:registerScriptTouchHandler")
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

--UI
    self.node_skillTips:setVisible(false)
    self.node_heroUnlockShow:setVisible(false)
    self.node_Talent:setVisible(false)
    self.m_skillNode1:setVisible(false)
    self.m_skillNode2:setVisible(false)
    CCCommonUtilsForLua:setSpriteGray(self.img_talentNumBg, true)
    CCCommonUtilsForLua:setSpriteGray(self.img_Talent, true)
    
    self.m_requestUpdate = false
end

function HeroGraveView:initListNode()
    MyPrint("HeroGraveView:initListNode")
    self.m_heroId = ""
    self.m_heroInfo = {}
    self.m_dataList = {}
    self.m_countNum = 0
    local m_heroTable = HeroManager.getHeroInfo()
    if nil == m_heroTable then
        MyPrint("read xml fail!")
        return
    end
    self.m_requestUpdate = false
    local dataList = {}
    for k,v in pairs(m_heroTable) do
        if v.obtain == true and v.state == HeroState.Dead then
            local dataInfo = {}
            dataInfo.key = k
            dataInfo.data = v
            table.insert(dataList,dataInfo)
        end
    end
    dump(dataList, "HeroGraveView:initListNode dump dataList ")
    if table_is_empty(dataList) then
        MyPrint("get revive hero list nil")
        self = tolua.cast(self,"PopupBaseView")
        self:call("closeSelf")
        return
    end    

--callback
    local function heroListCB(heroId)
        if heroId == self.m_heroId then
            return
        end
        self.m_heroId = heroId
        self:refreshView(self.m_heroId)
    end

    self.m_dataList = dataList
    local list = HeroList:create(150,heroListCB,dataList)
    self.listNode = list
    self.node_heroList:removeAllChildren()
    self.node_heroList:addChild(list) 
end

function HeroGraveView:refreshView(heroId)
    if heroId == nil then
        return
    end
    --heroinfo
    local m_heroTable = HeroManager.getHeroInfo()
    if nil == m_heroTable then
        MyPrint("read xml fail!")
        return
    end
    self.m_heroInfo = m_heroTable[heroId]
    if self.m_heroInfo == nil then
        MyPrint("HeroGraveView: self.m_heroInfo == nil")
        return
    end

    --UI    
    self.m_nNode:setVisible(false)
    if self.m_heroInfo.talentPoint then
        self.m_nLabel:setString(self.m_heroInfo.talentPoint)
        if self.m_heroInfo.talentPoint > 0 then
            self.m_nNode:setVisible(true)
        end
    end
    
    if self.m_heroInfo.title ~= nil then
        self.m_titleTxt:setString(getLang(tostring(self.m_heroInfo.title)))
    end
    if self.m_heroInfo.name ~= nil then    
        self.m_nameTxt:setString(getLang(tostring(self.m_heroInfo.name)))
    end
    if self.m_heroInfo.reviveTime ~= nil then
        local now = LuaController:call("getTimeStamp")
        self.m_countNum = tonumber(self.m_heroInfo.reviveTime) - now
        -- self.txt_heroStaleCount:setString(format_time(self.m_countNum))
        self.txt_heroStaleCount:setColor(cc.c3b(0,255,0))
    end        
    if self.m_heroInfo.level then
        self.m_expLevelTxt:setString(self.m_heroInfo.level)
        MyPrint("HeroMainView::initHeroInfoFromXML Begin!")
        local heroLevelTable = {}
        heroLevelTable = CCCommonUtilsForLua:getGroupByKey("general_level")
        for k,v in pairs(heroLevelTable) do
            if v.level == tostring(self.m_heroInfo.level) then
                self.m_heroJindutiaoMax = v.exp
            end
        end       
        local expScale = self.m_heroInfo.exp / self.m_heroJindutiaoMax
        expScale = math.min(1,expScale)
        self.m_expBar:setScaleX(expScale)
        self.m_expTxt:setString(self.m_heroInfo.exp.."/"..self.m_heroJindutiaoMax)
    end
    self.node_heroUnlockShow:setVisible(true)
    self.node_Talent:setVisible(true)
    self.txt_heroStaleLable:setString(getLang("164879"))
    self.node_heroKillPic:setVisible(false)
    self.btn_heroKill:setEnabled(false)     
    self.m_skillNode1:setVisible(true)
    self.m_skillNode2:setVisible(true)
    self.txt_talent:setString(getLang("169619"))

    self.m_heroskillTable = {}
    if self.m_heroInfo.base_skill then
        self.m_heroskillTable = string.split(tostring(self.m_heroInfo.base_skill), ";")
        if self.m_heroskillTable  then
             for i,v in ipairs(self.m_heroskillTable) do
                local name = CCCommonUtilsForLua:call("getPropById", v, "name")
                local description = CCCommonUtilsForLua:call("getPropById", v, "description")
                local pic = CCCommonUtilsForLua:call("getIcon", v)
                if i == 1 then
                    self.m_skillNode2:setVisible(false)
                    self.m_skillLevelText1:setString("1")
                    self.m_heroSkillTitle1 = getLang(name)
                    self.m_heroSkillContent1= getLang(description)
                    self.m_skillPicNode1:removeAllChildren()
                    local spr = CCLoadSprite:createSprite(pic)
                    CCCommonUtilsForLua:setSpriteGray(spr, true);
                    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
                    self.m_skillPicNode1:addChild(spr)
                elseif i == 2 then
                    self.m_skillNode2:setVisible(true)
                    self.m_skillLevelText2:setString("1")
                    self.m_heroSkillTitle2 = getLang(name)
                    self.m_heroSkillContent2 = getLang(description)
                    self.m_skillPicNode2:removeAllChildren()
                    local spr = CCLoadSprite:createSprite(pic)
                    CCCommonUtilsForLua:setSpriteGray(spr, true);
                    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
                    self.m_skillPicNode2:addChild(spr)
                end
            end
        end
    end

    --判断技能个数，设计UI
    if false == self.m_skillNode2:isVisible() then
        self.m_skillNode1:setPositionX( cc.Director:getInstance():getIFWinSize().width / 2)
    end

    if self.m_dataList ~= nil then
        --英雄半身像
        local spriteHero = HeroManager.createHeroBody(self.m_heroId, 700, true)
        self.img_heroBody:addChild(spriteHero)

        --背景
        self.img_heroBg:removeAllChildren()
        local heroHeadBg = "hero_graveyard_bg.png"
        local spriteBg = CCLoadSprite:createSprite(heroHeadBg)
        spriteBg:setScale(2)
        self.img_heroBg:addChild(spriteBg)
        
        --英雄动画
        spriteHero:setOpacity(0)
        spriteHero:runAction(cc.FadeIn:create(0.5) )

        --英雄粒子
        if nil~= self.node_particle then
           local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/HeroJail_rain")
           if nil ~= particle1 then
               self.node_particle:addChild(particle1)
               particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function HeroGraveView:onEnter()
    self:initListNode()

    local function onRefresh( ref )
        MyPrint("HeroGraveView:onRefresh")
        self:initListNode()
    end
    
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
    self = tolua.cast(self, "PopupBaseView")
    MyPrint("HeroGraveView:onEnter registerScriptObserver")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function HeroGraveView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function HeroGraveView:update(dt)
    self.m_countNum = self.m_countNum - 1
    self.m_countNum = math.max(0,self.m_countNum)
    self.txt_heroStaleCount:setString(format_time(self.m_countNum))
    if self.m_countNum == 0 and self.m_requestUpdate == false then
        HeroManager.heroCheckRelive(self.m_heroId)
        self.m_requestUpdate = true
    end
end

function HeroGraveView:onHeroKillClick()
    
end
--装备
function HeroGraveView:onClickEquip1()
    self:onClickEquip(1)
end 
function HeroGraveView:onClickEquip2()
    self:onClickEquip(2)
end 
function HeroGraveView:onClickEquip3()
    self:onClickEquip(3)
end 
function HeroGraveView:onClickEquip4()
    self:onClickEquip(4)
end 
function HeroGraveView:onClickEquip5()
    self:onClickEquip(5)
end 
function HeroGraveView:onClickEquip6()
    self:onClickEquip(6)
end 
function HeroGraveView:onClickEquip7()
    self:onClickEquip(7)
end 
function HeroGraveView:onClickEquip8()
    self:onClickEquip(8)
end 
    
function HeroGraveView:onClickEquip(index)

end

function HeroGraveView:onClickTalent()    
    local luaPath = "game.hero.NewUI_v2.HeroTalentView"
    local herotalent = Drequire(luaPath):create(self.m_heroId,"")

    PopupViewController:addPopupInView(herotalent)
end 
--技能

function HeroGraveView:onClickSkill1()

    self.node_skillTips:setVisible(true)
    self.node_skillTips:setPositionX(self.m_skillNode1:getPositionX() + 50)
    self.txt_skillTitle:setString(self.m_heroSkillTitle1)
    self.txt_skillContent:setString(self.m_heroSkillContent1)

    if self.txt_skillContent:getContentSize().height > 100 then
        local exHeight = self.txt_skillContent:getContentSize() - height
        self.spr_heroSkillBG:setContentSize(self.spr_heroSkillBG:getContentSize() + CCSize(0, exHeight))
        self.spr_heroSkillLine:setPositionY(sell.spr_heroSkillLine:getPositionY() + exHeight)
        self.txt_skillTitle:setPositionY(self.txt_skillTitle:getPositionY() + exHeight)
    end
end 

function HeroGraveView:onClickSkill2()

    self.node_skillTips:setVisible(true)
    self.node_skillTips:setPositionX(self.m_skillNode2:getPositionX() + 50)
    self.txt_skillTitle:setString(self.m_heroSkillTitle2)
    self.txt_skillContent:setString(self.m_heroSkillContent2)

    if self.txt_skillContent:getContentSize().height > 100 then
        local exHeight = self.txt_skillContent:getContentSize() - height
        self.spr_heroSkillBG:setContentSize(self.spr_heroSkillBG:getContentSize() + CCSize(0, exHeight))
        self.spr_heroSkillLine:setPositionY(sell.spr_heroSkillLine:getPositionY() + exHeight)
        self.txt_skillTitle:setPositionY(self.txt_skillTitle:getPositionY() + exHeight)
    end
end 

--信息
function HeroGraveView:onClickInfo()
    require("lua_static.game.hero.HeroEffectView")
    PopupViewController:addPopupView(HeroEffectView:create(self.m_heroId))
end 


function HeroGraveView:onTipBtnClick()
    LuaController:call("showFAQ","45248")
end


function HeroGraveView:onTouchBegan(x, y)
    if false == touchInside(self.spr_heroSkillBG, x, y) then

        self.node_skillTips:setVisible(false)
    end
    return true
end
function HeroGraveView:onTouchMoved(x, y)
    
end
function HeroGraveView:onTouchEnded(x, y)
    
end

