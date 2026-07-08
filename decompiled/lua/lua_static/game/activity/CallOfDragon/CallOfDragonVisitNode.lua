local CallOfDragonVisitNode = class("CallOfDragonVisitNode", Drequire("game.FestivalActivities.FestivalActivitiesVisitNode"))

function CallOfDragonVisitNode:create(actId)
	local node = CallOfDragonVisitNode.new(actId)
	if node:initNode() then return node end
end

function CallOfDragonVisitNode:showFunc()
	local key = "guide_CallOfDragon_julonglaixi"
	if not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", key) then
		-- 4249957=愚蠢的人类，竟敢窃取我们巢穴内的宝物
		-- 4249958=我们将会摧毁你们的城堡，屠杀你们的士兵
		-- 4249959=感受我们的怒火吧
		local view = Drequire("game.activity.CallOfDragon.CallOfDragonGuideView"):create({"4249957", "4249958", "4249959"})
		PopupViewController:addPopupView(view)
		FunBuildController:call("SendRecordeToServer", key)
	end
end

return CallOfDragonVisitNode