-- 巨龙战役建筑提示页
local DragonTileTipsView = class("DragonTileTipsView",
	function()
		return PopupBaseView:create()
	end
)
DragonTileTipsView.__index = DragonTileTipsView

function DragonTileTipsView:create(params)
	local view = DragonTileTipsView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TipsNewViewLua.ccbi",0,nil,true)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonTileTipsView:initView(params)
	if not params.text or params.text == ""then
        params.text = "Loading..."
    end
	local viewSize = self.ui.m_nodeDesc:getContentSize()
	local fSize = params.fontSize or 20
	local contentLabel = cc.Label:createWithSystemFont(params.text, "Helvetica", fSize, cc.size(0.0,0))
	contentLabel:setSystemFontSize(params.fontSize or 20)
	contentLabel:setColor(params.color or cc.c3b(255, 255, 255))
	contentLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
	contentLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	contentLabel:setDimensions(viewSize.width, 0)
	contentLabel:setAnchorPoint(cc.p(0,0))
	local contentSize = contentLabel:getContentSize()
	if contentSize.height < viewSize.height then
		self.ui.m_nodeDesc:setContentSize(contentSize)
		viewSize = contentSize
	end
	self.ui.m_nodeDesc:setPositionY(viewSize.height*0.5+15)
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)
	local posY = string.isNilOrEmpty(params.tips) and 0 or 35
	scrollView:setPosition(cc.p(0,posY))
	local mainNode = cc.Node:create()
	scrollView:addChild(mainNode)
	mainNode:addChild(contentLabel)
	mainNode:setPosition(cc.p(0, 0))
	scrollView:setContentSize(contentSize)
	scrollView:setContentOffset(CCPoint(0, self.ui.m_nodeDesc:getContentSize().height - contentSize.height))
	scrollView:setTouchEnabled(contentSize.height > viewSize.height)

	self:addExtTips(params.tips)
	registerTouchHandler(self)
	return true
end

function DragonTileTipsView:addExtTips(tips)
	if string.isNilOrEmpty(tips) then return end
	self.ui.m_nodeExtInfo:setVisible(true)
	local nodeBuff = CCNode:create()
	local picBuffBg = CCLoadSprite:call("createSprite", "new_iconBg.png")
	local picBuff = CCLoadSprite:call("createSprite", "DBSE_jiantou.png")
	picBuffBg:setScale(0.8)
	picBuff:setScale(0.7)
	nodeBuff:addChild(picBuffBg)
	nodeBuff:addChild(picBuff)
	nodeBuff:setPosition(ccp(-158, -20))
	self.ui.m_nodeExtInfo:addChild(nodeBuff)

	local extWidth = 380
    local extHeight = 90
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(cc.size(extWidth,extHeight))
	scrollView:ignoreAnchorPointForPosition(true)
	local extBuffNode = CCNode:create()
	
	local extBuffTbl = string.splitNSep(tips, "|;" )
	local count = #extBuffTbl
	for index, value in ipairs(extBuffTbl) do
		if #value > 2 then
			local str = getLang(value[1], value[2])
			local label = cc.Label:createWithSystemFont(str, "Helvetica", 18, cc.size(0.0,0))
			local strColor = value[3]=="0" and cc.c3b(124,230,87) or cc.c3b(223,41,44)
			label:setColor(strColor)
			label:setDimensions(extWidth, 0)
			label:setAlignment(cc.TEXT_ALIGNMENT_LEFT)
			label:setPosition(ccp(0,36*(count+1-index)))
			label:setAnchorPoint(cc.p(0, 0.5))
			extBuffNode:addChild(label)
		end
	end	
	scrollView:setPosition(cc.p(-105,-extHeight*0.5-25))
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:addChild(extBuffNode)
	local eHeight = count * 36
	local offset = scrollView:getContentOffset()
	scrollView:setContentSize(cc.size(extWidth, eHeight+10))
	scrollView:setContentOffset(ccp(0, extHeight-eHeight-20))
	scrollView:setTouchEnabled(#extBuffTbl > 2)
    self.ui.m_nodeExtInfo:addChild(scrollView)
end

function DragonTileTipsView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_buildBG, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end
	return false
end

function DragonTileTipsView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

return DragonTileTipsView
