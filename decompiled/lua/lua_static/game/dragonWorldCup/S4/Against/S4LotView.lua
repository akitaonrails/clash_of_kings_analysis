-- 世界杯S4抽签动画
local S4LotView = class("S4LotView", PopupBaseView)

ccb["DragonWorldCupS4LotView"] = ccb["DragonWorldCupS4LotView"] or {}

function S4LotView:create()
    local view = S4LotView.new()
    Drequire("game.dragonWorldCup.S4.Against.S4LotView_ui"):create(view, 1)
    if view:initView() then return view end
end

function S4LotView:initView()
    self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

	local dragonWorldCupManager = require("game.dragonWorldCup.DragonWorldCupManager")
	self.worldCupInfo = dragonWorldCupManager.getWorldCupData()
    
	self.animationManager = ccb["DragonWorldCupS4LotView"]["mAnimationManager"]
	self.sign = nil 

	utils.requestServer('worldcup.sign', 
    nil, nil, function ( tbl )
			-- dump(tbl, "worldcup.sign", 10)
			self.sign = tbl.sign
			self:playAni()
    end, nil , function (tbl)
		self:call("closeSelf")
	end)

    return true
end

function S4LotView:addParticle(type)
	if type == 1 then
		local tmpStart1 = "UIGlow_UD_"
		local tmpStart2 = "UIGlow_LR_"
		local count = 3
		local offsetP = 87.0
		local offsetS = 1.5
		for i=1, count do
			if i ~= 2 then
				local par1 = ParticleController:call("createParticle", string.format( "%s%d",tmpStart1, i))
				par1:setPosition(ccp(0, offsetP))
				par1:setScaleX(offsetS)
				self.ui.m_nodeCardAniFinal:addChild(par1)

				local par2 = ParticleController:call("createParticle", string.format( "%s%d",tmpStart2, i))
				par2:setPosition(ccp(offsetP, 0))
				par2:setScaleY(offsetS)
				self.ui.m_nodeCardAniFinal:addChild(par2)
			end
		end
		
		for i=1, count do
			if i ~= 2 then
				local par1 = ParticleController:call("createParticle", string.format( "%s%d",tmpStart1, i))
				par1:setPosition(ccp(0, -offsetP))
				par1:setScaleX(offsetS)
				self.ui.m_nodeCardAniFinal:addChild(par1)

				local par2 = ParticleController:call("createParticle", string.format( "%s%d",tmpStart2, i))
				par2:setPosition(ccp(-offsetP, 0))
				par2:setScaleY(offsetS)
				self.ui.m_nodeCardAniFinal:addChild(par2)
			end
		end
	elseif type == 2 then
		for k=1, 8 do
			local par = ParticleController:call("createParticle", string.format( "ScienceOut_%d", k))
			self.ui.m_particleNode:addChild(par)
		end
	elseif type == 3 then
		for k=1, 4 do
			local par = ParticleController:call("createParticle", string.format( "Reversal_%d", k))
			self.ui.m_particleNode:addChild(par)
		end
	elseif type == 4 then
		for k=1, 8 do
			local par = ParticleController:call("createParticle", string.format( "Synthesis_%d", k))
			par:setScale(3.5)
			self.ui.m_particleNode2:addChild(par)
		end
	elseif type == 5 then
		local par2 = ParticleController:call("createParticle", "LevelUp_1")
		local par3 = ParticleController:call("createParticle", "LevelUp_7")
		self.ui.m_particleNode2:addChild(par2)
		self.ui.m_particleNode2:addChild(par3)
	end
end

function S4LotView:addFont()
	local config = "pve_fnt_boss.fnt"
	local label = cc.LabelBMFont:create(self.sign or "", config)
    if label ~= nil then
        self.ui.m_nodeSign:addChild(label)
    end
end

function S4LotView:playAni()
	self:runAction(utils.getDelayAction(1.5, function (  )
		local function callback4()
			self:call("closeSelf")
		end
		local function callback3()
			self.ui.m_nodeResult:setVisible(true)
			self.animationManager:setAnimationCompletedCallback(callback4)
			self.animationManager:runAnimationsForSequenceNamed("Result")
			self:addParticle(1)
			self:addParticle(2)
			self:addParticle(5)
			self:addFont()
			self.worldCupInfo.areaIndex = atoi(self.sign)
			self.sign = 0
        end
		local function callback2()
			local fade_out = cc.FadeOut:create(1.0)
			self.ui.m_nodeMain:runAction(cc.Sequence:create(fade_out,cc.CallFunc:create(callback3)))
        end
        local function callback1()
            self.animationManager:setAnimationCompletedCallback(callback2)
            self.animationManager:runAnimationsForSequenceNamed("Shuffle")
		end
		callback1()
	end ))
end

function S4LotView:updateSign(dict)
	local tbl = dictToLuaTable(dict)
	self.sign = tbl.sign
end

function S4LotView:onEnter()
    registerScriptObserver(self, self.updateSign, "MsgS4LotResult")
end

function S4LotView:onExit()
	unregisterScriptObserver(self, "MsgS4LotResult")
end

function S4LotView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function S4LotView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	if self.sign ~= nil then
		self:call("closeSelf")
	end
end

return S4LotView