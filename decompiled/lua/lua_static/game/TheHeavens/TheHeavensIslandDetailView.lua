-- 天空之境-岛屿详情
local TheHeavensIslandDetailView = class("TheHeavensIslandDetailView",
	function()
		return PopupBaseView:create()
	end
)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function TheHeavensIslandDetailView:create(params)
	local view = TheHeavensIslandDetailView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensIslandDetailView.ccbi",0,nil,true,{"onClickGoBtn","onCloseButtonClick"})
	if view:initView(params) then
		return view
	end
end

function TheHeavensIslandDetailView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIslandIcon_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensMonsterIcon_face")
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.params = params
	self.islandId = self.params.islandId
	self.fightTotalPower = self.thCtrl:getFightTotalPower()
	local landCfg = self.thCtrl:getLandCfgById(self.islandId)
	if not landCfg then return false end
	self.landCfg = landCfg
	
	self.ui.m_titleLabel:setString(getLang(landCfg.name))
	local sf = CCLoadSprite:call("getSF", landCfg.icon..".png")
    if sf then
        self.ui.m_icon:setSpriteFrame(sf)
    end
	self.descLabel = self:initDesc(self.ui.m_descNode, getLang(landCfg.desc))
	local hardLevel,hardLevelName = self.thCtrl:getHardLevelByPower(self.fightTotalPower,1,self.islandId)
	if hardLevel ~= nil then
		local hardStr = getLang("52645214")..hardLevelName
		self.ui.m_lbHardLevel:setString(hardStr)
	end
	self.ui.m_lblCondition:setString(getLang("52691128"))
	self.ui.m_lblRequire:setString(getLang("52645209"))
	self.ui.m_lblMonster:setString(getLang("52645215"))
	self.ui.m_lblReward:setString(getLang("52027186"))
	self.ui.m_lbgoBtn:setString(getLang("106228"))

	self:initTableView()
	self:updateView()
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Island_Goto", self.ui.m_goBtn)
	registerTouchHandler(self)
	return true
end

function TheHeavensIslandDetailView:updateView()
	self.exploreLv = self.thCtrl.curExploreLv
	self.m_monsterData = self:getMonstersByIsland(self.landCfg)
	self:createMonstersTableView(self.ui.m_nodeTableView2, self.m_monsterData)
	self.m_rewardData = self:getDropRewards(self.landCfg)
	self:createRewardTableView(self.ui.m_nodeTableView3, self.m_rewardData)

	self:updateRequires()
end

function TheHeavensIslandDetailView:updateRequires( )
	local height = 290
	local mPosY = 235
	local data = self.landCfg
	local conditionState,conditionData = self:getConditionData(data)
	local showCondition = #conditionData>0
	if showCondition then
		self.ui:setTableViewDataSource("m_listTableView", conditionData)
		self.ui.m_listTableView:setTouchEnabled(#conditionData>=3)
		height = height + 135
		mPosY = mPosY - 140
	end
	self.ui.m_conditionNode:setVisible(showCondition)

	local exploreCostData,costNeedState = self.thCtrl:getExploreRewards(data.id)
	self.m_exploreCostData = exploreCostData
	local showNeed = #self.m_exploreCostData > 0
	self.ui.m_needNode:setVisible(showNeed)
	if showNeed then
		self.ui.m_needNode:setPositionY(mPosY)
		self:createRequiresTableView(self.ui.m_nodeTableView1, self.m_exploreCostData)
		height = height + 135
		mPosY = mPosY - 140
	end
	local goState = conditionState and costNeedState
	self.ui.m_goBtn:setEnabled(goState)

	self.ui.m_monsterNode:setPositionY(mPosY)
	self.ui.m_rewardsNode:setPositionY(mPosY-140)
	self.ui.m_bgSpr:setContentSize(cc.size(538, height))
end

function TheHeavensIslandDetailView:initDesc(infoList, content, size)
	if not size then size = 18 end
	infoList:removeAllChildren()
    local ContentLabel = cc.Label:createWithSystemFont(content, "Helvetica", size, cc.size(0.0,0))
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
	return ContentLabel
end

function TheHeavensIslandDetailView:initTableView()
	TableViewSmoker:createView(self.ui, "m_listTableView", "game.TheHeavens.TheHeavensRenovationConditionCell", 1, 3, "TheHeavensRenovationConditionCell")
end

function TheHeavensIslandDetailView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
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

function TheHeavensIslandDetailView:gridAtIndex(tab, idx)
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

function TheHeavensIslandDetailView:numberOfCellsInTableView(tab)
	return #self.m_rewardData
end

function TheHeavensIslandDetailView:numberOfGridsInCell(tab)
	return 1
end

function TheHeavensIslandDetailView:gridSizeForTable(tab)
	return 85, 85
end

function TheHeavensIslandDetailView:createRewardTableView(nodeTableView)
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

function TheHeavensIslandDetailView:gridAtIndex2(tab, idx)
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

function TheHeavensIslandDetailView:numberOfCellsInTableView2(tab)
	return #self.m_exploreCostData
end

function TheHeavensIslandDetailView:createRequiresTableView(nodeTableView)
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


function TheHeavensIslandDetailView:gridAtIndexM(tab, idx)
	if (idx >= #self.m_monsterData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_monsterData[idx + 1]
	data.parentView = self
	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx) end
	else
		local node = Drequire("game.TheHeavens.TheHeavensIslandDetailIconCell"):create(data, idx)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function TheHeavensIslandDetailView:numberOfCellsInTableViewM(tab)
	return #self.m_monsterData
end

function TheHeavensIslandDetailView:createMonstersTableView(nodeTableView)
	nodeTableView:removeAllChildren()
	local listSize = nodeTableView:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndexM(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableViewM(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_monstersTableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_monstersTableView:setDelegate(delegate)
	self.m_monstersTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	nodeTableView:addChild(self.m_monstersTableView)

	self.m_monstersTableView:reloadData()
end

-- 获取岛屿前置条件数据
function TheHeavensIslandDetailView:getConditionData(landCfg)
	local conditionState = true
	local conditionData = {}
	if not landCfg then return conditionState,conditionData end
	if landCfg.exploreLowerLimitLv ~= nil then
		conditionState = self.exploreLv >= landCfg.exploreLowerLimitLv
		if landCfg.exploreLowerLimitLv > 0 then
			table.insert(conditionData, {conditionStr="", level=landCfg.exploreLowerLimitLv,okState=conditionState, jump="levelup",fromViewType=2, parentView=self})
		end
	end
	local devicesStr = landCfg.requirement_device_level
	if devicesStr then
		local tempTbl = string.split(devicesStr, "|")
		for key,v in pairs(tempTbl) do
			local vTbl = string.split(v, ";")
			local level = self.thCtrl:getDeviceLevelById(vTbl[1])
			if level < atoi(vTbl[2]) then 
				conditionState = false
			end
			table.insert(conditionData, {deviceId=vTbl[1], level=vTbl[2],okState=level>=atoi(vTbl[2]),fromViewType=2, parentView=self})
		end
	end
	
	return conditionState,conditionData
end

-- 获取岛屿的掉落奖励
function TheHeavensIslandDetailView:getDropRewards(islandData)
	if string.isNilOrEmpty(islandData) or string.isNilOrEmpty(islandData.item) then return {} end
	local m_rewards = {}
	local tempItemTbl = string.split(islandData.item, ";") 
	for index, _itemid in ipairs(tempItemTbl) do
		local isItemBling = self.thCtrl:isBlingItem(_itemid)
		table.insert(m_rewards, {type=getRewardType(_itemid), value={itemId=_itemid,num=0},isBling=isItemBling})
	end
	return m_rewards
end

-- 获取岛屿的怪
function TheHeavensIslandDetailView:getMonstersByIsland(islandData)
	if string.isNilOrEmpty(islandData) or string.isNilOrEmpty(islandData.monster) then return {} end
	local monsterData = {}
	local monsterArr = string.split(islandData.monster, "|")
	local totalRate = 0
	for k, value in ipairs(monsterArr) do
		local valueArr = string.split(value, ";")
		totalRate = totalRate + atoi(valueArr[2])
	end
	for k, value in ipairs(monsterArr) do
		local valueArr = string.split(value, ";")
		local monsterId = valueArr[1]
		local mData = self.thCtrl:getMonsterById(monsterId)
		if mData then
			mData.monsterId = monsterId
			local rate = (atoi(valueArr[2]) / totalRate) * 1000000
			mData.rate = rate
			table.insert( monsterData, #monsterData + 1, mData )
		end
	end
	return monsterData
end

function TheHeavensIslandDetailView:setIconTouchTip(params)
	local tbl = dictToLuaTable(params)
	if tbl.state then
		local x,y = atoi(tbl.x),atoi(tbl.y)
		local scale = 1
        if not self.m_descNode then
            self.m_descNode = CommonItemDescNode:call("create", getLang(tbl.name), getLang(tbl.desc), false)
			self:addChild(self.m_descNode)
		end
		callItSelfCallFunc(self.m_descNode, "setItemNameAndContent", getLang(tbl.name), getLang(tbl.desc))
		self.m_descNode:setVisible(true)
		if x and y then
			local p = self:convertToNodeSpace(cc.p(x,y))
			if p.x - self.m_descNode:getContentSize().width * scale / 2 <= 0 then
				p.x = self.m_descNode:getContentSize().width * scale / 2 + 40
			end
			if p.x + self.m_descNode:getContentSize().width * scale  / 2 >= self:getContentSize().width then
				p.x = self:getContentSize().width - self.m_descNode:getContentSize().width * scale  / 2 - 40
			end
			p.y = p.y+90
			self.m_descNode:setPosition(p)
		end
	else
		if self.m_descNode then
			self.m_descNode:setVisible(false)
		end
	end
end

function TheHeavensIslandDetailView:theHeavensInfoBack(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.exploreLv ~= nil and self.exploreLv ~= atoi(tbl.exploreLv) then
		self.exploreLv = atoi(tbl.exploreLv)
		self:updateView()
	end
end

function TheHeavensIslandDetailView:onEnter( )
	registerScriptObserver(self, self.updateRequires, "MsgTheHeavensReformCommand")
	registerScriptObserver(self, self.setIconTouchTip, "MsgTheHeavensShowTouchTip")
	registerScriptObserver(self, self.theHeavensInfoBack, "MsgTheHeavensInfoCommand")
end

function TheHeavensIslandDetailView:onExit( )
	unregisterScriptObserver(self, "MsgTheHeavensReformCommand")
	unregisterScriptObserver(self, "MsgTheHeavensShowTouchTip")
	unregisterScriptObserver(self, "MsgTheHeavensInfoCommand")
end

function TheHeavensIslandDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensIslandDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensIslandDetailView:onClickGoBtn()
	self.thCtrl:requestChooseIsland(self.islandId)
	self:call("closeSelf")
end

function TheHeavensIslandDetailView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensIslandDetailView