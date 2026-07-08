
local HolyLandNewsView = class("HolyLandNewsView", PopupBaseView)
local HolyLandNewsCell = class("HolyLandNewsCell", cc.Layer)

function HolyLandNewsCell:create(index, data)
	local node = HolyLandNewsCell.new()
	Drequire("game.holyland.ui.HolyLandNewsCell_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandNewsCell:refreshCell(index, data)
	self.index = index
	self.m_data = data
	self.ui.m_rootNode:setVisible(false)

	local userData = HolyLandController:getInstance():getLordData()
	if data.power then
		self.ui.m_rootNode:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_agreeBtn, getLang("115044"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_denialBtn, getLang("115045"))
		self.ui.m_nameLab:setString(data.name)
		self.ui.m_powerLab:setString(data.power)
		--local desc = string.format("%s, %d, nodeId:%d", dataType, data.camp, data.nodeId)
		if data.state and data.state > 1 then
			self.ui.m_agreeBtn:setEnabled(false)
			self.ui.m_denialBtn:setEnabled(false)
		end
	else
		self.ui.m_desLab:setString(getLang(data.id,data.param))
	end
	
	local time = os.date("%Y-%m-%d %H:%M",tonumber(data.time)/1000)
	self.ui.m_timeLab:setString(time)
end

function HolyLandNewsCell:onAgreeClick()
    print("onAgreeClick")
	HolyLandController.getInstance():getCmdManager():reqAgreeApplyCamp(self.m_data.uid,2)

end

function HolyLandNewsCell:onDenialClick()
	print("onDenialClick")
	HolyLandController.getInstance():getCmdManager():reqAgreeApplyCamp(self.m_data.uid,3)

end

function HolyLandNewsCell:onAgreeApplyCamp(params)
	local data = dictToLuaTable(params)
	if self.m_data.uid == data.toUid then
		self.m_data.state = data.opt
		if data.opt > 1 then
			self.ui.m_agreeBtn:setEnabled(false)
			self.ui.m_denialBtn:setEnabled(false)
		end
	end
end

function HolyLandNewsCell:onEnter()
	registerScriptObserver(self, self.onAgreeApplyCamp, "sanctuaryCross.agreeApplyCamp")
end

function HolyLandNewsCell:onExit()
	unregisterScriptObserver(self, "sanctuaryCross.agreeApplyCamp")
end

function HolyLandNewsView:create(config, idx,callback,changeCallBack)
	local view = HolyLandNewsView.new()
    Drequire("game.holyland.ui.HolyLandNewsView_ui"):create(view, 1)
    view:initView()
	return view
end

function HolyLandNewsView:initView()
	self.ui.m_titleLabel:setString("消息")
    HolyLandController.getInstance():getCmdManager():reqApplyCampList()
    
    return true
end

function HolyLandNewsView:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function HolyLandNewsView:selectCallBack(idx)
	
end

function HolyLandNewsView:cellSizeForTable(table, idx)
    return 533, 130
end

function HolyLandNewsView:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)
	local  data = self.campList[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx, data)
	else
		cell = HolyLandNewsCell:create(idx, data)
	end
	return cell
end

function HolyLandNewsView:numberOfCellsInTableView(table)
	local count = #self.campList
	return count
end

function HolyLandNewsView:onCloseButtonClick()
	self:closeSelf()
end

function HolyLandNewsView:onEnter()
	registerScriptObserver(self, self.onApplyCampList, "sanctuaryCross.applyCampList")
	registerScriptObserver(self, self.onAgreeApplyCamp, "sanctuaryCross.agreeApplyCamp")
	
end

function HolyLandNewsView:onExit()
	unregisterScriptObserver(self, "sanctuaryCross.applyCampList")
	unregisterScriptObserver(self, "sanctuaryCross.agreeApplyCamp")
end

function HolyLandNewsView:onApplyCampList(params)
	local data = dictToLuaTable(params)
	self.campList = {}
	local userData = HolyLandController:getInstance():getLordData()
	if userData.user.kingdomGroup == 0 or  userData.user.kingdomGroup == 1 then
		table.sort( data.msgList, function (a, b)
			return a.time > b.time
		end)
		table.sort( data.applyList, function (a, b)
			return a.time > b.time
		end)
		for key, v in pairs(data.applyList) do
			table.insert(self.campList,v)
		end
		for key, v in pairs(data.msgList) do
			table.insert(self.campList,v)
		end
		
	else
		table.sort( data.msgList, function (a, b)
			return a.time > b.time
		end)
		self.campList = data.msgList
	end
	
	self:createTableView()

end

function HolyLandNewsView:onAgreeApplyCamp(params)
	local data = dictToLuaTable(params)
	for key, v in pairs(self.campList) do
		if data.uid == v.uid then
			v.state = data.opt
			break
		end
	end
	
	--self.m_tableView:reloadData()
end

return HolyLandNewsView