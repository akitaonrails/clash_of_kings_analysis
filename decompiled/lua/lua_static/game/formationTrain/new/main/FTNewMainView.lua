-- @Author: yanwei
-- @Date:   2020-11-20 12:02:45
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-12 09:46:35
-- 阵法主界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTNewMainView = class('FTNewView', cc.Node)
function FTNewMainView:create( contenSize )
	local view = FTNewMainView.new()
	Drequire("game.formationTrain.new.main.FTNewMainView_ui"):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTNewMainView:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.configModel = self.control:getConfigModel()

	self.selectPage = 1 --当前选中的标签页
	self.posItems = {} --八个球
	self.pageItems = {} --阵法页Item
	self.selectPos = -1--选中的阵法
    self:initPositionItems()
    self.m_svPages = self:createScrollView(self.ui.m_pagesList, kCCScrollViewDirectionHorizontal)
	self.m_svPros = self:createScrollView(self.ui.m_prosList)
	self.m_spine = Utils.createSpine('sk_ftn_dianliang', nil,'sk_ftn_dianliang')
	if self.m_spine then
		self.ui.m_sk_zfp:addChild(self.m_spine)
	else
		self.ui.m_sprBg:setVisible(true)
	end
	local particle3 = Utils.createParticle('dianliang3')
	local particle4 = Utils.createParticle('dianliang4')
	if particle3 and particle4 then
		self.ui.m_particleGrard1:addChild(particle3)
		self.ui.m_particleGrard2:addChild(particle4)
	end
	local particle1 = Utils.createParticle('dianliang1')
	if particle1 then
		self.ui.m_nodeParticle1:addChild(particle1)
	end
	return true
end

function FTNewMainView:refreshView(  )
	--切换页签刷新
	self.pageData = self.bagModel:getFTPages()[self.selectPage] or {}
	self.totalDatas = self.bagModel:getPageEffects(self.pageData)
	self.suitDatas = self.bagModel:getPageCombEffect(self.pageData)
	self:updatePositionItems()
	self:updateGuard()
	self:updatePages()
	self:updatePros()

	self:playAnimation()
end

function FTNewMainView:playAnimation()
	-- 播放动画
	if not self.m_spine then
		return
	end
	local isFull = true
	for i = 1, 8 do
		if not self.pageData[i] then
			isFull = false
			break
		end
	end
	local actname = ''
	if isFull then
		actname = '2_loop'
	end
	self.ui.m_nodeParticle:removeAllChildren()
	self.m_spine:setToSetupPose()
	if not string.isNilOrEmpty(actname) then
		self.m_spine:setAnimation(0, actname, true) --初始状态都是待机
		local particle2 = Utils.createParticle('dianliang2')
		if particle2 then
			self.ui.m_nodeParticle:addChild(particle2)
		end
	else
		self.m_spine:clearTracks()
	end
end

function FTNewMainView:playGrowUpAnimation()
	-- 激活
	if not self.m_spine then
		return
	end
	self.ui.m_nodeParticle:removeAllChildren()
	local function spineEventHandler( event )
		self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_EVENT)
		local particle2 = Utils.createParticle('dianliang2')
		if particle2 then
			self.ui.m_nodeParticle:addChild(particle2)
		end
	end
	local function spineEventComplete(event)
		self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
		self:playAnimation()
	end
	self.m_spine:setToSetupPose()
	--shilianchou_tx1 shilianchou_tx2
	self.m_spine:registerSpineEventHandler(function(event) spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	self.m_spine:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
	self.m_spine:setAnimation(0, '1_growup', false)
end

function FTNewMainView:createTableView( parent, direction )
	local tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTNewMainView:createScrollView( parent, direction )
	--创建详情的滑动
	local viewSize = parent:getContentSize();
	local scrollView = CCScrollView:create(viewSize)
    scrollView:setDirection(direction or kCCScrollViewDirectionVertical)
    -- scrollView:setPosition(cc.size(viewSize.width/2, viewSize.height/2))
    local function _scrollViewDidScroll( view )
    	self:scrollViewDidScroll(scrollView)
    end
    scrollView:setDelegate()
    scrollView:registerScriptHandler(_scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
    parent:addChild(scrollView)
    return scrollView
end

function FTNewMainView:scrollViewDidScroll( view )
	if view == self.m_svPages then
		local dx = self.m_svPages:getContentOffset().x
		local viewSize = self.m_svPages:getViewSize()
		local contenSize = self.m_svPages:getContentSize()
	    self.ui.m_sprArrow:setVisible(dx>-contenSize.width+viewSize.width+50)
	end
end

function FTNewMainView:initPositionItems(  )
	--8个位置
	local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
	local FTNewPositionItem = Drequire('game.formationTrain.new.main.FTNewPositionItem')
	for i=1,8 do
		local item = FTNewPositionItem:create(i, true)
		self.ui['m_node'..i]:addChild(item)
		self.posItems[i] = item
		FTIconBase:setFTPos(self.ui['m_lblPos'..i], i)
	end
end

function FTNewMainView:updatePositionItems( )
	local isFull = true
	for i=1,8 do
		local item = self.posItems[i]
		local itemData = self.pageData[i]
		item:refreshItem(itemData, self.selectPage)
		if not itemData then
			isFull = false
		end
	end
	local bgPath = 'ftn_main_bg_light.png'
	if not isFull then
		bgPath = 'ftn_main_bg_gray.png'
	end
	self.ui.m_sprBg:setSpriteFrame(CCLoadSprite:call('loadResource', bgPath))
end

function FTNewMainView:updatePages(  )
	-- 阵法页列表
	local FTNewMainPageItem = Drequire('game.formationTrain.new.main.FTNewMainPageItem')
	local costs = self.configModel:parseFTPageUnlockCost()
	local maxPage = #costs
	if #self.pageItems <=0 then
		local root = cc.Node:create()
		local width = 0
		for i = 1, maxPage do
			local cell = FTNewMainPageItem:create()
			self.pageItems[i] = cell
			self.m_svPages:addChild(cell)
			cell:setPositionX(width)
			width = width+cell:getContentSize().width
		end
		self.m_svPages:addChild(root)
		local viewSize = self.ui.m_pagesList:getContentSize()
		local contentSize = cc.size(width, viewSize.height)
		self.m_svPages:setContentSize(contentSize)
		self.m_svPages:setContentOffset(ccp(0, 0));
	end
	local pageData = self.bagModel:getPageData()
	for i,v in ipairs(self.pageItems) do
		v:refreshCell(pageData[i], i-1, self.selectPage)
	end
end

function FTNewMainView:updatePros(  )
	-- 刷新属性
	self.ui.m_suitTitle:retain()
	self.ui.m_suitTitle:removeFromParent()
	self.ui.m_prosList:addChild(self.ui.m_suitTitle)
	self.ui.m_suitTitle:release()
	self.m_svPros:getContainer():removeChildByTag(99)
	local root = cc.Node:create()
	root:setTag(99)
	local height = 0
	--属性总览
	local FTNewMainTotalProsTCell = Drequire('game.formationTrain.new.main.FTNewMainTotalProsTCell')
	for i,v in ipairs(self.totalDatas) do
		local cell = FTNewMainTotalProsTCell:create()
		cell:refreshCell(v, i)
		height = height - cell:getContentSize().height
		root:addChild(cell)
		cell:setPositionY(height)
	end
	height = height -2
	--套装属性
	self.ui.m_suitTitle:setVisible(false)
	if #self.suitDatas>0 then
		height = height-16
		self.ui.m_suitTitle:setVisible(true)
		self.ui.m_suitTitle:retain()
		self.ui.m_suitTitle:removeFromParent()
		root:addChild(self.ui.m_suitTitle)
		self.ui.m_suitTitle:release()
		self.ui.m_suitTitle:setPositionY(height)
		height = height-16
	end
	local FTNewMainTotalProsSCell = Drequire('game.formationTrain.new.main.FTNewMainTotalProsSCell')
	for i,v in ipairs(self.suitDatas) do
		local _width, _height = 640, 112
		local suitList = v
	    if not table.isNilOrEmpty( suitList ) then
	        _height = _height + 56 * (#suitList - 1)
	    end
	    local cell = FTNewMainTotalProsSCell:create({width = _width, height = _height})
	    cell:refreshCell(v, i)
	    height = height-cell:getContentSize().height
	    root:addChild(cell)
	    cell:setPositionY(height)
	end
	local viewSize = self.ui.m_prosList:getContentSize()
	local contentSize = cc.size(viewSize.width, -height)
	self.m_svPros:setContentSize(contentSize)
	self.m_svPros:addChild(root)
	root:setPositionY(-height)
	self.m_svPros:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTNewMainView:updateGuard(  )
	-- 设置守城中
	local pageInfo = self.bagModel:getPageByIdx(self.selectPage)
	if not pageInfo then
		self.ui.m_nodeGuard:setVisible(false)
		self.ui.m_content:setVisible(false)
		return
	else
		self.ui.m_nodeGuard:setVisible(true)
		self.ui.m_content:setVisible(true)
	end
	local pageDefence = tonumber(pageInfo.defence)
	--9700205=设置守城  9700224=守城使用中 --9700225=出征中
	if pageDefence == 1 then
		self.ui.m_guardLabel:setString(getLang('9700224'))
	else
		self.ui.m_guardLabel:setString(getLang('9700205'))
	end
end

function FTNewMainView:onDefence( defence )
	-- 设置守军阵法页
	self:updateGuard()
end

function FTNewMainView:onClickSetGuard(  )
	--9700222=是否将此阵法设置为守城阵法
	--9700223=是否取消此阵法为守城阵法
	local pageInfo = self.bagModel:getPageByIdx(self.selectPage)
	local pageDefence = tonumber(pageInfo.defence)
	local dialog = getLang('9700222')
	local putOn = true
	if pageDefence == 1 then
		putOn = false
		dialog = getLang('9700223')
	end
	local dialogView = YesNoDialog:call("showYesDialog", dialog,false,cc.CallFunc:create(function() 
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainDefence(self.selectPage, putOn)
	end ), false)
end

function FTNewMainView:onShowPosition( posArr )
	-- 生效位置
	for i,idx in ipairs(posArr) do
		local item = self.posItems[idx]
		item:showItem()
	end
end

function FTNewMainView:reSelectPage( idx )
	--重新选择标签页
	self.selectPage = idx --当前选中的标签页
	self:refreshView()
end

function FTNewMainView:onNewPage( pageIdx )
	local cell = self.pageItems[pageIdx]
	local pageData = self.bagModel:getPageData()
	cell:refreshCell(pageData[pageIdx], pageIdx-1, self.selectPage)
end

function FTNewMainView:onLevelUp()
	-- 升级
	self:refreshView()
end

function FTNewMainView:onEnter(  )
	--设置守军阵法页
	gNotifierCenter:listen(Events.FormationTrainDefence, self.onDefence, self)
	--生效位置
	gNotifierCenter:listen(Events.FTMainPositionShow, self.onShowPosition, self)
	--选择阵法页
	gNotifierCenter:listen(Events.FTMainSelectPage, self.reSelectPage, self)
	--解锁新阵法页
	gNotifierCenter:listen(Events.FormationTrainNewPage, self.onNewPage, self)
	--升级
	gNotifierCenter:listen(Events.FTNewLevelUpDone, self.onLevelUp, self) --升级
end

function FTNewMainView:onExit(  )
	gNotifierCenter:ignoreScope(self)
end

return FTNewMainView