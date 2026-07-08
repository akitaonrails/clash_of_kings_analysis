local superClass = require("game.shop.ShopMallController")
local integrateWorkFestivalShopMgr = class("integrateWorkFestivalShopMgr",superClass)
--[[
]]

local _instance = nil
function integrateWorkFestivalShopMgr.getInstance()
    if _instance == nil then
        _instance = integrateWorkFestivalShopMgr.new("111")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function integrateWorkFestivalShopMgr:requestMallDataInfo( callBack )
    superClass.requestMallDataInfo(self,self.m_mallId,callBack)
end

function integrateWorkFestivalShopMgr:buyShopItem(itemId,callBack)
    utils.requestServer( 'mall.buy', {
        {"mallId", CCString:create(self.m_mallId)},
        {"goodsId", CCString:create(itemId)},
        {"num", CCInteger:create(1)}
    }, nil, function ( tbl )
        if callBack then
            callBack(tbl)
        end
    end )
end

return integrateWorkFestivalShopMgr