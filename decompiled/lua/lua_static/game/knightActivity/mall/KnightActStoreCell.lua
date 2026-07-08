local KnightActStoreCell = class("KnightActStoreCell", Drequire("game.shop.ShopMallCell"))

function KnightActStoreCell:create()
    return KnightActStoreCell.new(nil, "KnightActStore_BuyConfirm")
end

return KnightActStoreCell