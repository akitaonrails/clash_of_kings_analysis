ParticleFireAni = class("ParticleFireAni",
	function()
		return cc.Layer:create()
	end
)
ParticleFireAni.__index = ParticleFireAni

function ParticleFireAni:create()
	local view = ParticleFireAni.new()
	view:initView()
	return view
end

function ParticleFireAni:initView()
	print("ParticleFireAni initView start")
	self.m_clickNode = CCLoadSprite:call("createScale9Sprite", "8999")
	self.m_clickNode:setOpacity(2)
	self.m_clickNode:setContentSize(CCSizeMake(120, 120))
	self:addChild(self.m_clickNode, -100)

	self.m_paticleNode = cc.Node:create()
	self:addChild(self.m_paticleNode)

	self.m_clickParNode = cc.Node:create()
	self:addChild(self.m_clickParNode)

	self.m_first = true

	for i = 1, 4, 1 do
		local str = string.format("UiFire_%d", i)
		local particle = ParticleController:call("createParticle", str)
		self.m_paticleNode:addChild(particle)
	end
	self.m_touchTime = 0

	print("ParticleFireAni initView middle")

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	print("ParticleFireAni initView end")
end

function ParticleFireAni:onTouchBegan(x, y)
	local current = os.time()
	if (current - self.m_touchTime > 200) then
		self.m_touchTime = current
		return true
	end
	return false
end

function ParticleFireAni:onTouchEnded(x, y)
	local gapTime = os.time() - self.m_touchTime
	if isTouchInside(self.m_clickNode, x, y) then
		local file = "FireGrow"
		local rand = math.random(0, math.huge) % 10000000
		local size = self.m_paticleNode:getChildren()
		if (rand % 2 == 0 and (not self.m_first) and size > 0) then
			file = "FireFlicker"
			self.m_paticleNode:removeAllChildren()
		else
			local num = self.m_paticleNode:getChildrenCount()
			if (num == 0) then
				for i = 1, 4, 1 do
					local str = string.format("UiFire_%d", i)
					local particle = ParticleController:call("createParticle", str)
					if self.m_first then
						particle:setScale(1.5)
					end
					self.m_paticleNode:addChild(particle)
				end
			end
			self.m_first = false
		end

		for i = 1, 4, 1 do
			local str = string.format("%s_%d", file, i)
			local particle = ParticleController:call("createParticle", str)
			self.m_clickParNode:addChild(particle)
		end
	end
end