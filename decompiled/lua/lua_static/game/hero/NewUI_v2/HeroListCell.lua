--【英雄列表单元格】
-- type=0: 一行4格
-- type=1: 分割线
local HeroManager = require("game.hero.HeroManager")
local NewHeroListManager = Drequire("game.hero.NewUI.NewHeroListManager")
local HeroBuffManager = require('game.hero.NewUI_v2.HeroBuffManager')
-------------------------------------------- HeroListCell Start --------------------------------------------

local HeroListCell = class("HeroListCell", function()
    return cc.Layer:create()
end)

local Hero_Type_Res = {
    ["1"] = {bg = "skill_red01.png", icon = "ICON_leixingtubiao_zhandou.png"},
    ["2"] = {bg = "skill_blue01.png", icon = "ICON_leixingtubiao_fazhan.png"},
    ["3"] = {bg = "skill_Green01.png", icon = "ICON_leixingtubiao_fuzhu.png"},
}

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai1.png",
    "BG_yingxiongpinzhibeiban_cheng1.png",
    "BG_yingxiongpinzhibeiban_lv1.png",
    "BG_yingxiongpinzhibeiban_lan1.png",
    "BG_yingxiongpinzhibeiban_zi1.png",
    "BG_yingxiongpinzhibeiban_jin1.png",
}

local HERO_SUBTYPE = {
    "ICON_leixingtubiao_quanbu.png",
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}

local HERO_SUBTYPE2 = {
    "yingxiong_biaoqian_bu.png",
    "yingxiong_biaoqian_qi.png",
    "yingxiong_biaoqian_gong.png",
    "yingxiong_biaoqian_che.png",
}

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

function HeroListCell:create(idx)
    local ret = HeroListCell.new()
    Drequire("game.hero.NewUI_v2.HeroListCell_ui"):create(ret)
    self.heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
    ret:initView()
    return ret
end

function HeroListCell:initView(  )
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroTag_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    local function initTbl(name)
        self[name] = {}
        for i=1,4 do
            local cell = self.ui["m"..name.."_"..i]
            table.insert(self[name],cell)
        end
    end

    initTbl("_nodeCell")
    initTbl("_cellBg")
    initTbl("_picNode")
    initTbl("_capture")
    initTbl("_lock")
    initTbl("_nodeLevel")
    initTbl("_lvLabel")
    initTbl("_rightTop")
    initTbl("_cornerText")
    initTbl("_nodeStar")
    initTbl("_stateLabel")
    initTbl("_nodeSubType")
    initTbl("_getNode")
    initTbl("_getBtn")
    initTbl("_descLabel")   
    initTbl("_nowLabel")
    initTbl("_totalLabel")
    initTbl("_pieceNode")
    initTbl("_redPoint")
    initTbl("_nodeStarBuff")
    initTbl("_nodeBuff")
    initTbl("_scoreBuff")
    initTbl("_heroName")
    initTbl("_raceRoot")
    initTbl("_raceIcon")
    initTbl("_headFrame")
    initTbl("_frameRoot")
    initTbl("_nodeScore")
    initTbl("_nodeNewView")
    initTbl("_nodeState")
    initTbl("_lblPower")
    initTbl("_nodePower")
    initTbl("_nodeStar")
    initTbl("_nodeScoreSub")
    initTbl("_sprDi")
    initTbl("_nodeStateBg")

    for index, node in ipairs(self._nodeCell) do
        node:setUseTouchScale(true)
        self._cellBg[index]:setUseTouchScale(true)
        self._frameRoot[index]:setUseTouchScale(true)
    end
    
    self._clickToGet = {}
    self._heroID = {}
    self._itemID = {}
    return true
end

function HeroListCell:refreshCell(info , idx)
    
    if idx == 0 then 
        LuaScriptGuideController:getInstance():addUI("HeroSelect_INF_1", self.ui.m_nodeCell_1)
    end

    -- Dprint('HeroListCell:refreshCell. idx='..idx)
    -- LuaController:call("LuaSystemRunTime", "HeroListCell:refreshCell Start index "..idx)
    self._entrance = info.entrance
    self._tabIndex = info.tabIndex
    self._clickArea = info.clickArea
    self._parent = info.parent
    self._heroBuff = info.heroBuff

    local heroAwakenOpen = isFunOpenByKey("hero_awaken")

    if info.type == 0 then  -- 一行4单元格
        self.ui.m_cellLine:setVisible(true)
        self.ui.m_splitLine:setVisible(false)

        -- local StarCell = Drequire("game.hero.NewUI.HeroStarCell")
        self._clickToGet = {}
        self._heroID = {}
        self._itemID = {}
        for i = 1, 4 do
            if i > #info.data then
                -- 基础的显因控制
                self._nodeCell[i]:setVisible(false)
                self._cellBg[i]:setVisible(false)
                self._sprDi[i]:setVisible(false)
                self._lock[i]:setVisible(false)
                self._capture[i]:setVisible(false)
                self._frameRoot[i]:setVisible(false)
            else
                self._nodeCell[i]:setVisible(true)
                self._cellBg[i]:setVisible(true)
                self._sprDi[i]:setVisible(true)

                self._heroID[i] = info.data[i].heroid
                self._redPoint[i]:setVisible(false)
                local heroName = CCCommonUtilsForLua:call("getPropByIdGroup","general_base", self._heroID[i], "name")
                self._heroName[i]:setString(getLang(heroName))

                if isFunOpenByKey("general_tag") then
                    local civilization = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self._heroID[i], "civilization")
                    local spriteName = HeroRaceIcon[atoi(civilization)]
                    if spriteName then
                        self._raceIcon[i]:setSpriteFrame(CCLoadSprite:call("loadResource", spriteName))
                    end
                    self._raceRoot[i]:setVisible(true)
                else
                    self._raceRoot[i]:setVisible(false)
                end

                if info.data[i].heroid == "empty" then -- 英雄监狱栏位未满时显示 或者 墓地填充界面时显示
                    self._nodeLevel[i]:setVisible(false)
                    self._capture[i]:setVisible(false)
                    self._lock[i]:setVisible(false)
                    self._getNode[i]:setVisible(false)
                    self._frameRoot[i]:setVisible(false)

                    local frame = CCLoadSprite:call("getSF", 'BG_yingxiongpinzhibeiban_bai1.png')
                    if frame then
                        self._cellBg[i]:setSpriteFrame(frame)
                    end
                    self._picNode[i]:removeAllChildren()
                    self._nodeStar[i]:removeAllChildren()
                    self._nodeStarBuff[i]:removeAllChildren()
                    self._nodeStar[i]:getParent():setVisible(false)
                    self._stateLabel[i]:setString('')
                    self._raceRoot[i]:setVisible(false)
                    self._nodeStateBg[i]:setVisible(false)
                    self._stateLabel[i]:setVisible(false)

                elseif info.data[i].heroid == "lock" then -- 英雄栏位未解锁
                    self._nodeLevel[i]:setVisible(false)
                    self._capture[i]:setVisible(false)
                    self._lock[i]:setVisible(true)
                    self._getNode[i]:setVisible(false)
                    self._frameRoot[i]:setVisible(false)
                    self._stateLabel[i]:setString(getLang("103073"))

                    local frame = CCLoadSprite:call("getSF", 'BG_yingxiongpinzhibeiban_bai1.png')
                    if frame then
                        self._cellBg[i]:setSpriteFrame(frame)
                    end
                    self._picNode[i]:removeAllChildren()
                    self._nodeStar[i]:removeAllChildren()
                    self._nodeStarBuff[i]:removeAllChildren()
                    self._nodeStar[i]:getParent():setVisible(false)
                    self._nodeStateBg[i]:setVisible(false)
                    self._raceRoot[i]:setVisible(false)
                    self._stateLabel[i]:setString('')
                else
                    local heroList = nil
                    if self._entrance == NewHeroListEntrance.Prison then
                        heroList = HeroManager:getPrisonerInfo()
                    else
                        heroList = HeroManager:getHeroInfo()
                    end
                    local heroInfo = nil
                    if heroList ~= nil then
                        heroInfo = heroList[self._heroID[i]]
                    end

                    -- 设置背景
                    local heroType = HeroManager.getHeroType(self._heroID[i])
                    local frame = CCLoadSprite:call("getSF", HERO_BG[atoi(heroType) + 1])
                    if frame then
                        self._cellBg[i]:setSpriteFrame(frame)
                    end

                    if heroList == nil or heroInfo == nil then
                        self._nodeLevel[i]:setVisible(false)
                        self._capture[i]:setVisible(false)
                        self._lock[i]:setVisible(true)
                        self._getNode[i]:setVisible(false)
                        self._frameRoot[i]:setVisible(false)
                        self._stateLabel[i]:setString(getLang(""))
                        return
                    end

                    if self._entrance == NewHeroListEntrance.Prison then
                        self._nodeLevel[i]:setVisible(false)
                        self._lock[i]:setVisible(false)
                        self._capture[i]:setVisible(true)
                        self._getNode[i]:setVisible(false)
                        self._stateLabel[i]:setString(getLang("164885"))
                        self._stateLabel[i]:setColor(cc.c3b(179, 179, 179))
                        local spr = HeroManager.createHeroHead(heroInfo.generalId, nil, true)--被监禁会脱装默认经典皮肤
                        spr:setScale(1.2)
                        self._picNode[i]:addChild(spr)
                    else
                        self._lock[i]:setVisible(false)
                        self._capture[i]:setVisible(heroInfo.state == HeroState.Captured)
                        self._getNode[i]:setVisible(false)
                        self._nodeLevel[i]:setVisible(heroInfo.obtain)
                        self._stateLabel[i]:getParent():setVisible(heroInfo.obtain)

                        -- 设置头像
                        self._picNode[i]:removeAllChildren()
                        local spr = HeroManager.createHeroHead(self._heroID[i])
                        if spr then
                            spr:setScale(1.2)
                            self._picNode[i]:addChild(spr)
                            if not heroInfo.obtain or heroInfo.state == HeroState.Dead then
                                CCCommonUtilsForLua:call("setSpriteGray", spr, true)
                            end
                        end

                        -- 头像框
                        if heroAwakenOpen then
                            local headFrame = HeroManager.getHeroAwakeHeadFrame(heroInfo.awakeLevel, 1)
                            if headFrame then
                                self._frameRoot[i]:setVisible(true)
                                self._headFrame[i]:setSpriteFrame(CCLoadSprite:call("loadResource", headFrame))
                            else
                                self._frameRoot[i]:setVisible(false)
                            end
                        else
                            self._frameRoot[i]:setVisible(false)
                        end

                        -- 设置星级
                        self._nodeStar[i]:getParent():setVisible(true)
                        self._nodeStar[i]:removeAllChildren()
                        self._nodeStarBuff[i]:removeAllChildren()
                        local totalcnt = heroInfo:getMaxStar()
                        if self._heroBuff then
                            self._nodeBuff[i]:setVisible(true)
                            local curStar = heroInfo:getStar()
                            if heroInfo.state ~= HeroState.Captured then
                                for j=1,totalcnt do
                                    local iconStar = 'icon_xingxing02.png'
                                    if j <= curStar then
                                        iconStar = 'icon_xingxing01.png'
                                    end

                                    local frame = CCLoadSprite:call('getSF', iconStar)
                                    if frame then
                                        local spr = CCLoadSprite:createSprite(iconStar)
                                        if spr then
                                            spr:setPosition(cc.p(0, -(j-1) * 20))
                                            spr:setScale(0.4)
                                            self._nodeStarBuff[i]:addChild(spr)
                                        end
                                    end
                                end
                            end
                            local score = HeroBuffManager:getScore(heroInfo.level, curStar)
                            self._scoreBuff[i]:setString(score)
                        else
                            -- 此处的星星貌似都没有显示，所以先这样吧
                            -- self._nodeBuff[i]:setVisible(false)
                            -- local totalw = 20 * (totalcnt - 1)
                            -- for j=1,totalcnt do
                            --     local cell = StarCell.create(self._heroID[i], j)
                            --     if cell then
                            --         self._nodeStar[i]:addChild(cell)
                            --         cell:setPositionX(-totalw * 0.5 + (j - 1) * 20)
                            --         cell:setScale(0.3)
                            --     end
                            -- end
                        end

                        -- 设置子类别
                        self._nodeSubType[i]:removeAllChildren()
                        if (tonumber(heroInfo.subtype) or 0) > 0 then
                            if CCCommonUtilsForLua:isFunOpenByKey("hero_official_revise") then
                                local sprSubTypeBg = CCLoadSprite:createSprite(Hero_Type_Res[heroInfo.subtype].bg)
                                sprSubTypeBg:setRotation(45)
                                if sprSubTypeBg then
                                    self._nodeSubType[i]:addChild(sprSubTypeBg)
                                    local sprSubType = nil
                                    local sc = 2
                                    if self.heroPowerControl:isOpenNewHeroView() and heroInfo.subtype2 and heroInfo.subtype2 ~= "" and heroInfo.subtype2 ~= "0" then --subtype2存在就用它替换subtype显示
                                        sprSubType = CCLoadSprite:createSprite(HERO_SUBTYPE2[atoi(heroInfo.subtype2)])
                                        sc = 3
                                        sprSubTypeBg:setVisible(false)
                                    else
                                        sprSubType = CCLoadSprite:createSprite(Hero_Type_Res[heroInfo.subtype].icon)
                                    end
                                    if sprSubType then
                                        sprSubType:setScale(sc)
                                        self._nodeSubType[i]:addChild(sprSubType)
                                        sprSubTypeBg:setVisible(true)
                                    end
                                    self._nodeSubType[i]:setScale(0.30)
                                    self._nodeSubType[i]:setPositionX(-65)
                                end
                            else
                                local sprSubTypeBg = CCLoadSprite:createSprite('BG_dengjidiban.png')
                                if sprSubTypeBg then
                                    self._nodeSubType[i]:addChild(sprSubTypeBg)
                                    local sprSubType = nil
                                    local sc = 0.5
                                    if self.heroPowerControl:isOpenNewHeroView() and heroInfo.subtype2 and heroInfo.subtype2 ~= "" and heroInfo.subtype2 ~= "0" then --subtype2存在就用它替换subtype显示
                                        sprSubType = CCLoadSprite:createSprite(HERO_SUBTYPE2[atoi(heroInfo.subtype2)])
                                        sprSubTypeBg:setVisible(false)
                                        sc = 0.75
                                    else
                                        sprSubType = CCLoadSprite:createSprite(HERO_SUBTYPE[atoi(heroInfo.subtype)+1])
                                        sprSubTypeBg:setVisible(true)
                                    end
                                    if sprSubType then
                                        sprSubType:setScale(sc)
                                        self._nodeSubType[i]:addChild(sprSubType)
                                    end
                                end
                            end

                            -- 角标
                            if CCCommonUtilsForLua:isFunOpenByKey("hero_official_revise") then
                                self._rightTop[i]:setVisible(false)
                            else
                                self._rightTop[i]:setVisible(true)
                            end
                            -- 角标上文字
                            self._cornerText[i]:setString(getLang('169957'))
                            local size = self._cornerText[i]:getContentSize()
                            local contentWidth = 47
                            if size.width > contentWidth then
                                self._cornerText[i]:setScale(contentWidth / size.width)
                            end
                        else
                            self._rightTop[i]:setVisible(false)
                        end

                        -- 设置状态
                        local heroState = "164881" --空闲
                        if heroInfo.state == HeroState.March then
                            heroState = "164883" --出征
                            self._stateLabel[i]:setColor(cc.c3b(0, 160, 234))
                        elseif heroInfo.state == HeroState.Garrison then
                            heroState = "169607" --驻守
                            self._stateLabel[i]:setColor(cc.c3b(255, 174, 0))
                        elseif heroInfo.state == HeroState.Captured then
                            heroState = "164885" --被掠夺
                            self._stateLabel[i]:setColor(cc.c3b(179, 179, 179))
                        elseif heroInfo.state == HeroState.Dead then
                            heroState = "164884" --死亡
                            self._stateLabel[i]:setColor(cc.c3b(179, 179, 179))
                        elseif heroInfo.state == HeroState.Office then
                            heroState = self:getheroOfficeTitleByHeroId(self._heroID[i])
                            if heroState =='' then
                                heroState = "169931" --任命中
                            end
                            self._stateLabel[i]:setColor(cc.c3b(255, 174, 0))
                        else
                            self._stateLabel[i]:setColor(cc.c3b(22, 179, 1))
                        end
                        self._stateLabel[i]:setString(getLang(heroState))

                        -- 等级
                        self._lvLabel[i]:setString("Lv."..tostring(heroInfo.level))


                        if not heroInfo.obtain then
                            self._nodeStar[i]:getParent():setVisible(false)
                            -- local frame = CCLoadSprite:call('getSF', 'normal_btn.png')
                            -- if frame then
                            --     self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
                            --     self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
                            --     self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
                            -- end
                            self._nodePower[i]:setVisible(false)

                            self._pieceNode[i]:removeAllChildren()
                            local noCiv = true  -- 没有文明
                                -- 未获取的，且存在文明条件的
                            local faction = tonumber(heroInfo.faction) or 0
                            if faction ~= 0 then
                                noCiv = false
                                self._totalLabel[i]:setString('')
                                self._getNode[i]:setVisible(true)
                                self._raceRoot[i]:setVisible(false)
                                local needLevel = tonumber(heroInfo.reputation_level) or 1
                                local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
                                local curCivType = CivilizationController:getCivilizationType()  -- 当前文明类型
                                self._nowLabel[i]:setAnchorPoint(cc.p(0.5, 0.5))
                                self._nowLabel[i]:setContentSize(CCSize(100, 30))
                                self._nowLabel[i]:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
                                self._clickToGet[i] = true
                                self._descLabel[i]:setColor(cc.c3b(255,255,255))
                                if faction == curCivType then
                                    -- 当前文明的声望系统
                                    local levelData = CivilizationController:getReputationLevelDatabyLevel(needLevel)   -- 文明等级数据
                                    self._descLabel[i]:setString(getLang("169869"))
                                    -- dump(levelData.dialog, "needLevel["..needLevel.."]levelData name is: ")
                                    self._nowLabel[i]:setString(getLang(levelData.dialog))   -- 文明等级名称
                                    if curLevel >= needLevel then
                                        -- 已达成
                                        self._descLabel[i]:setColor(cc.c3b(236,220,170))
                                        self._nowLabel[i]:setColor(cc.c3b(255,255,255))
                                        self._clickToGet[i] = false
                                        self._redPoint[i]:setVisible(true)
                                    else
                                        self._nowLabel[i]:setColor(cc.c3b(255,0,0))
                                    end
                                else
                                    -- 其他文明系统
                                    self._descLabel[i]:setString(getLang("169871"))
                                    self._nowLabel[i]:setColor(cc.c3b(255,0,0))
                                    local civData = CivilizationController:getCivilizationXMLData()    -- 文明数据
                                    self._nowLabel[i]:setString(getLang(civData[faction].name))    -- 文明名称
                                end
                                local heroNeedPieces = string.split(tostring(heroInfo.need_pieces), ";")
                                if #heroNeedPieces == 2 then
                                    self._itemID[i] = heroNeedPieces[1]
                                    local pic = CCCommonUtilsForLua:call("getIcon", tostring(self._itemID[i]))
                                    -- dump(pic, self._itemID[i].." pic is: ")
                                    local spr = CCLoadSprite:call("createSprite", pic)
                                    spr:setScale(0.5)
                                    self._pieceNode[i]:addChild(spr)
                                end
                            else
                                self._nowLabel[i]:setAnchorPoint(cc.p(1, 0.5))
                            end

                            if noCiv then
                                local heroNeedPieces = string.split(tostring(heroInfo.need_pieces), ";")
                                if #heroNeedPieces == 2 then
                                    self._getNode[i]:setVisible(true)
                                    self._raceRoot[i]:setVisible(false)
                                    self._itemID[i] = heroNeedPieces[1]
                                    local totalNum = heroNeedPieces[2]

                                    local itemInfo = ToolController:call("getToolInfoForLua", tonumber(self._itemID[i]))
                                    local haveNum = 0
                                    if itemInfo ~= nil then
                                        haveNum = itemInfo:call("getCNT")
                                    end
                                    local pic = CCCommonUtilsForLua:call("getIcon", tostring(self._itemID[i]))
                                    local spr = CCLoadSprite:call("createSprite", pic)
                                    spr:setScale(0.5)
                                    self._pieceNode[i]:addChild(spr)
                                    if tonumber(haveNum) >= tonumber(totalNum) then
                                        self._descLabel[i]:setColor(cc.c3b(236,220,170))
                                        self._descLabel[i]:setString(getLang("169615"))
                                        self._nowLabel[i]:setColor(cc.c3b(255,255,255))
                                        self._nowLabel[i]:setString(tostring(haveNum))
                                        self._totalLabel[i]:setString("/"..tostring(totalNum))
                                        self._clickToGet[i] = false
                                        self._redPoint[i]:setVisible(true)
                                    else
                                        self._descLabel[i]:setString(getLang("105086"))
                                        self._descLabel[i]:setColor(cc.c3b(255,255,255))
                                        self._nowLabel[i]:setString(tostring(haveNum))
                                        self._nowLabel[i]:setColor(cc.c3b(255,0,0))
                                        self._totalLabel[i]:setString("/"..tostring(totalNum))
                                        self._clickToGet[i] = true
                                    end
                                end
                            end
                        else
                            if self.heroPowerControl:isOpenNewHeroView() then
                                self._nodeScore[i]:setVisible(false)
                                self._nodeNewView[i]:setVisible(true)
                                self._nodeState[i]:setPositionY(179)
                                self._nodeSubType[i]:setPositionX(-60)
                                self._raceRoot[i]:setVisible(false)
                                self._nodePower[i]:setVisible(false)
                                self._nodeLevel[i]:setPositionY(35)
                                self._nodeScoreSub[i]:setPositionY(150)
                                self._lblPower[i]:setString(CC_CMDITOA(info.data[i].power))
                                self:refreshStars(self._nodeStar[i], heroInfo)
                                if heroState == "164881" then
                                    self._nodeStateBg[i]:setVisible(false)
                                    self._stateLabel[i]:setVisible(false)
                                else
                                    self._nodeStateBg[i]:setVisible(true)
                                    self._stateLabel[i]:setVisible(true)
                                end
                            else
                                self._nodePower[i]:setVisible(false)
                                self._nodeNewView[i]:setVisible(false)
                            end
                        end

                    end

                    if self.heroPowerControl:isOpenNewHeroView() then
                        self._nodeScoreSub[i]:setPositionY(150)
                    end
                    if self._entrance == NewHeroListEntrance.Prison or self._entrance == NewHeroListEntrance.Graveyard then
                        self._raceRoot[i]:setVisible(false)
                    end

                    if heroInfo.obtain and self._entrance == NewHeroListEntrance.HallOfHero then
                        --【Awen】是否提示英雄换装
                        if self._redPoint[i]:isVisible() == false then
                            local _isShow = require("game.hero.HeroSkinManager").getInstance():isShowHint(self._heroID[i])
                            if _isShow then
                                self._redPoint[i]:setPositionX(self._nodeCell[i]:getContentSize().width - 20)
                                self._redPoint[i]:setVisible(true)
                            end
                        end

                        --【Awen】是否提示英雄升星
                        if self._redPoint[i]:isVisible() == false then
                            if CCCommonUtilsForLua:call("isFunOpenByKey", "star_up") then
                                if heroInfo.state ~= HeroState.Captured and heroInfo.state ~= HeroState.Dead then
                                    if heroInfo:getStar() < heroInfo:getMaxStar() then
                                        local itemId, costNum = heroInfo:getNextStarCostIdAndNum()
                                        local tinfo = ToolController:call("getToolInfoForLua", itemId)
                                        local ownNum = 0
                                        if tinfo then
                                            ownNum = tinfo:call("getCNT")
                                        end
                                        local isSkillLock = false
                                        local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
                                        if  HeroStarSkillTreeCtl:isOpen(self._heroID[i]) then
                                            local id =  heroInfo:getNextStarUnlockSkillId()
                                            isSkillLock = not HeroStarSkillTreeCtl:isSkillCanUnlock(self._heroID[i],id)
                                            -- 补充天赋觉醒等级前置条件检查，与 HeroMainView:refreshStars 保持一致
                                            if not isSkillLock and not string.isNilOrEmpty(id) then
                                                if not HeroManager.isTalentSatisfiedAwakenLevel(id, self._heroID[i]) then
                                                    isSkillLock = true
                                                end
                                            end
                                        end
                                        if ownNum > costNum and not isSkillLock then
                                            self._redPoint[i]:setPositionX(self._nodeCell[i]:getContentSize().width - 20)
                                            self._redPoint[i]:setVisible(true)
                                        end
                                    end
                                end
                            end
                        end

                        -- 是否提示英雄觉醒
                        if self._redPoint[i]:isVisible() == false then
                            if CCCommonUtilsForLua:call("isFunOpenByKey", "hero_awaken") then
                                local canAwake = HeroManager.isHeroCanAwake(self._heroID[i])
                                if canAwake then
                                    self._redPoint[i]:setPositionX(self._nodeCell[i]:getContentSize().width - 20)
                                    self._redPoint[i]:setVisible(true)
                                end
                            end
                        end
                    end
                end
                local guideHeroId = cc.UserDefault:getInstance():getStringForKey("need.guide.hero.id", "")
                if guideHeroId and guideHeroId ~= "" and guideHeroId == tostring(self._heroID[i]) then 
                    self:addGuidHand(true, self._nodeCell[i])
                end
            end
        end
    else    -- 分割线
        self.ui.m_cellLine:setVisible(false)
        self.ui.m_splitLine:setVisible(true)
        self.ui.m_splitText:setString(getLang('169609'))
    end
    -- LuaController:call("LuaSystemRunTime", "HeroListCell:refreshCell End index "..idx)
end

function HeroListCell:refreshStars(starNode, heroInfo)
    starNode:removeAllChildren()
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
    
    local StarCell = Drequire("game.hero.NewUI.HeroStarCell")
    local totalcnt = heroInfo:getMaxStar()
    for i=1,totalcnt do
        local cell = StarCell.create(heroInfo.id, i)
        if nil ~= cell then
            starNode:addChild(cell)
            cell:setPositionY(-((i - 1) * 20))
            cell:useNewStar()
            cell:setScale(0.35)
        end
    end
end

function HeroListCell:addGuidHand(bAdd,mainNode)
    dump(bAdd,"HeroListCell:addGuidHand+++")
    if bAdd then 
        if not self.m_flyArrow then 
            self.m_flyArrow = CCLoadSprite:call("createSprite", "UI_hand.png")
            -- self.m_flyArrow:setAnchorPoint(ccp(0, 0))
            self.m_flyArrow:setRotation(160)
            self.m_flyArrow:setPosition(ccp(0, 0))
            self.m_flyArrow:setVisible(true)
            mainNode:addChild(self.m_flyArrow)

            local moveBy = cc.MoveBy:create(0.5, ccp(20, 30))
            local moveRBy = cc.MoveBy:create(0.5, ccp(-20, -30))
            local fadeAction = cc.Sequence:create(moveBy, moveRBy)
            local fadeForever = cc.RepeatForever:create(fadeAction)
            self.m_flyArrow:runAction(fadeForever)

            local node = cc.Node:create()
            mainNode:addChild(node)
            performWithDelay(node, function() self:hideFlyArrow() end, 99999.0)
        end
    else
        self:hideFlyArrow()
    end
end

function HeroListCell:hideFlyArrow()
    if self.m_flyArrow then 
        self.m_flyArrow:stopAllActions()
        self.m_flyArrow:removeFromParent()
        self.m_flyArrow = nil
    end
end

function HeroListCell:onClickGet_1(  )
    self:onClick(1)
end

function HeroListCell:onClickGet_2(  )
    self:onClick(2)
end

function HeroListCell:onClickGet_3(  )
    self:onClick(3)
end

function HeroListCell:onClickGet_4(  )
    self:onClick(4)
end

function HeroListCell:onClick( index )
    if self._clickToGet[index] then
        local civState = CivilizationController:getFunOpen()
        if civState then
            -- 未获取的，且存在文明条件的
            local heroList = nil
            if self._entrance == NewHeroListEntrance.Prison then
                heroList = HeroManager:getPrisonerInfo()
            else
                heroList = HeroManager:getHeroInfo()
            end
            local heroInfo = nil
            if heroList ~= nil then
                heroInfo = heroList[self._heroID[index]]
            end
            local faction = tonumber(heroInfo.faction) or 0
            if faction ~= 0 then
                CivilizationController:fireCommonEvent("openPrestigeMainView")
                return 
            end
        end

        if CCCommonUtilsForLua:call("isFunOpenByKey", "general_sale") == false then
            LuaController:call("openBagView",1)
        else
            if CCCommonUtilsForLua:isFunOpenByKey("hero_get") then
                if self._itemID[index] ~= "" then
                    -- 是否使用新的获取更多来显示
                    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                    PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self._itemID[index]), self._heroID[index]))
                end
            else
                package.loaded["game.hero.HeroBuyFragmentView"] = nil
                local HeroBuyFragmentView = require("game.hero.HeroBuyFragmentView")
                local useItemView = HeroBuyFragmentView:create(self._heroID[index])
                PopupViewController:addPopupInView(useItemView)    
            end
        end
    else
        HeroManager.recruitHero(tonumber(self._heroID[index]))
    end     
end


function HeroListCell:onTouchBegan(x, y)
    -- Dprint("HeroListCell:onTouchBegan. x="..x..'  y='..y)
    self:addGuidHand(false)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    self._clickCellIndex = 0
    if self._parent and touchInside(self._clickArea, x, y) then
        if touchInside(self.ui.m_nodeCell_1, x, y) then
            self._clickCellIndex = 1
        elseif touchInside(self.ui.m_nodeCell_2, x, y) then
            self._clickCellIndex = 2
        elseif touchInside(self.ui.m_nodeCell_3, x, y) then
            self._clickCellIndex = 3
        elseif touchInside(self.ui.m_nodeCell_4, x, y) then
            self._clickCellIndex = 4
        end
        
        if self._clickCellIndex > 0 and self._clickCellIndex <= 4 then
            self._nodeCell[self._clickCellIndex]:setTouchScaled(true)
            self._cellBg[self._clickCellIndex]:setTouchScaled(true)
            self._frameRoot[self._clickCellIndex]:setTouchScaled(true)
        end
        return true
    end
    return false
end

function HeroListCell:onTouchMoved(x, y)
    -- Dprint("HeroListCell:onTouchMoved. x="..x..'  y='..y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true

            for index, node in ipairs(self._nodeCell) do
                node:setTouchScaled(false)
                self._cellBg[index]:setTouchScaled(false)
                self._frameRoot[index]:setTouchScaled(false)
            end
        end
    end
end

function HeroListCell:onTouchEnded(x, y)
    -- Dprint("HeroListCell:onTouchEnded ")
    for index, node in ipairs(self._nodeCell) do
        node:setTouchScaled(false)
        self._cellBg[index]:setTouchScaled(false)
        self._frameRoot[index]:setTouchScaled(false)
    end

    if self.touchMoved then
        return 
    end
    
    if self._parent == nil or touchInside(self._parent.ui.m_pNodeBotTouchArea, x, y) then
        return 
    end
    if self._clickCellIndex > 0 and touchInside(self._clickArea, x, y) then
        Dprint("HeroListCell:onTouchEnded heroID="..self._clickCellIndex)
        if self._clickCellIndex > #self._heroID then
            return
        end
        self:onClickHero()
    end
end

function HeroListCell:onClickHero()
    if self._heroID[self._clickCellIndex] == "empty" then
    -- CCCommonUtilsForLua:call("flyHint", "", "", getLang(""))
    elseif self._heroID[self._clickCellIndex] == "lock" then
        if self._entrance == NewHeroListEntrance.HallOfHero then
            -- CCCommonUtilsForLua:call("flyHint", "", "", getLang(""))
        elseif self._entrance == NewHeroListEntrance.Prison then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("169745"))
        end
    else
        local dataList = NewHeroListManager:getData(false, self._entrance, self._tabIndex, self._clickArea:getContentSize().height, true)
        if self._entrance == NewHeroListEntrance.HallOfHero then
            local lua_path = "game.hero.NewUI_v2.HeroMainView"
            package.loaded[lua_path] = nil
            local view = Drequire(lua_path):create(self._heroID[self._clickCellIndex], dataList,false)
            PopupViewController:addPopupInView(view)
        elseif self._entrance == NewHeroListEntrance.Prison then
            local lua_path = "game.hero.NewUI_v2.HeroPrisonView"
            package.loaded[lua_path] = nil
            local view = Drequire(lua_path):create(self._heroID[self._clickCellIndex], dataList)
            PopupViewController:addPopupInView(view)
        elseif self._entrance == NewHeroListEntrance.Graveyard then
            local lua_path = "game.hero.NewUI_v2.HeroMainView"
            package.loaded[lua_path] = nil
            local view = Drequire(lua_path):create(self._heroID[self._clickCellIndex], dataList)
            PopupViewController:addPopupInView(view)
        end
    end
end

function HeroListCell:getheroOfficeTitleByHeroId( heroId )
    -- Dprint("HeroListCell:getheroOfficeTitleByHeroId ", heroId)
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

function HeroListCell:getCellNode(index)
    return self._nodeCell[index]
end

-------------------------------------------- HeroListCell End --------------------------------------------

return HeroListCell
