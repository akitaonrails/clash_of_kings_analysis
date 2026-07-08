-- 天空之境-战斗日志
local Utils = Drequire('game.formationTrain.utils.Utils')

local TheHeavensFightLogView = class("TheHeavensFightLogView", function( )
	return PopupBaseView:create()
end)

function TheHeavensFightLogView:create()
	local view = TheHeavensFightLogView.new()
	Drequire("game.TheHeavens.TheHeavensFightLogView_ui"):create(view, 0)
	if view:initView() then return view end
end

function TheHeavensFightLogView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIslandIcon_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensMonsterIcon_face")
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.listData = {}
	self:createTableView()
	self.thCtrl:requestTheHeavensFightLog()
	registerTouchHandler(self)
	
	return true
end

function TheHeavensFightLogView:onEnter()
	registerScriptObserver(self, self.updateView, "MsgTheHeavensFightLogCommand")
end

function TheHeavensFightLogView:onExit()
	unregisterScriptObserver(self, "MsgTheHeavensFightLogCommand")
end

function TheHeavensFightLogView:updateView(params)
	local tbl = type(params) == 'table' and params or dictToLuaTable(params)
	self.m_data = tbl
	self:parseData(tbl)
	self.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.listData))
	if self.m_tableView then 
		self.m_tableView:reloadData() 
	end
end

function TheHeavensFightLogView:parseData(tbl)
	local fightLogsData = tbl.fightLogs or {}
	local tempData = {}
	for key, value in pairs(fightLogsData) do
		local exploreUuid = value.exploreUuid
		if not string.isNilOrEmpty(exploreUuid) then
			if not tempData[exploreUuid] then
				tempData[exploreUuid] = {}
			end
			table.insert(tempData[exploreUuid], value)
		end
	end

	local listData = {}
	for k2, v2 in pairs(tempData) do
		table.sort(v2, function (a, b)
			return tonumber(a.index) < tonumber(b.index)
		end)
		local vTime = v2[1] and atoi(v2[1].time) or 0
		table.insert(listData, {celldata=v2,time=vTime})
	end
	table.sort(listData, function (a, b)
        return tonumber(a.time) > tonumber(b.time)
    end)

	local data = {}
	for index, v1 in ipairs(listData) do
		for index2, v2 in ipairs(v1.celldata or {}) do
			table.insert(data, v2)
		end 
	end 
	self.listData = data
end

function TheHeavensFightLogView:gridAtIndex(tab, idx)
	if (idx >= #self.listData) then 
		return 
	end
	local cell = tab:dequeueGrid()
	local data = self.listData[idx + 1]
	if not cell then
		cell = Drequire("game.TheHeavens.TheHeavensFightLogCell"):create()
	end
	cell:refreshCell(data, idx) 
	return cell
end

function TheHeavensFightLogView:numberOfCellsInTableView(tab)
	return #self.listData
end

function TheHeavensFightLogView:numberOfGridsInCell(tab)
	return 1
end

function TheHeavensFightLogView:createTableView()
	self.ui.m_nodeTableView:removeAllChildren()
	local listSize = self.ui.m_nodeTableView:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_nodeTableView:addChild(self.m_tableView)

	self.m_tableView:reloadData()
end

function TheHeavensFightLogView:gridSizeForTable(tab, idx)
	if idx ~= nil then
		local data = self.listData[idx + 1]
		local vHeight = string.isNilOrEmpty(data.rewardInfo) and 175 or 310
		if data.index == "0" then
			vHeight = vHeight + 35
		else
			vHeight = vHeight - 21
		end
		return 540, vHeight
	end
	return 540, 323
end

function TheHeavensFightLogView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensFightLogView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensFightLogView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensFightLogView