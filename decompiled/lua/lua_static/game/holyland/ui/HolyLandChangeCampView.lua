
local HolyLandChangeCampView = class("HolyLandChangeCampView", PopupBaseView)
local HolyLandChangeCampCell = class("HolyLandChangeCampCell", cc.Layer)

function HolyLandChangeCampCell:create(index, data)
	local node = HolyLandChangeCampCell.new()
	Drequire("game.holyland.ui.HolyLandChangeCampCell_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandChangeCampCell:refreshCell(index, data)
	self.index = index
	self.m_data = data
	self.ui.m_applyBtn:setVisible(false)
	self.ui.m_joinBtn:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_applyBtn, getLang("115019"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("623424"))
	if data.state == 0  then
		self.ui.m_applyBtn:setVisible(true)
	elseif data.state == 1 or data.state == 3  then
		self.ui.m_applyBtn:setVisible(true)
		self.ui.m_applyBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_applyBtn, getLang("132101"))
	elseif data.state == 2 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("115043"))
		self.ui.m_joinBtn:setVisible(true)
		self.ui.m_joinBtn:setEnabled(true)
	elseif data.state == 5 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("105356"))
		self.ui.m_joinBtn:setVisible(true)
		self.ui.m_joinBtn:setEnabled(false)
	end
	--local desc = string.format("%s, %d, nodeId:%d", dataType, data.camp, data.nodeId)
	self.ui.m_powerLab:setString(CC_CMDITOA(data.power))
	self.ui.m_campCountLab:setString(data.curNum)
	self.ui.m_kingNumberLab:setString(getLang("80000275")..":"..data.campId)
	local userData = HolyLandController:getInstance():getLordData()

	if userData.user.kingdomGroup < 2 then
		self.ui.m_applyBtn:setEnabled(false)
	end

	-- 只有休息阶段可换
    local subState =  HolyLandController:getInstance():getCurSubStage()
    if subState ~= NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD  then
		self.ui.m_applyBtn:setEnabled(false)
		self.ui.m_joinBtn:setEnabled(false)
	end

	self.ui.m_nameLab:setString(data.name)	
	self.ui.m_icon:setScale(0.5)
	self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("getSF",data.pic..".png"))
end

function HolyLandChangeCampCell:onApplyClick()
    print("onApplyClick")
	local function confirmFunc()
		HolyLandController.getInstance():getCmdManager():reqApplyCamp(self.m_data.campId)
	end
	local view = YesNoDialog:show(getLang("53107851",self.m_data.campId), confirmFunc)
	YesNoDialog:showCancelButton(view)
end

function HolyLandChangeCampCell:onJoinClick()
	print("onJoinClick")
	local itemInfo = ToolController:call("getToolInfoForLua", 36013810)
	local count = itemInfo ~= nil and itemInfo:call("getCNT") or 0
   
	local function confirm()
		if count > 0 then
			local function confirmFunc()
				HolyLandController:getInstance():getCmdManager():reqJoinCamp(self.m_data.campId)
			end
			local view = YesNoDialog:show(getLang("53107848",1,itemInfo:call("getName")), confirmFunc)
			YesNoDialog:showCancelButton(view)
		else
			local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
			local view = ItemGetMethodView:create(762751)
			PopupViewController:call("addPopupView", view)
		end
					
	end
	local remaining, total = HolyLandController:getInstance():getCommissionInfo()
	local view = Drequire("game.holyland.ui.HolyLandConfirmDlg"):create(getLang("53107847"), {itemId=211094}, confirm,nil,getLang("53107896"),getLang("52044955"))
	PopupViewController:addPopupView(view)

	
end

function HolyLandChangeCampView:create()
    local view = HolyLandChangeCampView.new()
    Drequire("game.holyland.ui.HolyLandChangeCampView_ui"):create(view, 1)
    view:initView(callback,pageId)
	return view
end

function HolyLandChangeCampView:ctor()
  
end

function HolyLandChangeCampView:initView()
    self.ui.m_titleLabel:setString(getLang("53107845"))
	HolyLandController.getInstance():getCmdManager():reqChangeCamp()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pControlButton25, getLang("115018"))

	-- local userData = HolyLandController:getInstance():getLordData()
	-- if userData.user.kingdomGroup == 0 then
	-- 	self.ui.m_pControlButton25:setEnabled(true)
	-- else
	-- 	self.ui.m_pControlButton25:setEnabled(false)
	-- end
    return true
end

function HolyLandChangeCampView:createTableView()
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

function HolyLandChangeCampView:selectCallBack(idx)
	
end

function HolyLandChangeCampView:cellSizeForTable(table, idx)
    return 533, 130
end

function HolyLandChangeCampView:tableCellAtIndex(table, idx)
	local  data = self.campList[idx+1]

	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx+1, data)
	else
		cell = HolyLandChangeCampCell:create(idx+1, data)
	end
	return cell
end

function HolyLandChangeCampView:getcampListAtIndex(index)
	if index < #self.campList then
		return  self.campList[index + 1]
	end
end

function HolyLandChangeCampView:numberOfCellsInTableView(table)
	local count = #self.campList
	return count
end


function HolyLandChangeCampView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function HolyLandChangeCampView:onCheckMessage()
	--local view = HolyLandNewsView:create()
	local view = Drequire("game.holyland.ui.HolyLandNewsView"):create()
	PopupViewController:call("addPopupView", view)
end

function HolyLandChangeCampView:onCampList(params)
	
	local data = dictToLuaTable(params)
	self.campList = data.campList
	self:createTableView()
end

function HolyLandChangeCampView:onApplyCamp(params)
	
	local data = dictToLuaTable(params)
	for key, v in pairs(self.campList) do
		if data.toCampId == v.campId then
			v.state = 1
			break
		end
	end
	self.m_tableView:reloadData()
end

function HolyLandChangeCampView:onCloseButtonClick()
    self:closeSelf()
end

function HolyLandChangeCampView:onEnter()
	registerScriptObserver(self, self.onCampList, "sanctuaryCross.campList")
	registerScriptObserver(self, self.onApplyCamp, "sanctuaryCross.applyCamp")
	
end

function HolyLandChangeCampView:onExit()
	unregisterScriptObserver(self, "sanctuaryCross.campList")
	unregisterScriptObserver(self, "sanctuaryCross.applyCamp")
end

return HolyLandChangeCampView