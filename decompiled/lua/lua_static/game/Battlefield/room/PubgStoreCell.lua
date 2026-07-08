local PubgStoreCell = class("PubgStoreCell", Drequire("game.shop.ShopMallCell"))

function PubgStoreCell:create(_, info)
    return PubgStoreCell.new(nil, info.notifyKey)
end

return PubgStoreCell