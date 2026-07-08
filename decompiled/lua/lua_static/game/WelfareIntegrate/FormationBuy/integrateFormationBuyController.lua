-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠整合类

local _controller = require("game.WelfareIntegrate.FormationBuy.FormationBuyMgr").getInstance()
local integrateFormationBuyController = class("integrateFormationBuyController")
integrateFormationBuyController.__index = integrateFormationBuyController

local _instance = nil
function integrateFormationBuyController.getInstance()
    if not _instance then 
        _instance = integrateFormationBuyController.new() 
    end
    return _instance
end

function integrateFormationBuyController:getViewKey()
    return "integrateFormationBuy"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateFormationBuyController:checkOpen()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateFormationBuyController:getTipsCount()
    return _controller:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateFormationBuyController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.FormationBuy.FormationBuyView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateFormationBuyController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", _controller:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52122101"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function integrateFormationBuyController:getObjIcon()
    local pic = "FormationBuy_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

return integrateFormationBuyController

