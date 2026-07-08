local HeroManager = require("game.hero.HeroManager")
-------------------------------------------- HeroGarrisonEnterHeadCell Start --------------------------------------------
local HeroGarrisonEnterHeadCell = class("HeroGarrisonEnterHeadCell", function()
    return cc.Layer:create()
end)

local Hero_Type_Res = {
    ["1"] = {bg = "skill_red01.png", icon = "ICON_leixingtubiao_zhandou.png"},
    ["2"] = {bg = "skill_blue01.png", icon = "ICON_leixingtubiao_fazhan.png"},
    ["3"] = {bg = "skill_Green01.png", icon = "ICON_leixingtubiao_fuzhu.png"},
}

local HERO_SUBTYPE = {
    "ICON_leixingtubiao_quanbu.png",
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}

function HeroGarrisonEnterHeadCell:create(idx)
    local ret = HeroGarrisonEnterHeadCell.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonEnterHeadCell_ui"):create(ret)
    self = ret
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return ret
end

function HeroGarrisonEnterHeadCell:refreshCell(info , idx)
    self.m_cellId = idx + 1
    self._canGet = false
    self.needLevelUp = false
    self._pieceItemId = nil
    self._heroInfo = info
    self.ui.m_sprSuggest:setVisible(false)
    
    if info then
        if info.id then
            self.ui.m_headNode:removeAllChildren()
            self.m_heroId = info.id
            local heroIcon = HeroManager.createHeroHead(self.m_heroId)
            if heroIcon then
                heroIcon:setPositionY(-55)
                self.ui.m_headNode:addChild(heroIcon)
                CCCommonUtilsForLua:call("setSpriteMaxSize", heroIcon, 110, true)
                if not info.obtain then
                    CCCommonUtilsForLua:call("setSpriteGray", heroIcon, true)
                end
            end
        end
        if info.state then
            if info.state == HeroState.Free then
                self.ui.m_nameLabel:setString(getLang("169922"))
                self.ui.m_nameLabel:setColor(cc.c3b(86, 166, 40))
                self.ui.m_nameLabelMq:setString(getLang("169922"))
                self.ui.m_nameLabelMq:setColor(cc.c3b(86, 166, 40))
            elseif info.state == HeroState.Office then
                local dailog1 = self:getheroOfficeTitleByHeroId(self.m_heroId)
                if dailog1 ~= "" then
                    self.ui.m_nameLabel:setString(getLang(dailog1))
                    self.ui.m_nameLabel:setColor(cc.c3b(238, 182, 13))
                    self.ui.m_nameLabelMq:setString(getLang(dailog1))
                    self.ui.m_nameLabelMq:setColor(cc.c3b(238, 182, 13))
                else
                    self.ui.m_nameLabel:setString(getLang("169922"))
                    self.ui.m_nameLabel:setColor(cc.c3b(86, 166, 40))
                    self.ui.m_nameLabelMq:setString(getLang("169922"))
                    self.ui.m_nameLabelMq:setColor(cc.c3b(86, 166, 40))
                end
            end
            if self.ui.m_nameLabel:getContentSize().height > 30 then
                self.ui.m_nameLabel:setVisible(false)
                self.ui.m_nameLabelMq:setVisible(true)
            else
                self.ui.m_nameLabel:setVisible(true)
                self.ui.m_nameLabelMq:setVisible(false)
            end
        end
        if info.subtype then
            if '0' == info.subtype then
                self.ui.m_typeLabel:setString(getLang('169956'))
            elseif '1' == info.subtype then
                self.ui.m_typeLabel:setString(getLang('169624'))
            elseif '2' == info.subtype then
                self.ui.m_typeLabel:setString(getLang('169625'))
            elseif '3' == info.subtype then
                self.ui.m_typeLabel:setString(getLang('169626'))
            end
        end
        if info.isSuggested then
            self.ui.m_typeLabel:setString(getLang('115837'))
        end
        self.ui.m_sprSuggest:setVisible(info.isSuggested)

        local heroName = CCCommonUtilsForLua:call("getPropByIdGroup","general_base", self.m_heroId, "name")
        self.ui.m_heroName:setString(getLang(heroName))

        self.ui.m_nodeSubType:removeAllChildren()
        if (tonumber(info.subtype) or 0) > 0 then
            if CCCommonUtilsForLua:isFunOpenByKey("hero_official_revise") then
                local sprSubTypeBg = CCLoadSprite:createSprite(Hero_Type_Res[info.subtype].bg)
                sprSubTypeBg:setRotation(45)
                if sprSubTypeBg then
                    self.ui.m_nodeSubType:addChild(sprSubTypeBg)
                    local sprSubType = CCLoadSprite:createSprite(Hero_Type_Res[info.subtype].icon)
                    if sprSubType then
                        sprSubType:setScale(2)
                        self.ui.m_nodeSubType:addChild(sprSubType)
                    end
                    self.ui.m_nodeSubType:setScale(0.30)
                    -- self.ui.m_nodeSubType:setPositionX(-65)
                end
            else
                local sprSubTypeBg = CCLoadSprite:createSprite('BG_dengjidiban.png')
                if sprSubTypeBg then
                    self.ui.m_nodeSubType:addChild(sprSubTypeBg)
                    local sprSubType = CCLoadSprite:createSprite(HERO_SUBTYPE[atoi(info.subtype)+1])
                    if sprSubType then
                        sprSubType:setScale(0.5)
                        self.ui.m_nodeSubType:addChild(sprSubType)
                    end
                end
            end
        end

        if info.level then
            self.ui.m_busyLabel:setString("Lv." .. info.level)
            if info.appoint_hero_level > 0 and info.level < info.appoint_hero_level then
                self.ui.m_busyLabel:setColor(cc.c3b(255, 0, 0))
            else
                self.ui.m_busyLabel:setColor(cc.c3b(249, 243, 227))
            end
            self.ui.m_busyLabelBg:setVisible(true)
        else
            self.ui.m_busyLabel:setVisible(false)
            self.ui.m_busyLabelBg:setVisible(false)
        end
        if not info.obtain then
            self.ui.m_getBtn:setVisible(true)
            self.ui.m_descLabel:setVisible(true)
            self.ui.m_busyLabel:setVisible(false)
            self.ui.m_nameLabel:setVisible(false)
            self.ui.m_nameLabelMq:setVisible(false)
            local faction = tonumber(info.faction) or 0
            if 0 ~= faction then
                local curCivType = CivilizationController:getCivilizationType()
                if faction == curCivType then
                    self.ui.m_descLabel:setString(getLang("169869"))
                else
                    self.ui.m_descLabel:setString(getLang("169871"))
                end
                self.ui.m_getBtn:setEnabled(false)
            else
                self.ui.m_getBtn:setEnabled(true)
                local heroNeedPieces = string.split(tostring(info.need_pieces), ";")
                if #heroNeedPieces == 2 then
                    self._pieceItemId = heroNeedPieces[1]
                    local itemInfo = ToolController:call("getToolInfoForLua", tonumber(heroNeedPieces[1]))
                    local haveNum = 0
                    if itemInfo ~= nil then
                        haveNum = itemInfo:call("getCNT")
                    end
                    local totalNum = heroNeedPieces[2]
                    if tonumber(haveNum) >= tonumber(totalNum) then
                        self._canGet = true
                        self.ui.m_descLabel:setColor(cc.c3b(236,220,170))
                        self.ui.m_descLabel:setString(getLang("169615"))
                    else
                        self._canGet = false
                        self.ui.m_descLabel:setString(getLang("105086"))
                        self.ui.m_descLabel:setColor(cc.c3b(255,255,255))
                    end
                end
            end
        else
            if info.isSuggested and info.appoint_hero_level > 0 and info.level < info.appoint_hero_level then
                self.ui.m_getBtn:setVisible(true)
                self.ui.m_descLabel:setVisible(true)
                self.ui.m_descLabel:setString(getLang("221272"))
                self.needLevelUp = true
            else
                self.ui.m_getBtn:setVisible(false)
                self.ui.m_descLabel:setVisible(false)
            end
            self.ui.m_busyLabel:setVisible(true)
            if self.ui.m_nameLabel:getContentSize().height > 30 then
                self.ui.m_nameLabel:setVisible(false)
                self.ui.m_nameLabelMq:setVisible(true)
            else
                self.ui.m_nameLabel:setVisible(true)
                self.ui.m_nameLabelMq:setVisible(false)
            end
        end

        -- particle
        self.ui.node_heroSelectParticle:removeAllChildren()
        for i=1,3 do
            local particle = ParticleController:call("createParticle", "HeroSelect_"..(i - 1))
            particle:setPosition(cc.p(0,0))
            particle:setContentSize(cc.size(9999, 9999))
            self.ui.node_heroSelectParticle:addChild(particle)
        end
        self.ui.node_heroSelectParticle:setVisible(false)
        if info.changedHeroId and tonumber(info.changedHeroId) == tonumber(info.id) then
        -- if self.m_cellId ~= 1 then
            self.ui.node_heroSelectParticle:setVisible(true)
        end
    end
end

function HeroGarrisonEnterHeadCell:isHeroSuggested(heroId)
end

function HeroGarrisonEnterHeadCell:onTouchBegan(x, y)
    self.touchType = nil
    if (isTouchInside(self.ui.spr_bg, x, y)) then
        self.m_startTouchPt = cc.p(x, y)
        self.touchType = 1
        return true
    end
    return false
end

function HeroGarrisonEnterHeadCell:onTouchMoved(x, y)    
    if self.touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > 100 then
            self.touchType = nil
        end
    end
end

function HeroGarrisonEnterHeadCell:onTouchEnded(x, y)
    if self.touchType ~= 1 then
        return
    end
    if self.m_cellId and self.m_heroId and self._heroInfo then
        if self._heroInfo.obtain then
            -- local pobj = CCDictionary:create()
            -- pobj:setObject(CCInteger:create(self.m_cellId), "cellId")
            -- pobj:setObject(CCInteger:create(self.m_heroId), "heroId")
            local tbl = {}
            tbl.cellId = self.m_cellId
            tbl.heroId = self.m_heroId
            tbl.heroLevel = self._heroInfo.level or 0
            -- CCSafeNotificationCenter:postNotification("heroGarrison_ChangedHead_Touched",pobj)
            gNotifierCenter:trigger("heroGarrison_ChangedHead_Touched", tbl)
        else
            local lua_path = "game.hero.NewUI_v2.HeroMainView"
            local datalist =
            {
                [1] = self.m_heroId
            }
            local view = Drequire(lua_path):create(self.m_heroId, datalist, true)
            PopupViewController:addPopupInView(view)
        end
    end
end

function HeroGarrisonEnterHeadCell:getSelectCellTouchedBack( dict )
    -- local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    if dict.cellId and tonumber(dict.cellId) == tonumber(self.m_cellId) then
        self.ui.node_heroSelectParticle:setVisible(true)
    else
        self.ui.node_heroSelectParticle:setVisible(false)
    end
end

function HeroGarrisonEnterHeadCell:onEnter()
    -- registerScriptObserver(self, self.getSelectCellTouchedBack, "heroGarrison_ChangedHead_Touched")
    gNotifierCenter:listen("heroGarrison_ChangedHead_Touched", self.getSelectCellTouchedBack, self)
end

function HeroGarrisonEnterHeadCell:onExit()
    -- unregisterScriptObserver(self, "heroGarrison_ChangedHead_Touched")
    gNotifierCenter:ignoreScope(self)
end

function HeroGarrisonEnterHeadCell:onClickGet()
    if self.needLevelUp then
        local lua_path = "game.hero.NewUI_v2.HeroMainView"
        local datalist =
        {
            [1] = self.m_heroId
        }
        local view = Drequire(lua_path):create(self.m_heroId, datalist, true)
        PopupViewController:addPopupInView(view)
    elseif not self._canGet then
        local civState = CivilizationController:getFunOpen()
        if civState then
            -- 未获取的，且存在文明条件的
            local faction = tonumber(self._heroInfo.faction) or 0
            if faction ~= 0 then
                CivilizationController:fireCommonEvent("openPrestigeMainView")
                return 
            end
        end

        if CCCommonUtilsForLua:call("isFunOpenByKey", "general_sale") == false then
            LuaController:call("openBagView",1)
        else
            if CCCommonUtilsForLua:isFunOpenByKey("hero_get") then
                if self._pieceItemId then
                    -- 是否使用新的获取更多来显示
                    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                    PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self._pieceItemId), self.m_heroId))
                end
            else
                package.loaded["game.hero.HeroBuyFragmentView"] = nil
                local HeroBuyFragmentView = require("game.hero.HeroBuyFragmentView")
                local useItemView = HeroBuyFragmentView:create(self.m_heroId)
                PopupViewController:addPopupInView(useItemView)    
            end
        end
    else
        HeroManager.recruitHero(tonumber(self.m_heroId))
    end   
end

function HeroGarrisonEnterHeadCell:getheroOfficeTitleByHeroId( heroId )
    local heroOfficeTitle = ""
    if heroId then
        heroId = tonumber(heroId)
        local officeInfo = HeroManager:getHeroOfficeInfo()
        if officeInfo then
            for k,v in pairs(officeInfo) do
                for i=1,#v.heroOrderList do
                    if v.heroOrderList[i] and v.heroOrderList[i] ==tostring(heroId) then
                        heroOfficeTitle = CCCommonUtilsForLua:call("getPropById", tostring(v.id), "name")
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

-------------------------------------------- HeroGarrisonEnterHeadCell End --------------------------------------------

return HeroGarrisonEnterHeadCell