local CivilizationHeroNode = class("CivilizationHeroNode", cc.Layer)

function CivilizationHeroNode:ctor(param)
    self.heroId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "civi_scien_mission", "k7")
    self.openDays = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "civi_scien_mission", "k8")
    --英雄碎片
    self.itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "civi_scien_mission", "k9")
    --套装挂件道具
    self.itemId2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "civi_scien_mission", "k10")
    self.suitGroup = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "civi_scien_mission", "k11")
    --是否拥有希尔
    self.obtain = false
    --是否任命官职
    self.isOfficer = false
    --是否拥有套装
    self.obtainSuit = false
    --是否穿在希尔身上
    self.wearSuit = false
    --是否有可用技能
    self.hasSkill = false
    
    if self:checkOpen() then
        Drequire("game.civilization.raceHero.CivilizationHeroNode_ui"):create(self, 0)
        self:initNode()

        local parentNode = param:objectForKey("parentNode")
        if parentNode then parentNode:addChild(self) end
    end
end

function CivilizationHeroNode:checkOpen()
    local serverOpenTimeForUser = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    local passTime = getTimeStamp() - serverOpenTimeForUser
    local secondsPerDay = 86400

    if passTime > atoi(self.openDays) * secondsPerDay then
        return true
    else
        return false
    end
end

function CivilizationHeroNode:initNode()
    local sf = CCLoadSprite:call("loadResource", "civigeneral_1.png")
    if sf then self.ui.m_skillSp:setSpriteFrame(sf) end

    local suitSf = CCLoadSprite:call("loadResource", "equip_s16.png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    if suitSf then self.ui.m_equipSp:setSpriteFrame(suitSf) end
end

function CivilizationHeroNode:refreshNode()
    self:refreshHero()
    self:refreshSuit()
    self:refreshSkill()
end

function CivilizationHeroNode:refreshHero()
    local heroInfo = HeroManager.getHeroInfoById(self.heroId)
    self.obtain = heroInfo and heroInfo.obtain or false

    if self.obtain then
        local officeId = HeroManager.getHeroOfficeId(self.heroId)
        self.isOfficer = (officeId == "53838")
    end

    if self.obtain then
        local head = HeroManager.createHeroHead(self.heroId)
        head:setAnchorPoint(ccp(0.5, 0.5))
        self.ui.m_headNode:removeAllChildren()
        self.ui.m_headNode:addChild(head)
        CCCommonUtilsForLua:setSpriteMaxSize(head, 100, true)

        if self.isOfficer == false then
            CCCommonUtilsForLua:call("setSpriteHGray", head, true)
        end
    end
end

function CivilizationHeroNode:refreshSuit()
	local function func(info)
        if info:call("getSuitGroupId") == atoi(self.suitGroup) then
            self.obtainSuit = true
            
            if info:call("getBeOn") and 
                info:call("getHeroId") == self.heroId then
                self.wearSuit = true
            end
		end
	end
	local handler = luaRegisterHandler(func)
    EquipmentController:call("dumpMyEquipsForLua", handler)
    
    if self.obtainSuit then
        CCCommonUtilsForLua:call("setSpriteHGray", self.ui.m_equipSp, false)
    else
        CCCommonUtilsForLua:call("setSpriteHGray", self.ui.m_equipSp, true)
    end

    if self.obtainSuit and not self.wearSuit then
        self.ui.m_suitTip:setVisible(true)
    else
        self.ui.m_suitTip:setVisible(false)
    end
end

function CivilizationHeroNode:refreshSkill()
    self.ui.m_skillNode:setVisible(self.obtain)

    self.hasSkill = isHeroHasFreeSkill(self.heroId)
    if self.hasSkill then
        CCCommonUtilsForLua:call("setSpriteHGray", self.ui.m_skillSp, false)
    else
        CCCommonUtilsForLua:call("setSpriteHGray", self.ui.m_skillSp, true)
    end
end

function CivilizationHeroNode:onEnter()
    self:refreshNode()

    registerScriptObserver(self, self.refreshNode, PAYMENT_COMMAND_RETURN)
end

function CivilizationHeroNode:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function CivilizationHeroNode:onClickHero()
    if not self.obtain then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
        PopupViewController:call("addPopupView", view)
        return
    end

    if not self.isOfficer then
        local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new"):create()
	    PopupViewController:addPopupInView(view)
    end
end

function CivilizationHeroNode:onClickSuit()
    if not self.obtainSuit then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId2)
        PopupViewController:call("addPopupView", view)
        return
    end

    if not self.wearSuit then
        local data = { [1] = self.heroId }
        --骑士之剑Icon
        CCLoadSprite:call("loadDynamicResourceByName", "SwordOfKnight_face")
        local view = Drequire("game.hero.NewUI_v2.HeroMainView"):create(self.heroId, data, false)
        PopupViewController:addPopupInView(view)
    end
end

function CivilizationHeroNode:onClickSkill()
    if self.hasSkill then
        local dataTbl = {}
        dataTbl.heroId = self.heroId
        
        if CCCommonUtilsForLua:call("isFunOpenByKey", "star_up") then
            local view = Drequire("game.hero.NewUI_v2.HeroSkillView").create(self.heroId, 2)
            PopupViewController:call("addPopupInView", view)
        else
            local view = Drequire("game.hero.NewUI_v2.HeroSkillLayer"):create(dataTbl)
            PopupViewController:addPopupInView(view)
        end
    end
end

return CivilizationHeroNode