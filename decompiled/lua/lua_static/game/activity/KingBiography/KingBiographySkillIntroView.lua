local KingBiographySkillIntroView =
    class(
    "KingBiographySkillIntroView",
    function()
        return PopupBaseView:call("create")
    end
)
KingBiographySkillIntroView.__index = KingBiographySkillIntroView

function KingBiographySkillIntroView:create(bookType, skillIndex)
    local view = KingBiographySkillIntroView.new()
    Drequire("game.activity.KingBiography.KingBiographySkillIntroView_ui"):create(view, 0)
    if view:initView(bookType, skillIndex) == false then
        return nil
    end
    return view
end

function KingBiographySkillIntroView:initView(bookType, skillIndex)
    -- registerNodeEventHandler(self)
    self:registerTouchFuncs()
    self.bookType = bookType
    self.skillIndex = skillIndex
    self.ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()

    self:refreshView()
    return true
end

function KingBiographySkillIntroView:onCleanup()
end

function KingBiographySkillIntroView:onEnter()
end

function KingBiographySkillIntroView:onExit()
end

function KingBiographySkillIntroView:refreshView()
    --创建scrollView
    local function createScrowView(parent,list)
        -- body
        if next(list) == nil or parent == nil then return end
        local scrollView = cc.ScrollView:create()
        local viewSize = parent:getContentSize()
        viewSize = CCSize(viewSize.width, viewSize.height)
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        parent:addChild(scrollView)  
        local sizeHeight = 0 
        local len = #list
        for index = 1, len do
            local i = len - index + 1
            local label = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(viewSize.width,0))
            label:setColor(list[i].color)
            label:setString(list[i].text)
            label:setAnchorPoint(0, 0)
            label:setPosition(0,sizeHeight)
            sizeHeight = sizeHeight + label:getContentSize().height + 8
            scrollView:addChild(label)
        end
        scrollView:setContentSize(CCSize(viewSize.width,sizeHeight))
        scrollView:setContentOffset(cc.p(0, viewSize.height - sizeHeight))
    end
   

    local detail = self.ctl:getSkillDetail(self.bookType, self.skillIndex)
    self:refreshSkill(1)

    local list = {}

    local title1 = {
        text = getLang("10010062"),
        color = cc.c3b(182, 158, 119)
    }
    table.insert(list, title1)

    -- local nowEffectTbl = detail.data.config and detail.data.config.effect or {}
    -- nowEffectTbl = self.ctl:changeEffectToEffectGroup(nowEffectTbl)
    -- for k, v in pairs(nowEffectTbl) do
    --     local info = self.ctl:getDialogByEffId(k, v)
    --     table.insert(list, info)
    -- end
    local effectStr = self.ctl:getSkillEffDialog(self.bookType, self.skillIndex)
    local effectStrList = effectStr:split("\n")
    for k, v in ipairs(effectStrList) do
        table.insert(
            list,
            {
                text = v,
                color = cc.c3b(18, 195, 38)
            }
        )
    end

    if detail.data.next_config then
        local title2 = {
            text = getLang("10010064"),
            color = cc.c3b(182, 158, 119)
        }
        table.insert(list, title2)

        -- local nextEffectTbl = detail.data.next_config and detail.data.next_config.effect or {}
        -- nextEffectTbl = self.ctl:changeEffectToEffectGroup(nextEffectTbl)
        -- for k, v in pairs(nextEffectTbl) do
        --     local info = self.ctl:getDialogByEffId(k, v, true)
        --     table.insert(list, info)
        -- end
        local nextLv = detail.data.next_config.level
        local effectStr = self.ctl:getSkillEffDialog(self.bookType, self.skillIndex, nextLv)
        local effectStrList = effectStr:split("\n")
        for k, v in ipairs(effectStrList) do
            table.insert(
                list,
                {
                    text = v,
                    color = cc.c3b(0xa0, 0xa0, 0xa0)
                }
            )
        end

        if detail.data.next_config.requireLevel and #detail.data.next_config.requireLevel > 0 then
            local list2 = {}

            local title3 = {
                text = getLang("10010045"),
                color = cc.c3b(182, 158, 119)
            }
            if detail.data.config then
                title3.text = getLang("10010046")
            end
            table.insert(list2, title3)

            local reqCardStr = detail.data.next_config.requireLevel
            local arr = reqCardStr:split(";")
            for k, v in ipairs(arr) do
                local cardIndex = tonumber(k)
                local needLv = tonumber(v) or 0

                if needLv > 0 then
                    local card = self.ctl:getCardDetail(self.bookType, cardIndex)
                    if card then
                        local str
                        if self.ctl:checkLevelOptiOpen() then
                            str = getLang("10010044", atoi(card.data.order), needLv)
                        else
                            str = getLang("10010044", cardIndex, needLv)
                        end

                        local curLv = card.data.config and card.data.config.level or 0

                        local info = {
                            text = str .. " (" .. curLv .. "/" .. needLv .. ")",
                            color = cc.c3b(18, 195, 38)
                        }
                        if tonumber(curLv) < tonumber(needLv) then
                            info.color = cc.c3b(213, 43, 43)
                        end

                        table.insert(list2, info)
                    end
                end
            end
            createScrowView(self.ui.m_skillUpgradeNode,list2)
            --self.ui:setTableViewDataSource("m_skillUpgradeLabel", list2)
        end
    end
    createScrowView(self.ui.m_skillInfoNode,list)
    --self.ui:setTableViewDataSource("m_skillInfoTableView", list)
end

function KingBiographySkillIntroView:refreshSkill(i)
    local ColorsBG = {
        [1] = "BG_jinengkuang_bai.png",
        [2] = "BG_jinengkuang_lv.png",
        [3] = "BG_jinengkuang_lan.png",
        [4] = "BG_jinengkuang_zi.png",
        [5] = "BG_jinengkuang_cheng.png",
        [6] = "BG_jinengkuang_jin.png"
    }

    local detail = self.ctl:getSkillDetail(self.bookType, self.skillIndex)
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

function KingBiographySkillIntroView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function KingBiographySkillIntroView:onTouchBegan(x, y)
    self.touchToRemove = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchToRemove = 1
    end
    return true
end

function KingBiographySkillIntroView:onTouchMoved(x, y)
end

function KingBiographySkillIntroView:onTouchEnded(x, y)
    if self.touchToRemove == 1 and touchInside(self.ui.m_sprBg, x, y) == false then
        PopupViewController:call("removePopupView", self)
    end
end

function KingBiographySkillIntroView:addSkillAniByColor(node, color)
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

return KingBiographySkillIntroView
