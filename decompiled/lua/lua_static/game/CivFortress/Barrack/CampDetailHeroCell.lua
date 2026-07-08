---
--- Created by pengzhou.
--- DateTime: 2018/5/24 下午4:46
---

local CampDetailHeroCell = class("CampDetailHeroCell", function()
    return cc.Layer:create()
end)

function CampDetailHeroCell:create()
    local view = CampDetailHeroCell.new()
    Drequire("game.CivFortress.Barrack.CampDetailHeroCell_ui"):create(view, 0)
    return view
end

function CampDetailHeroCell:setData(heroId , level)
    local headIcon = HeroManager.createHeroHead(heroId, nil, true)
    headIcon:setAnchorPoint(0.5, 0.5)
    CCCommonUtilsForLua:setSpriteMaxSize(headIcon, 80, false)
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_headNode:addChild(headIcon)

    local name  = CCCommonUtilsForLua:getPropByIdGroup("general_base",heroId, "name")
    self.ui.m_nameLabel:setString(getLang(name))
    self.ui.m_lvLabel:setString(level)
end

return CampDetailHeroCell