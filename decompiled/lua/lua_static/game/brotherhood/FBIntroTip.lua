FBIntroTip = class("FBIntroTip",
	function()
		return cc.Node:create()
	end
)
FBIntroTip.__index = FBIntroTip

function FBIntroTip:create(up, pos, tipStr, icon)
	local tip = FBIntroTip.new()
	if (tip:initNode(up, pos, tipStr, icon)) then
		return tip
	end
end

function FBIntroTip:initNode(up, pos, tipStr, icon)
	self.m_up = up
	self.m_pos = pos
	self.m_tipStr = tipStr
	self.icon = icon
	self.m_delayTime = 0
	self.m_showTime = 0
	self.m_tipsType = 0

	local proxy = cc.CCBProxy:create()
	local ccbUri = "FBIntroTip.ccbi"
	local ccbNode = CCBReaderLoad(ccbUri, proxy, self)
	local size = ccbNode:getContentSize()
	self:addChild(ccbNode)
	self:setContentSize(size)


	self.m_tip:setString(self.m_tipStr)

	local height = self.m_tip:getContentSize().height

	--self.m_tip = tolua.cast(self.m_tip, "cc.LabelIF")
	local scaleY = self.m_tip:getScaleY()
	--self.m_tip = tolua.cast(self.m_tip, "cc.LabelTTF")

	local textH = height * scaleY + 40

	if (self.m_up) then
		self.m_arrow:setRotation(90)
	else
		self.m_arrow:setRotation(-90)
	end

	self.m_arrow:setPosition(self.m_pos)

	MyPrint("m_icon", self.m_icon)
	if (self.m_icon and self.m_icon ~= "" and self.m_iconNode) then
		self.m_tip:setDimensions(380, 0)
		textH = math.max(textH, 200)

		local spr = CCLoadSprite:call("createSprite", self.m_icon)
		spr:setPositionY(textH / 2)
		self.m_iconNode:addChild(spr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 120, false)
		self.m_bg:setInsetBottom(30)
		self.m_bg:setInsetTop(30)
		self.m_bg:setInsetLeft(30)
		self.m_bg:setInsetRight(30)
		self.m_bg:setContentSize(CCSizeMake(520, textH))
		self.m_tip:setPosition(ccp(120 + 380 / 2, textH / 2))
		self.m_tip:setHorizontalAlignment(0)
	elseif (textH > self.m_bg:getContentSize().height) then
		self.m_bg:setInsetBottom(30)
		self.m_bg:setInsetTop(30)
		self.m_bg:setInsetLeft(30)
		self.m_bg:setInsetRight(30)
		self.m_bg:setContentSize(CCSizeMake(self.m_bg:getContentSize().width, textH))
		self.m_tip:setPositionY(textH / 2)

		if (self.m_up) then
			self.m_arrow:setPosition(ccp(self.m_pos.x, textH + 10))
		else
			self.m_arrow:setPosition(ccp(self.m_pos.x, self.m_arrow:getPositionY()))
		end
	end

	self.m_tipsType = -1
	self.m_isAutoAjust = false
	return true
end