local KingdomTransNodeIcons = class("KingdomTransNodeIcons", cc.Layer)

function KingdomTransNodeIcons:create(actId)
	local node = KingdomTransNodeIcons.new(actId)
	Drequire("game.FestivalActivities.kingdomTrans.KingdomTransNodeIcons_ui"):create(node)
	if node:initNode() then return node end
end

function KingdomTransNodeIcons:ctor(actId)
	self.actId = actId
end

function KingdomTransNodeIcons:initNode()
	self.ui.m_name1:setString(getLang("650227"))
	self.ui.m_name2:setString(getLang("650220"))
	self.ui.m_nameLabel:setString(getLang("650292"))
	
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	
	local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("KingdomTransNodeIcon.png") 
	if frame1 then
		self.ui.m_icon1Node:removeAllChildren()

		local icon1 = cc.Sprite:createWithSpriteFrame(frame1)
		self.ui.m_icon1Node:addChild(icon1)
	end

	local frame2 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("item201.png") 
	if frame2 then
		self.ui.m_icon2Node:removeAllChildren()

		local icon2 = cc.Sprite:createWithSpriteFrame(frame2)
		self.ui.m_icon2Node:addChild(icon2)
	end

	return true
end

--聊天
function KingdomTransNodeIcons:onBtn1Click( )
	local view = Drequire("game.FestivalActivities.kingdomTrans.KingdomTransExplainView"):create()
	PopupViewController:addPopupInView(view)
    self:closeSelf()
end

--好感
function KingdomTransNodeIcons:onBtn2Click()
	local actID = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance().actID or ""
    local pointStr = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actID , "para1"),";")
    if #pointStr >1 then
    	
    	
    	local index = WorldController:call("getIndexByPoint", cc.p(tonumber(pointStr[1]),tonumber(pointStr[2])))
    	 local point = WorldController:call("getPointByIndex", tonumber(index))
    	CCCommonUtilsForLua.jumpToTarget(11,index)
    end

    self:closeSelf()
end

function KingdomTransNodeIcons:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode,x,y) then
		self.onTouch = true
	else
		self.onTouch = false
	end

	return true
end

function KingdomTransNodeIcons:onTouchMoved(x, y)
	
end

function KingdomTransNodeIcons:onTouchEnded(x, y)
	if not self.onTouch then self:closeSelf() end
end

function KingdomTransNodeIcons:closeSelf( )
	self:removeFromParent()
end

return KingdomTransNodeIcons