local superClass = require("game.shop.ShopMallController")
local VipDukeShopMgr = class("VipDukeShopMgr",superClass)
--[[
]]

local _instance = nil
function VipDukeShopMgr.getInstance()
    if _instance == nil then
        _instance = VipDukeShopMgr.new("110")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function VipDukeShopMgr:requestMallDataInfo( mallId,callBack )
    superClass.requestMallDataInfo(self,mallId,callBack)
end

function VipDukeShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36002124"
end

function VipDukeShopMgr:getCurrenceIcon(  )
    return 'diamond.png'
end

function VipDukeShopMgr:getCurrenceCount(  )
    return PlayerInfoController:getCrystalGold()
end

function VipDukeShopMgr:getLocalData(  )
    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("nobility_mall")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.item_id] = v
        end
        self.m_itemInBasin = t
    end

    return t
end

function VipDukeShopMgr:getLocalDataByItemId( item_id )
    local lvl2Group = self.m_lvl2Group
    if not lvl2Group then
        lvl2Group = table.mapChangeKey(self:getLocalData(),'item_id')
        self.m_lvl2Group = lvl2Group
    end
    return item_id and lvl2Group[item_id] or lvl2Group
end

return VipDukeShopMgr