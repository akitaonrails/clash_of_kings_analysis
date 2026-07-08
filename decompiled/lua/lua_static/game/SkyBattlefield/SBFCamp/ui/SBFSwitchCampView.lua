-- Cell

local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
local SBFSwitchCampCell = class("SBFSwitchCampCell",
	function()
		return cc.Layer:create() 
	end
)


local SBFCampRankDetail = class("SBFCampRankDetail",
	function()
		return cc.Layer:create() 
	end
)


-- Item
local SBFCampSelectItem = class("SBFCampSelectItem",
	function()
		return cc.Layer:create() 
	end
)

-- Item

-- View
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local ITEM_COUNT = 4
local classOpenVec = {}
local ANGLE_VIEW_UP = "ANGLE_VIEW_UP"

local SBFSwitchCampView = class("SBFSwitchCampView", function()
	return PopupBaseView:create()
end)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function SBFSwitchCampView:ctor(params) 
    utils.getExtendClass( "Template_ui" ):create(self,"SBFSwitchCampView.ccbi",0,nil,true,{
		'onHelpClick','onButtonMsg','onReturnButtonClick',
	})
	self:initView()
end

function SBFSwitchCampView:initView()
    self.m_data = {}
	self.m_myRank = {}
	
    self:initTableView()
    self.m_campCtrl = SBFCampCtrl.getInstance()
	self.ui.m_nameLab:setString(getLang("380043"))
	self.ui.m_rankLab:setString(getLang("3200092"))
	self.ui.m_scoreLab:setString(getLang("380044"))
	self.ui.m_pLabelMessageName:setString(getLang("149208"))
	-- local rank = {}
	-- for i = 1, 4, 1 do
	-- 	table.insert(rank,{rank = i,
	-- 	angleType = i,name = "",score = 200})
	-- end
	
	-- for i = 1, 4, 1 do
	-- 	local data = {
	-- 		angleType = i,
	-- 		score = 10,
	-- 		rank = rank
	-- 	}
	-- 	table.insert(self.m_data,data)
	-- end
	--self:refreshView()

	return true
end

function SBFSwitchCampView:selectCamp()
	SBFCController:reqGoddessRank(function(data)
		self.m_data = data
	    SBFCController:reqCampChangeData()
	end)
end 

function SBFSwitchCampView:onButtonMsg()
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSwitchMessageView"):create()
    PopupViewController:addPopupView(view)
end 
function SBFSwitchCampView:onEnter()
     self.ui.m_titleTxt:setString(getLang("360416"))
	local function callback1(pObj) self:updateInfoOnTouch(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, ANGLE_VIEW_UP)

	gNotifierCenter:listen("switchCampView_refreshView", self.refreshView, self)
	gNotifierCenter:listen("switchCampView_select", self.selectCamp, self)
	SBFCController:reqGoddessRank(function(data)
		self.m_data = data
	    SBFCController:reqCampChangeData()
	end)
	  gNotifierCenter:listen("switchCampView_campChangeLog",self.updateChangeRedPoint, self)
	
	  self:updateChangeRedPoint()
end

function SBFSwitchCampView:updateChangeRedPoint()

    local isRedPoint = SBFCController:updateChangeRedPoint()
     
   self.ui.m_pSpriteChangeRed:setVisible(isRedPoint > 0)
    
end 
function SBFSwitchCampView:onExit()
	 gNotifierCenter:ignore("switchCampView_refreshView", self.refreshView, self)
	 gNotifierCenter:ignore("switchCampView_select", self.selectCamp, self)
    gNotifierCenter:ignore("switchCampView_campChangeLog",self.updateChangeRedPoint, self)
	CCSafeNotificationCenter:unregisterScriptObserver(self,ANGLE_VIEW_UP)
end

function SBFSwitchCampView:onReturnButtonClick()
    self:call("closeSelf")
end

function SBFSwitchCampView:updateInfoOnTouch(pObj)
	local miny = self.m_tableView:minContainerOffset().y
	local pos = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()

	local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
end

function SBFSwitchCampView:onCleanup()
   -- gNotifierCenter:ignoreScope(self)
    SBFCController:requsetStageInfo()
	gNotifierCenter:trigger("switchCampView_campChangeLog")
end

-- refreshView -- 刷新视图
function SBFSwitchCampView:refreshView()
	if table.isNilOrEmpty(self.m_data) then
		return
	end
	table.sort( self.m_data, function(a, b)
		return (tonumber(a.score) or 0) > (tonumber(b.score) or 0)
	end)
	if not table.isNilOrEmpty(self.m_data) then
		for i = 1, #self.m_data do
			classOpenVec[#classOpenVec + 1] = 0
		end
		self.m_tableView:reloadData()
	end

end
-- 设置我的排行数据
function SBFSwitchCampView:setMyRankData()

end
-- initTableView -- 初始化tableview
function SBFSwitchCampView:initTableView()
    self.ui.m_listNode:removeAllChildren()
	self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getPositionY()-100))
    self.viewSize = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function SBFSwitchCampView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
--	local titleH = idx+1 == 4 and 12 or 0
	if (classOpenVec[idx + 1] ~= 0) then
		local t = self.m_data[idx + 1]
		local num = #t
		return 640, 323 + 110
		-- +; titleH
	else
		return 640, 110 
		--+ titleH
	end
end

function SBFSwitchCampView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_data[idx+1],idx+1,classOpenVec[idx + 1])
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFSwitchCampCell:create()
		if node then
			node:refreshCell(self.m_data[idx+1],idx+1,classOpenVec[idx + 1])
			node:setTag(666)
			cell:addChild(node)
		end
	end
	return cell
end

function SBFSwitchCampView:numberOfCellsInTableView(table)
	return math.ceil(#self.m_data)  or 0
end

------------------------SBFSwitchCampCell-----------------------------
function SBFSwitchCampCell:create()
	local node = SBFSwitchCampCell.new()
	if (node:initNode()) then
		return node
	end
end
function SBFSwitchCampCell:initNode()
	local ccbUri = "SBFSwitchCampCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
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

function SBFSwitchCampCell:refreshCell(data, idx,_type)
	self.m_type = _type
	self.m_idx = idx
	self.m_detailNode:removeAllChildren()
	local curY = 30
    local height = 0
	if (self.m_type == 0) then 
		self.m_jiantouSpr:setRotation(0)
		self.m_topNode:setPositionY(0)
	else
		self.m_jiantouSpr:setRotation(90)
		if (CCCommonUtilsForLua:call("isFlip")) then
			self.m_jiantouSpr:setRotation(-90)
		end
		local height = 0	
		local cell = SBFCampRankDetail:create()
		if cell then
			cell:refreshCell(data)
			cell:setPositionY(height)
			cell:setPositionX(-5)
			self.m_detailNode:addChild(cell)			
		end
	 
		self.m_topNode:setPositionY(322)

	end

	self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "angle_rank_cell_"..idx..".png"))
	local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(data.angleType)+1))
    if angleInfo  then
		self.m_name:setString(getLang(angleInfo.name))
	end 
	self.m_rank:setString(tostring(idx))
	self.m_scoreLab:setString(tostring(data.score))
    self:setState(data.rank)
end
function SBFSwitchCampCell:setState(rank)
	local data =  SBFCController.campChangeData.userApplyList
	self.m_pLabelState:setVisible(false)
	for _,v in pairs(rank) do
		for k,value in pairs(data) do
			if value.campId == v.campId then
				self.m_pLabelState:setVisible(true)
				self.m_pLabelState:setString(getLang("132101"))
			end
		end
		--if v.campId == 
	end
end 

function SBFSwitchCampCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (isTouchInside(self.m_topNode, x, y)) then
		return true
	else
		local cellVec = self.m_detailNode:getChildren()
		if (#cellVec > 0) then
			for i = 1, #cellVec do
				-- local cell = cellVec[i]
				-- if (cell and cell:isTouchInNode(x, y, self.m_touchPoint)) then
				-- 	cell:onTouchBegan(x, y)
				-- 	return true
				-- end
			end
		end
	end

	return false
end
function SBFSwitchCampCell:onTouchMoved(x, y)
	local cellVec = self.m_detailNode:getChildren()
	if (#cellVec > 0) then
		for i = 1, #cellVec do
			local cell = cellVec[i]
			if cell then
				--cell:onTouchMoved(x, y)
			end
		end
	end
end
function SBFSwitchCampCell:onTouchEnded(x, y)
	--showDescFunc(false)
	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end

	local cellVec = self.m_detailNode:getChildren()
	if (#cellVec) then
		-- for i = 1, #cellVec do
		-- 	local cell = cellVec[i]
		-- 	if (cell and cell:isTouchInNode(x, y)) then
		-- 		cell:onTouchEnded(x, y)
		-- 		return
		-- 	end
		-- end
	end
	
	if (self.m_type == 0) then
		self.m_type = 1
		classOpenVec[self.m_idx] = self.m_type
		self:onClickOpen(90)
		
		CCSafeNotificationCenter:postNotification(ANGLE_VIEW_UP)
	else
		self.m_type = 0
		classOpenVec[self.m_idx] = self.m_type
		self:onClickOpen(0)

		CCSafeNotificationCenter:postNotification(ANGLE_VIEW_UP)
	end
end

function SBFSwitchCampCell:onClickOpen(ration)
	if (CCCommonUtilsForLua:call("isFlip")) then
		ration = ration * (-1)
	end
	local rotateto = cc.RotateTo:create(0.2, ration)
	self.m_jiantouSpr:runAction(rotateto)
end

------------------------SBFCampRankDetail-----------------------------
function SBFCampRankDetail:create()
	local node = SBFCampRankDetail.new()
	if (node:initNode()) then
		return node
	end
end
function SBFCampRankDetail:initNode()
	local ccbUri = "SBFCampRankCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	self:initTableView()
    return true
end

function SBFCampRankDetail:refreshCell(data)
	for i = 1, ITEM_COUNT, 1 do
		self["m_rankNode"..i]:removeAllChildren()
	end
	self.m_data = data.rank
	--self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "angle_bg.png"))
  
	self.m_dikuang:setVisible(false)
	self.m_tableView:reloadData()
    
	self:setRankData()

    
end
-- 设置排行数据
function SBFCampRankDetail:setRankData()

end
-- 设置奖励数据
function SBFCampRankDetail:setAwardData()

end
-- initTableView -- 初始化tableview
function SBFCampRankDetail:initTableView()
    self.m_listNode:removeAllChildren()
	--self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width,self.m_listNode:getPositionY()-100))
    self.viewSize = self.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_listNode:addChild(self.m_tableView)
end

function SBFCampRankDetail:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	return 640, 70
	
end

function SBFCampRankDetail:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:setData(self.m_data[idx+1],idx+1,(idx+1) == #self.m_data)
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFCampSelectItem:create()
		if node then
			node:setData(self.m_data[idx+1],idx+1,(idx+1) == #self.m_data)
			node:setTag(666)
			cell:addChild(node)
		end
	end
	return cell
end

function SBFCampRankDetail:numberOfCellsInTableView(table)
	local count = #self.m_data
	return count
end
------------------------SBFCampSelectItem-----------------------------
function SBFCampSelectItem:create()
	local node = SBFCampSelectItem.new()
	utils.getExtendClass( "Template_ui" ):create(node,"SBFCampSelectItem.ccbi",0,nil,true,{"onButtonApply"})
	if (node:initView()) then
		return node
	end
end
function SBFCampSelectItem:initView()
	
    return true
end

--[[
	点击弹窗确认后、服务器回包前的临时文案：
	- apply → 360471（申请处理中；回包后 refreshState：通过待审用 360471/132101，未通过回到 115019）
	- join  → 360472（加入处理中；成功→已加入，失败→仍 115020 可再点）
	未配置语言 key 时回退 132101 / 115020。
]]
function SBFCampSelectItem:setScoreLabPending(pendingKind)
	local s = (pendingKind == "join") and getLang("115020") or getLang("132101")
	self.ui.m_scoreLab:setString(s)
	self.ui.m_pButtonApply:setEnabled(false)
end

function SBFCampSelectItem:onButtonApply() --申请 
    

	local data = SBFCController.campChangeData.userApplyList[self.m_data.campId]
     
	if data and tonumber(data.state) == 1 then
		local callBack = function()
			self:setScoreLabPending("join")
			SBFCController:reqCampChangeJoin(self.m_data.campId)
		end
		local view =  Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSwitchConfirm"):create(callBack)
        PopupViewController:addPopupView(view)
	else 
		local callfunc = function ()
			self:setScoreLabPending("apply")
			SBFCController:reqCampChangeApply(self.m_data.campId, function()
				gNotifierCenter:trigger("switchCampView_select")
			end)
    	end
		YesNoDialog:call("showYesNoFun",getLang("360422"),cc.CallFunc:create(callfunc),getLang("110031"), nil, getLang("cancel_btn_label"))
	end
   
end 
function SBFCampSelectItem:setData(data, idx,isMax)
    --self.ui.m_head:setSpriteFrame()
	if data == nil then
		return
	end
	self.m_data = data
    self.ui.m_rank:setString(data.rank)
    self.ui.m_name:setString(data.campName)
	
	if isMax then
		self.ui.m_line:setVisible(false)
	end
   
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(data.angleType)+1))
    if angleInfo  then
        self.ui.m_campFlag:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
    end

	local campName = SBFCampCtrl.getInstance():getCampName(data,data.angleType)
	self.ui.m_name:setString(campName)
	
     
	
     self:refreshState()
	-- if tonumber(data.changeCampNum) >= SBFCController.resetChangeCampNum then
	-- 	self.ui.m_scoreLab:setString(getLang("132101"))
	-- end
end
function SBFCampSelectItem:refreshState()

	if SBFCController:isbattlefieldLeader() then 
		self.ui.m_scoreLab:setString(getLang("360470"))
		self.ui.m_pButtonApply:setEnabled(false)
		return 
	end
	if tonumber(self.m_data.changeCampNum) >= SBFCController.resetChangeCampNum then
		self.ui.m_scoreLab:setString(getLang("132235"))
		self.ui.m_pButtonApply:setEnabled(false)
		return 
	end
	-- 0申请 1同意 2拒绝 3已加入
	local data = SBFCController.campChangeData.userApplyList[self.m_data.campId]
	if data then
		local st = tonumber(data.state)
		if st == 3 then
			self.ui.m_scoreLab:setString(getLang("622005")) -- 次数不足
			self.ui.m_pButtonApply:setEnabled(false)
			return
		end
		if st == 1 then
			self.ui.m_scoreLab:setString(getLang("115020")) --加入
			self.ui.m_pButtonApply:setEnabled(true)
			return
		end
		if st == 2 then
			self.ui.m_scoreLab:setString(getLang("138667")) -- 已拒绝
			self.ui.m_pButtonApply:setEnabled(false)
			return
		end
		self.ui.m_scoreLab:setString(getLang("132101"))
		self.ui.m_pButtonApply:setEnabled(false)
		return
	end

	if tonumber(SBFCController.m_cId) == tonumber(self.m_data.campId) then 
		self.ui.m_scoreLab:setString(getLang("140460")) -- 本服
		self.ui.m_pButtonApply:setEnabled(false)
		return 
	end

	if tonumber(SBFCController.campChangeData.changeCampNum) >= tonumber(SBFCController.campChangeData.applyLimit) then
		self.ui.m_scoreLab:setString(getLang("622005")) -- 次数不足
		self.ui.m_pButtonApply:setEnabled(false)
		return 
	end

	self.ui.m_scoreLab:setString(getLang("115019"))
    self.ui.m_pButtonApply:setEnabled(true)
end

return SBFSwitchCampView