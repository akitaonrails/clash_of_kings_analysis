-- @Author: tangwen
-- @Desc:   元旦商店管理类
-- @Note:   None
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019ShopMgr")
-- require("game.shop.ShopMallController")
local NewYearDay2020ShopMgr = class("NewYearDay2020ShopMgr",superClass)
--[[
]]

local _instance = nil
function NewYearDay2020ShopMgr.getInstance()
    if _instance == nil then
      --dump("NewYearDay2020ShopMgr create one")
        _instance = NewYearDay2020ShopMgr.new("108")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewYearDay2020ShopMgr:getCurrenceId(  )
    local infoData = self:getLastInfoRespData()
    return infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36002598"
end

function NewYearDay2020ShopMgr:getOneTimeFlag(  )
    local oneTimeFlag = self.m_oneTimeFlag
    if not oneTimeFlag then
        oneTimeFlag = utils.getExtendClass("localOneTimeFlag"):create("nydlog_")
        self.m_oneTimeFlag = oneTimeFlag
    end
    return oneTimeFlag
end

return NewYearDay2020ShopMgr