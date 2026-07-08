local TotemRange = class("TotemRange", function (  )
	-- return cc.Sprite:createWithSpriteFrameName("ArrowTower_blue.png")
	-- local frame = CCLoadSprite:call("loadResource", "allianceLine_blue.png")
	return cc.Node:create()
end)

function TotemRange:ctor( range )
	MyPrint("TotemRange:ctor ", range)
	self.range = range
	-- self:setOpacity(0)
	self:setAnchorPoint(cc.p(0, 0))
	MyPrint("sprite sprite sfd")
	local frame = CCLoadSprite:call("loadResource", "allianceLine_blue.png")

	if nil == frame then
		return
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX((i - 1) * 256 * 0.5)
		spr:setPositionY((range - i) * 128 * 0.5)
		self:addChild(spr)
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX((i - 1) * 256 * 0.5)
		spr:setPositionY(-(range - i) * 128 * 0.5)
		spr:setScaleY(-1)
		self:addChild(spr)
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX(-(i - 1) * 256 * 0.5)
		spr:setPositionY((range - i) * 128 * 0.5)
		spr:setScaleX(-1)
		self:addChild(spr)
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX(-(i - 1) * 256 * 0.5)
		spr:setPositionY(-(range - i) * 128 * 0.5)
		spr:setScaleX(-1)
		spr:setScaleY(-1)
		self:addChild(spr)
	end

	local spr = CCLoadSprite:call("createSprite", "blue_block_spiculate.png")
	spr:setOpacity(80)
	spr:setScale(range)
	spr:setPositionY(50 / 9 * range)
	self:addChild(spr, -1)
end

return TotemRange