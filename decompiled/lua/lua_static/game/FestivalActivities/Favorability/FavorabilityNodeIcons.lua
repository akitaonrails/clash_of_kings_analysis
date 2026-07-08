local FavorabilityNodeIcons = class("FavorabilityNodeIcons", cc.Layer)

function FavorabilityNodeIcons:create(actId)
	local node = FavorabilityNodeIcons.new(actId)
	Drequire("game.FestivalActivities.Favorability.FavorabilityNodeIcons_ui"):create(node)
	if node:initNode() then return node end
end

function FavorabilityNodeIcons:ctor(actId)
	self.actId = actId
end

function FavorabilityNodeIcons:initNode()
	self.ui.m_name1:setString(getLang("650155"))
	self.ui.m_name2:setString(getLang("650156"))
	self.ui.m_nameLabel:setString(getLang("650161"))
	
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	
	local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("merchantChat.png") 
	if frame1 then
		self.ui.m_icon1Node:removeAllChildren()

		local icon1 = cc.Sprite:createWithSpriteFrame(frame1)
		self.ui.m_icon1Node:addChild(icon1)
	end

	local frame2 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("favorability.png") 
	if frame2 then
		self.ui.m_icon2Node:removeAllChildren()

		local icon2 = cc.Sprite:createWithSpriteFrame(frame2)
		self.ui.m_icon2Node:addChild(icon2)
	end

	return true
end

--聊天
function FavorabilityNodeIcons:onBtn1Click( )
	local view = Drequire("game.FestivalActivities.Favorability.FavorabilityTaskView"):create(self.actId)
    PopupViewController:addPopupView(view)
    self:closeSelf()
end

--好感
function FavorabilityNodeIcons:onBtn2Click()
    local view = Drequire("game.FestivalActivities.Favorability.FavorabilityMainView"):create(self.actId)
    PopupViewController:addPopupInView(view)
    self:closeSelf()
end

function FavorabilityNodeIcons:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode,x,y) then
		self.onTouch = true
	else
		self.onTouch = false
	end

	return true
end

function FavorabilityNodeIcons:onTouchMoved(x, y)
	
end

function FavorabilityNodeIcons:onTouchEnded(x, y)
	if not self.onTouch then self:closeSelf() end
end

function FavorabilityNodeIcons:closeSelf( )
	self:removeFromParent()
end

return FavorabilityNodeIcons