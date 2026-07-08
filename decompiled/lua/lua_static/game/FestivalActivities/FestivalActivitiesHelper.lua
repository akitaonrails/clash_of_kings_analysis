local FestivalActivitiesHelper = class("FestivalActivitiesHelper")

local actIdToFileMap = {
	--万圣节
	["30437601"] = "game.activity.halloween.HalloweenMainView",
	--SNK合金弹头
	["30437602"] = "game.activity.SNKMetalSlug.SNKMetalSlugMainView",
	--圣诞节
	["30437604"] = "game.activity.ChristmasDay.ChristmasDayMainView",
	--巨龙召集
	["30437605"] = "game.activity.CallOfDragon.CallOfDragonMainView",
	--春节
	["30437606"] = "game.activity.ChineseNewYear.ChineseNewYearMainView",
	--3.8妇女节
	["30437607"] = "game.activity.WomensDay.WomensDayMainView",
	-- 侍魂活动
	["30437608"] = "game.activity.SamuraiShodown.SamuraiMainView", 
	-- 国战主题活动
	["30437610"] = "game.activity.KingdomWar.KingdomWarMainView",
	-- 斋月活动
	["30437611"] = "game.activity.RamadanActivity.RamadanMainView",
	--哥斯拉活动
	["30437612"] = "game.activity.GodzillaAct.GodzillaActMainView",
    --怀旧服一周年节日活动
    ["30437620"] = "game.FestivalActivities.FiveAnniversary.FestivalActFiveYearMainView",
}


function FestivalActivitiesHelper.openFestivalView(festivalId, activityId)
	local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	if festivalCtl:isFestivalOpenById(festivalId) then
		local file = "game.FestivalActivities.FestivalActivitiesMainView"
		if actIdToFileMap[festivalId] then
			file = actIdToFileMap[festivalId]
		end
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(activityId), "activityId")
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE", dict)
		local view = Drequire(file):create(festivalId)
		PopupViewController:addPopupView(view)
		if activityId ~= nil and festivalCtl:isActivityOpenById(activityId) then

			CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_OPEN_ACTIVIY", dict)
		end

		if CCCommonUtilsForLua:isFunOpenByKey("advice_version") then
			local festivalConfig = festivalCtl:getOpenFestivalConfig()
			if festivalConfig and festivalConfig.advice_version then
				if CCCommonUtilsForLua:call("checkVersion", festivalConfig.advice_version) == false then
					YesNoDialog:show(getLang("500103", festivalConfig.advice_version))
				end
			end
		end
	end
end

return FestivalActivitiesHelper
