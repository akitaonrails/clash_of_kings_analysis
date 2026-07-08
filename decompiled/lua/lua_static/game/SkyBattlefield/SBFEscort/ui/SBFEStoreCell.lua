-- @Author: yanwei
-- @Date:   2019-12-05 15:41:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2019-12-05 15:57:11
local SBFEStoreCell = class("SBFEStoreCell", Drequire("game.shop.ShopMallCell"))

function SBFEStoreCell:create()
    return SBFEStoreCell.new(nil, "CommercialStore_BuyConfirm")
end

return SBFEStoreCell