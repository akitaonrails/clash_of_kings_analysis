--[[
    血色蔷薇
    --COK-1511 【活动】血色蔷薇界面移植-前端
    author:zhangxinlei
    time:2022-04-22 10:25:26
]]

local FestivalActLotteryBloodRoseController = class("FestivalActLotteryBloodRoseController")
FestivalActLotteryBloodRoseController.__index = FestivalActLotteryBloodRoseController

local _instance = nil
function FestivalActLotteryBloodRoseController.getInstance()
    if not _instance then 
        _instance = FestivalActLotteryBloodRoseController.new() 
    end
    return _instance
end

function FestivalActLotteryBloodRoseController:ctor()
    self.activityId = '57450'
    return self
end


function FestivalActLotteryBloodRoseController:getViewKey()
    return "lotteryBloodRose"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function FestivalActLotteryBloodRoseController:checkOpen()
    local open = isFunOpenByKey('diwali_chest')
    if not open then
        return
    end
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "entrance")
    if entrance ~= '1' then
        return false
    end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))  
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    if nowtime >= sT and nowtime < eT then
		return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActLotteryBloodRoseController:getTipsCount()
    return 0
end


-- 必须实现的函数，创建对应页面
function FestivalActLotteryBloodRoseController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.LotteryBloodRose.FestivalActLotteryBloodRoseView"):create(cc.size(viewSize.width, viewSize.height + 80), true)
    return view
end

-- 必须实现的函数
function FestivalActLotteryBloodRoseController:getObjName()
    return getLang("670528")  --670528=血色蔷薇
end


-- 必须实现的函数
function FestivalActLotteryBloodRoseController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "lotteryBloodRose_face")
    local icon = "lotteryBloodRoseIcon.png"
    local spr,isdef = utils.getSafeSprite(icon,"Ativity_iconLogo_12.png")
    return spr
end

return FestivalActLotteryBloodRoseController

