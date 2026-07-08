--[[
    EquipmentSmeltShopController
    装备熔炼商城Controller
]]

local superClass = require("game.shop.ShopMallController")
local EquipmentSmeltShopController = class("EquipmentSmeltShopController",superClass)

local _instance = nil
function EquipmentSmeltShopController.getInstance()
    if _instance == nil then
        _instance = EquipmentSmeltShopController.new("118")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

local mallDataCmdInfo = class("mallDataCmdInfo", LuaCommandBase)
function mallDataCmdInfo.create(mallId, callBack)
    local ret = mallDataCmdInfo.new()
    ret:initWithName("mall.data")
    ret:putParam("mallId", CCString:create(mallId))

    ret._callBack = callBack
    return ret
end

function mallDataCmdInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function EquipmentSmeltShopController:getSellItem(mallId)
    mallId = mallId or self.m_mallId

    self.m_mallId = tostring(mallId)
    self.m_SellItemInfoMap = {}
    self.m_AllSellItemInfo = {}
    
    local function callBack(data)
        self.m_SellItemInfoMap = {}
        self.m_AllSellItemInfo = {}
        self:retGetSellItems(data)
    end
    local cmd = mallDataCmdInfo.create(self.m_mallId, callBack)
    cmd:send()
end

function EquipmentSmeltShopController:getCurrenceId()
    if self.m_currenceId then
        return self.m_currenceId
    end

    local infoData = self:getLastInfoRespData()
    self.m_currenceId = infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36005788"
    return self.m_currenceId
end

function EquipmentSmeltShopController:getCurrenceIcon()
    if self.m_currenceIcon then
        return self.m_currenceIcon
    end

    local itemId = self:getCurrenceId()
    self.m_currenceIcon = CCCommonUtilsForLua:call("getIcon", tostring(itemId)) or "craft_shop_coin.png"
    return self.m_currenceIcon 
end

function EquipmentSmeltShopController:getCurrenceCount()
    local itemId = self:getCurrenceId()
    local _, info = utils.getItemNameByItemId(itemId)
    return info and info:call("getCNT") or 0
end

function EquipmentSmeltShopController:showItemGetMethodView()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getCurrenceId()))
end

function EquipmentSmeltShopController:getLocalData()
    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("discount_mall")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.item_id] = v
        end
        self.m_itemInBasin = t
    end

    return t
end

return EquipmentSmeltShopController