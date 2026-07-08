-------------------------------------------- HeroGarrisonEnterCell Start --------------------------------------------
local HeroGarrisonEnterCell = class("HeroGarrisonEnterCell", function()
    return cc.Layer:create()
end)

function HeroGarrisonEnterCell:create(idx)
    local ret = HeroGarrisonEnterCell.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonEnterCell_ui"):create(ret)
    return ret
end

function HeroGarrisonEnterCell:refreshCell(info , idx)
    
end

function HeroGarrisonEnterCell:onEnter()
end

function HeroGarrisonEnterCell:onExit()
end

-------------------------------------------- HeroGarrisonEnterCell End --------------------------------------------

return HeroGarrisonEnterCell