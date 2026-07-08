--[[ 
	新战报-英雄界面
	2019.10.29	Awen
 ]]
local MailBattleReport2HeroView = class("MailBattleReport2HeroView", function() return PopupBaseView:create() end)
local MailManager = require("game.Mail.MailManager").getInstance()

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}
function MailBattleReport2HeroView.create(data)
    local view = MailBattleReport2HeroView.new()
    Drequire("game.Mail.MailBattleReport2HeroView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView(data) then
        return view
    end
end
 
function MailBattleReport2HeroView:initView(data)
    if data and data.id then
        CCLoadSprite:call("doResourceByCommonIndex", 3, true)
        CCLoadSprite:call("doResourceByCommonIndex", 4, true)
        CCLoadSprite:call("doResourceByCommonIndex", 5, true)
        CCLoadSprite:call("doResourceByCommonIndex", 105, true)

        CCLoadSprite:call("loadDynamicResourceByName", "goods")
        CCLoadSprite:call("loadDynamicResourceByName", "equipment")
        CCLoadSprite:call("loadDynamicResourceByName", "newHero")
        CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
        CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
        CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
        CCLoadSprite:call("loadDynamicResourceByName", "science")
        CCLoadSprite:call("doResourceByCommonIndex", 209, true)
        CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")

        -- 英雄
        local _heroList = HeroManager:getHeroInfo()
        if _heroList then
            local _heroInfo = _heroList[data.id]
            if _heroInfo then
                self.ui.m_labelName:setString(getLang(_heroInfo.name))
                -- 背景
                local _heroType = HeroManager.getHeroType(data.id)
                local _frame = CCLoadSprite:call("getSF", HERO_BG[atoi(_heroType) + 1])
                if _frame then
                    self.ui.m_heroBg:setSpriteFrame(_frame)
                end
                
                -- 头像
                local _headStr = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",data.id,"pic")
                local _head
                if data.marchSkinId and data.marchSkinId ~= "" then
                    _head = CCLoadSprite:createSprite(string.format("%s_%s.png", _headStr, data.marchSkinId))
                else
                    _head = CCLoadSprite:createSprite(string.format("%s.png", _headStr))
                end
                _head:setScale(1.2)
                self.ui.m_nodeHead:addChild(_head)

                -- 点数
                local _curStar = atoi(data.star)
                local HeroBuffManager = require('game.hero.NewUI_v2.HeroBuffManager')
                local score = HeroBuffManager:getScore(_heroInfo.level, _curStar)
                self.ui.m_labelScore:setString(score)

                -- 等级
                if data.level then
                    self.ui.m_labelLevel:setString("Lv." .. data.level)
                end

                -- 星级
                if _curStar > 0 then
                    local _max = _heroInfo:getMaxStar()
                    for i = 1, _max do
                        local iconStar = i <= _curStar and 'icon_xingxing01.png' or 'icon_xingxing02.png'
                        local frame = CCLoadSprite:call('getSF', iconStar)
                        if frame then
                            local spr = CCLoadSprite:createSprite(iconStar)
                            if spr then
                                spr:setPosition(cc.p(0, -(i-1) * 20))
                                spr:setScale(0.4)
                                self.ui.m_nodeStar:addChild(spr)
                            end
                        end
                    end
                end

                -- 专有技能
                self.v_baseData = _heroInfo:getAllBaseSkillInfo()
            end
        end

        -- 装备
        for i,v in ipairs(data.equipList or {}) do
            self:setItem(self.ui['m_nodeIcon' .. i], self.ui["m_labelLv" .. i], v, 74)
        end
        
        -- 技能
        local _skillList = {}
        if data.id then
            local _skillObtain = {}
            for i,v in ipairs(data.skillList or {}) do
                _skillObtain[v.skillId] = true
            end

            local _skillTemp = {}
            local _xmlData = CCCommonUtilsForLua:getGroupByKey("general_skill")
            for k,v in pairs(_xmlData or {}) do
                local _type = atoi(v.type)
                if data.id == v.general and _type ~= 0 and _type ~= 2 then
                    local _obtain = _skillObtain[v.id] and 1 or 0
                    _skillTemp[v.id] = {skillId = v.id, obtain = _obtain}
                end
            end

            for skillId, skillData in pairs(_skillTemp) do
                local tmp = _xmlData[skillId]
                if tmp.replace then
                    for i, key in pairs(string.split(tmp.replace, ";") or {}) do
                        if _skillTemp[key] then
                            if _skillTemp[key].obtain == 1 then
                                -- 如果高级技能存在，且已经学会,丢弃自己
                                _skillTemp[skillId] = nil
                                break
                            else
                                -- 如果高级技能没学会，则丢弃高级技能
                                _skillTemp[key] = nil
                            end
                        end
                    end
                end
            end

            for k,v in pairs(_skillTemp or {}) do
                table.insert(_skillList, v)
            end

            table.sort(_skillList, function(a, b)
                local hasA = false
                local hasB = false
                for _,v in pairs(self.v_baseData) do
                    if v.id == a.skillId then
                        hasA = true
                    end
                    if v.id == b.skillId then
                        hasB = true
                    end
                end
                if hasA and hasB then
                    return a.skillId < b.skillId
                end

                return a.obtain > b.obtain
            end)
        end

        if table.isNilOrEmpty(_skillList) then
            self.ui.m_nodeSkill:setVisible(false)
        else
            self.ui:setTableViewDataSource("m_tableView", _skillList)
        end

        return true
    end
end

function MailBattleReport2HeroView:setItem(node, label, data, size)
    node:removeAllChildren()
    if data and data.itemId then
        local _info = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(data.itemId))
        if _info then
            -- 背景颜色图
            local _itemColorName = CCCommonUtilsForLua:call("getToolBgByColor", _info:call("getColor"))
            local _itemColor = CCLoadSprite:createSprite(_itemColorName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _itemColor, size)
            node:addChild(_itemColor)

            -- 图标
            local _itemIconName = CCCommonUtilsForLua:call("getIcon", data.itemId)
            local _itemIcon = CCLoadSprite:createSprite(_itemIconName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _itemIcon, size)
            node:addChild(_itemIcon)

            -- 等级
            label:setString("Lv." .. _info:call("getLevel"))

            if data.strength_level and atoi(data.strength_level) > 0 then
                local _iconName = string.format("equipment_strength_%s.png", data.strength_level)
                local _icon = CCLoadSprite:createSprite(_iconName)
                _icon:setPosition(cc.p(20, 30))
                node:addChild(_icon)
            end
        end
    end
end

-- 点击关闭
function MailBattleReport2HeroView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function MailBattleReport2HeroView:onTouchBegan(x, y)
    if touchInside(self.ui.m_bg, x, y) then
        return false
    end
    return true
end

function MailBattleReport2HeroView:onTouchMoved(x, y)
end

function MailBattleReport2HeroView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return MailBattleReport2HeroView
