
 local AllianceDuelContributionRankCell = class("AllianceDuelContributionRankCell",
	function() 
		return cc.Layer:create()
	end
)

function AllianceDuelContributionRankCell:create(idx)
	local view = AllianceDuelContributionRankCell.new()
	Drequire("game.AllianceDuel.AllianceDuelContributionRankCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceDuelContributionRankCell:initView()
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()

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

function AllianceDuelContributionRankCell:onEnter( )

end

function AllianceDuelContributionRankCell:onExit( )
	
end

function AllianceDuelContributionRankCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_layerTouch, x, y) 
	and self.m_awardUid 
	and self.m_awardUid ~="" 
	and self.adCtrl:isAllianceLeader() 
	and (self.m_info.award == nil or self.m_info.award == "" ) then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function AllianceDuelContributionRankCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	local function confirm()
		self.adCtrl:requestData(self.adCtrl:getMsgStr("award"), {rewardId=self.id, awardUid=self.m_awardUid})
	end
	YesNoDialog:show(getLang("623947", getLang(self.giftName), self.m_name), confirm)
end

function AllianceDuelContributionRankCell:refreshCell(info, idx)
	dump(info, "AllianceDuelContributionRankCell:refreshCell", 10)
	self.m_info = info
	self.id = self.m_info.id
	self.giftName = self.adCtrl:getGiftNameById(self.id)
	self.m_awardUid = self.m_info.info.uid
	self.m_name = self.m_info.info.name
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

	local head = info.info.pic or "g044"
	head = head .. ".png"
	local uid = info.info.uid
	local picVer = info.info.picVer
	local picfraId = info.info.picfraId
	self.ui.m_headNode:removeAllChildren()
	local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
	self.ui.m_headNode:addChild(picSpr)
	self.ui.m_lblName:setString(info.info.name)
	self.ui.m_lblNum:setString(getLang("623950", info.sumScore))
	if self.m_info.award and self.m_info.award ~= "" then
		self.ui.m_lblGiftDes:setVisible(true)
		self.ui.m_lblNum:setPositionY(80)
		local giftName = self.adCtrl:getGiftNameById(self.m_info.award)
		self.ui.m_lblGiftDes:setString(getLang("623951", getLang(giftName)))
	else
		self.ui.m_lblNum:setPositionY(55)
		self.ui.m_lblGiftDes:setVisible(false)
	end
end

return AllianceDuelContributionRankCell