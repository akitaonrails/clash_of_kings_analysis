local integrateNewPlayerSigninController = class("integrateNewPlayerSigninController")
integrateNewPlayerSigninController.__index = integrateNewPlayerSigninController

function integrateNewPlayerSigninController:ctor()
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateNewPlayerSigninController:checkOpen()
    --【Awen】新服活动开启，关闭此活动 
    local _controller = require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()
    if _controller:isActivityOpen() then
        return false
    end

    if CCCommonUtilsForLua:call("isTestPlatformAndServer", "guide_3") then 
        local newPalyerRDMap = PortActController:call("getInstance"):getProperty("m_newPalyerRDMap")
        if sizen(newPalyerRDMap) > 0 then
            if PortActController:call("getInstance"):getProperty("m_newLoginDay") < 7 then 
                -- local wallLv = FunBuildController:call("getWallLv") 
                -- if wallLv >= 2 then
                -- 应策划需求，干掉新兵物资城墙2级限制
                if true then
                    if CCCommonUtilsForLua:isFunOpenByKey("novice_rewards") then
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateNewPlayerSigninController:getTipsCount()
    -- dump("integrateNewPlayerSigninController:getTipsCount")
    local getRewardToday = PortActController:call("getNewHaveGetReward") -- 今天是否领奖 1为领过
    if getRewardToday == 1 then 
        return 0
    end
    return 1
end

-- 必须实现的函数，创建对应页面
function integrateNewPlayerSigninController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.newPlayerSignin.integrateNewPlayerSigninView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateNewPlayerSigninController:getObjName()
    return getLang("106035")
end

-- 必须实现的函数
function integrateNewPlayerSigninController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "NewPlayerSigninReward.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateNewPlayerSigninController

