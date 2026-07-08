-- Cell
local SBFAngleRankCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFAngleRankCell.__index = SBFAngleRankCell

local SBFCampRankDetail = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFCampRankDetail._index = SBFCampRankDetail

-- Item
local SBFCampRankItem = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFCampRankItem.__index = SBFCampRankItem
-- Item
local SBFCampAwardItem = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFCampAwardItem.__index = SBFCampAwardItem
-- View
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local ITEM_COUNT = 4
local classOpenVec = {}
local ANGLE_VIEW_UP = "ANGLE_VIEW_UP"

local SBFAngleRankView = class("SBFAngleRankView", function()
	return cc.Layer:create() 
end)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function SBFAngleRankView:ctor(params) 
    utils.getExtendClass( "Template_ui" ):create(self,"SBFAngleRankView.ccbi",0,nil,true,{
		'onHelpClick'
	})
	self:initView()
end

function SBFAngleRankView:initView()
    self.m_data = {}
	self.m_myRank = {}
	
    self:initTableView()
    self.m_campCtrl = SBFCampCtrl.getInstance()
	self.ui.m_nameLab:setString(getLang("380043"))
	self.ui.m_rankLab:setString(getLang("3200092"))
	self.ui.m_scoreLab:setString(getLang("380044"))
	self.ui.m_tipsLab:setString(getLang("150343"))
	local cmd = "skyGameHandler.goddessRank"
	if SkyBattlefieldController:isSkyBattlefield() then
         cmd =  "skyFightHandler.goddessRank"
    end
	utils.requestServer(cmd, 
    nil, nil, function ( tbl )
      self.m_data = tbl.angleArray
	
	  self:refreshView()
    end ,nil) 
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
	self:refreshView()

	return true
end


function SBFAngleRankView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	
	local function callback1(pObj) self:updateInfoOnTouch(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, ANGLE_VIEW_UP)
end

function SBFAngleRankView:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, ANGLE_VIEW_UP)
end

function SBFAngleRankView:updateInfoOnTouch(pObj)
	local miny = self.m_tableView:minContainerOffset().y
	local pos = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()

	local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
end

function SBFAngleRankView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function SBFAngleRankView:refreshView()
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

	self.ui.m_tipsLab:setString("")
end
-- 设置我的排行数据
function SBFAngleRankView:setMyRankData()

end
-- initTableView -- 初始化tableview
function SBFAngleRankView:initTableView()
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

function SBFAngleRankView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	local titleH = idx+1 == 4 and 12 or 0
	if (classOpenVec[idx + 1] ~= 0) then
		local t = self.m_data[idx + 1]
		local num = #t
		return 640, 323 + 110 + titleH
	else
		return 640, 110 + titleH
	end
end

function SBFAngleRankView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_data[idx+1],idx+1,classOpenVec[idx + 1])
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFAngleRankCell:create()
		if node then
			node:refreshCell(self.m_data[idx+1],idx+1,classOpenVec[idx + 1])
			node:setTag(666)
			cell:addChild(node)
		end
	end
	return cell
end

function SBFAngleRankView:numberOfCellsInTableView(table)
	return math.ceil(#self.m_data)  or 0
end

------------------------SBFAngleRankCell-----------------------------
function SBFAngleRankCell:create()
	local node = SBFAngleRankCell.new()
	if (node:initNode()) then
		return node
	end
end
function SBFAngleRankCell:initNode()
	local ccbUri = "SBFAngleRankCell.ccbi"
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
	self.m_titleLab:setString(getLang("380045"))
    return true
end

function SBFAngleRankCell:refreshCell(data, idx,_type)
	self.m_type = _type
	self.m_idx = idx
	self.m_detailNode:removeAllChildren()
	local curY = 30
    local height = 0
	if (self.m_type == 0) then 
		self.m_jiantouSpr:setRotation(0)
		--self.ui.m_name:setColor(cc.c3b(119,181,243))
		--self.ui.m_scoreLbl:setColor(cc.c3b(212,212,212))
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
		--self.ui.m_name:setColor(cc.c3b(255,228,0))
		--self.ui.m_scoreLbl:setColor(cc.c3b(255,228,0))
	end

	self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "angle_rank_cell_"..idx..".png"))
	local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(data.angleType)+1))
    if angleInfo  then
		self.m_name:setString(getLang(angleInfo.name))
	end 
	self.m_rank:setString(tostring(idx))
	self.m_scoreLab:setString(tostring(data.score))
	self.m_rootNode:setPositionY(idx == 4 and -43 or 0)
	self.m_titleNode:setVisible(idx == 4)
end


function SBFAngleRankCell:onTouchBegan(x, y)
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
function SBFAngleRankCell:onTouchMoved(x, y)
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
function SBFAngleRankCell:onTouchEnded(x, y)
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

function SBFAngleRankCell:onClickOpen(ration)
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
		local node = SBFCampRankItem:create()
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
------------------------SBFCampRankItem-----------------------------
function SBFCampRankItem:create()
	local node = SBFCampRankItem.new()
	if (node:initNode()) then
		return node
	end
end
function SBFCampRankItem:initNode()
	local ccbUri = "SBFAngleRankItem.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
    return true
end

function SBFCampRankItem:setData(data, idx,isMax)
    --self.ui.m_head:setSpriteFrame()
	if data == nil then
		return
	end
	self.m_data = data
    self.m_rank:setString(data.rank)
    self.m_name:setString(data.campName)
	self.m_pControlButton85:setVisible(false)
	self.m_scoreLab:setString(data.score)
	if isMax then
		self.m_line:setVisible(false)
	end
   
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(data.angleType)+1))
    if angleInfo  then
        self.m_campFlag:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
    end

	local campName = SBFCampCtrl.getInstance():getCampName(data,data.angleType)
	self.m_name:setString(campName)
	
end

return SBFAngleRankView