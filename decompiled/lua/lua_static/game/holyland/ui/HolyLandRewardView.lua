
local HolyLandRewardView = class("HolyLandRear dView", PopupBaseView)

local dialog = {getLang("53108229"),getLang("53108230"),getLang("53108231")}
local RewardCell = class("RewardCell", 
	function()
		return cc.Layer:create()
	end
)

function RewardCell:create()
	local view = RewardCell.new()
	Drequire("game.chapter.ChapterRewardCell_ui"):create(view)
	return view
end

function RewardCell:refreshCell(info, idx)

	LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_picNode, 95, nil, nil, nil, true)
	self.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
end

function RewardCell:onEnter()
	 MyPrint("RewardCell:onEnter")
    
end

function RewardCell:onExit()
  MyPrint("RewardCell:onExit")
end


local HolyLandRewardCell1 = class("HolyLandRewardCell1", cc.Layer)

function HolyLandRewardCell1:create(index, data)
	local node = HolyLandRewardCell1.new()
	Drequire("game.holyland.ui.HolyLandRewardCell1_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandRewardCell1:refreshCell(index, data)
	self.index = index
	self.m_data = data
	--self.ui.m_rootNode:setVisible(false)
	self.ui.m_pRankSp:setVisible(false)
	self.ui.m_numLab:setString("")
	if index > 3 then
		self.ui.m_numLab:setString(index)
		
	else
		self.ui.m_pRankSp:setVisible(true)
		self.ui.m_pRankSp:setSpriteFrame(CCLoadSprite:call("loadResource", "hanshuang_icon_paiming"..index..".png"))
	end
	
	local rwd = GlobalData:call("getCachedRewardData", data.reward)
    self.m_rewardList = arrayToLuaTable(rwd)
    if #self.m_rewardList == 0 then
        GlobalData:call("requestRewardData", data.reward)
    else
		self.ui.m_pNodeList:removeAllChildren()
        local _scrollSize = self.ui.m_pNodeList:getContentSize()
        local _scrollView = cc.ScrollView:create()
        _scrollView:setViewSize(_scrollSize)
        _scrollView:setDirection(kCCScrollViewDirectionHorizontal)
        self.ui.m_pNodeList:addChild(_scrollView)
        local totalWidth = 0
        for i,v in ipairs(self.m_rewardList) do
            local _cell = RewardCell:create()
			_cell:setScale(0.7)
            local _cellSize = _cell:getContentSize()
            _cell:setPosition((i - 1) * 80, 0)
            _cell:refreshCell(v, i)
            _scrollView:addChild(_cell)
			totalWidth = totalWidth + 80
        end

		local contentSize = cc.size(totalWidth, _scrollSize.height)
		_scrollView:setContentSize(contentSize)
		_scrollView:setContentOffset(ccp(0, 0));
	end
end


---------------------------------------------HolyLandRewardCell2------------------------------------

local HolyLandRewardCell2 = class("HolyLandRewardCell2", cc.Layer)

function HolyLandRewardCell2:create(index, data)
	local node = HolyLandRewardCell2.new()
	Drequire("game.holyland.ui.HolyLandRewardCell2_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandRewardCell2:refreshCell(index, data)
	self.index = index
	self.m_data = data
	local dialog = data.dialog and getLang(data.dialog) or ""	
	self.ui.m_pLabelDes:setString(dialog)
    self.ui.m_pNodeList:removeAllChildren()
    local rwd = GlobalData:call("getCachedRewardData", data.reward)
    self.m_rewardList = arrayToLuaTable(rwd)
    if #self.m_rewardList == 0 then
        GlobalData:call("requestRewardData", data.reward)
    else
        local _scrollSize = self.ui.m_pNodeList:getContentSize()
        local _scrollView = cc.ScrollView:create()
        _scrollView:setViewSize(_scrollSize)
        _scrollView:setDirection(kCCScrollViewDirectionHorizontal)
        self.ui.m_pNodeList:addChild(_scrollView)
        local totalWidth = 0
        for i,v in ipairs(self.m_rewardList) do
            local _cell = RewardCell:create()
			_cell:setScale(0.6)
            local _cellSize = _cell:getContentSize()
            _cell:setPosition((i - 1) * (70), 0)
            _cell:refreshCell(v, i)
            _scrollView:addChild(_cell)
			totalWidth = totalWidth + 70
        end
		local contentSize = cc.size(totalWidth, _scrollSize.height)
		_scrollView:setContentSize(contentSize)
		_scrollView:setContentOffset(ccp(0, 0));
	end
end


local HolyLandRewardNode = class("HolyLandRewardNode", cc.Layer)
function HolyLandRewardNode:create(index, data)
	local node = HolyLandRewardNode.new()
	Drequire("game.holyland.ui.HolyLandRewardNode_ui"):create(node, 1)
	node:refreshCell(index,data )
	return node
end

function HolyLandRewardNode:refreshCell(index, data)
	self.index = index
	self.m_data = data
	--self.ui.m_rootNode:setVisible(false)
    self.ui.m_pLabelName:setString(dialog[index])
	self.m_h = 410
	--self.ui.m_desLab:setString(getLang(data.stagedialog))
	if index == 2 then
		local h = 125 * #data
		local total_h = h + 35
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,h))
		self.ui.m_pControlButton33:setContentSize(cc.size(self.ui.m_pControlButton33:getContentSize().width,h))
		self.ui.m_pLayerColor30:setContentSize(cc.size(self.ui.m_pLayerColor30:getContentSize().width,total_h))
		self.ui.m_pSprite31:setPositionY(total_h)
		self.ui.m_pLabelName:setPositionY(total_h - 16)
		self.m_h = total_h
	end
	self:createTableView()
end

function HolyLandRewardNode:getHeight()
	return self.m_h
end


function HolyLandRewardNode:createTableView()
	self.ui.m_listNode:removeAllChildren()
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

function HolyLandRewardNode:selectCallBack(idx)
	
end

function HolyLandRewardNode:cellSizeForTable(table, idx)
	if self.index == 1 then
		return 534,114
	end
    return 534, 125
end

function HolyLandRewardNode:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)
	local data = self.m_data[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx+1, data)
	else
		if self.index == 1 then
			cell = HolyLandRewardCell1:create(idx+1, data)
		else
			cell = HolyLandRewardCell2:create(idx+1, data)
		end
		
	end
	return cell
end

function HolyLandRewardNode:numberOfCellsInTableView(table)
	local count = #self.m_data
	return count
end


----------------------------------HolyLandRewardView-----------------------------------------------


function HolyLandRewardView:create(data)
	local view = HolyLandRewardView.new()
    Drequire("game.holyland.ui.HolyLandRewardView_ui"):create(view, 1)
    view:initView(data)
	return view
end

function HolyLandRewardView:initView(data)
	CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_city_face")
	self.ui.m_titleLabel:setString(getLang("350405"))
	

	self.m_arrData = data
	-- local list = {}
    -- local data = HolyLandController.getInstance():getConfigModel():getSanReward()
	-- for key, v in pairs(data) do
	-- 	if table.isNilOrEmpty(self.m_arrData[tonumber(v.type)]) then
	-- 		self.m_arrData[tonumber(v.type)] = {}
	-- 		table.insert(self.m_arrData[tonumber(v.type)],v)
	-- 	else
	-- 		table.insert(self.m_arrData[tonumber(v.type)],v)
	-- 	end
	-- 	local rewards = GlobalData:call("getCachedRewardData", v.free_reward)
    --     if not rewards then
    --        table.insert(list,v.reward)
    --     end
		
	-- end


	-- if #list > 0 then
	-- 	GlobalData:call("shared"):call("requestMultiRewardData", list)
	-- end

	self:createTableView()
    return true
end


function HolyLandRewardView:createTableView()
	local viewSize = self.ui.m_listNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
	local h = 0
	for i = #self.m_arrData, 1, -1 do
		 local  data = self.m_arrData[i]
		 local cell = HolyLandRewardNode:create(i, data)
		scrollView:addChild(cell)
		cell:setPosition(cc.p(0, h))
		cell:setAnchorPoint(cc.p(0, 0))
		h = h + cell:getHeight()
	end
   
	
    scrollView:setContentSize(cc.size(viewSize.width, h))
    scrollView:setContentOffset(cc.p(0, viewSize.height - h))
end

function HolyLandRewardView:selectCallBack(idx)
	
end

function HolyLandRewardView:cellSizeForTable(table, idx)
    return 528, 420
end

function HolyLandRewardView:tableCellAtIndex(table, idx)
	--local dataType, warSituationData = self:getWarSituationDataAtIndex(idx)
	local  data = self.m_arrData[idx+1]
	local cell = table:dequeueCell()
	if cell then
		cell:refreshCell(idx+1, data)
	else
		cell = HolyLandRewardNode:create(idx+1, data)
	end
	return cell
end

function HolyLandRewardView:numberOfCellsInTableView(table)
	local count = #self.m_arrData
	return count
end

function HolyLandRewardView:onCloseButtonClick()
	self:closeSelf()
end

function HolyLandRewardView:onEnter()
	
end

function HolyLandRewardView:onExit()
	
end





return HolyLandRewardView