local superClass = require("game.shop.ShopMallController")
local SingleFestival2019ShopMgr = class("SingleFestival2019ShopMgr",superClass)
--[[
]]

local _instance = nil
function SingleFestival2019ShopMgr.getInstance()
    if _instance == nil then
      --dump("SingleFestival2019ShopMgr create one")
        _instance = SingleFestival2019ShopMgr.new("105")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

local mallDataCmdInfo = class("mallDataCmdInfo", LuaCommandBase)
function mallDataCmdInfo.create(mallId, callBack, lotteryType)
    local ret = mallDataCmdInfo.new()
    ret:initWithName("mall.data")
    ret:putParam("mallId", CCString:create(mallId))
    ret:putParam("lotteryType", CCInteger:create(lotteryType or 0))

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

function SingleFestival2019ShopMgr:getSellItem(mallId)
    mallId = mallId or superClass.getTicketMallId()

    self.m_mallId = tostring(mallId)
    self.m_SellItemInfoMap = {}
    self.m_AllSellItemInfo = {}
    local function callBack(data)
        self:retGetSellItems(data)
    end
    local cmd = mallDataCmdInfo.create(self.m_mallId, callBack, superClass.getTicketType().Single2019Shop)
    cmd:send()
end

function SingleFestival2019ShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36001958"
end

function SingleFestival2019ShopMgr:showItemGetMethodView(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getCurrenceId()))
end

function SingleFestival2019ShopMgr:getLocalData(  )
    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("lucky_ticket_mall")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.item_id] = v
        end
        self.m_itemInBasin = t
    end

    return t
end

return SingleFestival2019ShopMgr