


local SkyCityShopClubController = class("SkyCityShopClubController")
SkyCityShopClubController.__index = SkyCityShopClubController

local _instance = nil
function SkyCityShopClubController.getInstance()
    if not _instance then 
        _instance = SkyCityShopClubController.new() 
    end
    return _instance
end


function SkyCityShopClubController:checkSkyBattleOpen()
     if not CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") then
       return false
     end
     
    if self.timeData == nil then return false end
    local nowtime = getTimeStamp()
    local sT = tonumber(self.timeData.startTime) / 1000
    local eT = tonumber(self.timeData.endTime) / 1000
    if sT <= nowtime and nowtime <= eT then return true end
    return false

end 
-- 必须实现的函数，依赖返回的值来判定是否开启
function SkyCityShopClubController:checkOpen()

    if CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") then
        return false
    end
    if isCrossServerNow() then
		return false
	end
    -- if isCrossServerNow() or not CCCommonUtilsForLua:isFunOpenByKey('skycity_shopclub_shop') then return false end
    if self.timeData == nil then return false end
    local nowtime = getTimeStamp()
    local sT = tonumber(self.timeData.startTime) / 1000
    local eT = tonumber(self.timeData.endTime) / 1000
    if sT <= nowtime and nowtime <= eT then return true end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function SkyCityShopClubController:getTipsCount()
    if not self:checkOpen() then
        return 0
    end
    local ctrl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    if ctrl and ctrl:checkRedPoint() > 0 then
        return 1
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function SkyCityShopClubController:createView(viewSize)
    local view = Drequire("game.SkyCity.Shop.SkyCityShopView"):create(viewSize)
    return view
end

-- 必须实现的函数
function SkyCityShopClubController:getObjName()
    return getLang("672501")
end

-- 必须实现的函数
function SkyCityShopClubController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_clubshop_face")
    local pic = "shangcheng_tab_shengou.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(0,0)
    end
    return tpic
end

function SkyCityShopClubController:setTimeData(data)
    self.timeData = data
end

return SkyCityShopClubController

