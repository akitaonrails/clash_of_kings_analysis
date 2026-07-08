local NationalWarFightOccupyReward = class("NationalWarFightOccupyReward",
	function()
		return PopupBaseView:create()
	end
)

function NationalWarFightOccupyReward:create(rewardData, buffData)
	local view = NationalWarFightOccupyReward.new()
	Drequire("game.NationalWar.NationalWarFightOccupyReward_ui"):create(view, 1)
	if view:initView(rewardData, buffData) then
		return view
	end
end

function NationalWarFightOccupyReward:initView(rewardData, buffData)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local sourceData = {}
	for index = 1, #rewardData do
		local id = rewardData[index].value.id
		local des = CCCommonUtilsForLua:call("getPropById", id, "name")
		table.insert(sourceData, {itemId = rewardData[index].value.id, desc = des})
	end
	self.ui:setTableViewDataSource("m_listTableView", sourceData)

	for i = 1, #buffData do
		buffData[i].scale = 1
	end
	self.ui:setTableViewDataSource("m_buffTable", buffData)

	self.ui.m_titleLabel:setString(getLang("9200783"))
	self.ui.m_desLabel:setString(getLang("9200785"))

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

function NationalWarFightOccupyReward:onEnter( )

end

function NationalWarFightOccupyReward:onExit( )
	
end

function NationalWarFightOccupyReward:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function NationalWarFightOccupyReward:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function NationalWarFightOccupyReward:onCloseButtonClick()
	self:call("closeSelf")
end

return NationalWarFightOccupyReward