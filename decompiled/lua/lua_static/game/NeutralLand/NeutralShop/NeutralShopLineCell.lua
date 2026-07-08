-------------------------------------------- NeutralShopLineCell Start --------------------------------------------
local NeutralShopLineCell = class("NeutralShopLineCell", function()
    return cc.Layer:create()
end)

function NeutralShopLineCell:create(idx)
    local ret = NeutralShopLineCell.new()
    Drequire("game.NeutralLand.NeutralShop.NeutralShopLineCell_ui"):create(ret)
    return ret
end

function NeutralShopLineCell:refreshCell(info , idx)
end

function NeutralShopLineCell:onEnter()
end

function NeutralShopLineCell:onExit()
end

-------------------------------------------- NeutralShopLineCell End --------------------------------------------

return NeutralShopLineCell