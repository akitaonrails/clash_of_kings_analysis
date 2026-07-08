-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 宝石狂欢特惠 整合类

local _mgrIns = require("game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyMgr").getInstance()
local integrateGemCarnivalBuyController = class("integrateGemCarnivalBuyController")
integrateGemCarnivalBuyController.__index = integrateGemCarnivalBuyController

local _instance = nil
function integrateGemCarnivalBuyController.getInstance()
    if not _instance then 
        _instance = integrateGemCarnivalBuyController.new() 
    end
    return _instance
end

function integrateGemCarnivalBuyController:getViewKey()
    return "integrateGemCarnivalBuy"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateGemCarnivalBuyController:checkOpen()
    return _mgrIns:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateGemCarnivalBuyController:getTipsCount()
    return _mgrIns:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateGemCarnivalBuyController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateGemCarnivalBuyController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", _mgrIns:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        -- 52122139=宝石狂欢特惠
        nameStr = "52122139"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function integrateGemCarnivalBuyController:getObjIcon()
    local pic = "FormationBuy_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

return integrateGemCarnivalBuyController

