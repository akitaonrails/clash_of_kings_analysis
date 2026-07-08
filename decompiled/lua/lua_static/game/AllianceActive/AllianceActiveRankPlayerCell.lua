
 local AllianceActiveRankPlayerCell = class("AllianceActiveRankPlayerCell",
	function() 
		return cc.Layer:create()
	end
)

function AllianceActiveRankPlayerCell:create(idx)
	local view = AllianceActiveRankPlayerCell.new()
	Drequire("game.AllianceActive.AllianceActiveRankPlayerCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceActiveRankPlayerCell:initView()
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

function AllianceActiveRankPlayerCell:onEnter( )

end

function AllianceActiveRankPlayerCell:onExit( )
	
end

function AllianceActiveRankPlayerCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_layerTouch, x, y) then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function AllianceActiveRankPlayerCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
end

function AllianceActiveRankPlayerCell:refreshCell(info, idx)
	-- dump(info, "AllianceActiveRankPlayerCell:refreshCell", 10)
	self.m_info = info
	local rankNum = idx + 1
	local ret = CCLoadSprite:call("getSF", "Alliance_Ranking"..(rankNum+1)..".png")
	if ret then
		self.ui.m_sprRank:setVisible(true)
		self.ui.m_rankLabel:setVisible(false)
		self.ui.m_sprRank:setSpriteFrame(ret)
	else
		self.ui.m_sprRank:setVisible(false)
		self.ui.m_rankLabel:setVisible(true)
		self.ui.m_rankLabel:setString(tostring(rankNum))
	end

	self.ui.m_headNode:removeAllChildren()
	local head = self.m_info.pic or "g044"
	head = head .. ".png"
	local uid = self.m_info.uid
	local picVer = self.m_info.picVer
	local picfraId = self.m_info.picfraId
	self.ui.m_headNode:removeAllChildren()
	local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
	self.ui.m_headNode:addChild(picSpr)

	self.ui.m_lblName:setString(self.m_info.name or "")
	self.ui.m_lblWeekNum:setString(self.m_info.curScore or "0")
	self.ui.m_lblHistoryNum:setString(self.m_info.hisScore or "0")

	self.ui.m_nodeNew:setVisible(self.m_info.beNew == "1")
	local curLanguage = LocalController:call("getLanguageFileName")
	local sf = nil
	if curLanguage == "zh_CN" then
		sf = CCLoadSprite:call("getSF", "cn_newicon.png")
	else
		sf = CCLoadSprite:call("getSF", "NewProp_2.png")
	end
	if sf then
		self.ui.m_sprNewIcon:setSpriteFrame(sf)
		self.ui.m_sprNewIcon1:setSpriteFrame(sf)
	end
end

return AllianceActiveRankPlayerCell