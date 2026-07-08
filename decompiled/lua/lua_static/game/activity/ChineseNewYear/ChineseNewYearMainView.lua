local ChineseNewYearMainView = class("ChineseNewYearMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

local ccb_ui = "game.activity.ChineseNewYear.ChineseNewYearMainView_ui"

function ChineseNewYearMainView:create(festivalId)
	CCLoadSprite:call("loadDynamicResourceByName", "ChineseNewYear_face")
	local view = ChineseNewYearMainView.new(festivalId, ccb_ui)
	if view:initView() then return view end
end

function ChineseNewYearMainView:initView()
	-- spine 动画
	local tblSkeleton = {
		{parent = self.ui.m_shiziNode, json = "ChineseNewYear_BigLionDance.json", atlas = "sk_ChineseNewYear_BigLionDance.atlas", animation = "shizi"},
		{parent = self.ui.m_denglongNode, json = "ChineseNewYear_BigLionDance.json", atlas = "sk_ChineseNewYear_BigLionDance.atlas", animation = "denglong"}
	}
	for _, v in pairs(tblSkeleton) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local json = rootPath .. v.json
		local atlas = rootPath .. v.atlas
		if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if animationObj then
				animationObj:setToSetupPose()
				animationObj:setAnimation(0, v.animation, true)
				v.parent:addChild(animationObj)

			end
		end
	end
	-- 粒子特效
	local tblParticle = {
		{"chunjie_yinghua", 0, 98},
		{"chunjie_chun", 0, 460},
		{"chunjie_gold", 0, 718},
	}
	for i,v in ipairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			particle:setContentSize(999999,9999999)
			self.ui.m_particleNode:addChild(particle)
		end
	end
	-- 春节分享
	self:setActFile("57332", "game.activity.ChineseNewYear.ChineseNewYearShareNode")
	-- 公主与骑士
	self:setActFile("57336", "game.activity.ChineseNewYear.ChineseNewYearVisitNode")
	-- 扎灯笼
	self:setActFile("57339", "game.activity.ChineseNewYear.ChineseNewYearLanternNode")
	return true
end

return ChineseNewYearMainView