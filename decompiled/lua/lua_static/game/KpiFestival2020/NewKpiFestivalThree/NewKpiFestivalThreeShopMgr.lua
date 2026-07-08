-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 商店管理累

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019ShopMgr")
local NewKpiFestivalThreeShopMgr = class("NewKpiFestivalThreeShopMgr",superClass)

local _instance = nil
function NewKpiFestivalThreeShopMgr.getInstance()
    if _instance == nil then
        _instance = NewKpiFestivalThreeShopMgr.new("127")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewKpiFestivalThreeShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36002598"
end

function NewKpiFestivalThreeShopMgr:getOneTimeFlag(  )
    local oneTimeFlag = self.m_oneTimeFlag
    if not oneTimeFlag then
        oneTimeFlag = utils.getExtendClass("localOneTimeFlag"):create("nydlog_new")
        self.m_oneTimeFlag = oneTimeFlag
    end
    return oneTimeFlag
end

function NewKpiFestivalThreeShopMgr:getLocalData(  )
    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("discount_mall_new")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.item_id] = v
        end
        self.m_itemInBasin = t
    end
    return t
end

return NewKpiFestivalThreeShopMgr