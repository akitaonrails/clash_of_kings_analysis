local KingReturnLoginActivityFestStoreCell = class("KingReturnLoginActivityFestStoreCell", Drequire("game.shop.ShopMallCell"))

function KingReturnLoginActivityFestStoreCell:create()
    return KingReturnLoginActivityFestStoreCell.new("game.activity.FestivalStore.FestivalStoreCell_ui", "FestivalStore_BuyConfirm")
end

return KingReturnLoginActivityFestStoreCell