local ChristmasDayLotteryNode = class("ChristmasDayLotteryNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

local ccb_ui = "game.activity.ChristmasDay.ChristmasDayLotteryNode_ui"

function ChristmasDayLotteryNode:create(actId)
	local node = ChristmasDayLotteryNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function ChristmasDayLotteryNode:initNode()
	-- 粒子特效
	local tblParticle = {
		{"shengdan_libao1", -160, 164},
		{"shengdan_libao2", 0, 162},
		{"shengdan_libao3", 140, 164},
		{"shengdan_libao4", -60, 24},
		{"shengdan_libao5", 42, 26},
		{"shengdan_libao6", 62, 22},
		{"shengdan_libao7", -68, 90},
	}
	for _, v in pairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_particleNode:addChild(particle)
		end
	end

	return true
end

return ChristmasDayLotteryNode