local HalloweenMainView = class("HalloweenMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

function HalloweenMainView:create(festivalId)
	local view = HalloweenMainView.new(festivalId)
	if view:initView() then return view end
end

function HalloweenMainView:initView()
	--添加界面效果以及动画
	local tblSkeleton = {
		{parent = self.ui.m_ghostNode, json = "halloweenAni", animation = "ani01"},
		{parent = self.isPad and self.ui.m_spiderIpadNode or self.ui.m_spiderNode, json = "halloweenAni", animation = "ani02"},
		{parent = self.ui.m_batNode, json = "halloweenBat", animation = "animation"},
	}

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	for _, v in pairs(tblSkeleton) do
		local json = rootPath .. v.json .. ".json"
		local atlas = rootPath .. "halloweenAni_face.atlas"
		if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if animationObj then
				animationObj:setAnimation(0, v.animation, true)
				v.parent:addChild(animationObj)
			end
		end
	end

	for index = 1, 3 do
		local plistPath = rootPath .. "halloweenParticle/wansheng_Candle_1.plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			self.ui["m_fireNode" .. index]:addChild(particle)
		end
	end

	for index = 1, 2 do
		local plistPath = rootPath .. "halloweenParticle/wansheng_star1.plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			self.ui["m_lightNode" .. index]:addChild(particle)
		end
	end

	for index = 1, 14 do
		local plistPath = rootPath .. "halloweenParticle/wsj_guang" .. index .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			self.ui["m_particleNode" .. index]:addChild(particle)
		end 
	end

	--如果某个子活动比较特殊 可以继承活动基类 在这里指定继承类
	self:setActFile("57305", "game.activity.halloween.HalloweenCandyNode")

	return true
end

return HalloweenMainView