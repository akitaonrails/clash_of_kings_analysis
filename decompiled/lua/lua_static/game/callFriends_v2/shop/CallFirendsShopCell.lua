local CallFirendsShopCell = class("CallFirendsShopCell", Drequire("game.shop.ShopMallCell"))

function CallFirendsShopCell:create()
    return CallFirendsShopCell.new(nil, "KnightActStore_BuyConfirm")
end

return CallFirendsShopCell