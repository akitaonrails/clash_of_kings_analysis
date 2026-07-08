local ChineseNewYearVisitNode = class("ChineseNewYearVisitNode", Drequire("game.FestivalActivities.FestivalActivitiesVisitNode"))

function ChineseNewYearVisitNode:create(actId)
	local node = ChineseNewYearVisitNode.new(actId)
	if node:initNode() then return node end
end

function ChineseNewYearVisitNode:showFunc()
	local key = "guide_ChineseNewYear_PrincessAndKnight"
	if not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", key) then
		-- 4250018=我的剑将指向公主的敌人
		-- 4250019=我的骑士在哪里
		-- 4250020=该死的恶龙，让我和公主走散了
		-- 4250021=我尊贵的公主，我一定会永远守护着你
		-- 4250022=我英勇的骑士，你在哪里
		local guideTbl = {
			[1] = {filePath = "game.activity.ChineseNewYear.ChineseNewYearGuideView", message = {"4250018"}},
			[2] = {filePath = "game.FestivalActivities.FestivalActivitiesGuideView", message = {"4250019"}},
			[3] = {filePath = "game.activity.ChineseNewYear.ChineseNewYearGuideView", message = {"4250020", "4250021"}},
			[4] = {filePath = "game.FestivalActivities.FestivalActivitiesGuideView", message = {"4250022"}}
		}
		local guideIndex = 1
		function callback()
			if guideIndex <= #(guideTbl) then
				local view = Drequire(guideTbl[guideIndex].filePath):create(guideTbl[guideIndex].message, callback)
				PopupViewController:addPopupView(view)
			end
			guideIndex = guideIndex + 1
		end
		callback()

		FunBuildController:call("SendRecordeToServer", key)
	end
end

return ChineseNewYearVisitNode