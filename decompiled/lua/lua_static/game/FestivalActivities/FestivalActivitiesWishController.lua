local FestivalActivitiesWishController = class("FestivalActivitiesWishController")

local FestivalActivitiesWishInstance = FestivalActivitiesWishInstance or nil
function FestivalActivitiesWishController.getInstance()
	if FestivalActivitiesWishInstance == nil then
		FestivalActivitiesWishInstance = FestivalActivitiesWishController.new()
	end
	return FestivalActivitiesWishInstance
end

function FestivalActivitiesWishController:ctor()
	--do nothing
end

function FestivalActivitiesWishController:getRedDotNum(activityId)
	local redDotNum = 0 --此界面不需要红点
	return redDotNum
end

function FestivalActivitiesWishController:setActityAndShardId(actId, shareId)
	self.m_actId = actId
	self.m_shareId = shareId
end

return FestivalActivitiesWishController
