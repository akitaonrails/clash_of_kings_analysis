local superClass = require("game.shop.ShopMallCell")
local MasterArcherShopCell = class("MasterArcherShopCell", superClass)

function MasterArcherShopCell:create()
    local r = MasterArcherShopCell.new("game.activity.FestivalStore.FestivalStoreCell_ui", "FestivalStore_BuyConfirm")
    r.refreshCell = self.refreshCell
    return r
end

function MasterArcherShopCell:refreshCell( info , idx )
    superClass.refreshCell(self, info , idx)

    local createDataItemType = 0
    local shopData = info
    local itemId = shopData:getBuyItemId()
    createDataItemType = shopData:getItemType()

    local tstr = info.m_info.itemNum and tonumber(info.m_info.itemNum) > 1 and info.m_info.itemNum or ""

    if createDataItemType == 1 then
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "name")
        self.ui.m_nameLabel:setString(tstr .. getLang(name))
    else
        local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if toolInfo then
            local name = toolInfo:call("getName")
            self.ui.m_nameLabel:setString(tstr .. name)
        end
    end
end

return MasterArcherShopCell