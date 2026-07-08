

local BeginnerJoinAllianceCell = class("BeginnerJoinAllianceCell", cc.Layer)

function BeginnerJoinAllianceCell:create()
	local cell = BeginnerJoinAllianceCell.new()
	Drequire("game.BeginnerStory.alliance.BeginnerJoinAllianceCell_ui"):create(cell)
	cell:initView()
	return cell
end

function BeginnerJoinAllianceCell:initView()
	local function touchHandle( eventType, x, y )
		MyPrint("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			self:onTouchEnded(x, y)
		end
	end
	
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(false)

	LuaScriptGuideController:getInstance():addUI("NewGuide_Alliance_Choose_INF_1", self.ui.touchLayer);
end

function BeginnerJoinAllianceCell:onTouchBegan(x, y)
	self.m_touchPos = ccp(x, y)
	if (self.ui.m_touchNode and isTouchInside(self.ui.m_touchNode, x, y)) then
		return true
	end

	return false
end

function BeginnerJoinAllianceCell:onTouchEnded(x, y)
	local inside1 = isTouchInside(self.ui.m_touchNode, x, y)
	local inside2 = isTouchInside(self.ui.m_clickNode, x, y)
	local move = math.abs(self.m_touchPos.y - y)
	if (self.ui.m_touchNode and inside1 and inside2 and (move < 30) and self.m_info) then
		local BeginnerCheckNewAllianceInfoView = Drequire("game.BeginnerStory.alliance.BeginnerCheckNewAllianceInfoView"):create(self.m_info)
		PopupViewController:addPopupInView(BeginnerCheckNewAllianceInfoView)
	end
end


function BeginnerJoinAllianceCell:refreshCell(info, idx)

	self.m_info = info
    dump(info)
    

    local str = "(" .. info.shortName .. ")" .. info.name
    self.ui.m_nameTxt:setString(str)
    self.ui.m_leaderTxt:setString( info.leader )
    self.ui.m_allianceNumTxt:setString(string.format("%d/%d", info.currentNum, info.maxNum))
    self.ui.m_forceTxt:setString( CC_CMDITOA(info.totalForce) )

    local icon = info.getAllianceIcon
	local flag = AllianceFlagPar:call("create", icon)
	flag = tolua.cast(flag, "cc.Node")
	self.ui.m_allianceIcon:addChild(flag, 0, 444)
    self.ui.m_language:setString(getLang("115600"))

    self.ui.m_appNode:setVisible(false)
	self.ui.bntRevoke:setVisible(false)
	self.ui.m_btnJoin:setVisible(false)
	self.ui.m_applyBtn:setVisible(false)
	self.ui.m_language:setVisible(true)

	self.ui.bntRevoke:setEnabled(false)
	self.ui.m_applyBtn:setEnabled(false)
	self.ui.m_btnJoin:setEnabled(false)

end


return BeginnerJoinAllianceCell
