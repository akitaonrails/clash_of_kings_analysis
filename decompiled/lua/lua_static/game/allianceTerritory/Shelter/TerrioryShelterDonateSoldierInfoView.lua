-- 援护所捐兵详情
local TerrioryShelterDonateSoldierInfoView = class("TerrioryShelterDonateSoldierInfoView",
	function()
		return PopupBaseView:create()
	end
)

function TerrioryShelterDonateSoldierInfoView:create(params1, params2)
	local view = TerrioryShelterDonateSoldierInfoView.new()
	Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateSoldierInfoView_ui"):create(view, 1)
	if view:initView(params1, params2) then
		return view
	end
end

function TerrioryShelterDonateSoldierInfoView:initView(params1, params2)
	self.troopData = {}
	self.troopData[1] = self:analysisData(params1)
	self.troopData[2] = self:analysisData(params2)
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

	self:onBtnLeft()
	return true
end

-- 解析部队信息
function TerrioryShelterDonateSoldierInfoView:analysisData(params)
	local troopData = {}
	for k, v in pairs(params or {}) do
		if atoi(v) > 0 then
			local tempInfo = {
				itemId = k,
				itemNum = atoi(v),
				itemType = 3,
			}
			table.insert(troopData, #troopData + 1, tempInfo)
		end
	end
	table.sort( troopData, function (a, b)
		return a.itemNum > b.itemNum
	end )

	local dataNew = {}
	local oneArrData = {}
	for i=1, #troopData do
		if i%2 == 0 then
			table.insert( oneArrData, #oneArrData + 1, troopData[i] )
			table.insert( dataNew, #dataNew + 1, oneArrData )
			oneArrData = {}
		else
			table.insert( oneArrData, #oneArrData + 1, troopData[i] )
			if i == #troopData then
				table.insert( dataNew, #dataNew + 1, oneArrData )
				oneArrData = {}
			end
		end
	end

	return dataNew
end

function TerrioryShelterDonateSoldierInfoView:onEnter( )
	
end

function TerrioryShelterDonateSoldierInfoView:onExit( )
	
end

function TerrioryShelterDonateSoldierInfoView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TerrioryShelterDonateSoldierInfoView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TerrioryShelterDonateSoldierInfoView:onCloseButtonClick()
	self:call("closeSelf")
end

function TerrioryShelterDonateSoldierInfoView:setViewByTab(tab)
	if tab == self.m_tab then 
		return
	end
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)

	local sourceData = self.troopData[self.m_tab]
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function TerrioryShelterDonateSoldierInfoView:onBtnLeft()
	self:setViewByTab(1)
end

function TerrioryShelterDonateSoldierInfoView:onBtnRight()
	self:setViewByTab(2)
end

return TerrioryShelterDonateSoldierInfoView