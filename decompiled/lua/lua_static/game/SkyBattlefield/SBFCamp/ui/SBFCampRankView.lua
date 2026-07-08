-- Cell
local SBFCampRankCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFCampRankCell.__index = SBFCampRankCell
local SBFCampAwardCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFCampAwardCell.__index = SBFCampAwardCell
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
local ANGLE_TAB_INDEX = 3 -- 天使排行索引
local camp_flag = {"tiankongzhanchang37","tiankongzhanchang38","tiankongzhanchang39","tiankongzhanchang40"}
local SBFCampRankView = class("SBFCampRankView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function SBFCampRankView:ctor(params)
    --local viewSize = params.viewSize
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFCampRankView.ccbi",0,nil,true,{
		'onClickClose','onReturnButtonClick','onTabClick','onHelpClick'
	})
	self:initView()
end

function SBFCampRankView:initView()
    self.m_data = {}
	self.m_myRank = {}
	self.m_select = 3
	self.isFirst = true
    self:initTableView()
    self.m_campCtrl = SBFCampCtrl.getInstance()
	self.ui.m_sideLab:setString(getLang("52661075"))
	self.ui.m_nameLab:setString(getLang("165222"))
	self.ui.m_awardLab:setString(getLang("52661072"))
	self.ui.m_rankLab:setString(getLang("3200092"))
	self.ui.m_award:setString(getLang("52661072"))
	self.ui.m_awardRankLab:setString(getLang("52661073"))
	self.ui.m_rewardDesLab:setString(getLang("52661076"))
	
	local name = {getLang("52661071"),getLang("52661077"),getLang("380042")}
	for i = 1, 3, 1 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_tabBtn"..i], name[i])  
	end
	
	-- touch 事件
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
	self:refreshView()
	return true
end

function SBFCampRankView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_rewardBtn, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function SBFCampRankView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_rewardBtn, x, y) then
		local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankReward"):create(self.m_myRank)
		PopupViewController:addPopupView(view)
    end
end

function SBFCampRankView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52661070"))
	self.ui.m_titleTxt:setString(getLang("52661070"))
	UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.refreshView, "ANGEL_CAMP_INFO_BACK")
end

function SBFCampRankView:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "ANGEL_CAMP_INFO_BACK")
end

function SBFCampRankView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661411"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

function SBFCampRankView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function SBFCampRankView:refreshView()
	-- 天使排行
	self:rereshTab()
	self.ui.m_rankNode:setVisible(false)
	self.ui.m_angleNode:removeAllChildren()
	if self.m_select == ANGLE_TAB_INDEX then
		local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFAngleRankView"):create()
		if view then
			self.ui.m_angleNode:addChild(view)
			self.ui.m_angleNode:setVisible(false)
		end
		return
	end
	self.ui.m_rankNode:setVisible(true)
	if self.isFirst then
		local _rewardArr = {}
		for key, v in pairs(self.m_data) do
			table.insert( _rewardArr, v.rewardId)
		end
		GlobalData:call("shared"):call("requestMultiRewardData", _rewardArr)
		self.isFirst = false
	end
	self.ui.m_awardTitle:setVisible(self.m_select ~= 1)
	self.ui.m_rankTitle:setVisible(self.m_select == 1)
	self.ui.m_rewardDesLab:setVisible(self.m_select ~= 1)
	self.ui.m_myRankNode:setVisible(self.m_select == 1)
    self.m_tableView:reloadData()
	
	if table.isNilOrEmpty(self.m_myRank) then
		return
	end
	self.ui.m_rank:setString(self.m_myRank.rank)
	local campName = SBFCampCtrl.getInstance():getCampName(self.m_myRank,self.m_myRank.angleType)
	self.ui.m_name:setString(campName)
	self.ui.m_mySide:setString(getLang("52661158",self.m_myRank.area))
	local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(self.m_myRank.angleType)+1))
    if angleInfo  then
        self.ui.m_campFlag:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
    end
end

function SBFCampRankView:rereshTab()
	for i = 1, 3, 1 do
		self.ui["m_tabBtn"..i]:setEnabled(i ~= self.m_select)
	end
end

-- 设置我的排行数据
function SBFCampRankView:setMyRankData()

end
-- initTableView -- 初始化tableview
function SBFCampRankView:initTableView()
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

function SBFCampRankView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end	
	return 640, 323
end

function SBFCampRankView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_data,idx+1,self.m_select)
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFCampRankCell:create()
		if node then
			node:refreshCell(self.m_data,idx+1,self.m_select)
			node:setTag(666)
			cell:addChild(node)
		end
	end
	return cell
end

function SBFCampRankView:numberOfCellsInTableView(table)
	return math.ceil(#self.m_data/ITEM_COUNT)  or 0
end

function SBFCampRankView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end
-- 页签事件
function SBFCampRankView:onTabClick(pSender, event)
    local tag = pSender:getTag()
	if tag == self.m_select then
		return
	end
	self.m_select = tag
	if table.isNilOrEmpty(self.m_data) and  tag < ANGLE_TAB_INDEX then
		self:reqRankData(tag)
	else
		self:refreshView()
	end
end
-- 请求排行数据
function SBFCampRankView:reqRankData(tag)
	local cmd = "skyGameHandler.campRank"
	if SkyBattlefieldController:isSkyBattlefield() then
		cmd = "skyFightHandler.campRank"
	end
	utils.requestServer(cmd, 
    nil, nil, function ( tbl )
      self.m_data = tbl.campRank
	  self.m_myRank = tbl.myRank
	  self.m_select = tag
	  self:refreshView()
    end ,nil) 
end
-- 请求奖励数据
function SBFCampRankView:reqAwardData(tag)
	utils.requestServer( 'new_bp.getData', 
    {{"activityId",CCString:create(  self.activityId)}}, nil, function ( tbl )
      self.m_data = tbl
	  self.m_select = tag
	  self:refreshView()
    end ,nil) 
end
------------------------SBFCampRankCell-----------------------------
function SBFCampRankCell:create()
	local node = SBFCampRankCell.new()
	if (node:initNode()) then
		return node
	end
end
function SBFCampRankCell:initNode()
	local ccbUri = "SBFCampRankCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
    return true
end

function SBFCampRankCell:refreshCell(data, idx,type)
	for i = 1, ITEM_COUNT, 1 do
		self["m_rankNode"..i]:removeAllChildren()
	end
    -- 计算当前第几组 一组最多四个
    local count = idx*ITEM_COUNT <= #data and ITEM_COUNT or #data - (idx - 1)*ITEM_COUNT
    local current_idx = (idx-1)*ITEM_COUNT
    local index = 1
    for i = current_idx+1, current_idx + count, 1 do
		local info = data[i]
		local node = type == 1 and SBFCampRankItem:create() or SBFCampAwardItem:create()
		if node then
			node:setData(info,index)
			node:setPosition(cc.p(-50,-50))
			self["m_rankNode"..index]:addChild(node)
		end
		index = index + 1
    end
	local area = tostring(idx)
    local bg = idx % 2 == 0 and "tiankongzhanchang35" or "tiankongzhanchang34"
    self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", bg..".png"))
	--self.m_side:setString(getLang("52661158",(area)))
    self.m_side:setVisible(type == 1)
	self.m_dikuang:setVisible(type == 1)
	self.m_side:removeAllChildren()
    if type == 1 then
	    self:setRankData()
		for i = 1 , area:len() do
			local v = string.sub(area, i,i)
			local iconSpr = CCLoadSprite:createSprite(v..".png")
			iconSpr:setScale(0.3)
			iconSpr:setPosition(cc.p(10,15))
			self.m_side:addChild(iconSpr)
			if area:len() > 1 then
				if i == 1 then
					iconSpr:setAnchorPoint(ccp(1,0.5))
					iconSpr:setPosition(cc.p(13,15))
				elseif i == 2 then
					iconSpr:setAnchorPoint(ccp(0,0.5))
					iconSpr:setPosition(cc.p(7,15))
				end
			end
		end
    else
		self:setAwardData()
    end
end
-- 设置排行数据
function SBFCampRankCell:setRankData()

end
-- 设置奖励数据
function SBFCampRankCell:setAwardData()

end
------------------------SBFCampRankItem-----------------------------
function SBFCampRankItem:create()
	local node = SBFCampRankItem.new()
	if (node:initNode()) then
		return node
	end
end
function SBFCampRankItem:initNode()
	local ccbUri = "SBFCampRankItem.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
    return true
end

function SBFCampRankItem:setData(data, idx)
    --self.ui.m_head:setSpriteFrame()
	if data == nil then
		return
	end
	self.m_data = data
    self.m_rank:setString(data.rank)
    self.m_name:setString(data.campName)
   
    self.m_line:setVisible(idx ~= ITEM_COUNT)
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(data.angleType)+1))
    if angleInfo  then
        self.m_campFlag:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
    end

	--local campName = data.campName == "" and getLang("52661034")..data.campCoding or data.campName
	local campName = SBFCampCtrl.getInstance():getCampName(data,data.angleType)
	self.m_name:setString(campName)

	
end

function SBFCampRankItem:onRewardClick()
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankReward"):create(self.m_data)
    PopupViewController:addPopupView(view)
	
end
------------------------SBFCampAwardItem-----------------------------
function SBFCampAwardItem:create()
	local node = SBFCampAwardItem.new()
	if (node:initNode()) then
		return node
	end
end
function SBFCampAwardItem:initNode()
	local ccbUri = "SBFCampAwardItem.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
    return true
end

function SBFCampAwardItem:setData(data, idx)
   -- GlobalData:call("shared"):call("requestMultiRewardData", {data.rewardId})
    local rewards = GlobalData:call("getCachedRewardData", data.rewardId)
    local rwdData = arrayToLuaTable(rewards)
	local _data = {}
	for i = #rwdData, 1, -1 do
		local item = rwdData[i]
		table.insert(_data, 1, {
			type = item.type,
			value = {
				itemId = item.value.id,
				num = item.value.num,
			}
		})
	end
	
	self.m_listNode:removeAllChildren()
	local n1 = utils.getMultiRewardNode(_data, { 450, "icon_kuang.png", 51, 80, 1, {cc.c3b(255, 255, 255), 11}, 6,1})
	n1:setPositionX(-100)
	self.m_listNode:addChild(n1)
	--self.m_rank:setString(data.rank)
    self.m_line:setVisible(idx ~= ITEM_COUNT)
	
	for i = 1 , data.rank:len() do
		local v = string.sub(data.rank, i,i)
		local iconSpr = CCLoadSprite:createSprite(v..".png")
		iconSpr:setScale(0.3)
		iconSpr:setPosition(cc.p(10,0))
		self.m_rank:addChild(iconSpr)
		
		iconSpr:setAnchorPoint(ccp(0,0.5))
		local x = iconSpr:getContentSize().width*0.2*(i-1) 
		iconSpr:setPosition(cc.p(x - 10,0))
		
		self.m_rank:setPositionX(-300 - (x/2))
	end
end
return SBFCampRankView