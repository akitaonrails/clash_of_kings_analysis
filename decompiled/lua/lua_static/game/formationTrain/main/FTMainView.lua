-- @Author: yanwei
-- @Date:   2020-01-02 14:17:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 19:00:21
-- 阵法主界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTPositionItem = Drequire('game.formationTrain.main.FTPositionItem')

local BottomName = {--底部控件的名字
	FTMainTotalProsNode = 'FTMainTotalProsNode', --属性总览
	FTMainOneProsNode = 'FTMainOneProsNode', --阵法详情
	FTMainNoneNode = 'FTMainNoneNode', --阵法列表
}

local FTMainView = class('FTMainView', function()
    return PopupBaseView:create()
end)
FTMainView.__index = FTMainView

function FTMainView:create( page, select )
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	local view = FTMainView.new()
	Drequire("game.formationTrain.main.FTMainView_ui"):create(view, 1)
	if view:initView(page, select) then
		return view
	end
end

function FTMainView:initView( page, select )
	--适配
	-- local winSize = self.ui.m_root:getContentSize()
	-- local scale = 1136/winSize.height
	-- scale = math.min(scale, 1)
	-- self.ui.m_baseNode:setScale(scale)

	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()

	self.posItems = {} --八个球
	self.pageNode = nil --阵法页选择界面
	self.selectPage = page or 1 --当前选中的标签页
	self.selectPos = select or -1--选中的阵法
    self:initPositionItems()
    
    self:showDrawAction()
	return true
end

function FTMainView:showDrawAction(  )
	-- 抽卡动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --粒子
	local plistPath = rootPath .. "skinparticle/zhefashilianchou_lizi1.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath)
    if particle then
        self.ui.m_nodeAct:addChild(particle)
        particle:setZOrder(1)
    end
    --动画
    local skin_file = rootPath .. "sk_shilianchoutx.atlas" 
    local skin_json = rootPath .. "sk_shilianchoutx.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if cktx then
        	local function spineEventHandler( event )
        		cktx:setAnimation(0, "shilianchou_tx1_loop", false)
        	end
        	cktx:setToSetupPose()
        	--shilianchou_tx1 shilianchou_tx2
            cktx:setAnimation(0, "shilianchou_tx1", false)
            cktx:registerSpineEventHandler(function(event) spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            self.ui.m_nodeAct:addChild(cktx)
        end
    end
end

function FTMainView:updateUI( page, selectPos )
	--重新选择标签页
	self.selectPage = page or self.selectPage --当前选中的标签页
	self.pageData = self.bagModel:getFTPages()[self.selectPage] or {}
	self.selectPos = selectPos or self.selectPos --选中的阵法
	self:updatePositionItems()
	self:onClickPosition(self.selectPos, true)
    self:initFTPage()
    self:updateGuard()
end

function FTMainView:initPositionItems( ... )
	--8个位置
	for i=1,8 do
		local item = FTPositionItem:create(i, true)
		self.ui['m_node'..i]:addChild(item)
		self.posItems[i] = item
	end
end

function FTMainView:updatePositionItems( )
	for i=1,8 do
		local item = self.posItems[i]
		local itemData = self.pageData[i]
		item:refreshItem(itemData)
	end
end

function FTMainView:reSelectPage( idx )
	--重新选择标签页
	self.selectPage = idx or self.selectPage --当前选中的标签页
	self.pageData = self.bagModel:getFTPages()[self.selectPage] or {}
	self.selectPos = -1 --选中的阵法
	self:initBottom(BottomName.FTMainTotalProsNode)
    self:initFTPage()
    self:updatePositionItems()
    self:updateGuard()
end

function FTMainView:initBottom( findName )
	--底部
	local children = self.ui.m_bottom:getChildren()
	local findNode = nil
	for idx, node in pairs(children) do
		if node:getName() ~= findName then
			node:setVisible(false)
		else
			findNode = node
			node:setVisible(true)
		end
	end
	self:updateBottomNode(findName, findNode)
end

function FTMainView:updateBottomNode( nodeName, findNode )
	local node = findNode
	local bottomSize = self.ui.m_bottom:getContentSize()
	if nodeName == BottomName.FTMainTotalProsNode then
		if not node then
			local cls = Drequire('game.formationTrain.main.FTMainTotalProsNode')
			node = cls:create(bottomSize)
			self.ui.m_bottom:addChild(node)
			node:setName(nodeName)
			node:setPosition(ccp(bottomSize.width/2, bottomSize.height))
		end
		node:refreshView(self.pageData)
	elseif nodeName == BottomName.FTMainOneProsNode then
		if not node then
			local cls = Drequire('game.formationTrain.main.FTMainOneProsNode')
			node = cls:create(bottomSize)
			self.ui.m_bottom:addChild(node)
			node:setName(nodeName)
			node:setPosition(ccp(bottomSize.width/2, bottomSize.height))
		end
		node:refreshView(self.pageData, self.pageData[self.selectPos])
	elseif nodeName == BottomName.FTMainNoneNode then
		if not node then
			local cls = Drequire('game.formationTrain.main.FTMainNoneNode')
			node = cls:create(bottomSize)
			self.ui.m_bottom:addChild(node)
			node:setName(nodeName)
			node:setPosition(ccp(bottomSize.width/2, bottomSize.height))
		end
		node:refreshView(self.selectPos, self.selectPage)
	end
end

function FTMainView:initFTPage(  )
	local pageName = self.bagModel:getPageNameByIdx(self.selectPage)
	self.ui.m_lblPageName:setString(pageName)
	self.ui.m_titleTxt:setString(pageName)
end

function FTMainView:showFTPage(  )
	-- 标签页
	if not self.pageNode then
		self.pageNode = Drequire('game.formationTrain.main.FTMainPageSelectNode'):create()
		self.ui.m_pageView:addChild(self.pageNode)
	end
	self.pageNode:refreshView(self.selectPage)
end

function FTMainView:updateGuard(  )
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

function FTMainView:onClickFAQ(  )
	FaqHelper:call("showSingleFAQ", "45301")
end

function FTMainView:onClickPosition( index, force )
	if not force and self.selectPos == index then
		return
	end
	if self.selectPos>0 then
		self.posItems[self.selectPos]:setBGLight(false)
	end
	self.selectPos = index
	if index ~= -1 then
		self.posItems[self.selectPos]:setBGLight(true)
		if self.pageData[index] then
			--选中有数据
			self:initBottom(BottomName.FTMainOneProsNode)
		else
			--选中位置没有数据
			self:initBottom(BottomName.FTMainNoneNode)
		end
	else
		--没有选中
		self:initBottom(BottomName.FTMainTotalProsNode)
	end
end

function FTMainView:onShowBottom( bottomName )
	if bottomName == BottomName.FTMainTotalProsNode then
		self:onClickPosition(-1)
	end
end

function FTMainView:onClickPage(  )
	-- 点击阵法页
	self:showFTPage()
end

function FTMainView:onClickSetGuard(  )
	-- 设置守城
	--[[
	--testyanwei
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(1), "aormationId")
	local FTBattleView = Drequire('game.formationTrain.common.FTBattleView')
	local view = FTBattleView:create(dict)
	PopupViewController:addPopupView(view)
	]]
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

function FTMainView:onClickLuck( ... )
	-- 阵法演练的跳转
	PopupViewController:call("removePopupView", self)
	
	local FTLuckDrawView = Drequire('game.formationTrain.luck.FTLuckDrawView')
    local view = FTLuckDrawView:create()
    PopupViewController:addPopupInView(view, false)
end

function FTMainView:onShowPosition( posArr )
	-- 生效位置
	for i,idx in ipairs(posArr) do
		local item = self.posItems[idx]
		item:showItem()
	end
end

function FTMainView:onChangeName( data )
	-- 修改阵法页名字
	if self.selectPage == tonumber(data.page) then
		self:initFTPage()
	end
end

function FTMainView:onDefence( defence )
	-- 设置守军阵法页
	self:updateGuard()
end

function FTMainView:onEnter(  )
	--选择一个阵法位置
	gNotifierCenter:listen(Events.FTPositionItemSelect, self.onClickPosition, self)
	--显示某个底
	gNotifierCenter:listen(Events.FTMainShowBottom, self.onShowBottom, self)
	--选择阵法页
	gNotifierCenter:listen(Events.FTMainSelectPage, self.reSelectPage, self)
	--更改阵法页名字
	gNotifierCenter:listen(Events.FormationTrainChangeName, self.onChangeName, self)
	--生效位置
	gNotifierCenter:listen(Events.FTMainPositionShow, self.onShowPosition, self)
	--刷新UI
	gNotifierCenter:listen(Events.FormationTrainChange, self.updateUI, self)
	--设置守军阵法页
	gNotifierCenter:listen(Events.FormationTrainDefence, self.onDefence, self)

	self:updateUI(self.selectPage, self.selectPos)
end

function FTMainView:onExit(  )
	gNotifierCenter:ignore(Events.FTPositionItemSelect, self.onClickPosition, self)
	gNotifierCenter:ignore(Events.FTMainShowBottom, self.onShowBottom, self)
	gNotifierCenter:ignore(Events.FTMainSelectPage, self.reSelectPage, self)
	gNotifierCenter:ignore(Events.FormationTrainChangeName, self.onChangeName, self)
	gNotifierCenter:ignore(Events.FTMainPositionShow, self.onShowPosition, self)
	gNotifierCenter:ignore(Events.FormationTrainChange, self.updateUI, self)
	gNotifierCenter:ignore(Events.FormationTrainDefence, self.onDefence, self)
end

return FTMainView