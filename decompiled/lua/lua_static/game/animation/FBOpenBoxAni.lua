FBOpenBoxAni = class("FBOpenBoxAni",
	function()
		return cc.Node:create()
	end
)
FBOpenBoxAni.__index = FBOpenBoxAni

FBOpenBoxAniOwner = FBOpenBoxAniOwner or {}
ccb["FBOpenBoxAniOwner"] = FBOpenBoxAniOwner

function FBOpenBoxAni:create( _type )
	local ani = FBOpenBoxAni.new()
	if (ani:initFBOpenBoxAni(_type)) then
		return ani
	end
end

function FBOpenBoxAni:initFBOpenBoxAni( _type )
	local proxy = cc.CCBProxy:create()
	local ccbUri = "BaozangCoin_v2.ccbi"
	local aniNode = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	aniNode:registerScriptHandler(onNodeEvent)

  	self:addChild(aniNode)
  	self.animationManager = ccb["FBOpenBoxAniOwner"]["mAnimationManager"]
  	
  	self.m_type = _type
  	return true
end

function FBOpenBoxAni:onEnter()
	local function delete()
		self:onDelete()
	end
	self.animationManager:runAnimationsForSequenceNamed("Coin")
	self.animationManager:setAnimationCompletedCallback(delete)

	if (self.m_type == 1) then
		self.m_oneNode:setVisible(true)
	elseif (self.m_type == 2) then
		self.m_twoNode:setVisible(true)
	elseif (self.m_type == 5) then
		self.m_fiveNode:setVisible(true)
	elseif (self.m_type == 10) then
		self.m_tenNode:setVisible(true)
	else
		--do nothing
	end

	if (self.m_type >= 5) then
		self.m_mutiNode:setVisible(true)
	end
end

function FBOpenBoxAni:onExit()
	-- body
end

function FBOpenBoxAni:onDelete()
	self:delayRemoveFromParent()
	self = nil
end
