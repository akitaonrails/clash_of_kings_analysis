local WorshipActivityController = class("WorshipActivityController")

local LegendaryRoadControllerInstance = LegendaryRoadControllerInstance or nil
function WorshipActivityController.getInstance()
	if LegendaryRoadControllerInstance == nil then
		LegendaryRoadControllerInstance = WorshipActivityController.new()
	end
	return LegendaryRoadControllerInstance
end

function WorshipActivityController:ctor()
	self.activityId = "57702"
end

--日常奖励入口需要实现方法
function WorshipActivityController:getViewKey()
    -- 活动的key
    return "WorshipActivityController"
end


function WorshipActivityController:checkOpen()
	
	if isCrossServerNow() then
		return false
	end
    CCLoadSprite:call("loadDynamicResourceByName", "Worship_face")
	local open = ActivityController.getInstance():isOpenWelfareByKey(self.activityId, 'ramadan_drum')
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function WorshipActivityController:getTipsCount()
    -- if self.todayLeftCount > 0 and self.leftGiftCount > 0 and self.codeTime <= 0 then
	-- 	return 1
	-- end
    return 0
end

-- 必须实现的函数，创建对应页面
function WorshipActivityController:createView(viewSize)

    local view = Drequire("game.activity.Worship.WorshipActivity"):create(viewSize)
    return view
end

-- 必须实现的函数
function WorshipActivityController:getObjName()
    local name =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if name then
        return getLang(name)
    else
        return getLang("52512545")
    end
end

function WorshipActivityController:getObjIcon()

	local resourceName  =   CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId,"para1")

	
	 local pic  = (resourceName  and resourceName ~= "") and resourceName..".png" or "Worship_Icon.png"

    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    tpic:setScale(0.6)
    return tpic
end

return WorshipActivityController