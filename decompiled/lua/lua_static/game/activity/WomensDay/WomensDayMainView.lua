
local WomensDayMainView = class("WomensDayMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

local ccb_ui = "game.activity.WomensDay.WomensDayMainView_ui"

function WomensDayMainView:create(festivalId)
	CCLoadSprite:call("loadDynamicResourceByName", "WomensDay_face")
	local view = WomensDayMainView.new(festivalId, ccb_ui)
	if view:initView() then 
		return view 
	end
end

function WomensDayMainView:initView()
	-- spine 动画
	local tblSkeleton = {
		{parent = self.ui.m_shiziNode, json = "womensDay_butterfly.json", atlas = "sk_WomensDay_Butterfly.atlas", animation = "hudie01"},
		{parent = self.ui.m_shiziNode, json = "womensDay_butterfly.json", atlas = "sk_WomensDay_Butterfly.atlas", animation = "hudie02"},
		{parent = self.ui.m_shiziNode, json = "womensDay_butterfly.json", atlas = "sk_WomensDay_Butterfly.atlas", animation = "hudie03"},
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
		{"nvshen_xingxing_1", 0, 0},
		{"nvshen_yinghua_1", 0, 0},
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
	self.ui.m_particleNode:setScale(1.5)
	--做蛋糕
	self:setActFile(actId_MakeCakesOnWomensDay, "game.activity.WomensDay.WomensDayMakeCakeNode")
	return true
end

return WomensDayMainView