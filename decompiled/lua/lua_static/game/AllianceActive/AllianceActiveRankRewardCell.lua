
 local AllianceActiveRankRewardCell = class("AllianceActiveRankRewardCell",
	function() 
		return cc.Layer:create()
	end
)

function AllianceActiveRankRewardCell:create(idx)
	local view = AllianceActiveRankRewardCell.new()
	Drequire("game.AllianceActive.AllianceActiveRankRewardCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceActiveRankRewardCell:initView()
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()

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

	return true
end

function AllianceActiveRankRewardCell:onEnter( )

end

function AllianceActiveRankRewardCell:onExit( )
	
end

function AllianceActiveRankRewardCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_layerTouch, x, y) then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function AllianceActiveRankRewardCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
end

function AllianceActiveRankRewardCell:refreshCell(info, idx)
	-- dump(info, "AllianceActiveRankRewardCell:refreshCell", 10)
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
	local itemData = info
	itemData.type = 0
	itemData.itemId = info.value.id
	itemData.desScale = 1
	itemData.num = info.value.num
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 75, nil, self.ui.m_iconNumLabel, nil, true)
	if info.curLv and info.lv then
		self.ui.m_nodeLock:setVisible(info.curLv < info.lv)
		self.ui.m_lblLockLv:setString(getLang("4200150", info.lv))
	end
	
	if info.bigNum then
		self.ui.m_iconNumLabel:setString("x" .. CC_ITOA_K(math.floor(info.value.num)))
	end
end

return AllianceActiveRankRewardCell