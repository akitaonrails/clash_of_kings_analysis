local SNKMetalSlugMainView = class("SNKMetalSlugMainView", Drequire("game.FestivalActivities.FestivalActivitiesMainView"))

local ccb_ui = "game.activity.SNKMetalSlug.SNKMetalSlugMainView_ui"
local FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()

function SNKMetalSlugMainView:create(festivalId)
	CCLoadSprite:call("loadDynamicResourceByName", "SNKMetalSlug_face")
	local view = SNKMetalSlugMainView.new(festivalId, ccb_ui)
	if view:initView() then return view end
end

function SNKMetalSlugMainView:initView()
	local festivalConfig = FestivalActivitiesCtl:getOpenFestivalConfig()
	local special_area = festivalConfig.special_area
	self.ui.m_headGlobal:setVisible(false)
	self.ui.m_headChina:setVisible(false)
	if not special_area then
		self.ui.m_headGlobal:setVisible(true)
	else
		self.ui.m_headChina:setVisible(true)
	end

	local childTable = self.ui.m_fireNode:getChildren()
	for _, node in pairs(childTable) do
		node:setOpacity(0)
		local fadeIn   = cc.FadeIn:create(1)
		local delay    = cc.DelayTime:create(0.5)
		local fadeOut  = cc.FadeOut:create(1)
		local sequence = cc.Sequence:create(fadeIn, delay, fadeOut)
		local action   = cc.RepeatForever:create(sequence)
		node:runAction(action)
	end

	-- 粒子特效
	local tblParticle = {
		{"tankehuoyan0", -180, 120},
		{"tankehuoyan1", -180, 120},
		{"tankehuoyan2", -180, 120},
		{"xiabiankuang2", -180, -540},
		{"xiabiankuang4", -180, -540},
		{"xiabiankuang5", -180, -540},
		{"youbiankuang2", 50, -220},
		{"youbiankuang4", 50, -240},
		{"youbiankuang5", 50, -260},
		{"zuobiankuang2", -460, -180},
		{"zuobiankuang4", -460, -200},
		{"zuobiankuang5", -180, -540},
	}
	for _, v in pairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2] + 200, v[3] + 200)
			self.ui.m_particleNode:addChild(particle)
		end
	end

	if not special_area then
		-- 在界面的特定区域随机添加弹孔

		local winScale = self:getScale()

		local posX, posY = self.ui.m_contentNode:getPosition()
		local contentSize = self.ui.m_contentNode:getContentSize()

		-- 弹出框左下角坐标
		local leftBottomLocal = cc.p(posX - contentSize.width / 2, posY - contentSize.height / 2)
		local leftBottomWorld = self.ui.m_root:convertToWorldSpace(leftBottomLocal)
		local leftBottomNode = cc.p(leftBottomWorld.x / winScale, leftBottomWorld.y / winScale)

		-- 弹出框右上角坐标
		local rightUpLocal = cc.p(posX + contentSize.width / 2, posY + contentSize.height / 2)
		local rightUpWorld = self.ui.m_root:convertToWorldSpace(rightUpLocal)
		local rightUpNode = cc.p(rightUpWorld.x / winScale, rightUpWorld.y / winScale)

		local winSize = cc.Director:getInstance():getIFWinSize()
		local addHeight = self:getExtendHeight()

		-- 窗口左下角坐标
		local leftBottomWin = cc.p(0 / winScale, (0 - addHeight / 2) / winScale)

		-- 窗口右上角坐标
		local rightUpWin = cc.p(winSize.width / winScale, (winSize.height - addHeight / 2) / winScale)

		-- 弹孔坐标（在窗口内弹出框之外）
		local bulletHolesPosTbl = {}
		local bulletHolesCount = math.random(4, 8)
		for _ = 1, 1000 do
			local x = math.random(leftBottomWin.x, rightUpWin.x)
			local y = math.random(leftBottomWin.y, rightUpWin.y)
			if x < leftBottomNode.x or x > rightUpNode.x or y < leftBottomNode.y or y > rightUpNode.y then
				local flag = true
				for _, v in pairs(bulletHolesPosTbl) do
					if math.abs(x - v.x) + math.abs(y - v.y) < 100 then
						flag = false
						break
					end
				end
				if flag then
					bulletHolesPosTbl[#bulletHolesPosTbl + 1] = cc.p(x, y)
				end
			end
			if #bulletHolesPosTbl >= bulletHolesCount then
				break
			end
		end

		-- 添加弹孔到界面
		for _, v in pairs(bulletHolesPosTbl) do
			local delay = cc.DelayTime:create(math.random())
			local function callback()
				local str = string.format("BG_SNK_dk_%d.png", math.random(1, 3))
				spr = CCLoadSprite:call("createSprite", str)
				spr:setPosition(v)
				self:addChild(spr)
				spr:setScale(3)
				local scaleTo = cc.ScaleTo:create(0.1, 1)
				spr:runAction(scaleTo)
			end
			local callfunc = cc.CallFunc:create(callback)
			local sequence = cc.Sequence:create(delay, callfunc)
			self:runAction(sequence)
		end
	end

	-- 备战
	self:setActFile("57311", "game.activity.SNKMetalSlug.SNKMetalSlugShareNode")
	-- X 军团入侵
	self:setActFile("57313", "game.activity.SNKMetalSlug.SNKMetalSlugMonsterNode")
	-- X 军团进攻
	self:setActFile("57314", "game.activity.SNKMetalSlug.SNKMetalSlugDKnightNode")
	-- X 物资空投
	self:setActFile("57315", "game.activity.SNKMetalSlug.SNKMetalSlugVisitNode")

	return true
end

return SNKMetalSlugMainView