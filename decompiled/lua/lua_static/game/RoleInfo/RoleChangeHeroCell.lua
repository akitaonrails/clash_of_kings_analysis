--[[
    RoleChangeHeroCell
    领主详情-军事能力-元素-英雄
]]

local RoleChangeHeroCell = class("RoleChangeHeroCell", cc.TableViewCell)
local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}

function RoleChangeHeroCell:create(heroId, idx, parent_view)
    local view = RoleChangeHeroCell.new()
    Drequire("game.RoleInfo.RoleChangeHeroCell_ui"):create(view)
    if view:initView(heroId, idx, parent_view) then
        return view
    end
    return false
end

function RoleChangeHeroCell:ctor()

end

function RoleChangeHeroCell:initView(heroInfo, idx, parent_view)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")

    self.m_parent_view = parent_view

    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            return self:onTouchEnded(x, y)
        end
    end

    self.ui.m_layer:registerScriptTouchHandler(onTouch)
    self.ui.m_layer:setTouchEnabled(true)
    self.ui.m_layer:setSwallowsTouches(false)

    self:setData(heroInfo, idx)
    return true
end

function RoleChangeHeroCell:onTouchBegan( x,y )
    self.startTouchPt = cc.p(x, y)
    return isTouchInside(self.m_parent_view.ui.m_listNode, x, y) and isTouchInside(self.ui.m_layer, x, y)
end

function RoleChangeHeroCell:onTouchEnded( x, y )
    if not isTouchInside(self.m_parent_view.ui.m_listNode, x, y) or not isTouchInside(self.ui.m_layer, x, y) then
        return
    end

    local dis = 10
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dis = 20
    end

    if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
        return
    end

    self:onClickHero()
end

function RoleChangeHeroCell:setData(heroInfo, idx)
    self.m_data = heroInfo
    self.m_idx  = idx

    self:unselectHero()
    -- local heroInfo = HeroManager.getHeroInfoById(self.m_data)
    if (self.m_data) then
        local picName = self.m_data.pic

        --【Awen】英雄换装
        if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(self.m_data.id), "heroId")
            require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)

            local status = 0
            if (dict:objectForKey("isEquip")) then
                status = dict:valueForKey("isEquip"):intValue()
            end
            if(status == 1 and dict:objectForKey("skinId")) then
                picName = picName..dict:valueForKey("skinId"):getCString()
            end
        end

        picName = picName..".png"
        if (CCLoadSprite:call("getSF", picName) == nil) then
            picName = "hero_head_1.png"
        end

        self.ui.m_picNode:removeAllChildren()
        local face = CCLoadSprite:call("createSprite", picName)
        face:setScale(0.6)
        self.ui.m_picNode:addChild(face)
        self.ui.m_name:setString(getLang(self.m_data.name))
        self.ui.m_lvLabel:setString("Lv."..self.m_data.level)

        local curStar = self.m_data.star
        for i = 1, curStar do
            local iconStar = 'icon_xingxing01.png'

            local frame = CCLoadSprite:call('getSF', iconStar)
            if frame then
                local spr = CCLoadSprite:createSprite(iconStar)
                if spr then
                    spr:setPosition(cc.p((i-1) * 18, 0))
                    spr:setScale(0.35)
                    self.ui.m_nodeStarBuff:addChild(spr)
                end
            end
        end

        --英雄背景
        local heroType = self.m_data.type
        local frame = CCLoadSprite:call("getSF", HERO_BG[atoi(heroType) + 1])
        if frame then
            self.ui.m_cellBg:setSpriteFrame(frame)
        end
    else
        self.ui.m_picNode:removeAllChildren()
        self.ui.m_name:setString("")
        self.ui.m_cellBg:setSpriteFrame(CCLoadSprite:call("loadResource", "hero_bg_1.png"))
    end
end

function RoleChangeHeroCell:onEnter()

end

function RoleChangeHeroCell:onExit()

end


function RoleChangeHeroCell:onClickHero()
    if self.m_parent_view then
        self.ui.m_maskSprite:setVisible(true)
        self.m_parent_view:onClickHeroCell(self, self.m_data.id)
    end
end

function RoleChangeHeroCell:unselectHero()
    self.ui.m_maskSprite:setVisible(false)
end

return RoleChangeHeroCell
