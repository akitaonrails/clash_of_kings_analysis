---
--- Created by pengzhou.
--- DateTime: 2018/5/8 上午10:26
---

local PveHeroSelectCell_2 = class("PveHeroSelectCell_2", function()
    return cc.Layer:create()
end)

function PveHeroSelectCell_2:create(idx)
    local view = PveHeroSelectCell_2.new()
    Drequire("game.Training.PveHeroSelectCell_2_ui"):create(view, 0)
    return view
end

function PveHeroSelectCell_2:refreshCell(info , idx)

    local heroId    = info.id
    local process   = info.process

    if heroId ~= -1 then
        local name  = CCCommonUtilsForLua:getPropByIdGroup("general_base",heroId, "name")
        local picName = CCCommonUtilsForLua:getPropByIdGroup("general_base",heroId, "pic")..".png"

        --Dprint("@@ refreshCell", heroId)

        local headIcon = CCLoadSprite:call("createSprite", picName)
        headIcon:setScale(0.7)
        headIcon:setAnchorPoint(cc.p(0.5, 0.5))
        self.ui.m_headNode:removeAllChildren()
        self.ui.m_headNode:addChild(headIcon)

        self.ui.m_proLabel:setString(getLang(name))

        local HeroManager = require("game.hero.HeroManager")
        local heroInfo = HeroManager.getHeroInfoById(heroId)
        local level = string.format("Lv.%d",heroInfo.level)
        self.ui.m_desLabel:setString(level)

        self.ui.m_proNode:setVisible(true)
    else
        self.ui.m_proNode:setVisible(false)
        self.ui.m_headNode:removeAllChildren()

        if idx == 5 then
            local icon_lock = "img_lock.png"
            local spr_lock = CCLoadSprite:call("createSprite", icon_lock)
            self.ui.m_headNode:removeAllChildren()
            self.ui.m_headNode:addChild(spr_lock)
        end
    end

    if process then
        self.ui.m_proSprite:setScaleX(process)
        self.ui.m_proLabel:setString(string.format("%.2f%%", process * 100))
    end



end

return PveHeroSelectCell_2