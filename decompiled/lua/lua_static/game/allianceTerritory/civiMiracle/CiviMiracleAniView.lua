CiviMiracleAniCCB = CiviMiracleAniCCB or {}
ccb["CiviMiracleAniCCB"] = CiviMiracleAniCCB


local CiviMiracleAniView = class("CiviMiracleAniView", function() return PopupBaseView:call("create") end )

function CiviMiracleAniView:create(aniType)
	local view = CiviMiracleAniView.new()
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleAniView_ui"):create(view, 1)
	if view:initView(aniType) then
		return view
	end
end

function CiviMiracleAniView:initView(aniType)
	self.aniType = aniType or "finish"
    self:addParticle()
    self.bg = CCLoadSprite:createSprite("qijibg1.png")
    self.bg:setOpacity(0)
    self.bg:setPositionY(100)
    self.ui.m_particleBgNode:addChild(self.bg)

    local fadeIn = cc.FadeIn:create(3)
    local delay = cc.DelayTime:create(4)
    local fadeOut = cc.FadeOut:create(1)
    local seq = cc.Sequence:create(fadeIn, delay, fadeOut)
    self.bg:runAction(seq)
    self.ui.nodeccb:setPosition(320, 400)

    local aniNode = cc.Node:create()
    self:addChild(aniNode)

    local delay = cc.DelayTime:create(4)
    local function addLine() self:playLineAnimation1() end
    local func = cc.CallFunc:create(addLine)
   	local seq = cc.Sequence:create(delay, func)
   	aniNode:runAction(seq)

   	local civiType = require("game.allianceTerritory.civiMiracle.CiviMiracleManager").civiType or 4
   	civiType = civiType > 0 and civiType or 4
   	local civiMiraclePath = string.format("wonder_%d_3.png", civiType) 
   	dump(civiMiraclePath, "civiMiraclePath")
   	self.ui.m_civiMiraclePic:setSpriteFrame(CCLoadSprite:call("loadResource", civiMiraclePath))


    local lan = CCCommonUtilsForLua:call("getLanguage")
    if lan == "zh_CN" or lan == "zh_TW" then
    	self.ui.m_fallSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Wonder_Falls_CN.png"))
    else
    	self.ui.m_fallSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Wonder_Falls.png"))
    end
    return true
end

function CiviMiracleAniView:addParticle( ... )
	self.path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/CiviMiracleParticle/"
    self.format = self.path .. "qijitexiao_%d"

	local path = string.format(self.format , 1)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode1:addChild(par)

	local path = string.format(self.format , 2)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode2:addChild(par)

	local path = string.format(self.format , 3)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode3:addChild(par)

	local path = string.format(self.format , 3)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode4:addChild(par)

	local path = string.format(self.format , 4)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode5:addChild(par)
	
	local path = string.format(self.format , 5)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode6:addChild(par)

	local path = string.format(self.format , 6)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode7:addChild(par)

	local path = string.format(self.format , 7)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode8:addChild(par)

	local path = string.format(self.format , 8)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode9:addChild(par)

	local path = string.format(self.format , 8)
	local par = ParticleController:call("createParticleForLua", path)
	self.ui.m_particleNode10:addChild(par)
end

local ANGLE_CONST = 180 / math.pi
local linePath = "Ani_line.png"

local function getAngleByPos(p1,p2)
    local x = p2.x - p1.x
    local y = p2.y - p1.y
    return 360 - math.atan2(y, x) * ANGLE_CONST
end

function CiviMiracleAniView:playLineAnimation1()
	self.lineNodes = {}
	local index = 1
	local circle = { 1, 2, 3, 4, 5, 1 }
	local lineAnimation
	lineAnimation = function()
		if circle[index] and circle[index + 1] then
			local src = self.ui["m_starNode" .. circle[index]]
			local dst = self.ui["m_starNode" .. circle[index + 1]]
			if src and dst then
				local src = ccp(src:getPosition())
				local dst = ccp(dst:getPosition())
				local rotation = getAngleByPos(src, dst)
				local dis = ccpDistance(src, dst)

				local lineNode2 = cc.Node:create()
				lineNode2:setAnchorPoint(ccp(0, 0.5))
				lineNode2:ignoreAnchorPointForPosition(false)
				lineNode2:setRotation(rotation)
				lineNode2:setPosition(src.x, src.y)
				lineNode2:setScaleX(dis / 204)
				self.ui.m_starNode:addChild(lineNode2, -1)

				table.insert(self.lineNodes, lineNode2)
				
				local line2 = CCLoadSprite:createSprite(linePath)
				line2:setAnchorPoint(ccp(0, 0.5))
				lineNode2:addChild(line2)
				line2:setScale(0, 0.5)

				local scaleTo = cc.ScaleTo:create(0.3, 1, 0.5)
				local function callback()
					index = index + 1
					lineAnimation()
				end
				local func = cc.CallFunc:create(callback)
					
				local seq
				if index + 1 == #circle then
					local delay = cc.DelayTime:create(0.2)
					local function callback() self:playLineAnimation2() end
					local func2 = cc.CallFunc:create(callback)
					seq = cc.Sequence:create(scaleTo, func, delay, func2)
				else
					seq = cc.Sequence:create(scaleTo, func)
				end


				line2:runAction(seq)
			end
		end
	end
	lineAnimation()
end

function CiviMiracleAniView:playLineAnimation2()
	for _, lineNode in ipairs(self.lineNodes or {}) do
		lineNode:removeFromParent()
	end

	local lineAnimation
	lineAnimation = function(index)
		local src = self.ui["m_starNode" .. index]
		local dst = self.ui["m_starNode6"]
		if src and dst then
			local src = ccp(src:getPosition())
			local dst = ccp(dst:getPosition())
			local rotation = getAngleByPos(src, dst)
			local dis = ccpDistance(src, dst)

			local lineNode2 = cc.Node:create()
			lineNode2:setAnchorPoint(ccp(0, 0.5))
			lineNode2:ignoreAnchorPointForPosition(false)
			lineNode2:setRotation(rotation)
			lineNode2:setPosition(src.x, src.y)
			lineNode2:setScaleX(dis / 204)
			self.ui.m_starNode:addChild(lineNode2, -1)


			
			local line2 = CCLoadSprite:createSprite(linePath)
			line2:setAnchorPoint(ccp(0, 0.5))
			lineNode2:addChild(line2)
			line2:setScale(0, 0.5)

			local scaleTo = cc.ScaleTo:create(0.2, 1, 0.5)
			line2:runAction(scaleTo)
		end
	end

	for index = 1, 5 do
		lineAnimation(index)
	end
end

function CiviMiracleAniView:onEnter()
	self.animationManager = ccb["CiviMiracleAniCCB"]["mAnimationManager"]
	local compelte = function()
		local aniType = self.aniType
		PopupViewController:call("removePopupView", self)
		if aniType == "finish" then
        	FunBuildController:call("SendRecordeToServer", "civiMiracle_ani_begin")
        	FunBuildController:call("SendRecordeToServer", "civiMiracle_ani_finish")
        else
        	FunBuildController:call("SendRecordeToServer", "civiMiracle_ani_begin")
        end

        CCSafeNotificationCenter:postNotification("msg_civiMiracle_ani_finish")
        
    end
    self.animationManager:setAnimationCompletedCallback(compelte)
    self.animationManager:runAnimationsForSequenceNamed("appear")
end

function CiviMiracleAniView:onExit( ... )
	-- body
end

return CiviMiracleAniView