local CallOfDragonMainView = class("CallOfDragonMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

local ccb_ui = "game.activity.CallOfDragon.CallOfDragonMainView_ui"

function CallOfDragonMainView:create(festivalId)
	local view = CallOfDragonMainView.new(festivalId, ccb_ui)
	if view:initView() then return view end
end

function CallOfDragonMainView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "CallOfDragon_face")
	-- 召集令（分享）
	self:setActFile("57326", "game.activity.CallOfDragon.CallOfDragonShareNode")
	-- 巨龙来袭
	self:setActFile("57330", "game.activity.CallOfDragon.CallOfDragonVisitNode")

	--spine 龙
	local tblSkeleton = {
		{parent = self.ui.m_giftActNode, json = "CallOfDragon_Main_Dragon.json", atlas = "sk_CallOfDragon_Main_Dragon.atlas"},
	}
	for _, v in pairs(tblSkeleton) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local json = rootPath .. v.json
		local atlas = rootPath .. v.atlas
		if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if animationObj then
				animationObj:setToSetupPose()
				animationObj:setAnimation(0, "dj", true)
				v.parent:addChild(animationObj)

			end
		end
	end

	--particle 火焰等
	-- 粒子特效
	local tblParticle = {
		{"s8_fire_4"},
		{"s8_fire_3_1"},
		{"s8_fire_3_2"},
		{"s8_fire_3_3"},
		{"s8_fire_3"},
		{"s8_tankehuoyan0"},
		{"s8_fire_3"},
		{"s8_tankehuoyan0"},
		{"s8_fire_3"},
		{"s8_tankehuoyan2"},
		{"s8_fire_3"},
		{"s8_fire_3"},
		{"s8_tankehuoyan2"},
	}
	for i,v in ipairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			local posX = self.ui.node_particle:getChildByTag(i):getPositionX()
			local posY = self.ui.node_particle:getChildByTag(i):getPositionY()
			particle:setPosition(posX, posY)
			particle:setContentSize(999999,9999999)
			self.ui.node_particle:getChildByTag(i):addChild(particle)
		end
	end

	--particle 火焰等
	-- 粒子特效 2
	local tblParticle = {		
		{"s8_fire_3"},
		{"s8_fire_2"},
		{"s8_fire_3"},
		{"s8_fire_3"},
	}
	for i,v in ipairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			local posX = self.ui.node_effect2:getChildByTag(i):getPositionX()
			local posY = self.ui.node_effect2:getChildByTag(i):getPositionY()
			particle:setPosition(posX, posY)
			particle:setContentSize(999999,9999999)
			self.ui.node_effect2:getChildByTag(i):addChild(particle)
		end
	end

	return true
end

return CallOfDragonMainView