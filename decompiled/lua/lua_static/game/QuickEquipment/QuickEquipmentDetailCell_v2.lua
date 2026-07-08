--【英雄列表单元格】
-- type=0: 一行4格
-- type=1: 分割线
-------------------------------------------- QuickEquipmentDetailCell_v2 Start --------------------------------------------

local QuickEquipmentDetailCell_v2 = class("QuickEquipmentDetailCell_v2", function()
    return cc.Layer:create()
end)

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}
local HERO_SUBTYPE = {
    "ICON_leixingtubiao_quanbu.png",
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}

function QuickEquipmentDetailCell_v2:create(idx)
    local ret = QuickEquipmentDetailCell_v2.new()
    Drequire("game.QuickEquipment.QuickEquipmentDetailCell_v2_ui"):create(ret)
    ret:initView()
    return ret
end

function QuickEquipmentDetailCell_v2:initView(  )
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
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
    
    self._clickToGet = {}
    self._heroID = {}
    self._itemID = {}
    return true
end

function QuickEquipmentDetailCell_v2:refreshCell(info , idx)
    -- Dprint('QuickEquipmentDetailCell_v2:refreshCell. idx='..idx)
    self._entrance = info.entrance
    self._tabIndex = info.tabIndex
    self._clickArea = info.clickArea
    self._parent = info.parent
    self._heroBuff = info.heroBuff
    self.m_info = info

    if info.type == 0 then  -- 一行4单元格

        local StarCell = Drequire("game.hero.NewUI.HeroStarCell")
        self._clickToGet = {}
        self._heroID = {}
        self._itemID = {}
        for i=1,4 do
            self._nodeCell[i]:setVisible(false)
            if i <= #info.data then
                self._nodeCell[i]:setVisible(true)
                self._heroID[i] = info.data[i]
                self._redPoint[i]:setVisible(false)

                if info.data[i] == "empty" then -- 英雄监狱栏位未满时显示 或者 墓地填充界面时显示
                    self._nodeLevel[i]:setVisible(false)
                    self._capture[i]:setVisible(false)
                    self._lock[i]:setVisible(false)
                    self._getNode[i]:setVisible(false)

                    local frame = CCLoadSprite:call("getSF", 'BG_yingxiongpinzhibeiban_bai.png')
                    if frame then
                        self._cellBg[i]:setSpriteFrame(frame)
                    end
                    self._picNode[i]:removeAllChildren()
                    self._nodeStar[i]:removeAllChildren()
                    self._nodeStarBuff[i]:removeAllChildren()
                    self._nodeStar[i]:getParent():setVisible(false)
                    self._stateLabel[i]:setString('')

                elseif info.data[i] == "lock" then -- 英雄栏位未解锁
                    self._nodeLevel[i]:setVisible(false)
                    self._capture[i]:setVisible(false)
                    self._lock[i]:setVisible(true)
                    self._getNode[i]:setVisible(false)
                    self._stateLabel[i]:setString(getLang("103073"))

                    local frame = CCLoadSprite:call("getSF", 'BG_yingxiongpinzhibeiban_bai.png')
                    if frame then
                        self._cellBg[i]:setSpriteFrame(frame)
                    end
                    self._picNode[i]:removeAllChildren()
                    self._nodeStar[i]:removeAllChildren()
                    self._nodeStarBuff[i]:removeAllChildren()
                    self._nodeStar[i]:getParent():setVisible(false)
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
                        local spr = HeroManager.createHeroHead(heroInfo.generalId)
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
                            CCCommonUtilsForLua:call("setSpriteGray", spr, (not heroInfo.obtain or heroInfo.state == HeroState.Dead))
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
                            self._nodeBuff[i]:setVisible(false)
                            local totalw = 20 * (totalcnt - 1)
                            for j=1,totalcnt do
                                local cell = StarCell.create(self._heroID[i], j)
                                if cell then
                                    self._nodeStar[i]:addChild(cell)
                                    cell:setPositionX(-totalw * 0.5 + (j - 1) * 20)
                                    cell:setScale(0.3)
                                end
                            end
                        end

                        -- 设置子类别
                        self._nodeSubType[i]:removeAllChildren()
                        if (tonumber(heroInfo.subtype) or 0) > 0 then
                            local sprSubTypeBg = CCLoadSprite:createSprite('BG_dengjidiban.png')
                            if sprSubTypeBg then
                                self._nodeSubType[i]:addChild(sprSubTypeBg)
                                local sprSubType = CCLoadSprite:createSprite(HERO_SUBTYPE[atoi(heroInfo.subtype)+1])
                                if sprSubType then
                                    sprSubType:setScale(0.5)
                                    self._nodeSubType[i]:addChild(sprSubType)
                                end
                            end

                            -- 角标
                            self._rightTop[i]:setVisible(true)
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
                        self._stateLabel[i]:setColor(cc.c3b(22, 179, 1))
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
                        end
                        self._stateLabel[i]:setString(getLang(heroState))

                        -- 等级
                        self._lvLabel[i]:setString("Lv."..tostring(heroInfo.level))


                        if not heroInfo.obtain then
                            self._nodeStar[i]:getParent():setVisible(false)
                            local frame = CCLoadSprite:call('getSF', 'normal_btn.png')
                            if frame then
                                self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
                                self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
                                self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
                            end

                            local civState = CivilizationController:getFunOpen()
                            self._pieceNode[i]:removeAllChildren()
                            local noCiv = true  -- 没有文明
                            if civState then
                                -- 未获取的，且存在文明条件的
                                local faction = tonumber(heroInfo.faction) or 0
                                if faction ~= 0 then
                                    noCiv = false
                                    self._totalLabel[i]:setString('')
                                    self._getNode[i]:setVisible(true)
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
                                        dump(levelData.dialog, "needLevel["..needLevel.."]levelData name is: ")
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
                                        dump(pic, self._itemID[i].." pic is: ")
                                        local spr = CCLoadSprite:call("createSprite", pic)
                                        spr:setScale(0.5)
                                        self._pieceNode[i]:addChild(spr)
                                    end
                                else
                                    self._nowLabel[i]:setAnchorPoint(cc.p(1, 0.5))
                                end
                            end

                            if noCiv then
                                local heroNeedPieces = string.split(tostring(heroInfo.need_pieces), ";")
                                if #heroNeedPieces == 2 then
                                    self._getNode[i]:setVisible(true)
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
                                    self._descLabel[i]:setString(getLang("105086"))
                                    self._descLabel[i]:setColor(cc.c3b(255,255,255))
                                    self._nowLabel[i]:setString(tostring(haveNum))
                                    self._nowLabel[i]:setColor(cc.c3b(255,0,0))
                                    self._totalLabel[i]:setString("/"..tostring(totalNum))
                                    self._clickToGet[i] = true
                                    if tonumber(haveNum) >= tonumber(totalNum) then
                                        self._descLabel[i]:setColor(cc.c3b(236,220,170))
                                        self._descLabel[i]:setString(getLang("169615"))
                                        self._nowLabel[i]:setColor(cc.c3b(255,255,255))
                                        self._nowLabel[i]:setString(tostring(haveNum))
                                        self._totalLabel[i]:setString("/"..tostring(totalNum))
                                        self._clickToGet[i] = false
                                        self._redPoint[i]:setVisible(true)
                                    end
                                end
                            end 
                        end

                    end
                end
            end
            if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
                --英雄装备缺失提示信息
                local equipLackTbl = QuickEquipmentController.getInstance():getEquipLackTbl()
                local curIndex = QuickEquipmentController.getInstance().m_curIndex
                local nowHeroId = self._heroID[i]
                Dprint("nowHeroId ", nowHeroId, i)
                self.ui.m_cellLine:getChildByTag(i):getChildByTag(1):setVisible(true)
                if equipLackTbl[curIndex] and equipLackTbl[curIndex].heroDetail[nowHeroId] and "" ~= equipLackTbl[curIndex].heroDetail[nowHeroId] then
                    local showNum = tonumber(equipLackTbl[curIndex].heroDetail[nowHeroId])
                    local tempNode = self.ui.m_cellLine:getChildByTag(i):getChildByTag(1)
                    if showNum > 0 then
                        tempNode:getChildByTag(3):setString(showNum)
                    else
                        self.ui.m_cellLine:getChildByTag(i):getChildByTag(1):setVisible(false)
                    end
                else
                    local tempNode = self.ui.m_cellLine:getChildByTag(i):getChildByTag(1)
                    tempNode:getChildByTag(3):setString(6)
                end
            end
        end
        self.ui.node_general:setVisible(false)
        self.ui.m_splitLine:setVisible(false)
        self.ui.m_cellLine:setVisible(true)
    elseif info.type == 1 then     -- 分割线
        dump(info, "infoinfoinfoinfoinfo")
        self.ui.m_cellLine:setVisible(false)
        self.ui.m_splitLine:setVisible(true)
        self.ui.node_general:setVisible(false)
        self.ui.m_splitText:setString(info.title)
    elseif info.type == 2 then     -- 领主
        dump(info, "lingzhulingzhulingzhu")
        self.ui.m_cellLine:setVisible(false)
        self.ui.m_splitLine:setVisible(false)
        self.ui.node_general:setVisible(true)

        local m_info = GlobalData:call("shared"):getProperty("playerInfo")
        -- name
        self.ui.txt_generaName:setString(m_info:getProperty("name"))
        --icon
        CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 307, true)
        local pic = CCLoadSprite:createSprite(m_info:call("getBodyPic"))
        if pic then
            local picSize = 180
            self.ui.node_general1:removeAllChildren()
            self.ui.node_general1:addChild(pic)
            pic:setScale((picSize + 20)/pic:getContentSize().width)
            pic:setAnchorPoint(cc.p(0.5, 0))
        end
        --level
        local level = m_info:getProperty("level")
        self.ui.txt_generalLv:setString("Lv"..level)
        if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
            --领主装备缺失提示信息SettingListPlayerId
            local equipLackTbl = QuickEquipmentController.getInstance():getEquipLackTbl()
            local curIndex = QuickEquipmentController.getInstance().m_curIndex
            self.ui.node_generalLack:setVisible(false)
            if equipLackTbl[curIndex] and equipLackTbl[curIndex].generalLackEquipNum and equipLackTbl[curIndex].crystalLackNum then
                local showNum = tonumber(equipLackTbl[curIndex].generalLackEquipNum) + tonumber(equipLackTbl[curIndex].crystalLackNum)
                if showNum > 0 then
                    self.ui.node_generalLack:setVisible(true)
                    self.ui.node_generalLack:getChildByTag(2):setString(showNum)
                end
            end
        end
    end
end

function QuickEquipmentDetailCell_v2:hideFlyArrow()
    if self.m_flyArrow then 
        self.m_flyArrow:stopAllActions()
        self.m_flyArrow:removeFromParent()
        self.m_flyArrow = nil
    end
end

function QuickEquipmentDetailCell_v2:onClickGet_1(  )
    self:onClick(1)
end

function QuickEquipmentDetailCell_v2:onClickGet_2(  )
    self:onClick(2)
end

function QuickEquipmentDetailCell_v2:onClickGet_3(  )
    self:onClick(3)
end

function QuickEquipmentDetailCell_v2:onClickGet_4(  )
    self:onClick(4)
end

function QuickEquipmentDetailCell_v2:onClick( index )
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


function QuickEquipmentDetailCell_v2:onTouchBegan(x, y)
    -- Dprint("QuickEquipmentDetailCell_v2:onTouchBegan. x="..x..'  y='..y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    self._clickCellIndex = 0
    if touchInside(self._clickArea, x, y) then
        if touchInside(self.ui.m_nodeCell_1, x, y) and self.ui.m_nodeCell_1:isVisible() and self.ui.m_cellLine:isVisible() then
            self._clickCellIndex = 1
        elseif touchInside(self.ui.m_nodeCell_2, x, y) and self.ui.m_nodeCell_2:isVisible() and self.ui.m_cellLine:isVisible() then
            self._clickCellIndex = 2
        elseif touchInside(self.ui.m_nodeCell_3, x, y) and self.ui.m_nodeCell_3:isVisible() and self.ui.m_cellLine:isVisible() then
            self._clickCellIndex = 3
        elseif touchInside(self.ui.m_nodeCell_4, x, y) and self.ui.m_nodeCell_4:isVisible() and self.ui.m_cellLine:isVisible() then
            self._clickCellIndex = 4
        elseif touchInside(self.ui.node_generalTouch, x, y) and self.m_info.type == 2 then
            self._clickCellIndex = 5 -- 领主专属
        end
        return true
    end
    return false
end

function QuickEquipmentDetailCell_v2:onTouchMoved(x, y)
    -- Dprint("QuickEquipmentDetailCell_v2:onTouchMoved. x="..x..'  y='..y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function QuickEquipmentDetailCell_v2:onTouchEnded(x, y)
    -- Dprint("QuickEquipmentDetailCell_v2:onTouchEnded ", self.touchMoved)
    if self.touchMoved then
        return 
    end
    
    if self._clickCellIndex > 0 and touchInside(self._clickArea, x, y) then
        Dprint("_clickCellIndex ", self._clickCellIndex)
        self.heroInfo = nil
        self.heroInfo = {}
        if self._clickCellIndex > #self._heroID then
            self.heroInfo["type"] = 0
        else        
            self.heroInfo["type"] = 1
            self.heroInfo["hero"] = HeroManager.getHeroInfoById(self._heroID[self._clickCellIndex])
        end
        local view = Drequire("game.QuickEquipment.QuickEquipmentDetailView"):create(self.heroInfo)
        PopupViewController:addPopupInView(view)
    end
    self._clickCellIndex = 0
end

function QuickEquipmentDetailCell_v2:getheroOfficeTitleByHeroId( heroId )
    -- Dprint("QuickEquipmentDetailCell_v2:getheroOfficeTitleByHeroId ", heroId)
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
-------------------------------------------- QuickEquipmentDetailCell_v2 End --------------------------------------------

return QuickEquipmentDetailCell_v2