-- 巨龙s8商店控制类 DragonBattleS8ShopController

local superClass = require("game.shop.ShopMallController")
local DragonBattleS8ShopController = class("DragonBattleS8ShopController",superClass)

local _instance = nil
function DragonBattleS8ShopController.getInstance()
    if _instance == nil then
        _instance = DragonBattleS8ShopController.new("119")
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

function DragonBattleS8ShopController:getSellItem(mallId)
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

function DragonBattleS8ShopController:getCurrenceId(tab)
    self.m_currenceId = self:getS9CurrenceId()
    return self.m_currenceId[tab]
end

function DragonBattleS8ShopController:getCurrenceIcon(tab)
    local itemId = self:getCurrenceId(tab)
    self.m_currenceIcon = CCCommonUtilsForLua:call("getIcon", tostring(itemId)) or "DBSE_icon_goods.png"
    return self.m_currenceIcon 
end

function DragonBattleS8ShopController:getCurrenceCount(tab)
    local itemId = self:getCurrenceId(tab)
    local _, info = utils.getItemNameByItemId(itemId)
    return info and info:call("getCNT") or 0
end

function DragonBattleS8ShopController:showItemGetMethodView(tab)
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getCurrenceId(tab)))
end

function DragonBattleS8ShopController:getLocalData()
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

function DragonBattleS8ShopController:getS9CurrenceId()
    local curenceTbl = {"36009413", "36009414"}
    local k19 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k19")
    if not string.isNilOrEmpty(k19) then
        curenceTbl = string.split(k19, ";")
    end
    return curenceTbl
end

return DragonBattleS8ShopController