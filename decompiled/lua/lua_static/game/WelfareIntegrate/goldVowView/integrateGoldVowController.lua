local integrateGoldVowController = class("integrateGoldVowController")
integrateGoldVowController.__index = integrateGoldVowController

function integrateGoldVowController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateGoldVowController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("newcomer_trevi_fountain") then
        return false
    end
    local data = GoldVowController:getDataInfo()
    if not data then
        return false
    end
    if not data.remain or data.remain <= 0 then 
        return false
    end 
    return true
end

-- 必须实现的函数，返回nil,或者0，则不显示提示数量
function integrateGoldVowController:getTipsCount()
    -- local data = GoldVowController:getDataInfo()
    -- if data and data.remain then 
    --     return data.remain
    -- end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateGoldVowController:createView(viewSize)
    Dprint("@@@@@")
    local view = Drequire("game.WelfareIntegrate.goldVowView.integrateGoldVowView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateGoldVowController:getObjName()
    return getLang("9401189")   --9401189=金币许愿池
end

-- 必须实现的函数
function integrateGoldVowController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "integrateGrowthFund.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateGoldVowController

