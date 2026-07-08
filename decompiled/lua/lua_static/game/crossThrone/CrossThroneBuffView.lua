local CrossThroneBuffView = class("CrossThroneBuffView", PopupBaseView)
local CrossThroneBuffCell = class("CrossThroneBuffCell", cc.Layer)

function CrossThroneBuffView:ctor(battleType)
	Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
	self.battleType = battleType
	self.ctMgr = require("game.crossThrone.CrossThroneManager")
	self:initView()
end

function CrossThroneBuffView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "crossThrone_face")
	if self.battleType == DESPOT_BATTLE then
		self.ui.m_titleTxt:setString(getLang("138334"))
	else
		self.ui.m_titleTxt:setString(getLang("138335"))
	end

	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
	self.ui.m_tipBtn:setVisible(false)

	self.ctMgr:reqBuff()
	-- self:refreshView()

	return true
end

function CrossThroneBuffView:refreshView(params)	
	if self.battleType == DESPOT_BATTLE then
		self.buffData = self.ctMgr:getDespotBuffData()	
	else
		self.buffData = self.ctMgr:getEmpireBuffData()
	end

	local data = dictToLuaTable(params)
	local buildIds = data.buildIds or {}

	local xmlData = CCCommonUtilsForLua:getGroupByKey("overlord_building")
	local count = table.getn(buildIds)
	for index = count, 1, -1 do
		local buildId = buildIds[index].buildId
		table.insert(self.buffData, {
			name = xmlData[buildId].name,
			desc = xmlData[buildId].dec,
			icon = xmlData[buildId].building_pic,
			param = "",
		})

	end

	self.m_tableView:reloadData()
end

function CrossThroneBuffView:onEnter()
	registerScriptObserver(self, self.refreshView, "msg.crossthrone.buff")
end

function CrossThroneBuffView:onExit( ... )
	unregisterScriptObserver(self, "msg.crossthrone.buff")
end

function CrossThroneBuffView:cellSizeForTable(tabView, idx)
	return 640, 135
end

function CrossThroneBuffView:tableCellAtIndex(tabView, idx)
	if (idx >= sizen(self.buffData)) then return end

	local cell = tabView:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.buffData[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = CrossThroneBuffCell.new(self.buffData[idx + 1])
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function CrossThroneBuffView:numberOfCellsInTableView(tabView)
	return type(self.buffData == "table") and sizen(self.buffData) or 0
end

-------------------CrossThroneBuffCell-------------------------

function CrossThroneBuffCell:ctor(buffData)
	Drequire("game.crossThrone.KingOfAllServerBuffCell_ui"):create(self, 0)
	self:setData(buffData)
end

function CrossThroneBuffCell:setData(buffData)
	self.buffData = buffData

	self.ui.m_iconNode:removeAllChildren()

	local iconPath = buffData.icon .. ".png"
	local icon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.ui.m_iconNode:addChild(icon)
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 80, true)

	self.ui.m_nameLabel:setString(getLang(buffData.name))
	self.ui.m_detailLabel:setString(getLang(buffData.desc, buffData.param))
end

-------------------CrossThroneBuffCell-------------------------
return CrossThroneBuffView