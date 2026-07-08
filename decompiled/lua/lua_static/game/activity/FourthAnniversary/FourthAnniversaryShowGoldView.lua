
FourthAnniversaryShowGoldView = class("FourthAnniversaryShowGoldView",function ()
	return PopupBaseView:create()
end)

FourthAnniversaryShowGoldView.__index = FourthAnniversaryShowGoldView

function FourthAnniversaryShowGoldView:create(getGold,gold)
	local view = FourthAnniversaryShowGoldView.new()
	require("game.activity.FourthAnniversary.FourthAnniversaryShowGoldView_ui"):create(view)
	if view:initView(getGold,gold) then
		return view
	end
end

function FourthAnniversaryShowGoldView:initView(getGold,gold)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)


	local pic = CCLoadSprite:call("createSprite", "BG_4year_gold.png")
	self.ui.m_picNode:addChild(pic)
	self.m_goldNum = getGold
	self.m_gold = gold

	local hyperText = getLang("110258",tostring(self.m_goldNum))
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(450,0),true)
    dateLabel:setAnchorPoint(cc.p(0.5,0.5))

    self.ui.m_labelBtn2:setString(getLang("110261"))
	self.ui.m_centerNode:addChild(dateLabel)

	return true
end

function FourthAnniversaryShowGoldView:onClickSure()
	--关闭活动界面
	CCSafeNotificationCenter:postNotification("msg.FourthAnniversaryBlessView.close")

	--飞金币，金币数量变化
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(tostring(self.m_gold)), "gold")
	CCSafeNotificationCenter:postNotification("MSG_show_gold_fly",dict)
	self:closeView()
end

function FourthAnniversaryShowGoldView:closeView( )
	self:call("closeSelf")
end

function FourthAnniversaryShowGoldView:onEnter()
	
end

function FourthAnniversaryShowGoldView:onExit()
	
end

function FourthAnniversaryShowGoldView:onTouchBegan(x,y)
	if not isTouchInside(self.ui.m_touchLayer,x,y) then
		self:onClickSure()
	end
end

function FourthAnniversaryShowGoldView:onTouchEnded(x,y)
	-- body
end

return FourthAnniversaryShowGoldView