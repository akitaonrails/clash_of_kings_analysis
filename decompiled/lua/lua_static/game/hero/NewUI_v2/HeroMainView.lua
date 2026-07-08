-- 【英雄主界面】

local HeroManager = require("game.hero.HeroManager")
local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
local HeroRaceIcon = {
    "hero_tag_race_1.png",
    "hero_tag_race_2.png",
    "hero_tag_race_3.png",
    "hero_tag_race_4.png",
    "hero_tag_race_5.png",
    "hero_tag_race_6.png",
    "hero_tag_race_7.png",
    "hero_tag_race_8.png",
}

local HeroSubTypeIcon = {
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}

local HeroSubTypeIcon2 = {
    "yingxiong_biaoqian_bu.png",
    "yingxiong_biaoqian_qi.png",
    "yingxiong_biaoqian_gong.png",
    "yingxiong_biaoqian_che.png",
}

local HeroTitleBg = {
    "hero_tag_title_1.png",
    "hero_tag_title_2.png",
    "hero_tag_title_3.png",
    "hero_tag_title_4.png",
    "hero_tag_title_5.png",
    "hero_tag_title_6.png",
}

local HeroSexIcon = {
    "hero_tag_male.png",
    "hero_tag_female.png",
}

local HeroUnknownIcon = "hero_tag_unknown.png"

-- 5金色、1橙色、4紫色、3蓝色、2绿色、0白色
local HeroTitleBg = {
    ["0"] = "hero_tag_title_1.png",
    ["2"] = "hero_tag_title_2.png",
    ["3"] = "hero_tag_title_3.png",
    ["4"] = "hero_tag_title_4.png",
    ["1"] = "hero_tag_title_5.png",
    ["5"] = "hero_tag_title_6.png",
}
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

local ccud = cc.UserDefault:getInstance()

local scrollHeroList = {} -- HeadCell数据列表
local isMoving = false
local touchBeganX = 0
local touchBeganY = 0
local touchStartX = 1
local nowIndex = 0
local HeroMainView = class("HeroMainView",
    function()
        return PopupBaseView:create()
    end
)
HeroMainView.__index = HeroMainView


local HeroBageAndBooKConfirm = class("HeroBageAndBooKConfirm",cc.Layer)

function HeroMainView:create(param,datalist,isJumpToXL, isNoClose)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroTag_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHeroBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHeroBg_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHeroBg_2_face")
    loadCommonResource(666, true)
    if(NCPetController:getInstance():isOpenArmySkill()) then
        CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    end
    if  BattleBookCtl.getInstance():isOpen() then
        CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    end
    local view = HeroMainView.new()
    -- cclog("HeroMainView:create %s",debug.traceback())
    if CCCommonUtilsForLua:isFunOpenByKey("HeroChangeEquipmentView_open") then
        Drequire("game.hero.NewUI_v2.HeroMainView_v3_ui"):create(view, 0)
    else
        Drequire("game.hero.NewUI_v2.HeroMainView_ui"):create(view, 0)
    end
    self.heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
    if view:initView(param,datalist,isJumpToXL, isNoClose) == false then
        return nil
    end
    return view
end

function HeroMainView:initView(param,datalist,isJumpToXL, isNoClose)
    self.isNoClose = isNoClose
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    self.equipPanel = nil
    
    self.ui.m_badgeNode:setVisible(false)
    self.ui.m_nodeBook:setVisible(false)
    local winSize = cc.Director:getInstance():getIFWinSize()
    self.winSize = winSize

    local addHeight = winSize.height-self:getContentSize().height
    if not CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.m_heroTimeNode:setPositionY(self.ui.m_heroTimeNode:getPositionY() - addHeight)
    end
    self.ui.m_touchNode:setContentSize(cc.size(self.ui.m_touchNode:getContentSize().width,self.ui.m_touchNode:getContentSize().height+addHeight))
    self:bindEquipNode()

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_awakePtNodeMain:setVisible(false)
    self.ui.m_labelTalent:setString(getLang("160112"))
    self.ui.m_labelSkill:setString(getLang("102539"))
    self.ui.m_labelProperty:setString(getLang("102136"))
    self.m_equipPanel = nil

    LuaScriptGuideController:getInstance():addUI("HeroData_INF_1", self.ui.m_btnBattleBook)
    LuaScriptGuideController:getInstance():addUI("HeroData_INF_2", self.ui.m_btnBadge)
    LuaScriptGuideController:getInstance():addUI("HeroData_INF_3", self.ui.m_talentBtn)
    LuaScriptGuideController:getInstance():addUI("HeroData_INF_4", self.ui.m_skillBtn)
    LuaScriptGuideController:getInstance():addUI("HeroData_INF_5", self.ui.m_propBtn)
    LuaScriptGuideController:getInstance():addUI("HeroData_INF_6", self.ui.m_starTouchNode)
    LuaScriptGuideController:getInstance():addUI("HeroData_INF_7", self.ui.m_expBtn)

    --监禁英雄显示文字
    self.donwLabel = cc.Label:createWithSystemFont(getLang("164885"), "Helvetica", 22, cc.size(0.0,0))        
    self.donwLabel:setPositionX(self.ui.m_itemName:getPositionX())
    self.donwLabel:setPositionY(self.ui.m_itemName:getPositionY() - 50)
    self.donwLabel:setColor(cc.c3b(161, 161, 161))
    self.donwLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.donwLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    self.donwLabel:setDimensions(0, 0) 
    self.ui.m_heroTimeNode:addChild(self.donwLabel)

    --未招募英雄
    local heroStateText = "<s 22><c ff0000ff>"..getLang("169609")
    self.heroStateLabel = IFHyperlinkText:call("create",heroStateText,cc.size(600,0),true)
    self.ui.node_heroLockShow:addChild(self.heroStateLabel)

    self.m_currEquipType = -1
    self.heroImage = nil
    self.heroLocked = false
    self.isShowPowerList = false

    self.pageIndex = 1
    self:updatePageState()
    self.m_heroId = tostring(param)
    Dprint("self.m_heroId  ", self.m_heroId)
    scrollHeroList = datalist
    self:updateView()

    self.ui.m_reviveNode:setVisible(false)
    self.ui.btn_revive:setEnabled(false)

    -- iphone x 底部按钮适配
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        dump("[HeroMainView] checkBeIphoneX is wait test")
        
        local nodeArr = { self.ui.m_reviveNode, self.ui.node_bottomButtons, self.ui.m_expNode,  self.ui.node_heroLockShow}
        for k,tNode in ipairs(nodeArr) do
            tNode:setPositionY(tNode:getPositionY() + Cocos_iPhoneXBottomSpace)
        end
        
        local offsetY = 30
        self.ui.m_suitRoot:setPositionY(self.ui.m_suitRoot:getPositionY() + offsetY)
        self.ui.m_nodeEquips:setPositionY(self.ui.m_nodeEquips:getPositionY() + offsetY)
        self.ui.m_equipListBg:setPositionY(self.ui.m_equipListBg:getPositionY() + offsetY)
        self.ui.m_equipListNode:setPositionY(self.ui.m_equipListNode:getPositionY() + offsetY)
    end

    -- 动态调整装备列表尺寸
    local sizeBg = self.ui.m_equipListBg:getContentSize()
    local y = self.ui.m_equipListBg:getPositionY() + self.ui.m_equipListBg:getParent():getPositionY()
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.m_equipListBg:setContentSize(sizeBg.width, sizeBg.height - 100)
    else
        self.ui.m_equipListBg:setContentSize(sizeBg.width, winSize.height - y - 120)
    end
    local sizeList = self.ui.m_equipListNode:getContentSize()
    self.ui.m_equipListNode:setContentSize(sizeList.width, self.ui.m_equipListBg:getContentSize().height - 50)
    self.ui.m_equipTitle:setPositionY(self.ui.m_equipListBg:getPositionY() + self.ui.m_equipListBg:getContentSize().height - 18)

    -- 英雄图鉴
    if CCCommonUtilsForLua:isFunOpenByKey('hero_buff') then
        self.ui.m_starTouchNode:setPositionX(-self.ui.m_starTouchNode:getPositionX())
        self.ui.m_starMountNode:setPositionX(-self.ui.m_starMountNode:getPositionX())
        self.ui.m_nodeOfficial:setVisible(true)
        self.ui.m_labelOfficial:setString(getLang("169966"))    --169966=委任官职
    else
        self.ui.m_nodeOfficial:setVisible(false)
    end    

    self.ui.m_lblSeekHelp:setString(getLang("165500"))

    self.ui.m_labelSOK:setString(getLang('52015001'))--52015001=骑士之剑
    self:addRefreshAD()

    self:updateTagNode()

    if self.heroPowerControl:isOpenNewHeroView() then
        self.ui.m_starTouchNode:setPosition(cc.p(-self.ui.m_starTouchNode:getPositionX() + 10, self.ui.m_starTouchNode:getPositionY() - 90))
        self.ui.m_starMountNode:setPosition(cc.p(-self.ui.m_starMountNode:getPositionX() + 10, self.ui.m_starMountNode:getPositionY() - 90))
        self.ui.m_tagNode:setPositionY(self.ui.m_tagNode:getPositionY() - 50)
        self.ui.m_pDescNode:setPositionY(self.ui.m_pDescNode:getPositionY() - 50)
        self.ui.m_storyButton:setPosition(ccp(600, self.ui.m_nodePower:getPositionY()-10))
        self.ui.m_nodeSkin:setPosition(ccp(-265, self.ui.m_nodeSkin:getPositionY()+50))
        self.ui.m_sokNode:setPosition(ccp(-265, self.ui.m_nodeSkin:getPositionY()-115))
        self.ui.m_nodeOfficialIconAdd:setVisible(true)
        self.ui.m_nodeSKOIconAdd:setVisible(true)
        self.ui.m_nodeSkinIconAdd:setVisible(true)
        self.ui.m_raceRoot:setVisible(false)
        self.ui.m_sexRoot:setVisible(false)
        self.ui.m_subtypeRoot:setPosition(ccp(150, 40))
        self.ui.m_subtypeIcon:setScale(0.7)
        self.ui.node_prisoner:setPosition(ccp(self.ui.m_tagNode:getPositionX() + 250, self.ui.m_tagNode:getPositionY()+10))
    end
    return true
end

function HeroMainView:updatePowerInfo()
    self.ui.m_nodePowerList:setVisible(false)
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if not heroInfo or not heroInfo.obtain then
        return
    end

    if self.heroPowerControl:isOpenNewHeroView() then
        self.ui.m_nodePower:setVisible(true)
        local power = self.heroPowerControl:getHeroTotalPower(self.m_heroId)
        self.ui.m_lblPower:setString(CC_CMDITOA(power))
        self.ui.m_sprPower:setPositionX(self.ui.m_lblPower:getPositionX() - self.ui.m_lblPower:getContentSize().width/2 - 10)
        self.ui.m_btnPowerList:setPositionX(self.ui.m_lblPower:getPositionX() + self.ui.m_lblPower:getContentSize().width/2 + 40)
    end
end

function HeroMainView:updateTagNode()
    if not isFunOpenByKey("general_tag") or (self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Captured) then -- 被俘虏时不显示
        self.ui.m_tagNode:setVisible(false)
        return
    end

    self.ui.m_tagNode:setVisible(true)

    local subtype = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.m_heroId, "subtype")
    local spriteName = HeroSubTypeIcon[atoi(subtype)]
    if self.heroPowerControl:isOpenNewHeroView() then
        local subtype2 = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.m_heroId, "subtype2")
        if subtype2 and subtype2 ~= "" and subtype2 ~= "0" then
            spriteName = HeroSubTypeIcon2[atoi(subtype2)]
        end
        self.ui.m_subtypeBg:setVisible(false)
    else
        self.ui.m_subtypeBg:setVisible(true)
    end

    if spriteName then
        self.ui.m_subtypeIcon:setSpriteFrame(CCLoadSprite:call("loadResource", spriteName))
        self.ui.m_subtypeIcon:setScale(1)
    else
        self.ui.m_subtypeIcon:setSpriteFrame(CCLoadSprite:call("loadResource", HeroUnknownIcon))
        self.ui.m_subtypeIcon:setScale(1)
    end

    local gender = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.m_heroId, "gender")
    spriteName = HeroSexIcon[atoi(gender)]
    if spriteName then
        self.ui.m_sexIcon:setSpriteFrame(CCLoadSprite:call("loadResource", spriteName))
        self.ui.m_sexIcon:setScale(0.5)
    else
        self.ui.m_sexIcon:setSpriteFrame(CCLoadSprite:call("loadResource", HeroUnknownIcon))
        self.ui.m_sexIcon:setScale(1)
    end

    local civilization = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.m_heroId, "civilization")
    spriteName = HeroRaceIcon[atoi(civilization)]
    if spriteName then
        self.ui.m_raceIcon:setSpriteFrame(CCLoadSprite:call("loadResource", spriteName))
        self.ui.m_raceIcon:setScale(0.5)
    else
        self.ui.m_raceIcon:setSpriteFrame(CCLoadSprite:call("loadResource", HeroUnknownIcon))
        self.ui.m_raceIcon:setScale(1)
    end
end

function HeroMainView:addRefreshAD()
    -- 添加通用广告
    if not self.adKey then
        self.adKey = {
            ["53580"] = AD_TYPE.HERO_53580,
            ["53582"] = AD_TYPE.HERO_53582,
        }
    end
    local key = self.adKey[self.m_heroId]
    self.ui.m_adParentNode:setVisible( key ~= nil)
    if key ~= nil then
        local _node = Drequire('utils.commonAdNode'):create(key)
        if _node then
            self.ui.m_adParentNode:removeAllChildren()
            self.ui.m_adParentNode:addChild(_node)
        end
    end
end

function HeroMainView:onTouchBegan(x, y)
    Dprint("HeroMainView:onTouchBegan")
    self.touchType = 0
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if nil == heroInfo then
        return false
    end
    if self.ui.m_equipBagNode:isVisible() then
        return false
    end

    if self.ui.m_nodePowerList:isVisible() and not isTouchInside(self.ui.m_powerListNode, x, y) then
        self:closePowerListView()
        return false
    end

    if self.m_heroInfo.obtain == false and isTouchInside(self.ui.img_clickErea, x, y) and not isTouchInside(self.m_skillTouchSprite,x,y) then
        self.touchType = 1
        self.ui.m_touchNode:removeAllChildren()
        self.pageIndex = 1
        self.m_currEquipType = -1
        self:updatePageState()
        CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
        return false
    end 

    if heroInfo:isObtain() and isTouchInside(self.ui.m_starTouchNode, x, y) and self.ui.m_starNode:isVisible() then
        Dprint("touchType  3")
        self.touchType = 3
        return true
    end
    
    if isTouchInside(self.ui.m_touchNode, x ,y) then
        self.touchType = 2
        touchBeganX = x
        touchBeganY = y
        touchStartX = x
        return true
    end

    return false
end

function HeroMainView:onTouchMoved(x, y)
    if (isTouchInside(self.ui.m_touchNode, x, y)) then
        local dx = x - touchBeganX;
        isMoving = false;
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            if (dx > 24 or dx < -24) then
                isMoving = true;
            end
        else 
            if (dx > 10 or dx < -10) then
                isMoving = true;
            end
        end
        if isMoving then
            if CCCommonUtilsForLua:call("isIosAndroidPad") then
                dx = dx / 2.4
            end
            if dx > 0 then --往右滑动 显示上一个
                if nowIndex > 1 then
                    self.ui.img_heroBody:setPositionX(self.ui.img_heroBody:getPositionX() + dx / 5)
                end
            else
                if nowIndex + 1 <= #scrollHeroList then
                    self.ui.img_heroBody:setPositionX(self.ui.img_heroBody:getPositionX() + dx / 5)
                end
            end
        end
        touchBeganX = x
    end
end

function HeroMainView:onTouchEnded(x, y)
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if nil == heroInfo then
        return
    end
    if self.touchType == 2 then
        isMoving = false
        local dx = x - touchStartX;
        if dx > cc.Director:getInstance():getIFWinSize().width / 4 and nowIndex > 1 then -- 右
            nowIndex = nowIndex - 1
            self.m_heroId = scrollHeroList[nowIndex]
            self.pageIndex = 1
            self.m_currEquipType = -1
            self:updatePageState()
            self:addRefreshAD()
            CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
            self:updateArrow()
        elseif dx < -cc.Director:getInstance():getIFWinSize().width / 4 and nowIndex + 1 <= #scrollHeroList and scrollHeroList[nowIndex + 1] ~= "lock" then -- 左
            nowIndex = nowIndex + 1
            self.m_heroId = scrollHeroList[nowIndex]
            self.pageIndex = 1
            self.m_currEquipType = -1
            self:updatePageState()
            self:addRefreshAD()
            CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
            self:updateArrow()
        else
            local posx = cc.Director:getInstance():getIFWinSize().width / 2 - (nowIndex - 1) * cc.Director:getInstance():getIFWinSize().width
            if CCCommonUtilsForLua:call("isIosAndroidPad") then
                posx = posx / 2.4
            end
            self.ui.img_heroBody:setPositionX(posx)
        end
    end
    if self.touchType == 3 then
        if isTouchInside(self.ui.m_starTouchNode, x, y) then
           if heroInfo:isObtain() then
                if HeroStarSkillTreeCtl:isOpen(self.m_heroId) then
                    local skillId = heroInfo:getNextStarUnlockSkillId()
                    local skillInfo = not string.isNilOrEmpty(skillId) and  NewHeroBaseSkillInfo.new(skillId)
                    local view = Drequire("game.hero.NewUI_v2.HeroStarUpViewNew"):create(self.m_heroId,skillInfo,true)
                    PopupViewController:call("addPopupView", view)
                    return
                end
                local view = myRequire("game.hero.NewUI.HeroStarUpView").create(self.m_heroId)
                PopupViewController:call("addPopupInView", view)
            end
        end
    end
end

function HeroMainView:onLeftBtnClick()
    self:closePowerListView()
    if nowIndex > 1 then 
        nowIndex = nowIndex - 1
        self.m_heroId = scrollHeroList[nowIndex]
        self.pageIndex = 1
        self.m_currEquipType = -1
        self:updatePageState()
        self:addRefreshAD()
        CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
        self:updateArrow()
    end
end

function HeroMainView:onRightBtnClick()
    self:closePowerListView()
    if nowIndex + 1 <= #scrollHeroList and scrollHeroList[nowIndex + 1] ~= "lock" then
        nowIndex = nowIndex + 1
        self.m_heroId = scrollHeroList[nowIndex]
        self.pageIndex = 1
        self.m_currEquipType = -1
        self:updatePageState()
        self:addRefreshAD()
        CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
        self:updateArrow()
    end
end

function HeroMainView:updateArrow()
    self.ui.m_leftArrow:setVisible(nowIndex > 1)
    self.ui.m_sprLeftArrow:setVisible(nowIndex > 1)
    self.ui.m_rightArrow:setVisible(nowIndex + 1 <= #scrollHeroList and scrollHeroList[nowIndex + 1] ~= "lock")
    self.ui.m_sprRightArrow:setVisible(nowIndex + 1 <= #scrollHeroList and scrollHeroList[nowIndex + 1] ~= "lock")
end

--富文本跳转
function HeroMainView:onClickInfo()
    if self.m_heroInfo == nil then
        return
    end
    if DynamicResourceController2:call("checkDynamicResource", "newHero") == false or CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero") then
        LuaController:flyHint("", "", getLang(169633))
        return
    end
    --cjytest
    --升级状态可以打开驻守界面吗?
    if self.m_heroInfo.buildUuid then
        local buildInfo = FunBuildController:call("getInstance"):call("getFunBuildInfoByUuid",self.m_heroInfo.buildUuid)
        if buildInfo then
            Dprint(FunBuildInfo.getProperty, "FunBuildInfo.getProperty")
            buildInfo = tolua.cast(buildInfo, "FunBuildInfo")
            local buildId = buildInfo:getProperty("itemId")
            Dprint("cjy buildid: ",buildId)
            PopupViewController:call("removeAllPopupView")
            local scene = ImperialScene:call("getInstance")
            if scene then
                scene:call("onMoveToBuildAndOpen", buildId)                
                local lua_path = "game.hero.HeroGarrisonView"
                package.loaded[lua_path] = nil
                local dict = {
                    buildId = tostring(buildId),
                    uuid = tostring(self.m_heroInfo.buildUuid,1),
                    garrisonState = true
                }
                local bank = require(lua_path):create(dict)
                PopupViewController:addPopupInView(bank)
            end    
        end        
    end    
end 

function HeroMainView:updateView()
    local heroList = HeroManager.getHeroInfo()
    self.m_heroInfo = {}
    self.m_heroInfo = heroList[self.m_heroId]
    self.m_haveHero = false

    if self.m_heroInfo == nil then
        self.ui.m_heroFour:setVisible(false)
        return
    end
    -- 四周年英雄标志
    self.ui.m_heroFour:setVisible(self.m_heroInfo.id=='53544')

    local skinList = require("game.hero.HeroSkinManager").getInstance():getHeroSkinList(self.m_heroId)
    self.ui.m_nodeSkin:setVisible(#skinList > 0)
    self.ui.m_labelSkin:setString(getLang("176617"))    --176617=英雄时装
    
    --【Awen】英雄换装提示
    if require("game.hero.HeroSkinManager").getInstance():isShowHint(self.m_heroId) then
        self.ui.m_nodeSkinHint:setVisible(true)
        if self.ui.m_nodeSkinHint:getChildrenCount() == 1 then
            self.ui.m_sprNew:stopAllActions()
            local _moveUp = cc.MoveBy:create(0.3, cc.p(0, 15))
            local _moveDown = cc.MoveBy:create(0.3, cc.p(0, -15))
            local _seq = cc.Sequence:create(_moveUp, _moveDown)
            self.ui.m_sprNew:runAction(cc.RepeatForever:create(_seq))

            for index = 1, 2 do
                local pName = string.format("QueueGlow_%d", index)
                local particle = ParticleController:call("createParticle", pName)
                self.ui.m_nodeSkinHint:addChild(particle)
            end
        end
    else
        self.ui.m_nodeSkinHint:setVisible(false)
    end

    self.ui.btn_newFragment:setVisible(false)
    local heroLocked = self.m_heroInfo.state == HeroState.Captured or self.m_heroInfo.state == HeroState.Dead
    self:updateHeroImage(heroLocked)
    self.heroLocked = heroLocked
    
       self.isRed = false 
    if  CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_ab") then 
        self.isRed = HeroManager.getHeroTalentIsObsolete(self.m_heroId)
        if  self.ui.m_pSpriteRed then
           self.ui.m_pSpriteRed:setVisible(self.isRed)
        end 
    end 

    if self.ui.m_talentPtNodeMain then
        self.ui.m_talentPtNodeMain:stopAllActions()
        self.ui.m_talentPtNodeMain:setVisible(false)
        if self.m_heroInfo.obtain then
            self.ui.m_talentPtNodeMain:setVisible(self.m_heroInfo.talentPoint > 0 and (not self.isRed))
            if self.ui.m_talentPtNodeMain:isVisible() then
                local moveDown1 = cc.MoveBy:create(0.2, ccp(0, -8))
                local delay1 = cc.DelayTime:create(0.4)
                self.ui.m_talentPtNodeMain:runAction(cc.RepeatForever:create(cc.Sequence:create(moveDown1, moveDown1:reverse(), delay1)))
                self.ui.m_talentPtLabelMain:setString(tostring(self.m_heroInfo.talentPoint)) 
                
            end
        end
    end
    
 

   if self.ui.m_propertyPtNodeMain  then--wangyian   --免费属性洗炼次数气泡
        self.ui.m_propertyPtNodeMain:stopAllActions()
        self.ui.m_propertyPtNodeMain:setVisible(false)
        if self.m_heroInfo.obtain then
            local hasPro = self:IsHeroHasProperty()
            self.ui.m_propertyPtNodeMain:setVisible((HeroManager.getRefineCanUseNum() > 0) and hasPro)
            if self.ui.m_propertyPtNodeMain:isVisible() then
                local moveDown1 = cc.MoveBy:create(0.2, ccp(0, -8))
                local delay1 = cc.DelayTime:create(0.4)
                self.ui.m_propertyPtNodeMain:runAction(cc.RepeatForever:create(cc.Sequence:create(moveDown1,moveDown1:reverse(),delay1)))
                self.ui.m_propertyPtLabelMain:setString(tostring(HeroManager.getRefineCanUseNum()))

            end
        end
    end
    if self.ui.m_awakePtNodeMain  then
        self.ui.m_awakePtNodeMain:stopAllActions()
        self.ui.m_awakePtNodeMain:setVisible(false)
        if self.m_heroInfo.obtain then
            local canAwake = HeroManager.isHeroCanAwake(self.m_heroId)
            self.ui.m_awakePtNodeMain:setVisible(canAwake)
            if self.ui.m_awakePtNodeMain:isVisible() then
                local moveDown1 = cc.MoveBy:create(0.2, ccp(0, -8))
                local delay1 = cc.DelayTime:create(0.4)
                self.ui.m_awakePtNodeMain:runAction(cc.RepeatForever:create(cc.Sequence:create(moveDown1,moveDown1:reverse(),delay1)))
                self.ui.m_awakePtLabelMain:setString("1")

            end
        end
    end
    if not heroLocked then
        local haveHero = false
        if self.m_heroInfo.obtain == true then
            haveHero=true
            self:refreshEquipment()
            self:updateHeroExp()
            self:updateHeroState()
        else
            self:updateUnObtainHero()
        end
        self.m_haveHero = haveHero
        self.ui.node_heroUnlockShow:setVisible(haveHero)
        self.ui.node_heroLockShow:setVisible(not haveHero)
        if self.m_currEquipType==-1 then
            self.ui.m_expNode:setVisible(haveHero)
        end
        self:updateTakeOffBtns()
    else
        self.ui.m_killItemNode:removeAllChildren()
        local itemIcon = tostring(CCCommonUtilsForLua:call("getPropById", 211185, "icon"))..".png"
        itemIcon = CCCommonUtilsForLua:call("getIcon", "211185")
        local spr = CCLoadSprite:createSprite(itemIcon)
        if spr:getContentSize().width > 10 then
            self.ui.m_killItemNode:addChild(spr)
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, self.ui.m_killItemNode:getContentSize().width)
            spr:setPosition(self.ui.m_killItemNode:getContentSize().width/2,self.ui.m_killItemNode:getContentSize().height/2)
            spr:setScale(1.1)
        end
        self.ui.m_itemName:setString(CCCommonUtilsForLua:call("getNameById", "211185"))
        self.ui.m_itemName:setVisible(self.m_heroInfo.state == HeroState.Captured)
        self.donwLabel:setVisible(self.m_heroInfo.state == HeroState.Captured)
        self.ui.m_btnKill:setVisible(self.m_heroInfo.state == HeroState.Captured)
        self.ui.m_killItemNode:setVisible(self.m_heroInfo.state == HeroState.Captured)
        self.ui.m_nodeSeekHelp:setVisible(self.m_heroInfo.state == HeroState.Captured)
        if self.ui.m_killItemNode:isVisible() then
            self.ui.m_reviveNode:setVisible(false)
        end
        self:secondFrame(0)
        self.ui.node_countdown:setVisible(true)
        if self.m_heroInfo.state == HeroState.Captured then
            self.ui.node_countdown:setVisible(false)
        end
    end
    self.ui.m_heroHaveNode:setVisible(not heroLocked)
    self.ui.m_heroTimeNode:setVisible(heroLocked)

    self:refreshStars()

    -- 套装
    local hasSuit = true
    --[[
    local suitMap = {}
    for i = 0, 5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", i, self.m_heroId)
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", equipUuid)
            if equipInfo and equipInfo:call("isSuitEquip")then
                local suitId = equipInfo:call("getSuitId")
                suitMap[suitId] = suitMap[suitId] or 0
                suitMap[suitId] = suitMap[suitId] + 1
            end
        end
    end
    for k, v in pairs(suitMap) do
        if v >= 2 then
            hasSuit = true
            break
        end
    end
    ]]--
    if hasSuit then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_suitSpr, false)
        self.ui.m_suitBtn:setEnabled(true)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_suitSpr, true)
        self.ui.m_suitBtn:setEnabled(false)
    end

    self:refreshSOK()
    self:refreshBadge()
    self:updateArrow()
    self:updateAwake()
    self:refreshNightPet()
    self:refreshBattleBook()
    self:updataBadgeAndBookPos()
    self:updatePowerInfo()
end


function HeroMainView:getClickBadge()
     local badgeOpen =  CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_badge")

       if  not badgeOpen then 
         return true 
       end 
       
        local heroInfo =self:getHeroInfo()

       return heroInfo.m_wear_hero_badge  
end 

 function HeroMainView:getccud(key)
    local  tKey = PlayerInfoController:getUid().."_"..key
    return  ccud:getBoolForKey(tKey, false)
 end 
 function HeroMainView:setccud(key,value)
     local  tKey = PlayerInfoController:getUid().."_"..key
      ccud:setBoolForKey(tKey, value)
      ccud:flush()
 end 
function HeroMainView:getClickBook()
     
    local bookOpen =  CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_tactics_book") 

       if  not bookOpen then 
         return true 
       end 
        
      local heroInfo =self:getHeroInfo()

      return heroInfo.m_wear_tactics_book  
end 
--判断英雄bage 状态
function HeroMainView:updateBadge()
      
    local badgeOpen =  CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_badge")
    if  not badgeOpen then 
        return
    end 
      local heroInfo =self: getHeroInfo()

      if heroInfo.m_wear_hero_badge  then 
        return false 
      end 
      local uuid = self.m_heroInfo:getHeroBadge()
      if uuid ~= "0" then
         HeroManager.requestHeroBadgeAndBook(1,self.m_heroId, uuid)
       return  
     end 

     self.ui.m_badgeNode:setVisible(false)

end 

function HeroMainView:updateBook()

    local bookOpen =  CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_tactics_book") 
    if  not bookOpen then
        return  
    end 

    local heroInfo =self:getHeroInfo()
    
    if heroInfo.m_wear_tactics_book  then 
        return false
    end 

    if self.bookUuid ~= "" then
         HeroManager.requestHeroBadgeAndBook(2,self.m_heroId)
    end 
     self.ui.m_nodeBattleBook1:setVisible(false)
end 



function HeroMainView:updataBadgeAndBookPos(  )
    
    if  (not self.ui.m_badgeNode:isVisible() ) and  self.ui.m_nodeBattleBook1:isVisible()  then 

        local tx,ty = self.ui.m_badgeNode:getPosition()
        self.ui.m_nodeBattleBook1:setPosition(ccp(tx,ty))
    end 
    
end 
function HeroMainView:updataBadgeAndBook(  )
    self:updateBadge()
    self:updateBook()
    self:updataBadgeAndBookPos()
end 
function HeroMainView:refreshSOK(  )
    -- 刷新骑士之剑
    --石中剑
    local sokControl = require('game.swordOfKnight.SwordOfKnightController').getInstance()
    local isStone = self.m_haveHero
    isStone = isStone and sokControl:checkIsOpenByType()
    self.ui.m_sokNode:setVisible(isStone)
end

function HeroMainView:onClickSOK(  )
    self:closePowerListView()
    local control = require('game.swordOfKnight.SwordOfKnightController').getInstance()
    if not control:checkKnightLevel() then
        return
    end

    local shisPos = self.m_heroInfo:getShisPos()
    local SOKSSelectView = Drequire('game.swordOfKnight.common.SOKSSelectView')
    PopupViewController:addPopupView(SOKSSelectView:create(shisPos, self.m_heroId))
end
function HeroMainView:refreshBattleBook(ref)
    local isOpen = BattleBookCtl.getInstance():isOpen()
    self.ui.m_nodeBattleBook:setVisible(self.m_haveHero and isOpen)
    self.ui.m_lbBattleBook:setString(getLang("361009"))
    if not self.m_haveHero or not isOpen then return end
    if ref and  self.bookUuid ~= ref:getCString() then
      
        local equalUUid = ref:getCString()
        local isWear = equalUUid == "" and 0 or 1

        if isWear == 0  then
            BattleBookCtl.getInstance():reqWear(self.bookUuid,isWear,self.m_heroId)
        else 
            self.bookUuid =  equalUUid
            BattleBookCtl.getInstance():reqWear(self.bookUuid,isWear,self.m_heroId)
        end
        
        self:updatePowerInfo()
        return
    end
    local bookInfo = BattleBookCtl.getInstance():getBookInfoByHeroId(self.m_heroId)
    self.bookUuid =  bookInfo and bookInfo.uuid or ""
    self.ui.m_nodeBook:setVisible(  self.bookUuid ~= "")
    if  self.bookUuid == "" then return end
    self.ui.m_nodeBook:removeAllChildren()
    local bookItem = Drequire("game.BattleBook.BattleBookItem"):create(self.bookUuid)
    self.ui.m_nodeBook:addChild(bookItem)
    bookItem:setWearPicVisible(false)
    BattleBookCtl.getInstance():setBookUI({lbName = self.ui.m_lbBattleBook},self.bookUuid)
    self:updatePowerInfo()
   
end


function HeroMainView:onClickBattleBook()
    self:closePowerListView()
      if self:getClickBook() then
          BattleBookCtl.getInstance():showBattleBookSelectView(self.bookUuid,nil,self.m_heroId)
    else 
        self:setccud("hero_book",true)

        local cellBack = function()

              self.layerBook:removeFromParentAndCleanup(true)
        end 

        self.layerBook = HeroBageAndBooKConfirm:create(2,cellBack)
        self.layerBook:setZOrder(10000)
        self:addChild(self.layerBook)
    end 
       
end

function HeroMainView:refreshBadge()
    -- 英雄信物
    local control = require('game.hero.badge.HeroBadgeController'):getInstance()
    local configModel = control:getConfigModel()
    local isOpen = control:isOpenBadge() and self.m_haveHero
    self.ui.m_badgeNode:setVisible(isOpen)
    -- 刷新信物
    if not isOpen then
        return
    end
    HeroBadgeController:getInstance():loadBadgeRes()
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge2_face")
    local uuid = self.m_heroInfo:getHeroBadge()
    local haveBadge = false
    self.ui.m_badgeUnwear:setVisible(false)
    self.ui.m_badgeWear:setVisible(false)
    self.heroBadgeUuid = uuid
    if uuid ~= '0' then
        local model = HeroBadgeController:getInstance():getBadgeModel()
        local badgeObj = model:getHeroBadgeByUuid(uuid)
        if badgeObj then
            local BaseIcon = Drequire('game.hero.badge.HeroBadgeItemBase')
            self.ui.m_badgeWear:setVisible(true)
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_badgeBg, false)
            local belong = badgeObj.baseConfig.belong
            belong = not string.isNilOrEmpty(belong)
            self.ui.m_badgeSpecial:setVisible(belong)
            BaseIcon:setNormalPros({
                icon = self.ui.m_badgeIcon,
                star = self.ui.m_badgeStar,
                starParams = {starMax = badgeObj.star},
                color = self.ui.m_badgeColor
            }, badgeObj)
            --调整星级位置
            BaseIcon:adjustStarPos(self.ui.m_badgeStar, badgeObj, {starMax = badgeObj.star})
        end
    else
        self.ui.m_badgeUnwear:setVisible(true)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_badgeBg, true)
        self.ui.m_lblBadge:setString(getLang('681276')..getLang('671746'))-- 671746=护身符
    end
    
end

function HeroMainView:onClickBadge()
    self:closePowerListView()
    -- 装备信物

    if self:getClickBadge() then
         local view = Drequire('game.hero.badge.HeroBadgeChangeView'):create(self.m_heroId)
        PopupViewController:addPopupInView(view)
    else 
        self:setccud("hero_badge",true)
       
        local cellBack = function()
           
              self.layerBadge:removeFromParentAndCleanup(true)
        end 
       
        self.layerBadge = HeroBageAndBooKConfirm:create(1,cellBack)
        self.layerBadge:setZOrder(10000)
        self:addChild(self.layerBadge)
    end 
   
end

function HeroMainView:refreshNightPet()
    -- 刷新宠物
    local control = NCPetController:getInstance()
    local isOpen = control:isOpenArmySkill()
    isOpen = isOpen and self.m_haveHero
    self.m_petLockInfo = { condition = 0, unLock = false}--两个条件互斥
    -- awake level
    local unLockStage = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",tostring(self.m_heroId), "bind_pet_awaken_level")
    local awakeLevel = self.m_heroInfo.awakeLevel
    if awakeLevel == HeroAwakeLevel.LV_NONE or string.isNilOrEmpty(unLockStage) then
    else
        self.m_petLockInfo.condition = 1
        self.m_petLockInfo.unLockStage = tonumber(unLockStage)
        self.m_petLockInfo.awakeLevel = awakeLevel
        self.m_petLockInfo.unLock = self.m_petLockInfo.awakeLevel>=self.m_petLockInfo.unLockStage
    end
    -- hero level
    local unLockLevel = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",tostring(self.m_heroId), "bind_pet_hero_level")
    local heroLevel = self.m_heroInfo:getLevel()
    if self.m_petLockInfo.condition <= 0 then
        if string.isNilOrEmpty(unLockLevel) then
        else
            self.m_petLockInfo.condition = 2
            self.m_petLockInfo.unLockLevel = tonumber(unLockLevel)
            self.m_petLockInfo.heroLevel = heroLevel
            self.m_petLockInfo.unLock = self.m_petLockInfo.heroLevel>=self.m_petLockInfo.unLockLevel
        end
    end
    if (not string.isNilOrEmpty(unLockStage)) and (not string.isNilOrEmpty(unLockLevel)) then
        -- 两个条件都不为空 认为有问题
        self.m_petLockInfo.condition = 0
        self.m_petLockInfo.unLock = false
    end
    isOpen = isOpen and self.m_petLockInfo.condition>0
      
    isOpen = isOpen and (not CCCommonUtilsForLua:isFunOpenByKey("hero_optimization_pet"))
    self.ui.m_petNode:setVisible(isOpen)
    if not isOpen then
        return
    end
    control:loadRes()
    self.ui.m_lblPet:setString(getLang('52237479'))-- 52237479=携带魔物
    local petId = self.m_heroInfo:getNightPet()
    local unlock = self.m_petLockInfo.unLock
    self.ui.m_nodePetUnwear:setVisible(true)
    self.ui.m_nodePetWear:setVisible(true)
    self.ui.m_nodePetLock:setVisible(true)
    if unlock then
        self.ui.m_nodePetLock:setVisible(false)
        if not string.isNilOrEmpty(petId) and petId ~= '0' then
            local petModel = control:getPetModel()
            local petObj = petModel:getPetObjById(petId)
            local icon = petObj.baseConfig.icon..'.png'
            self.ui.m_sprPet:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
            self.ui.m_nodePetUnwear:setVisible(false)
        else
            self.ui.m_nodePetWear:setVisible(false)
        end
    else
        self.ui.m_nodePetUnwear:setVisible(false)
        self.ui.m_nodePetWear:setVisible(false)
    end
end

function HeroMainView:onClickNightPet()
    self:closePowerListView()
    -- check lock
    local lockInfo = self.m_petLockInfo
    if not lockInfo.unLock then
        local condition = lockInfo.condition
        if condition == 1 then
            local unLockStage = lockInfo.unLockStage
            LuaController:flyHint("", "", getLang('52237483', unLockStage)) --52237483=功能解锁需要英雄觉醒达到{0}
        elseif condition == 2 then
            local unLockLevel = lockInfo.unLockLevel
            LuaController:flyHint("", "", getLang('169777', unLockLevel)) --169777=英雄等级需{0}级
        end
        return
    end
    -- check empty
    local petList = NCPetController:getInstance():getPetModel():getHeroPetList()
    if #petList<=0 then
        LuaController:flyHint("", "", getLang('52237480')) --52237480=未拥有可携带的魔物
        return
    end
    -- open
    local view = Drequire('game.NightCity.nightPet.hero.NCPetHeroList'):create(self.m_heroId)
    PopupViewController:addPopupInView(view)
end

function HeroMainView:updateUnObtainHero()
    self.ui.node_property:setVisible(false)
    self.ui.m_talentLockSprite:setVisible(false)
    self.ui.m_talentBtn:setEnabled(true)
    -- self.ui.node_talent:setVisible(false)
    --设置字体适配
    self.ui.node_heroLock:setVisible(false)
    self.ui.txt_heroLockContent:setString(getLang(CCCommonUtilsForLua:call("getPropById", self.m_heroId, "desc")))
    self.ui.img_lockContentBg2:setScaleY((self.ui.txt_heroLockContent:getContentSize().height + 20) / self.ui.img_lockContentBg2:getContentSize().height)
    self.ui.img_lockContentBg1:setScaleY((self.ui.txt_heroLockContent:getContentSize().height + 20) / self.ui.img_lockContentBg1:getContentSize().height)

    self.ui.txt_heroFragment:setString(getLang("169733")) 

    local civState = CivilizationController:getFunOpen()
    local faction = tonumber(self.m_heroInfo.faction) or 0
    if civState and faction ~= 0 then
        local needLevel = tonumber(self.m_heroInfo.reputation_level) or 1
        local levelData = CivilizationController:getReputationLevelDatabyLevel(needLevel)   -- 文明等级数据
        local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
        local curCivType = CivilizationController:getCivilizationType()  -- 当前文明类型

        local spr = CCLoadSprite:createSprite(levelData.icon..".png")
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
        if CCCommonUtilsForLua:isIosAndroidPad() then
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 65, true)
        end
        self.ui.m_fragmentPicNode:removeAllChildren()
        self.ui.m_fragmentPicNode:addChild(spr)

        local fragmentDialog = getLang("169873")
        local color = "ff0000"
        if curCivType == faction and needLevel <= curLevel then
            color = "00ff00"
        end
        local civData = CivilizationController:getCivilizationXMLData()    -- 文明数据
        local civDesc = getLang(civData[faction].name)..getLang(levelData.dialog)

        local hyperText = "<s 20><c a78a6aff>"..getLang("169873").."<c "..color.."ff>"..civDesc
        local fragmentNumLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),true)
        fragmentNumLabel:setPosition(cc.p(self.ui.txt_fragment:getPosition()))
        self.ui.node_heroLockShow:removeChildByTag(999)
        self.ui.node_heroLockShow:addChild(fragmentNumLabel)
        fragmentNumLabel:setTag(999)
        self.heroStateLabel:setPosition(cc.p(fragmentNumLabel:getPositionX(),fragmentNumLabel:getPositionY() - 35))

        self.ui.txt_heroFragment:setString("")
    else
        --碎片总数
        self.m_heroMaxFragment = 2000--碎片默认值，测试数据
        if self.m_heroInfo.need_pieces then
            self.m_heroNeedPieces = string.split(tostring(self.m_heroInfo.need_pieces), ";")
            if self.m_heroNeedPieces  then
                for i,v in ipairs(self.m_heroNeedPieces) do
                    if i == 2 then
                        self.m_heroMaxFragment = v
                    elseif i== 1 then
                        self.m_fragmentID = tonumber(v)
                    end                   
                end
                local fragmentInfo = ToolController:call("getToolInfoForLua", self.m_fragmentID)
                local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_fragmentID))
                local spr = CCLoadSprite:createSprite(pic)
                CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
                if CCCommonUtilsForLua:isIosAndroidPad() then
                    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 65, true)
                end
                self.ui.m_fragmentPicNode:removeAllChildren()
                self.ui.m_fragmentPicNode:addChild(spr)
                if fragmentInfo == nil then
                    Dprint("fragmentInfo getToolInfo fail with itemId "..tostring(self.m_fragmentID))
                    self.m_heroNowFragment = 0
                else
                    self.m_heroNowFragment = fragmentInfo:call("getCNT")
                    
                end
            end
        end
        local fragmentDialog = CCCommonUtilsForLua:call("getPropById", tostring(self.m_fragmentID), "name")
        local hyperText = "<s 22><c a78a6aff>"..getLang("169614",getLang(fragmentDialog)).."<c ff0000ff>"..self.m_heroNowFragment.."<c a78a6aff>".."/"..self.m_heroMaxFragment
        if tonumber(self.m_heroNowFragment) >= tonumber(self.m_heroMaxFragment) then
            self.ui.txt_heroFragment:setString(getLang("169615"))
            hyperText = "<s 22><c a78a6aff>"..getLang("169614",getLang(fragmentDialog)).."<c 00ff00ff>"..self.m_heroNowFragment.."<c a78a6aff>".."/"..self.m_heroMaxFragment
        end
        local fragmentNumLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),true)
        fragmentNumLabel:setPosition(cc.p(self.ui.txt_fragment:getPosition()))
        self.ui.node_heroLockShow:removeChildByTag(999)
        self.ui.node_heroLockShow:addChild(fragmentNumLabel)
        fragmentNumLabel:setTag(999)
        self.heroStateLabel:setPosition(cc.p(fragmentNumLabel:getPositionX(),fragmentNumLabel:getPositionY() - 35))
    end

    self.ui.btn_newFragment:setVisible(true)
    self.ui.txt_fragment:setVisible(false)
end


function HeroMainView:updateHeroExp()
    if not self.heroLevelTable then
        self.heroLevelTable = CCCommonUtilsForLua:getGroupByKey("general_level")
    end
    local heroBaseInfo = HeroManager.getHeroInfo()[self.m_heroInfo.id]
    local keyStr = "exp"
    if heroBaseInfo.type == "0" then
        keyStr = "exp1"
    end
    for k,v in pairs(self.heroLevelTable) do
        if v.level == tostring(self.m_heroInfo.level) then
            self.m_heroJindutiaoMax = v[keyStr]
            break
        end
    end
    local expScale = self.m_heroInfo.exp / self.m_heroJindutiaoMax
    expScale = math.min(1,expScale)
    self.ui.dy_expBar:setScaleX(expScale)
    self.ui.m_expTxt:setString(self.m_heroInfo.exp.."/"..self.m_heroJindutiaoMax)
    self.ui.m_labelHeroLevel:setString("Lv."..tostring(self.m_heroInfo.level))
    self:refreshExpTupo()
end

function HeroMainView:updateHeroState()
    self.ui.node_property:setVisible(true)
    self.ui.node_talent:setVisible(true)
    self.ui.m_talentLockSprite:setVisible(false)
    self.ui.m_talentBtn:setEnabled(true)

    local heroInfo = self.m_heroInfo
    local heroState = "164881" --空闲
    local heroColor = 255
    self.ui.m_labelState:setColor(cc.c3b(53, 195, 46))
    if heroInfo.state == HeroState.March then
        heroState = "164883" --出征
        self.ui.m_labelState:setColor(cc.c3b(234, 211, 148))
    elseif heroInfo.state == HeroState.Garrison then
        heroState = "169607" --驻守
        self.ui.m_labelState:setColor(cc.c3b(234, 211, 148))
    elseif heroInfo.state == HeroState.Captured then
        heroState = "164885" --被掠夺
        self.ui.m_labelState:setColor(cc.c3b(161, 161, 161))
        heroColor=105
    elseif heroInfo.state == HeroState.Dead then
        heroState = "164884" --死亡
        self.ui.m_labelState:setColor(cc.c3b(161, 161, 161))
        heroColor=105
    elseif heroInfo.state == HeroState.Office then
        heroState = "169931" --任命中
        if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") then
            heroState = self:getheroOfficeTitleByHeroId(self.m_heroId)
        end
        self.ui.m_labelState:setColor(cc.c3b(234, 211, 148))
    end
    if heroInfo.obtain == false then
        heroState = "164886" -- 未获得
        self.ui.m_labelState:setColor(cc.c3b(161, 161, 161))
    end

    --如果被囚禁或者死亡的时候，天赋是进不去的
    if heroInfo.state == HeroState.Captured or heroInfo.state == HeroState.Dead then
        self.ui.m_talentLockSprite:setVisible(true)
        self.ui.m_talentBtn:setEnabled(false)
    else
        self.ui.m_talentLockSprite:setVisible(false)
        self.ui.m_talentBtn:setEnabled(true)
    end

    self.heroImage:setColor(cc.c3b(heroColor,heroColor,heroColor))

    if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") then
        if heroInfo.state == HeroState.Office then
            self.ui.m_labelState:setString(getLang("350275") .. getLang(heroState))     --当前：官职
        else
            self.ui.m_labelState:setString(getLang(heroState))
        end
    else
        self.ui.m_labelState:setString(getLang(heroState))
    end
end

function HeroMainView:onClickStoryButton()
    self:closePowerListView()
    local params = {}
    params.title = getLang(self.m_heroInfo.name)
    params.info = getLang(self.m_heroInfo.story)
    local view = Drequire("game.hero.NewUI_v2.HeroStoryView"):create(params)
    PopupViewController:addPopupView(view)
end

function HeroMainView:refreshLabelDesc(str)
    self.ui.m_labelDesc:setVisible(false)
    local bgSize = self.ui.m_descBgSprite:getContentSize()
    if not self.m_marqueeDes then
        local labelName = cc.Marquee:createEasy(str, {x=0, y=0, width=bgSize.width, height=bgSize.height}, 16, 8)
        local lbSize = labelName:getContentSize()
        labelName:setPositionY(bgSize.height/2 - lbSize.height/2)
        labelName:setAnchorPoint(ccp(0, 0))
        self.ui.m_descBgSprite:addChild(labelName)
        self.m_marqueeDes = labelName
    else
        self.m_marqueeDes:setString(str)
    end
end

function HeroMainView:updateHeroImage(heroLocked)
    -- 英雄发票
    self:setTitleName(getLang(tostring(self.m_heroInfo.name)))
    local screenHeight = cc.Director:getInstance():getIFWinSize().height
    if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") and self.m_heroInfo.general_desc then
        self.ui.m_pDescNode:setVisible(true)
        self.ui.m_labelDesc:setString(getLang(self.m_heroInfo.general_desc))
        self:refreshLabelDesc(getLang(self.m_heroInfo.general_desc))
        local spriteName = HeroTitleBg[self.m_heroInfo.type] or HeroTitleBg["0"]
        if spriteName then
            self.ui.m_descBgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", spriteName))
            self.ui.m_descBgSprite:setPreferredSize(cc.size(300, 30))
        end
    else
        self.ui.m_pDescNode:setVisible(false)
    end

    if isFunOpenByKey("general_tag") and self.m_heroInfo.story and self.m_heroInfo.story ~= "" then
        if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Captured then -- 被俘虏时不显示
            self.ui.m_storyButton:setVisible(false)
        else
            self.ui.m_storyButton:setVisible(true)
        end
    else
        self.ui.m_storyButton:setVisible(false)
    end
    self:updateTagNode()

    --英雄半身像
    self.ui.img_heroBody:removeAllChildren()
    local winSize = self:getContentSize()
    for i,v in ipairs(scrollHeroList) do
        if v ~= "lock" and v == self.m_heroId then
            local bePic = false
            if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Dead then
                bePic = true
            end
            local spriteHero = HeroManager.createHeroBody(v, winSize.height, bePic)
            spriteHero:setOpacity(120)
            spriteHero:runAction(cc.FadeIn:create(0.3))
            Dprint('HeroMainView:updateHeroImage', self.m_heroId, spriteHero:getPositionY())
            spriteHero:setPositionX((i - 1) * cc.Director:getInstance():getIFWinSize().width)
            if CCCommonUtilsForLua:call("isIosAndroidPad") then
                spriteHero:setPositionX(spriteHero:getPositionX() / 2.4)
            end
            Dprint("spriteHero posx : ",spriteHero:getPositionX(),heroHeadPic)
            -- spriteHero:setAnchorPoint(cc.p(0.5, 0))
            self.ui.img_heroBody:addChild(spriteHero)
            self.heroImage = spriteHero
            nowIndex = i
            break
        end
    end
    self.ui.img_heroBody:setPositionX(cc.Director:getInstance():getIFWinSize().width / 2 - (nowIndex - 1) * cc.Director:getInstance():getIFWinSize().width)
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.img_heroBody:setPositionX(self.ui.img_heroBody:getPositionX() / 2.4)
    end
    --英雄背景
    self.ui.img_heroBg:removeAllChildren()
    self.ui.m_heroBgNode:removeAllChildren()

    local isFree = true
    local heroHeadBg
    
    if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Captured then
        heroHeadBg = "hero_prison_bg.png"
        isFree = false
    end
    if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Dead then
        heroHeadBg = "hero_graveyard_bg.png"
        CCCommonUtilsForLua:call("setSpriteGray", self.heroImage, true)
        isFree = false
    end

    local winSize = self.ui.m_bgNode:getContentSize()
    --【Awen】英雄换装
    local _skinId = require("game.hero.HeroSkinManager").getInstance():getEquipSkin(self.m_heroId)

    if isFree == true then
        heroHeadBg = "BG_yingxiongdise_type_"..self.m_heroInfo.type..".png"
        if self.m_heroInfo.bg_pic and self.m_heroInfo.bg_pic ~= "" then
            local heroPicBg = self.m_heroInfo.bg_pic..".png"
            
            --【Awen】英雄换装
            if _skinId then
                CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", self.m_heroId))
                local _heroBg = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "heroBg")
                heroPicBg = nil
                heroHeadBg = _heroBg..".png"
            end

            local pf = HeroManager.getHeroBgFrame(heroPicBg)
            if pf then
                local picBg = cc.Sprite:createWithSpriteFrame(pf)
                self.ui.m_heroBgNode:addChild(picBg)
                local picSize = picBg:getContentSize()
                local scale = math.max(winSize.width / picSize.width, winSize.height / picSize.height)
                picBg:setScale(scale)
            end
        end
    end

    local phf = CCLoadSprite:call("getSF",heroHeadBg)
    if phf == nil then
        if tonumber(self.m_heroInfo.type) == 1 then
            heroHeadBg = "BG_yingxiongdise_cheng.png"
        elseif tonumber(self.m_heroInfo.type) == 2 then
            heroHeadBg = "BG_yingxiongdise_lv.png"
        elseif tonumber(self.m_heroInfo.type) == 3 then
            heroHeadBg = "BG_yingxiongdise_lan.png"
        elseif tonumber(self.m_heroInfo.type) == 4 then
            heroHeadBg = "BG_yingxiongdise_zi.png"
        elseif tonumber(self.m_heroInfo.type) == 5 then
            heroHeadBg = "BG_yingxiongdise_jin.png"
        else
            heroHeadBg = "BG_yingxiongdise_bai.png"
        end
    end

    local spriteBg = CCLoadSprite:call("createScale9Sprite", heroHeadBg)
    if spriteBg then
        local bgSize = spriteBg:getContentSize()
        spriteBg:setScaleX(winSize.width / bgSize.width)
        spriteBg:setScaleY(winSize.height / bgSize.height)
        self.ui.img_heroBg:addChild(spriteBg)
    end
    
    if _skinId then
        if self.ui.m_nodeSkinParticle:getChildrenCount()==0 then
            local _quad = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "quad")
            local _quadPos = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "quadPos")
    
            local tblQuad = {}
            local quad = splitString(_quad, "|")
            local quadPos = splitString(_quadPos, "|")
            if #quad == #quadPos then
                for index = 1, #quad do
                    local pslot = splitString(quadPos[index], ",")
                    if #pslot == 2 then
                        table.insert(tblQuad, {
                            name = quad[index],
                            pos = ccp(atoi(pslot[1]), atoi(pslot[2]))
                        })
                    end
                end
            end
            local skinPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/hero_skin_particle/"
            for _, value in ipairs(tblQuad) do
                local par = ParticleController:call("createParticleForLua", skinPath .. value.name)
                par:setContentSize(cc.size(600, 600))
                par:setPosition(value.pos)
                self.ui.m_nodeSkinParticle:addChild(par)
            end
        end
    else
        self.ui.m_nodeSkinParticle:removeAllChildren()
    end

    --英雄动画
    -- self.heroImage:setOpacity(0)
    -- self.heroImage:runAction(cc.FadeIn:create(0) )
    self.ui.node_prisoner:setVisible(false)
    if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Captured and self.m_heroInfo.ownername then
        self.ui.node_prisoner:setVisible(true)
        local name = ""
        if self.m_heroInfo.ownername then
            name = self.m_heroInfo.ownername
        end
        if self.m_heroInfo.alliancename and self.m_heroInfo.alliancename ~= "" then
            name = "("..self.m_heroInfo.alliancename..")"..name
        end
        name = string.gsub(name, "@", " ")
        local hyperPrisonText = "<c ca965dff>"..getLang("169753").."<c 00ff00ff><h "..name.."@1>"
        hyperPrisonText = "<s 24>"..hyperPrisonText
        local datePrisonLabel = IFHyperlinkText:call("create",hyperPrisonText,cc.size(600,0),false,true)
        datePrisonLabel:setAnchorPoint(cc.p(1,1))
        -- datePrisonLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
        self.ui.node_prisoner:removeAllChildren()
        self.ui.node_prisoner:addChild(datePrisonLabel)
        local function onRegisterPrisonHyper(rf)
            self:onClickPrisoner(rf)
        end
        local handlerSetHyperlinkPrison = self:registerHandler(onRegisterPrisonHyper)
        datePrisonLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlinkPrison)

        local hyperPrisonCoordText = "<c ca965dff>"..getLang("169754")
        if self.m_heroInfo.pointid then 
            local point = WorldController:call("getPointByIndex", tonumber(self.m_heroInfo.pointid))
            local coordX = point.x
            local coordY = point.y
            hyperPrisonCoordText = "<c 00ff00ff><h X:"..coordX.." Y:"..coordY.."@1>"
            local function onRegisterPrisonCoordHyper()
                self:onClickPrisonerCoord()
            end
            local handlerSetHyperlinkPrisonCoord = self:registerHandler(onRegisterPrisonCoordHyper)
            hyperPrisonCoordText = "<s 24>"..hyperPrisonCoordText
            local datePrisonCoordLabel = IFHyperlinkText:call("create",hyperPrisonCoordText,cc.size(600,0),false,true)
            datePrisonCoordLabel:setAnchorPoint(cc.p(1,1))
            datePrisonCoordLabel:setPositionY(-50)
            self.ui.node_prisoner:addChild(datePrisonCoordLabel)
            datePrisonCoordLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlinkPrisonCoord)
        end
    end

    --粒子
    local particlePath = "particle/HeroSelectbg_"
    local particleBeginNum = 0
    local particleEndNum = 2

    if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Captured then
        particlePath = "particle/HeroJail_"
        particleBeginNum = 0
        particleEndNum = 1
    end

    if self.m_heroInfo.obtain == true and self.m_heroInfo.state == HeroState.Dead then
        particlePath = "particle/HeroJail_rain"
        particleBeginNum = -1
        particleEndNum = -1
    end

    self.ui.node_particle:removeAllChildren()
    if particleBeginNum >= 0 and particleEndNum >= 0 then
        for i=particleBeginNum,particleEndNum do
            if nil~= self.ui.node_particle then
                local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", particlePath..i)
                if nil ~= particle1 then
                   self.ui.node_particle:addChild(particle1)
                   particle1:setPosition(CCPoint(0, 0))
                end
            end
        end
    else
        if nil~= self.ui.node_particle then
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", particlePath)
            if nil ~= particle1 then
               self.ui.node_particle:addChild(particle1)
               particle1:setPosition(CCPoint(0, 0))
            end
        end
    end 
end

function HeroMainView:onClickPrisonerCoord(  )
    if self.m_heroInfo == nil then
        return
    end

    if not self.m_heroInfo.pointid then
        return
    end
    if SceneController:call("getCurrentSceneId") == 11 then
        local point = WorldController:call("getPointByIndex", tonumber(self.m_heroInfo.pointid))
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", 11, false, true, tonumber(self.m_heroInfo.pointid))
    end
    PopupViewController:call("forceClearAll", true)
end

function HeroMainView:onClickPrisoner( rf )
    if self.m_heroInfo == nil then
        return
    end
    if self.m_heroInfo.predatoruid then
        local ownerUid = self.m_heroInfo.predatoruid
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("RoleInfoView"), "name")
        dict:setObject(CCString:create(ownerUid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end
function HeroMainView:refreshEquipment()
    for i=1,6 do
        self.m_equipNodeTbl[i]:removeAllChildren()
        self.m_equipLabelTbl[i]:setString("")
        self.m_equipLvBgTbl[i]:setVisible(false)
        self.m_equipMarkTbl[i]:setVisible(true)
    end

    if self.m_heroInfo == nil then
        return
    end

    if self.m_heroInfo.obtain == false then
        return
    end

    if self.m_heroId == "" then
        return
    end

    -- 套装信息
    local suitMap = {}
    for i = 0, 5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", i, self.m_heroId)
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", equipUuid)
            if equipInfo and equipInfo:call("isSuitEquip")then
                local suitId = equipInfo:call("getSuitId")
                suitMap[suitId] = suitMap[suitId] or 0
                suitMap[suitId] = suitMap[suitId] + 1
            end
        end
    end
    --装备强化特效
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
	local parNameTbl = {
		[1]={},
		[2]={"zblan_1","zblan_2","zblan_lizi"},
		[3]={"zbzi_1","zbzi_2","zbzi_lizi"},		
		[4]={"zbcheng_1","zbcheng_2","zbcheng_lizi"},
		[5]={"zbjin_1","zbjin_2","zbjin_lizi"}
	}
    for i=0,5 do
        local path_plist = ""
        local path_lizi = ""
        local isUpPic = false
        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(self.m_heroId))
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(equipUuid))
            if equipInfo ~= nil then
                self.m_equipLvBgTbl[i+1]:setVisible(true)
                self.m_equipMarkTbl[i+1]:setVisible(false)

	            --【Awen】lua装备图标
                if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
                    self.m_equipLabelTbl[i+1]:setString(string.format("Lv.%d", equipInfo:call("getLevel")))
                    Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(self.m_equipNodeTbl[i+1], {eUuid=equipUuid, size=75, board=1})
                else
                    local equipId = equipInfo:call("getEquipId")
                    local quality = equipInfo:call("getColor")
                    local bgPic = CCCommonUtilsForLua:call("getToolBgByColor", quality)
                    local bgSpr = CCLoadSprite:call("createSprite", bgPic)
                    CCCommonUtilsForLua:call("setSpriteMaxSize", bgSpr, 75, true)
                    self.m_equipNodeTbl[i+1]:addChild(bgSpr)

                    local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(equipId), "isStrengthen")
                    local strengthLevel = 0
                    local isUpPic = false
                    if isCanStrength == "1" and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
                        strengthLevel = equipInfo:call("getStrengthLevel") or 0                    
                        if quality >= 2 then
                            if strengthLevel >= 7 then
                                path_plist = rootPath..parNameTbl[quality][1]..".plist"					
                            end
                    
                            if strengthLevel >= 10 then
                                path_plist = rootPath..parNameTbl[quality][2]..".plist"	
                                path_lizi = rootPath..parNameTbl[quality][3]..".plist"	
                                isUpPic = true
                            end
                        end                    
                        local particle1 = ParticleController:call("createParticleForLua", path_plist)
                        local particle2 = ParticleController:call("createParticleForLua", path_lizi)
                        if particle1 then
                            particle1:setScale(0.75)
                            self.m_equipNodeTbl[i+1]:addChild(particle1)
                        end
                        if particle2 then
                            particle2:setScale(0.75)
                            if isUpPic then
                                self.m_equipNodeTbl[i+1]:addChild(particle2,25)
                            else
                                self.m_equipNodeTbl[i+1]:addChild(particle2)
                            end
                        end
                        
                    end

                    local pic = CCCommonUtilsForLua:call("getIcon", tostring(equipId))
                    local spr = CCLoadSprite:call("createSprite", pic, 4)
                    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 75, true)
                    self.m_equipNodeTbl[i+1]:addChild(spr)

                    local lvStr = "Lv."
                    local level = equipInfo:call("getLevel")
                    lvStr = lvStr..tostring(level)
                    self.m_equipLabelTbl[i+1]:setString(lvStr)

                    EquipmentController:tryAddStrengthNumOnEquip(equipId,self.m_equipNodeTbl[i+1],self.m_heroId,cc.p(30,40))
                end

                if i == 6 then
                    for j=0,2 do
                        local particle = ParticleController:call("createParticle", "DragonCristal_"..tostring(quality).."_"..tostring(j))
                        self.m_particle7:addChild(particle)
                    end
                end

                local isSuit = equipInfo:call("isSuitEquip")
                if CCCommonUtilsForLua:call("isFunOpenByKey", "suit") and isSuit and i ~= 6 and suitMap[equipInfo:call("getSuitId")] >= 2 then
                    local suitPar = "LordSuitO_"
                    if quality == 5 then
                        suitPar = "LordSuitY_"
                    end

                    for j=0,2 do
                        local particle = ParticleController:call("createParticle", suitPar..tostring(j))
                        particle:setScale(0.9)
                        self.m_equipNodeTbl[i+1]:addChild(particle, -1)
                    end
                end
            end
        end
    end
end

function HeroMainView:bindEquipNode()
    self.m_equipNodeTbl = {self.ui.m_equipNode1, self.ui.m_equipNode2, self.ui.m_equipNode3, self.ui.m_equipNode4, self.ui.m_equipNode5, self.ui.m_equipNode6}
    self.m_equipLabelTbl = {self.ui.m_equipLabel1, self.ui.m_equipLabel2, self.ui.m_equipLabel3, self.ui.m_equipLabel4, self.ui.m_equipLabel5, self.ui.m_equipLabel6}
    self.m_equipLvBgTbl = {self.ui.m_eLvBg1, self.ui.m_eLvBg2, self.ui.m_eLvBg3, self.ui.m_eLvBg4, self.ui.m_eLvBg5, self.ui.m_eLvBg6}
    self.m_equipMarkTbl = {self.ui.m_equipMark1, self.ui.m_equipMark2, self.ui.m_equipMark3, self.ui.m_equipMark4, self.ui.m_equipMark5, self.ui.m_equipMark6}
    self.m_equipTakeOffTbl = {self.ui.m_btnTakeOff1, self.ui.m_btnTakeOff2, self.ui.m_btnTakeOff3, self.ui.m_btnTakeOff4, self.ui.m_btnTakeOff5, self.ui.m_btnTakeOff6}
    self.m_equipSelectBgTbl = {self.ui.m_selectBg1, self.ui.m_selectBg2, self.ui.m_selectBg3, self.ui.m_selectBg4, self.ui.m_selectBg5, self.ui.m_selectBg6}
    self.m_arrSpriteTbl = {self.ui.m_arrSprite1, self.ui.m_arrSprite2, self.ui.m_arrSprite3, self.ui.m_arrSprite4, self.ui.m_arrSprite5, self.ui.m_arrSprite6}

    for i=1,6 do
        CCCommonUtilsForLua:setButtonTitle(self.m_equipTakeOffTbl[i], getLang("119003"))
    end
end

function HeroMainView:showPowerEffect( data )
    -- if CCCommonUtilsForLua:isFunOpenByKey("equipment_random_power") then 
    --     local power = tolua.cast(data,"CCDouble"):getValue()
    --     UIComponent:call("getInstance"):call("showFlyCBViewPower", power)
    -- end
end


function HeroMainView:updateBageAndBook(tbl)
  
        
    if  tbl.open == "1"   then 
            
        if tbl.flag == "1" then

           if tbl.type  == "1" then
              self.ui.m_badgeNode:setVisible(false)


             
              if self.heroBadgeUuid and  self.heroBadgeUuid ~= "0" then
                 local  data  = {}
                 data.badgeUuid = self.heroBadgeUuid
                 local model = HeroBadgeController:getInstance():getBadgeModel()
                 model:dealPutOff(data)
              end 
           elseif tbl.type  == "2" then
              self.ui.m_nodeBattleBook1:setVisible(false)
              BattleBookCtl.getInstance():reqData()
            --  CCSafeNotificationCenter:postNotification("msg_battleview_bookUuid",CCString:create(""))
           end 
        else 
             

           if tbl.type  == "1" then
             if not self:getccud("hero_badge") then 
               self.ui.m_pBadgeRed:setVisible(true)
             end 
           elseif tbl.type  == "2" then
             if not self:getccud("hero_book") then 
               self.ui.m_pBookRed:setVisible(true)
             end 
           end 

        end 

    end
    
    self:updataBadgeAndBookPos()
end 

function HeroMainView:onEnter()
    self = tolua.cast(self, "PopupBaseView")
    self:call("showCloseBtn", self.isNoClose == nil)
    local function onRefresh(ref)
        -- cclog("onRefresh,,,,,%s",debug.traceback())
        self.ui.m_nodeBattleBook1:setVisible(true)
        self.ui.m_badgeNode:setVisible(true)
        self:updateView()
        self:updataBadgeAndBook()
        if self.m_equipPanel ~= nil then
            self.m_equipPanel:refreshView()
        end
    end   
    local handler = self:registerHandler(onRefresh)

    -- local handler2 = t:registerHandler(function (  )
    --     cclog("handler2.... %s",debug.traceback())
    --     self:refreshEquipment()
    -- end)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "equip.puton.msg")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "equip.takeoff.msg")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_back_breach")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "equip.strength.done")
    --EquipmentStrengthView.refreshView
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_REFREASH_TOOL_DATA)
    registerScriptObserver(self, self.showPowerEffect, "equip.power.effect.show")
    BattleBookCtl.getInstance():getEvent('msg_BattleBook_refresh'):add(self.refreshBattleBook,self)
    registerScriptObserver(self, self.refreshBattleBook, "msg_battleview_bookUuid")
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_back_upstar")

    gNotifierCenter:listen("heroBadge.herNew", self.updateBageAndBook, self) --只用与打开ui时 刷新
    self:updateView()
    self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:secondFrame(dt) end, 1.0, false)

    self:updataBadgeAndBook()
end

function HeroMainView:onExit()
    if self.ui.m_talentPtNodeMain then
        self.ui.m_talentPtNodeMain:stopAllActions()
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.puton.msg")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.takeoff.msg")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_back_breach")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.strength.done")
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    unregisterScriptObserver(self, "equip.power.effect.show")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_back_upstar")
   
     unregisterScriptObserver(self, "msg_battleview_bookUuid")

       gNotifierCenter:ignore("heroBadge.herNew", self.updateBageAndBook, self)

    BattleBookCtl.getInstance():getEvent('msg_BattleBook_refresh'):remove(self.refreshBattleBook,self)
    if self.m_updateId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
        self.m_updateId=nil
    end
    
    self:call("showCloseBtn", false)
end
function HeroMainView:onClickNewFragment(  )
    self:closePowerListView()
    if self.pageIndex ~= 1 then
        return
    end

    local civState = CivilizationController:getFunOpen()
    local faction = tonumber(self.m_heroInfo.faction) or 0
    if civState and faction ~= 0 then
        local needLevel = tonumber(self.m_heroInfo.reputation_level) or 1
        local levelData = CivilizationController:getReputationLevelDatabyLevel(needLevel)   -- 文明等级数据
        local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
        local curCivType = CivilizationController:getCivilizationType()  -- 当前文明类型
        local beTrue = false
        if curCivType == faction and curLevel >= needLevel then
            beTrue = true
        end

        if beTrue then
            HeroManager.recruitHero(tonumber(self.m_heroId))
        else
            CivilizationController:fireCommonEvent("openPrestigeMainView")
        end
    else
        if(tonumber(self.m_heroNowFragment) < tonumber(self.m_heroMaxFragment)) then
            if CCCommonUtilsForLua:call("isFunOpenByKey", "general_sale") == false then
                LuaController:call("openBagView",1)
            else
                if CCCommonUtilsForLua:isFunOpenByKey("hero_get") then
                    -- 是否使用新的获取更多来显示
                    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                    PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self.m_fragmentID), self.m_heroId))
                else
                    package.loaded["game.hero.HeroBuyFragmentView"] = nil
                    local HeroBuyFragmentView = require("game.hero.HeroBuyFragmentView")
                    local useItemView = HeroBuyFragmentView:create(self.m_heroId)
                    PopupViewController:addPopupInView(useItemView)    
                end
            end
        elseif(tonumber(self.m_heroNowFragment) >= tonumber(self.m_heroMaxFragment)) then
            HeroManager.recruitHero(tonumber(self.m_heroId))          
        end        
    end
end

function HeroMainView:onClickEquip1()
    self:onClickEquip(0)
end 
function HeroMainView:onClickEquip2()
    self:onClickEquip(1)
end 
function HeroMainView:onClickEquip3()
    self:onClickEquip(2)
end 
function HeroMainView:onClickEquip4()
    self:onClickEquip(3)
end 
function HeroMainView:onClickEquip5()
    self:onClickEquip(4)
end 
function HeroMainView:onClickEquip6()
    self:onClickEquip(5)
end 

function HeroMainView:onTakeOffClick1()
    self:equipTakeOff(0)
end 
function HeroMainView:onTakeOffClick2()
    self:equipTakeOff(1)
end 
function HeroMainView:onTakeOffClick3()
    self:equipTakeOff(2)
end 
function HeroMainView:onTakeOffClick4()
    self:equipTakeOff(3)
end 
function HeroMainView:onTakeOffClick5()
    self:equipTakeOff(4)
end 
function HeroMainView:onTakeOffClick6()
    self:equipTakeOff(5)
end 

function HeroMainView:onTalentClick()
    self:closePowerListView()
    --把天赋拿到了这个界面，去掉了技能里面的天赋
    local luaPath = "game.hero.NewUI_v2.HeroTalentView"
    local view = Drequire(luaPath):create(self.m_heroId,"")
    PopupViewController:addPopupInView(view)
end 

function HeroMainView:onSkillClick()
    self:closePowerListView()
    local dataTbl = {}
    dataTbl.heroId = self.m_heroId

    -- [Awen]如果英雄属性中有skill_show，并且值为3时直接打开天赋界面
    if self.m_heroInfo.skill_show ~= nil and self.m_heroInfo.skill_show == "3" then
        self:onTalentClick()
        return
    end
    if CCCommonUtilsForLua:call("isFunOpenByKey", "star_up") then
        local view = myRequire("game.hero.NewUI_v2.HeroSkillView").create(self.m_heroId)
        PopupViewController:call("addPopupInView", view)
    else
        local lua_path = "game.hero.NewUI_v2.HeroSkillLayer"
        package.loaded[lua_path] = nil
        local view = require(lua_path):create(dataTbl)
        PopupViewController:addPopupInView(view)
    end
end 

function HeroMainView:IsHeroHasProperty( )
    -- cclog("IsHeroHasProperty %s,%s,%s",self.m_heroInfo.unlock_level,self.m_heroInfo.unlock_star,true)
    if self.m_heroInfo.unlock_level ~= nil and self.m_heroInfo.unlock_level == "0" then 
        if self.m_heroInfo.unlock_star ~= nil and self.m_heroInfo.unlock_star == "0" then 
            --认为该雄暂无属性
            return false
        end
    end
    return true
end

function HeroMainView:onPropertyClick()
    self:closePowerListView()
    if self:IsHeroHasProperty() == false then 
        -- cclog("no property")
        YesNoDialog:show(getLang("146313"))
        return 
    end

    if self.m_heroInfo.obtain == false then
        return
    end

    local dataTbl = {}
    dataTbl.heroId = self.m_heroId
    local propertyPanel = nil
    local panelPos = nil
    if CCCommonUtilsForLua:isFunOpenByKey("general_random_effect") then
        package.loaded["game.hero.NewUI_v2.HeroXLView"] = nil
        local HeroPropertyXLPanel = Drequire("game.hero.NewUI_v2.HeroXLView")
        propertyPanel = HeroPropertyXLPanel:create(dataTbl)
    end
    if propertyPanel then
        PopupViewController:addPopupInView(propertyPanel)
    end
end 



function HeroMainView:onClickRevive(  )
    self:closePowerListView()
    Dprint("HeroMainView:onClickRevive", self.m_heroId)
    local function laFunc(  )
        Dprint("HeroMainView:onClickRevive2", self.m_heroId)
        local cmd = Drequire("game.command.HeroQuickReliveCmd"):create(self.m_heroId)
        cmd:send()
        self.ui.m_reviveNode:setVisible(false)
        self.ui.btn_revive:setEnabled(false)
    end
    local toolInfo = ToolController:call("getToolInfoByIdForLua", 212113)
    local cnt = toolInfo:call("getCNT")
    if cnt > 0 then
        local name = toolInfo:call("getName")
        YesNoDialog:call("show", getLang("104955", name), cc.CallFunc:create(laFunc))
    else
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(212113)
        PopupViewController:addPopupView(view)
    end
end


function HeroMainView:updatePageState()
    self.ui.m_equipBagNode:setVisible(self.pageIndex==1 and self.m_currEquipType ~= -1)
    self.ui.m_expNode:setVisible(self.pageIndex==1 and self.m_currEquipType ~= -1)
    self.ui.node_scroll:setVisible(self.pageIndex==1)
end


function HeroMainView:onClickExperience()
    self:closePowerListView()
    Dprint("HeroMainView:onClickExperience")
    if self.pageIndex ~= 1 then
        return
    end
    if self.m_heroInfo.obtain == true then
        if self.m_heroInfo.state == HeroState.Dead or self.m_heroInfo.state == HeroState.Captured then
            return
        end
    end

    --经验最大时，不可加经验操作
    if tonumber(self.m_heroInfo.level) >= HeroManager.getHeroMaxLevel(self.m_heroId) then
        LuaController:flyHint("", "", getLang(169679))
    else
        local lua_path = "game.hero.HeroUseItemView"
        package.loaded[lua_path] = nil
        local HeroUseItemView = require(lua_path)
        local useItemView = HeroUseItemView:create(HeroUseItemType.HeroExp,self.m_heroId)
        PopupViewController:addPopupInView(useItemView)        
    end
end

function HeroMainView:onClickTupo(  )
    self:closePowerListView()
    Dprint("HeroMainView:onClickTupo")
    if self.pageIndex ~= 1 then
        return
    end
    local heroInfo = self:getHeroInfo()
    if nil == heroInfo then
        return
    end
    if heroInfo.obtain == true then
        if self.m_heroInfo.state == HeroState.Dead or self.m_heroInfo.state == HeroState.Captured then
            return
        end
    end
    local view = myRequire("game.hero.NewUI_v2.HeroTupoConfirmView").create(self.m_heroId)
    PopupViewController:call("addPopupView", view)
end

function HeroMainView:getHeroInfo(  )
    return HeroManager.getHeroInfoById(self.m_heroId)
end

function HeroMainView:refreshExpTupo(  )
    self.ui.m_expBtn:setEnabled(true)
    self.ui.m_tupoBtn:setEnabled(true)
    self.ui.m_expBtn:setVisible(false)
    self.ui.m_expSpr:setVisible(false)
    self.ui.m_tupoBtn:setVisible(false)
    self.ui.m_tupoSpr:setVisible(false)
    self.ui.m_expTipNode:setVisible(false)
    local heroInfo = self:getHeroInfo()
    if nil == heroInfo then
        return
    end
    if heroInfo.obtain ~= true then
        return
    end
    local nowLevel = heroInfo:getLevel()
    local maxLevel = heroInfo:getMaxLevel()
    local nextBreach = heroInfo:getNextBreach()
    local lastBreach = heroInfo:getLastBreach()
    if nowLevel == maxLevel then
        -- 已经到最大等级了
        -- 169828    等级已达上限
        self.ui.m_expTxt:setString(getLang("169828"))
        self.ui.m_expBtn:setVisible(true)
        self.ui.m_expSpr:setVisible(true)
        self.ui.dy_expBar:setScaleX(1)
    elseif nowLevel < maxLevel then
        if nowLevel == nextBreach then
            -- 要突破
            self.ui.m_expTxt:setString(getLang("169828"))
            -- 169830    突破
            --self.m_labelLevelUp:setString(getLang("169830"))
            self.ui.m_tupoBtn:setVisible(true)
            self.ui.m_tupoSpr:setVisible(true)
        else
            self.ui.m_expBtn:setVisible(true)
            self.ui.m_expSpr:setVisible(true)
        end

        self:checkCanLevelUp()
    end
end

function HeroMainView:checkCanLevelUp()
    local heroInfo = self:getHeroInfo()
    local needExp = atoi(self.m_heroJindutiaoMax) - heroInfo.exp

    if not self.expToolTable then
        local typeTools =  ToolController:call("getInstance"):getProperty("m_typeTools")
        self.expToolTable = typeTools[3] or {}
    end

    local canUseLord = atoi(heroInfo.lord_exp)
    local canLevelUp = false
    for i,v in ipairs(self.expToolTable) do
        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if toolInfo then
            local type2 = toolInfo:getProperty("type2")
            if type2 == 14 then
                local count = toolInfo:call("getCNT")
                if count > 0 then
                    local para = tonumber(toolInfo:getProperty("para2"))
                    local para3 = tostring(toolInfo:getProperty("para3")) or ""
                    local special = para3 ~= "" and 1 or 0
                
                    if canUseLord == 1 then
                        if para3 == "" or para3 == "all" or string.find(para3, tostring(self.m_heroId)) ~= nil then
                            needExp = needExp - para * count
                        end
                    elseif canUseLord == 0 then
                        if para3 == "all" or string.find(para3, tostring(self.m_heroId)) ~= nil then
                            needExp = needExp - para * count
                        end
                    end

                    if needExp <= 0 then 
                        canLevelUp = true
                        break
                    end
                end
            end
        end
    end

    self.ui.m_expTipNode:setVisible(canLevelUp)
end
    
function HeroMainView:onClickEquip(index)
    self:closePowerListView()
    if self.m_heroInfo == nil then
        return
    end

    if self.m_heroInfo.obtain == false then
        return
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("general_station_equip") and self.m_heroInfo.state == HeroState.Garrison then
        CCCommonUtilsForLua:call("flyHint","","",getLang("169735"))
        return
    end

    if self.m_heroInfo.state == HeroState.March then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169706"))
        return
    end

    if self.m_heroInfo.state == HeroState.Captured then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169707"))
        return
    end

    if self.m_heroInfo.state == HeroState.Dead then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169708"))
        return
    end

    if index == 7 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("119023"))
        return
    end

    if index == 6 and CCCommonUtilsForLua:call("isFunOpenByKey", "general_dragonglass") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("119023"))
        return
    end

    if index >= 0 and index <= 5 and CCCommonUtilsForLua:call("isFunOpenByKey", "general_equipment") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("119023"))
        return
    end

    if CCCommonUtilsForLua:isFunOpenByKey("HeroChangeEquipmentView_open") then
        self.m_currEquipType = index
        self:openChangeEquipment()
    else
        if self.m_currEquipType == index then
            return
        end
        self.m_currEquipType = index
        self:updateEquipList(true)
    end
end

function HeroMainView:openChangeEquipment()
    local filterFunc = function (info)
        return self.m_currEquipType == info:call("getSite") and self.m_heroId ~= info:call("getHeroId") 
    end

    local param = {
        parentView = self,
        filterFunc = filterFunc,
        heroId = self.m_heroId,
        equipType = self.m_currEquipType,
        equipCall = function (equipId)
            self:equipOn(equipId)
        end,
    }

    local view = Drequire("game.hero.NewUI_v2.HeroChangeEquipmentView"):create(param)
    PopupViewController:addPopupInView(view)
end

function HeroMainView:equipTakeOff(index)
    self:closePowerListView()
    local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(index), tostring(self.m_heroId))
    EquipmentController:call("startTakeOffEquipment", tostring(equipUuid), tostring(self.m_heroId))
end

-- 关闭装备弹出
function HeroMainView:onCloseEquipButtonClick()
    self:closePowerListView()
    if self.m_currEquipType == -1 or self.ui.m_equipBagNode:isVisible() == false then
        return
    end

    self.ui.m_equipBagNode:setVisible(false)
    self.ui.m_expNode:setVisible(true)
    self.ui.node_bottomButtons:setVisible(true)

    self.m_arrSpriteTbl[self.m_currEquipType +1]:setVisible(false)
    self.m_equipSelectBgTbl[self.m_currEquipType +1]:setVisible(false)
    self.m_equipTakeOffTbl[self.m_currEquipType +1]:setVisible(false)
    self.ui.txt_equipContentTitle:setString("")
    self.ui.node_equipContentCell:removeAllChildren()

    self.m_currEquipType = -1
    self:updateEquipList(false)
end

function HeroMainView:updateEquipList(showEquipList)
    self.ui.m_equipBagNode:setVisible(showEquipList)
    if self.m_currEquipType == -1 or showEquipList == false then
        self:updateTakeOffBtns()
        return
    end
    self.ui.m_expNode:setVisible(false)
    local titleDialog = 0
    if self.m_currEquipType < 6 then
        titleDialog = 119014+self.m_currEquipType
    else
        titleDialog = 111664
    end

    self.ui.m_labelEquipName:setString(getLang(tostring(titleDialog)))

    local function equipClickCall(equipId)
        self:equipOn(equipId)
    end

    self.ui.img_clickErea:setVisible(false)
    self.ui.node_bottomButtons:setVisible(false)
    local dataTbl = {}
    dataTbl.baseNode = self.ui.m_equipListNode
    dataTbl.heroId = self.m_heroId
    dataTbl.equipType = self.m_currEquipType
    dataTbl.equipCall = equipClickCall
    self.ui.m_equipListNode:removeAllChildren()

    local HeroEquipPanel = Drequire("game.hero.NewUI_v2.HeroEquipPanel")
    local equipPanel = HeroEquipPanel:create(dataTbl)
    self.ui.m_equipListNode:addChild(equipPanel)
    self.m_equipPanel = equipPanel
    self:updateTakeOffBtns()
end
 

function HeroMainView:addLabel(labelText,fontSize,color3b,pos)
    local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
    label:setColor(color3b)
    label:setAnchorPoint(0,1)
    self.ui.node_equipContentCell:addChild(label)
    label:setPosition(pos)
    if label:getContentSize().width > 260 then
        label:setScale(260 / label:getContentSize().width)
    end
    return label:getContentSize().height
end

function HeroMainView:updateTakeOffBtns()
    for i=1,6 do
        self.m_equipTakeOffTbl[i]:setVisible(false)
        self.m_equipSelectBgTbl[i]:setVisible(false)
        self.m_arrSpriteTbl[i]:setVisible(false)
    end
    self.ui.node_equipContent:setVisible(false)
    if self.ui.m_equipBagNode:isVisible()==true then
        for i=0,5 do
            local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(self.m_heroId))
            if equipUuid ~= "" and i==self.m_currEquipType then
                -- self.m_equipTakeOffTbl[i+1]:setVisible(true)
                -- self.ui.node_equipContent:setVisible(true)
                local equipInfo = EquipmentController:call("getMyEquipInfoByUuid",equipUuid)
                -- equipInfo = tolua.cast(equipInfo,"EquipmentInfo")
                self.ui.txt_equipContentTitle:setString(getLang(tostring(equipInfo:call("getName"))))
                local showDias = equipInfo:getProperty("showDias")  
                local tmpNum = {}
                for i=1,9 do
                    table.insert(tmpNum,i)
                end
                local totalHeight = 0
                self.ui.node_equipContentCell:removeAllChildren()
                --强化属性数值提升
                local itemId = equipInfo:call("getEquipId")
                local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "isStrengthen")
                local strengthLevel = 0
                if isCanStrength == "1" and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
                    strengthLevel = equipInfo:call("getStrengthLevel") or 0
                end
                for i,v in ipairs(tmpNum) do
                    if showDias[v] ~= nil then
                        local labelHeight = self:addLabel(getLang(tostring(showDias[v])),18,cc.c3b(147,147,147),cc.p(-190, totalHeight))
                        local valueShow = tostring(equipInfo:call("getBuffStr",v,strengthLevel))
                        self:addLabel(valueShow,18,cc.c3b(147,147,147),cc.p(100, totalHeight))
                        totalHeight = totalHeight - (labelHeight + 3)
                    end
                end
            end

            self.m_equipSelectBgTbl[i+1]:setVisible(i==self.m_currEquipType)
            self.m_arrSpriteTbl[i+1]:setVisible(i==self.m_currEquipType)
        end
    end
end

function HeroMainView:equipOn(equipId)
    local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(self.m_currEquipType), tostring(self.m_heroId))
    EquipmentController:call("startPutOnEquipment", tostring(equipId),tostring(equipUuid), tostring(self.m_heroId))
end

function HeroMainView:onKillHeroClick()
    Dprint("onHeroKillClick ")
    self:closePowerListView()
    local itemInfo = ToolController:call("getToolInfoByIdForLua", 211185)
    if itemInfo then
        local toolNum = itemInfo:call("getCNT")
        if toolNum > 0 then
            local function confirm()
                HeroManager.suicideHero(self.m_heroId)
            end
            YesNoDialog:show(getLang("164918"), confirm)
        else
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            PopupViewController:call("addPopupView", ItemGetMethodView:create(211185))
        end
    end
end

function HeroMainView:secondFrame(dt)
    if self.heroLocked==false then
        return
    end
    if self.m_heroInfo == nil then
        return
    end
    if self.m_heroInfo.state and self.m_heroInfo.state == HeroState.Captured then
        return
    end
    local countTime = 0
    local dialogId = ""
    if self.m_heroInfo.state == HeroState.Dead and CCCommonUtilsForLua:isFunOpenByKey("hero_revival")  then
        self.ui.m_reviveNode:setVisible(true)
        self.ui.btn_revive:setEnabled(true)
    end

    if self.m_heroInfo.state == HeroState.Dead then
        countTime = tonumber(self.m_heroInfo.reviveTime)
        dialogId = "164917"
    elseif self.m_heroInfo.state == HeroState.Captured then
        countTime = tonumber(self.m_heroInfo.killTime) 
        dialogId = "165113"
    end
    if tonumber(countTime) <=0 then
        return
    end
    local now = LuaController:call("getTimeStamp")
    local updateTimeFormate = tonumber(countTime) - now
    updateTimeFormate = math.max(updateTimeFormate,0)
    self.ui.m_timeBar:setScaleX(0)
    if updateTimeFormate > 0 then 
        self.ui.m_labelTime:setString(getLang(dialogId)..format_time(updateTimeFormate))
        if self.m_heroInfo.robtime then
            local allTime = countTime - tonumber(self.m_heroInfo.robtime)
            if allTime ~= 0 then
                local tempScale = updateTimeFormate / allTime
                tempScale = math.max(tempScale,0)
                self.ui.m_timeBar:setScaleX(tempScale)
            end            
        end
    elseif self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
        self.m_updateId=nil
        self:updateView()
    end
end

function HeroMainView:refreshStars(  )
    Dprint("HeroMainView:refreshStars ", self.m_heroId)
    self.ui.m_starNode:setVisible(false)
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    Dprint("heroInfo ", heroInfo)
    if nil == heroInfo then
        return
    end

    if heroInfo:isObtain() == false then
        Dprint("heroInfo not obtain !!!!!")
        return
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "star_up") == false then
        Dprint("star_up not open !!!!!")
        return
    end

    if heroInfo.state and (heroInfo.state == HeroState.Captured or heroInfo.state == HeroState.Dead) then
        return
    end
    self.ui.m_starNode:setVisible(true)
    self.ui.m_starMountNode:removeAllChildren()

    local totalcnt = heroInfo:getMaxStar()
    local StarCell = Drequire("game.hero.NewUI.HeroStarCell")
    local heroStar = heroInfo:getStar()

    local redHint = false
    if heroStar < totalcnt then
        local itemId, costNum = heroInfo:getNextStarCostIdAndNum()
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        local ownNum = 0
        if tinfo then
            ownNum = tinfo:call("getCNT")
        end
        redHint = ownNum > costNum
    end
    if HeroStarSkillTreeCtl:isOpen(self.m_heroId) then
        local id =  heroInfo:getNextStarUnlockSkillId()
        if not string.isNilOrEmpty(id) then
            redHint = redHint and HeroStarSkillTreeCtl:isSkillCanUnlock(self.m_heroId,id)

            redHint = redHint and  HeroManager.isTalentSatisfiedAwakenLevel(id,self.m_heroId)
        end
       
    end
     
  

    

    for i=1,totalcnt do
        local cell = StarCell.create(self.m_heroId, i)
        if nil ~= cell then
            self.ui.m_starMountNode:addChild(cell)
            cell:setPositionY(-((i - 1) * 60))
            cell:useNewStar()
            if i == heroStar+1 then
                local iconAdd = CCLoadSprite:createSprite ('Common666_jiahao_xiao.png')
                if iconAdd then
                    iconAdd:setScale(0.8)
                    iconAdd:setPositionY(-2)
                    cell:addChild( iconAdd )
                end
                --【Awen】英雄可升星提示
                if redHint then
                    local sprRed = CCLoadSprite:createSprite("unlock_tipPt.png")
                    if sprRed then
                        sprRed:setPosition(ccp(15,15))
                        cell:addChild( sprRed )
                    end
                end
            end
        end
    end
end
-- 打开英雄官职
function HeroMainView:onHeroOfficial(  )
    self:closePowerListView()
    local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new"):create()
    PopupViewController:addPopupInView(view)
end

function HeroMainView:closePowerListView()
    self.isShowPowerList = false
    self.ui.m_nodePowerList:setVisible(self.isShowPowerList)
end

function HeroMainView:onClickSuitBtn()
    self:closePowerListView()
    -- cclog("onClickSuitBtn...")
    -- local view = Drequire("game.hero.NewUI_v2.EquipSolderPopupView"):create(self.m_heroId)
    EquipmentController:openEquipmentSuit(self.m_heroId)
end

function HeroMainView:onSeekHelpClick()
    self:closePowerListView()
    if isCrossServerNow() then -- 跨服状态不能求助
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140329"))
        return false
    end
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
        return false
    end

    local name = ""
    if self.m_heroInfo.ownername then
        name = self.m_heroInfo.ownername
    end
    if self.m_heroInfo.alliancename and self.m_heroInfo.alliancename ~= "" then
        name = "(" .. self.m_heroInfo.alliancename .. ")" .. name
    end
    local point = WorldController:call("getPointByIndex", tonumber(self.m_heroInfo.pointid))
    local info = point.x .. ":" .. point.y
    local msg = getLang("165499", getLang(self.m_heroInfo.name), name, info)

    ChatController:call("sendCountryChat", msg, 2, 13)
    LuaController:flyHint("", "", getLang("115786"))
end

--打开英雄时装..
function HeroMainView:onHeroSkin()
    
    if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_opti") then
        local HeroSkinView2021 = Drequire("game.hero.Awaken.HeroSkinView2021.HeroSkinView2021"):create(self.m_heroId)
        PopupViewController:addPopupInView(HeroSkinView2021)
    else
        local skinView = Drequire("game.hero.HeroSkinView"):create(self.m_heroId)
        PopupViewController:addPopupInView(skinView)
    end

    --【Awen】打点
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
    local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
end

-- 获取引导结点
function HeroMainView:getGuideNode( key )
	Dprint("HeroMainView:getGuideNode", key)
	if key == 'LUA_hero_up' then
        return self.ui.m_expBtn
    elseif key == 'LUA_hero_official' then
        return self.ui.m_btnOfficial
	elseif key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end

function HeroMainView:getheroOfficeTitleByHeroId( heroId )
    -- Dprint("HeroListCell:getheroOfficeTitleByHeroId ", heroId)
    local heroOfficeTitle = "169931"        --任命中
    if heroId then
        heroId = tonumber(heroId)
        local officeInfo = HeroManager:getHeroOfficeInfo()
        if officeInfo then
            for k,v in pairs(officeInfo) do
                for i=1,#v.heroOrderList do
                    if v.heroOrderList[i] and v.heroOrderList[i] ==tostring(heroId) then
                        heroOfficeTitle = CCCommonUtilsForLua:getPropByIdGroup("general_official", tostring(v.id), "name")
                        break
                    end
                end
                if heroOfficeTitle ~= "" then
                    break
                end
            end
        end
    end
    return heroOfficeTitle
end

function HeroMainView:updateAwake()
    -- 英雄觉醒
    local canAwake = false
    if isFunOpenByKey("hero_awaken") then
        local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
        if heroInfo then
            local awakeConfig = HeroManager.getHeroAwakeConfig(self.m_heroId, heroInfo.awakeLevel+1)
            if heroInfo.awakeLevel > HeroAwakeLevel.LV_NONE or awakeConfig then
                canAwake = true
            end
        end
    end

    if canAwake then
        self.ui.node_talent:setPositionX(-210)
        self.ui.node_skill:setPositionX(-70)
        self.ui.node_property:setPositionX(210)
        self.ui.node_awake:setVisible(true)
        self.ui.node_awake:setPositionX(70)
    else
        self.ui.node_talent:setPositionX(-170)
        self.ui.node_skill:setPositionX(0)
        self.ui.node_property:setPositionX(170)
        self.ui.node_awake:setVisible(false)
    end
end

function HeroMainView:onAwakeClick()
    self:closePowerListView()
    if self.m_heroId then
        local keyStr = string.format("HeroAwakePreShow_%s_%s", tostring(self.m_heroId), utils.getSelfUid())
        local isOpen = cc.UserDefault:getInstance():getIntegerForKey(keyStr, 0)
        if self.m_heroInfo 
        and self.m_heroInfo.obtain == true 
        and self.m_heroInfo.awakeLevel == HeroAwakeLevel.LV_NONE
        and isOpen == 0 then
            local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeShowView"):create(self.m_heroId, 1)
            PopupViewController:call("addPopupView", view)
            cc.UserDefault:getInstance():setIntegerForKey(keyStr, 1)
            cc.UserDefault:getInstance():flush()
        else
            local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeView"):create(self.m_heroId)
            PopupViewController:call("addPopupInView", view)
        end
    end
end

function HeroMainView:onBtnPowerListClick()
    self.isShowPowerList = not self.isShowPowerList
    self.ui.m_nodePowerList:setVisible(self.isShowPowerList)
    if self.isShowPowerList then
        self:setPowerList()
    end
end

function HeroMainView:setPowerList()
    local layer = cc.Layer:create()
    layer:setAnchorPoint(cc.p(0,0))

    self.ui.m_powerListNode:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_powerListNode:getContentSize())
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:ignoreAnchorPointForPosition(false)
    scrollView:setAnchorPoint(ccp(0, 0))
    scrollView:setPosition(cc.p(0, 0))
    self.ui.m_powerListNode:addChild(scrollView)
    scrollView:addChild(layer)

    local cellHeight = 40
    local height = 0
    local arrText = {getLang("53110091"), getLang("53110090"), getLang("53110089"), getLang("53110088"), getLang("53110087"), getLang("53110086"), getLang("53110085")}
    for i=1, 7 do
        local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
        layerBg:setAnchorPoint(cc.p(0, 0))
        layerBg:setOpacity(115)
        layerBg:ignoreAnchorPointForPosition(false)
        layerBg:setPreferredSize(cc.size(self.ui.m_powerListNode:getContentSize().width, cellHeight))
        layerBg:setPosition(cc.p(0, height))
        layerBg:setVisible(i % 2 ~= 0)
        layer:addChild(layerBg)

        local lblText = cc.Marquee:createFull(arrText[i], {x=0, y=0, width=320, height=20}, 20, 8, cc.MARQUEE_STYLE_LEFT, ccc3(182, 158, 119), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
        lblText:setAnchorPoint(ccp(0, 0.5))
        lblText:setPosition(cc.p(20, height + cellHeight/2))
        layer:addChild(lblText)

        local lblValue = cc.LabelTTF:create()
        lblValue:setFontSize(20)
        lblValue:setColor(cc.c3b(182, 158, 119))
        lblValue:setAnchorPoint(cc.p(1, 0.5))
        lblValue:setPosition(cc.p(self.ui.m_powerListNode:getContentSize().width - 20, height + cellHeight/2))
        lblValue:setString(CC_CMDITOA(self:getPowerByIdx(i)))
        layer:addChild(lblValue)

        height = height + cellHeight
    end
    scrollView:setContentSize(cc.size(self.ui.m_powerListNode:getContentSize().width, height))
    scrollView:setContentOffset(cc.p(0, self.ui.m_powerListNode:getContentSize().height - height))
end

function HeroMainView:getPowerByIdx(idx)
    local power = 0
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if heroInfo == nil then
        return power
    end

    if idx == 1 then
        power = self.heroPowerControl:getHeroBadgePower(heroInfo) --英雄护身符战力
    elseif idx == 2 then
        power = self.heroPowerControl:getHeroTacticsBookPower(self.m_heroId) --战技书战力
    elseif idx == 3 then --装备宝石战斗力
        power = self.heroPowerControl:getHeroAllEquipGemPower(self.m_heroId)
    elseif idx == 4 then --装备套件战斗力
        power = self.heroPowerControl:getHeroAllEquipSuitPower(self.m_heroId)
    elseif idx == 5 then --英雄装备基础战斗力
        power = self.heroPowerControl:getHeroEquipPower(self.m_heroId) 
    elseif idx == 6 then
        power = self.heroPowerControl:getHeroAllSkillPower(self.m_heroId) --英雄技能总战力
    elseif idx == 7 then
        power = self.heroPowerControl:getHeroLevelPower(tostring(heroInfo.level)) --英雄等级战力
    end
    return power
end

------------------------HeroBageAndBooKConfirm------------------------------------
function HeroBageAndBooKConfirm:create(type,callBack)
    local view = HeroBageAndBooKConfirm.new()
    utils.getExtendClass( 'Template_ui' ):create(view,'HeroBageAndBooKConfirm.ccbi',0,nil,true,{'onButtonReset'})
    view:initView(type,callBack)
    return view
end 

--type  1 护身符 2  战技书
function HeroBageAndBooKConfirm:initView(type,callBack)
    self.m_type = type
    self.m_callBack = callBack
  
    local str = (type == 1)  and getLang("53109815") or getLang("53109816")

    self.ui.m_pLabelTittle:setString(getLang("108730"))

    self.ui.m_pLabelDes:setString(str)
    ButtonSmoker:setText(self.ui.m_pControlButton8,"101274")
   
end 

function HeroBageAndBooKConfirm:onButtonReset()
    if self.m_callBack ~= nil then
        self.m_callBack()
    end
   
end 

return HeroMainView
