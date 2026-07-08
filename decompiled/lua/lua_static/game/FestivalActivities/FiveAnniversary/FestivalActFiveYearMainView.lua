local FestivalActFiveYearMainView = class("FestivalActFiveYearMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

function FestivalActFiveYearMainView:create(festivalId)
	self.festivalId = festivalId
	local view = FestivalActFiveYearMainView.new(festivalId)
	if view:initView() then return view end
end

function FestivalActFiveYearMainView:initView()
	local curLanguage = LocalController:call("getLanguageFileName")
	local isChina = curLanguage == "zh_CN" or  curLanguage == "zh_TW"
	local str = isChina and "uiAnimationCN" or "uiAnimationEN"
	local temp = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", self.festivalId, str)
	if temp ~= "" then
		self:addAnimation(temp)
	end
	
	return true
end
return FestivalActFiveYearMainView