local GodzillaActMainView = class("GodzillaActMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))
function GodzillaActMainView:create(festivalId)
	local view = GodzillaActMainView.new(festivalId)
	if view:initView() then return view end
end

function GodzillaActMainView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "Godzilla_face")
	-- 召集令（分享）
	-- self:setActFile("57326", "game.activity.GodzillaAct.GodzillaActShareNode")
	-- -- 巨龙来袭
	-- self:setActFile("57330", "game.activity.GodzillaAct.GodzillaActVisitNode")
	-- 答题
	self:setActFile("57391", "game.activity.GodzillaAct.GodzillaQuestNode")
	return true
end

return GodzillaActMainView