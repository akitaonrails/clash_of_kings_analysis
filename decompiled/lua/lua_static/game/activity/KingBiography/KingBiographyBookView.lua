local KingBiographyBookView =
    class(
    "KingBiographyBookView",
    function()
        return PopupBaseView:call("create")
    end
)
KingBiographyBookView.__index = KingBiographyBookView

function KingBiographyBookView:create(bookType)
    local view = KingBiographyBookView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face")
    CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face1")
	CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face2")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    Drequire("game.activity.KingBiography.KingBiographyBookView_ui"):create(view, 0)
    if view:initView(bookType) == false then
        return nil
    end
    return view
end

function KingBiographyBookView:initView(bookType)
    if not require("game.activity.KingBiography.KingBiographyController").isOpen() then
        return false
    end
    -- registerNodeEventHandler(self)
    self.bookType = bookType
    self.ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
    Dprint("@@@bookType = ",bookType)

    self.m_isPageOpen = CCCommonUtilsForLua:isFunOpenByKey("kingdom_biography_page")
    self.ui.m_menuList:setVisible(false)
    self.ui.m_btnGo:setVisible(false)
    if self.m_isPageOpen then
        self:initMenuTabView()
    end
    self:refreshView()
    return true
end

function KingBiographyBookView:upgradeCardBack(dict)
    local tbl = dictToLuaTable(dict)
    if tbl and tonumber(tbl.bookType) == tonumber(self.bookType) then
        self:refreshAllSkill()
    end
end

function KingBiographyBookView:refreshPower()
    if self.ctl:checkBiographyPowerOpen() then
        self.ctl:addAndUpdatePower(self.ui.m_nodePower,self.ctl:getBookPower(self.bookType))
    end
end

function KingBiographyBookView:onCleanup()
end

function KingBiographyBookView:onEnter()
    registerScriptObserver(self, self.onClickMenuTabBtn, "KingBiographyBookTabCell:onTabClicked")
    registerScriptObserver(self, self.upgradeCardBack, "KingBiography:upgradeCard")
    registerScriptObserver(self, self.refreshPower, "KingBiography:upgradeCardRefreshPower")
    self:call("showCloseBtn", true)
end

function KingBiographyBookView:onExit()
    LuaScriptGuideController:getInstance():rmUI("kingdom_biography_first_card")
    unregisterScriptObserver(self, "KingBiographyBookTabCell:onTabClicked")
    unregisterScriptObserver(self, "KingBiography:upgradeCard")
    unregisterScriptObserver(self, "KingBiography:upgradeCardRefreshPower")
    self:call("showCloseBtn", false)
end

function KingBiographyBookView:initMenuTabView()
    self.m_bookGroup = self.ctl:getBookGroup(self.bookType)
    self.ui.m_menuList:setVisible(self.m_bookGroup and #self.m_bookGroup > 1)
    local data = {}
    for index, value in ipairs(self.m_bookGroup) do
        table.insert(data, {
            bookData = value,
            parent = self.ui.m_menuTableView,
        })
    end
    self.ui:setTableViewDataSource("m_menuTableView", data)
    self.ui.m_menuTableView:setVisible(false)
end

function KingBiographyBookView:refreshView()
    local detail = self.ctl:getBookDetail(self.bookType)
    self.detail = detail
    if not detail then
        return
    end

    local name = detail.xml and detail.xml.name or ""
    local desc = detail.xml and detail.xml.desc or ""
    self:setTitleName(getLang(name))
    self:refreshPower()
    self.ui.m_labelTitle:setString(getLang(name))
    self.ui.m_bookDescLabel:setString(getLang(desc))
    if self.m_isPageOpen then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_menuBtn, detail.xml and getLang(detail.xml.page_name) or "")
        local data = self.detail.data
        self.ui.m_btnGo:setVisible(data.page_gotype and data.page_go)
    end

    self:refreshAllSkill()

    if self.ctl:checkLevelOptiOpen() then
        if not table.isNilOrEmpty(detail.data.cards) then
            table.sort(detail.data.cards, function(a,b)
                if a.order ~= b.order then
                    return atoi(a.order) < atoi(b.order)
                else
                    return atoi(a.index) < atoi(b.index)
                end
            end)
        end
    else
        if not table.isNilOrEmpty(detail.data.cards) then
            table.sort(detail.data.cards, function(a,b)
                local detail1 = self.ctl:getCardDetail(self.bookType, a.index)
                local detail2 = self.ctl:getCardDetail(self.bookType, b.index)
                if not detail1 or not detail2 then
                    return false
                end
                if detail1.xml.order ~= detail2.xml.order then
                    return atoi(detail1.xml.order) < atoi(detail2.xml.order)
                else
                    return atoi(detail1.xml.index) < atoi(detail2.xml.index)
                end
            end)
        end
    end

    local list = {}
    local line = {
        type = 1,
        cards = {}
    }
    for k, v in ipairs(detail.data.cards or {}) do
        local cardIndex = v.index
        -- local cardDetail = self.ctl:getCardDetail(self.bookType, cardIndex)
        table.insert(
            line.cards,
            {
                bookType = self.bookType,
                cardIndex = cardIndex
            }
        )
        if line.type == 1 then
            if #line.cards >= 3 then
                table.insert(list, line)
                line = {
                    type = 2,
                    cards = {}
                }
            end
        else
            if #line.cards >= 2 then
                table.insert(list, line)
                line = {
                    type = 1,
                    cards = {}
                }
            end
        end
    end
    if #line.cards > 0 then
        table.insert(list, line)
    end

    LuaScriptGuideController:getInstance():rmUI("kingdom_biography_first_card")
    self.ui:setTableViewDataSource("m_listTableView", list)
end

function KingBiographyBookView:refreshAllSkill()
    local detail = self.ctl:getBookDetail(self.bookType)
    self.detail = detail
    if not detail then
        return
    end
    for i = 1, 3 do
        self.ui["m_skillNode" .. i]:setVisible(false)
    end
    if not table_is_empty(detail.xml.skills or {}) and detail.data.skills then
        for i = 1, 3 do
            if detail.data.skills and detail.data.skills[i] then
                self.ui["m_skillNode" .. i]:setVisible(true)
                self:refreshSkill(detail.data.skills[i].index, i)
            end
        end
        if not detail.data.skills[2] and not detail.data.skills[3] then
            self.ui["m_skillNode" .. 1]:setPosition(self.ui["m_skillNode" .. 2]:getPosition())
        else
            self.ui["m_skillNode1"]:setPositionX(150)
        end
    end
end

function KingBiographyBookView:refreshSkill(skillIndex, i)
    local ColorsBG = {
        [1] = "BG_jinengkuang_bai.png",
        [2] = "BG_jinengkuang_lv.png",
        [3] = "BG_jinengkuang_lan.png",
        [4] = "BG_jinengkuang_zi.png",
        [5] = "BG_jinengkuang_cheng.png",
        [6] = "BG_jinengkuang_jin.png"
    }

    local detail = self.ctl:getSkillDetail(self.bookType, skillIndex)
    if not detail then
        return
    end

    local color = tonumber(detail.xml and detail.xml.color or 0) + 1
    local sf = CCLoadSprite:call("getSF", "Common666_jineng_BG0.png")-- ColorsBG[color]
    if sf then
        self.ui["m_skillBgSp" .. i]:setSpriteFrame(sf)
    end
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui["m_skillBgSp" .. i], 94, true)
    local lv = detail.data and detail.data.config and detail.data.config.level or 0
    local name = detail.xml and detail.xml.name or ""
    local icon = detail.xml and detail.xml.pic or ""

    self.ui["m_skillLvLabel" .. i]:setString("Lv." .. lv)
    self.ui["m_skillNameLabel" .. i]:setString(getLang(name))

    local sp = CCLoadSprite:call("createSprite", icon .. ".png")
    if sp then
        self.ui["m_skillIconNode" .. i]:removeAllChildren()
        self.ui["m_skillIconNode" .. i]:addChild(sp)
    end

    if tonumber(lv) == 0 then
        CCCommonUtilsForLua:setSpriteGray(self.ui["m_skillBgSp" .. i], true)
        CCCommonUtilsForLua:setSpriteGray(sp, true)
    else
        self:addSkillAniByColor(self.ui["m_skillBgAniNode" .. i], color)
        CCCommonUtilsForLua:setSpriteGray(self.ui["m_skillBgSp" .. i], false)
        CCCommonUtilsForLua:setSpriteGray(sp, false)
    end
end

function KingBiographyBookView:onClickSkill1()
    self:onClickSkillIndex(1)
end

function KingBiographyBookView:onClickSkill2()
    self:onClickSkillIndex(2)
end

function KingBiographyBookView:onClickSkill3()
    self:onClickSkillIndex(3)
end

function KingBiographyBookView:onClickSkillIndex(index)
    if not self.detail or not self.detail.data.skills[index] then
        return
    end
    local skillIndex = self.detail.data.skills[index].index
    local view = Drequire("game.activity.KingBiography.KingBiographySkillIntroView"):create(self.bookType, skillIndex)
    PopupViewController:addPopupView(view)
end

function KingBiographyBookView:onClickBtnInfo()
    local content,tbl = self:getPropertyContent()
    local view = Drequire("game.activity.KingBiography.KingBiographyAllInfoView"):create(tbl)
    PopupViewController:addPopupView(view)
end

function KingBiographyBookView:onClickMenuBtn()
    if self.m_bookGroup then
        local visible = self.ui.m_menuTableView:isVisible()
        self.ui.m_menuTableView:setVisible(not visible)
    end
end

function KingBiographyBookView:onClickMenuTabBtn(params)
    self.ui.m_menuTableView:setVisible(false)
    self.bookType = params:getCString()
    self:refreshView()
end

function KingBiographyBookView:onClickBtnGo()
    local data = self.detail.data
    if data.page_gotype and data.page_go then
        self:call("closeSelf")
        CCCommonUtilsForLua.jumpToTarget(data.page_gotype, data.page_go)
    end
end

function KingBiographyBookView:getPropertyContent()
    local detail = self.ctl:getBookDetail(self.bookType)
    local nowTbl = detail.data.card_effect_now
    local totalTbl = detail.data.card_effect_all

    nowTbl = self.ctl:changeEffectToEffectGroup(nowTbl) or {}
    totalTbl = self.ctl:changeEffectToEffectGroup(totalTbl) or {}

    local skillTbl = {}
    local maxSkillEffects = detail.xml.maxSkillEffects
    local effectConfigList = self.ctl.effectConfigList
    for index, value in ipairs(detail.data.skills) do
        local effect = value.config and value.config.effect or nil
        local tempTbl = effect and self.ctl:changeEffectToEffectGroup(effect) or {}
        for key, effectVal in pairs(maxSkillEffects[index] or {}) do
            if effectConfigList[key] then
                if not totalTbl[key] then
                    totalTbl[key] = effectVal
                else
                    totalTbl[key] = totalTbl[key] + effectVal
                end

                if not nowTbl[key] then
                    nowTbl[key] = tempTbl[key] or 0
                else
                    nowTbl[key] = nowTbl[key] + (tempTbl[key] or 0)
                end
            end
        end
    end

    local keys = {}
    local contentTbl = {}
    for k, v in pairs(totalTbl) do
        table.insert(keys, k)
    end
    table.sort(keys)
    local content = ""
    for k, v in ipairs(keys) do
        local effData = self.ctl:getDialogByEffId(v, nowTbl[v] or 0)
        local str = effData.text
        local effectMax = totalTbl[v] or 0
        local maxStr = " (max: " .. effectMax .. ")"
        if effData.type == 1 then
            maxStr = " (max: " .. effectMax .. "%)"
        end
        str = str.. maxStr 
        content = content .. str .. "\n"
        table.insert(contentTbl, {text = str})
    end

    if content == "" then
        -- content = getLang("10010032")
        content = " "
    end

    return content,contentTbl
end

function KingBiographyBookView:addSkillAniByColor(node, color)
    local ColorAnis = {
        "king_biography_skill_light_white",
        "king_biography_skill_light_green",
        "king_biography_skill_light_blue",
        "king_biography_skill_light_purple",
        "king_biography_skill_light_orange",
        "king_biography_skill_light_golden"
    }
    node:removeAllChildren()
    local aniObj = Drequire("game.avatar.AvatarFaceShowView").new(ColorAnis[color])
    node:addChild(aniObj)
end

return KingBiographyBookView
