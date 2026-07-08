-- 世界杯S4商店控制类 S4ShopController

local superClass = require("game.shop.ShopMallController")
local S4ShopController = class("S4ShopController",superClass)

local _instance = nil
function S4ShopController.getInstance()
    if _instance == nil then
        _instance = S4ShopController.new("126")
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

function S4ShopController:getSellItem(mallId)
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

function S4ShopController:getCurrenceId()
    return "36007954"
end

function S4ShopController:getCurrenceIcon()
    local itemId = self:getCurrenceId()
    self.m_currenceIcon = CCCommonUtilsForLua:call("getIcon", tostring(itemId)) or "item36007954.png"
    return self.m_currenceIcon 
end

function S4ShopController:getCurrenceCount()
    local itemId = self:getCurrenceId()
    local _, info = utils.getItemNameByItemId(itemId)
    return info and info:call("getCNT") or 0
end

function S4ShopController:showItemGetMethodView()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getCurrenceId()))
end

function S4ShopController:getLocalData()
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

return S4ShopController