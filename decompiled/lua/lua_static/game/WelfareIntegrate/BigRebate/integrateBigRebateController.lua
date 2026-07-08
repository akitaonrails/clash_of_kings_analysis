-- @Author:fenghaibin 
-- @Date: 2020-12-24
-- @Description: 钜惠返利整合类

local _controller = require("game.WelfareIntegrate.BigRebate.BigRebateMgr").getInstance()
local integrateBigRebateController = class("integrateBigRebateController")
integrateBigRebateController.__index = integrateBigRebateController

local _instance = nil
function integrateBigRebateController.getInstance()
    if not _instance then 
        _instance = integrateBigRebateController.new() 
    end
    return _instance
end

function integrateBigRebateController:getViewKey()
    return "integrateBigRebate"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function integrateBigRebateController:checkOpen()
    return _controller:isOpen()
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function integrateBigRebateController:getTipsCount()
    return _controller:getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateBigRebateController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.BigRebate.BigRebateView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateBigRebateController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", _controller:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52092001"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function integrateBigRebateController:getObjIcon()
    local pic = "BigRebate_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

return integrateBigRebateController

