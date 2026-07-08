local ChristmasDayMainView = class("ChristmasDayMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

local ccb_ui = "game.activity.ChristmasDay.ChristmasDayMainView_ui"

function ChristmasDayMainView:create(festivalId)
	CCLoadSprite:call("loadDynamicResourceByName", "ChristmasDay_face")
	local view = ChristmasDayMainView.new(festivalId, ccb_ui)
	if view:initView() then return view end
end

function ChristmasDayMainView:initView()
	local tblSkeleton = {
		{parent = self.ui.m_giftActNode, json = "Xmas_gift.json", atlas = "sk_Xmas_gift.atlas"},
		{parent = self.ui.m_lightActNode, json = "Xmas_light.json", atlas = "sk_Xmas_light.atlas"},
	}
	for _, v in pairs(tblSkeleton) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local json = rootPath .. v.json
		local atlas = rootPath .. v.atlas
		if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if animationObj then
				animationObj:setAnimation(0, "animation", true)
				v.parent:addChild(animationObj)
			end
		end
	end

	-- 粒子特效
	local tblParticle = {
		{"shengdan_lizi1", 54, 514, 1},
		{"shengdan_lizi1", -168, 366, 1},
		{"shengdan_lizi1", 82, 380, 1},
		{"shengdan_lizi1", 166, 400, 1},
		{"shengdan_lizi1", 246, 276, 1},
		{"shengdan_Candle_1", 208, -298, 1},
		{"shengdan_Candle_1", 234, -318, 1},
		{"shengdan_snow_front", -72, -8, 2},
		{"shengdan_snow_back", -228, -4, 2},
	}
	for _, v in pairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui["m_particleNode" .. v[4]]:addChild(particle)
		end
	end

	-- 圣诞分享
	self:setActFile("57320", "game.activity.ChristmasDay.ChristmasDayShareNode")
	-- 新年礼物
	self:setActFile("57324", "game.activity.ChristmasDay.ChristmasDayLotteryNode")

	return true
end

return ChristmasDayMainView