
-- 世界杯S4 历史战绩view
local S4HistoryRecordView = class("S4HistoryRecordView",
	function()
		return PopupBaseView:create()
	end
)

function S4HistoryRecordView:create(params)
	local view = S4HistoryRecordView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4HistoryRecordView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function S4HistoryRecordView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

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
	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	CCLoadSprite:call("loadDynamicResourceByName", "worldCupBuilding_face")

	utils.requestServer('worldcup.history', 
    nil, nil, function ( tbl )
			-- dump(tbl, "worldcup.history", 10)
            self:refreshView(tbl)
	end )

	return true
end

function S4HistoryRecordView:refreshView(tbl)
    if tbl.match then
		for k, v in ipairs(tbl.match) do
			v.team[1].isWin = atoi(v.team[1].score) >= atoi(v.team[2].score)
			v.team[2].isWin = atoi(v.team[1].score) < atoi(v.team[2].score)
			if not string.isNilOrEmpty(v.crystalMine) then
				v.team[1].crystalMine = v.crystalMine == v.team[1].allianceId
				v.team[2].crystalMine = v.crystalMine == v.team[2].allianceId
			end
			
			if v.team[2].allianceId == self.dwcs4Ctrl:getSelfAllianceId() then
				local temp1 = v.team[1]
				v.team[1] = v.team[2]
				v.team[2] = temp1
			end
		end
		local sourceData = tbl.match
		table.sort( sourceData, function (a, b)
			if atoi(a.type) == atoi(b.type) then
				return tonumber(a.time) > tonumber(b.time)
			else
				return atoi(a.type) > atoi(b.type)
			end
		end )
		self.ui:setTableViewDataSource("m_listTableView", sourceData)
	end
end

function S4HistoryRecordView:onEnter( )
	
end

function S4HistoryRecordView:onExit( )
	
end

function S4HistoryRecordView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function S4HistoryRecordView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

return S4HistoryRecordView