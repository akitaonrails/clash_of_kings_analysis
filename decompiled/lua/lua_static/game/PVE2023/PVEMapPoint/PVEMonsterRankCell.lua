
 local PVEMonsterRankCell = class("PVEMonsterRankCell",
	function() 
		return cc.Layer:create()
	end
)
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

function PVEMonsterRankCell:create(idx)
	local view = PVEMonsterRankCell.new()
	Drequire("game.PVE2023.PVEMapPoint.PVEMonsterRankCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function PVEMonsterRankCell:initView()
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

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

function PVEMonsterRankCell:onEnter( )

end

function PVEMonsterRankCell:onExit( )
	
end

function PVEMonsterRankCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_sprBg1, x, y) and self.info.showType == 1 then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function PVEMonsterRankCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.info.showType == 1 then
		PVEMapCtl:getMonsterRankData(self.info.rankType, self.info.monsterIds, self.info.monsterConfig)
	end
end

function PVEMonsterRankCell:refreshCell(info, idx)
	-- dump(info, "PVEMonsterRankCell:refreshCell", 10)
	self.info = info
	self.ui.m_node1:setVisible(info.showType == 1)
	self.ui.m_node2:setVisible(info.showType == 2)
	if info.showType == 1 then
		self.ui.m_titleLabel1:setString(getLang(info.name))
		self.ui.m_pIconBg:setSpriteFrame(utils.getSafeSpriteFrame(info.icon .. ".png", "blankFrame.png"))
	else
		local rankNum = idx + 1
		local ret = CCLoadSprite:call("getSF", "Alliance_Ranking"..(rankNum+1)..".png")
		if ret then
			self.ui.m_sprRank:setVisible(true)
			self.ui.m_numText:setVisible(false)
			self.ui.m_sprRank:setSpriteFrame(ret)
		else
			self.ui.m_sprRank:setVisible(false)
			self.ui.m_numText:setVisible(true)
			self.ui.m_numText:setString(tostring(rankNum))
		end
		self.ui.m_headNode:removeAllChildren()
		if info.pic and info.picVer then
			local head = info.pic or "g044"
			head = head .. ".png"
			local uid = info.puid
			local picVer = info.picVer
			local picfraId = info.picfraId or ""
			self.ui.m_headNode:removeAllChildren()
			local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
			self.ui.m_headNode:addChild(picSpr)
		end
		if info.type == 1 then
			self.ui.m_text2:setString(info.name)
			self.ui.m_text3:setString(info.atkTime)
			self.ui.m_text4:setString(CC_CMDITOA(atoi(info.score)))
		elseif info.type == 2 then
			self.ui.m_text2:setString("#" .. info.sid)
			self.ui.m_text4:setDimensions(120, 0)
			self.ui.m_text4:setString(CCCommonUtilsForLua:call("timeStampToDate", atoi(info.killTime)/1000))
		else
			self.ui.m_text2:setString(info.name)
			self.ui.m_text3:setString("#" .. info.sid)
			self.ui.m_text4:setString(CC_CMDITOA(atoi(info.score)))
		end
	end
end

return PVEMonsterRankCell