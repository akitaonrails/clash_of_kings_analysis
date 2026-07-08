-- 天空之境-cell【1日志2岛屿3岛屿敌人】
local TheHeavensIslandCell = class("TheHeavensIslandCell",
    function()
        return cc.Layer:create()
    end
)
TheHeavensIslandCell.__index = TheHeavensIslandCell

local cellType = {
	Island				= 1, -- 岛屿
    Island_army			= 2, -- 岛屿敌人
	Log					= 3, -- 日志
}

function TheHeavensIslandCell:create()
    local ret = TheHeavensIslandCell.new()
	Drequire("game.TheHeavens.TheHeavensIslandCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function TheHeavensIslandCell:initView()
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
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

function TheHeavensIslandCell:refreshCell(m_data, idx, showType, fightTotalPower)
	self.m_data = m_data
	self.showType = showType
	self.fightTotalPower = fightTotalPower
	local data = showType == cellType.Island_army and m_data.cfg or m_data
	local frame = CCLoadSprite:call("getSF", data.icon .. ".png" )
	if frame then
		self.ui.m_icon1:setSpriteFrame(frame)
	end
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_icon1, 100 , true)
	self.ui.m_icon1:setVisible(frame~=nil)
	
	self.ui.m_infoList1:setContentSize(cc.size(394,98))
	local cellBgType = 2
	local posy = 300
	if showType == cellType.Island or showType == cellType.Island_army then
		self.ui.m_lbTitle:setString(getLang(data.name))
		self.ui.m_lbHardLevel:setVisible(showType == cellType.Island_army)
		local showArmyNode = not string.isNilOrEmpty(data.army_type)
		self.ui.m_armyNode1:setVisible(showArmyNode)
		if showArmyNode then
			self.ui.m_lbTitle:setPositionX(-15)
			local lbTitleWidth = self.ui.m_lbTitle:getContentSize().width
			self.ui.m_armyNode1:setPositionX(lbTitleWidth-15)
			local armyTypeArr = {1,3,5,7}
			local armyPic = string.format("Icon_army_type%d.png", armyTypeArr[atoi(data.army_type)])
			local _iconFrame =  CCLoadSprite:call("getSF", armyPic)
			if _iconFrame then
				self.ui.m_armyIcon1:setSpriteFrame(_iconFrame)
			end  
		else
			self.ui.m_lbTitle:setPositionX(0)
		end
		self.m_exploreCostData = {}
		local rate = string.format("%.4f%%", m_data.rate / 10000)
		if data.rate==1000000 or data.rate==0 then
			rate = string.format("%s%%", data.rate/10000)
		end
		self.ui.m_lbRate1:setString(rate)
		self.ui.m_lbRate1:setVisible(false)
		if showType == cellType.Island then
			self.m_exploreCostData = self.thCtrl:getExploreRewards(data.id)
		else
			local hardLevel,hardLevelName = self.thCtrl:getHardLevelByPower(self.fightTotalPower,2,data.id)
			if hardLevel ~= nil then
				local hardStr = getLang("52691130")..hardLevelName
				self.ui.m_lbHardLevel:setString(hardStr)
				self.ui.m_infoList1:setContentSize(cc.size(394,70))
			end
		end
		local content = showType == cellType.Island and getLang(data.desc) or getLang(data.desc)
		self:setLogDesc(self.ui.m_infoList1, content)
		
		self.m_rewardData = m_data.rewardTbl or {}
		local showReward = not table.isNilOrEmpty(self.m_rewardData)
		self.ui.m_rewards1:setVisible(showReward)
		local showCosts = showType == cellType.Island and not string.isNilOrEmpty(data.cost_item)
		if not showReward then
			posy = 166
			cellBgType = 1
		end
		if showCosts then
			posy = 430
			cellBgType = 3
		end
		self.ui.m_requireItems:setVisible(showCosts)
		self.ui.m_lblReward1:setString(showType == cellType.Island and getLang("52027186") or getLang("52691127"))
		self:createRewardTableView(self.ui.m_nodeTableView1, self.m_rewardData)
		self:createRequiresTableView(self.ui.m_nodeTableView2, self.m_exploreCostData)
	elseif showType == cellType.Log then
		self.ui.m_armyNode1:setVisible(false)
		local nameStr = getLang(data.name)
		self.ui.m_lbTitle:setString(nameStr)
		local timeStr = data.time or ""
		self.ui.m_lbTime:setString(timeStr)
		self:setLogDesc(self.ui.m_infoList, getLang(data.desc))

		self.m_rewardData = data.rewardTbl or {}
		self:createRewardTableView(self.ui.m_nodeTableView, self.m_rewardData)
	end
	self.ui.m_cellNode1:setPositionY(posy)
	for index = 1, 3 do
		self.ui["m_islandCellBg"..index]:setVisible(index==cellBgType)
	end
end

function TheHeavensIslandCell:setLogDesc(infoList, content)
	infoList:removeAllChildren()
    local ContentLabel = cc.Label:createWithSystemFont(content, "Helvetica", 18, cc.size(0.0,0))
    ContentLabel:setPosition(cc.p(0,0))
    ContentLabel:setAnchorPoint(cc.p(0, 0))
    ContentLabel:setColor(cc.c3b(188,188,188))
    ContentLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    ContentLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    ContentLabel:setDimensions(infoList:getContentSize().width, 0)

	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(infoList:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		infoList:addChild(scrollView);
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(ContentLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = ContentLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, infoList:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end
end

---------------------------- 奖励单元 start----------------------------
local TheHeavensRewardCellSuper = Drequire("game.TheHeavens.TheHeavensRewardCell")
local TheHeavensRewardCell = class('TheHeavensRewardCellV2', TheHeavensRewardCellSuper)
function TheHeavensRewardCell:create(data, idx, iconSize)
    local ret = TheHeavensRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensRewardCell_ui"):create(ret)
	if ret:initView(data, idx, iconSize) then
		return ret
    end
    return nil
end
---------------------------- 奖励单元 end----------------------------

function TheHeavensIslandCell:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]
	local iconSize = 65
	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx, iconSize) end
	else
	 	local node = TheHeavensRewardCell:create(data, idx, iconSize)
		node:setTag(666)
		node:setPositionY(3)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function TheHeavensIslandCell:numberOfCellsInTableView(tab)
	return #self.m_rewardData
end

function TheHeavensIslandCell:numberOfGridsInCell(tab)
	return 1
end

function TheHeavensIslandCell:gridSizeForTable(tab)
	return 85, 85
end

function TheHeavensIslandCell:createRewardTableView(nodeTableView)
	nodeTableView:removeAllChildren()
	local listSize = nodeTableView:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_rewardTableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_rewardTableView:setDelegate(delegate)
	self.m_rewardTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	nodeTableView:addChild(self.m_rewardTableView)

	self.m_rewardTableView:reloadData()
end

function TheHeavensIslandCell:gridAtIndex2(tab, idx)
	if (idx >= #self.m_exploreCostData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_exploreCostData[idx + 1]
	local iconSize = 65
	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx, iconSize) end
	else
	 	local node = TheHeavensRewardCell:create(data, idx, iconSize)
		node:setTag(666)
		node:setPositionY(3)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function TheHeavensIslandCell:numberOfCellsInTableView2(tab)
	return #self.m_exploreCostData
end

function TheHeavensIslandCell:createRequiresTableView(nodeTableView)
	nodeTableView:removeAllChildren()
	local listSize = nodeTableView:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView2(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_requiresTableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_requiresTableView:setDelegate(delegate)
	self.m_requiresTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	nodeTableView:addChild(self.m_requiresTableView)

	self.m_requiresTableView:reloadData()
end

function TheHeavensIslandCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_icon1, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensIslandCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 and not touchInside(self.m_icon1, x, y) then return end
	
	local view = Drequire("game.TheHeavens.TheHeavensIslandCardView"):create(self.m_data, self.showType)
	PopupViewController:addPopupView(view)
end

return TheHeavensIslandCell
