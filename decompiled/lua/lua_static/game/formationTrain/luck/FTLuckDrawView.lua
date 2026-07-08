-- @Author: yanwei
-- @Date:   2019-12-30 17:54:21
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-03 14:16:45
-- 阵法抽奖界面
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTLuckDrawView = class('FTLuckDrawView', function()
    return PopupBaseView:create()
end)
FTLuckDrawView.__index = FTLuckDrawView

local DRAW_1 = 1
local DRAW_2 = 10

function FTLuckDrawView:create( ... )
	local view = FTLuckDrawView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face")
	Drequire("game.formationTrain.luck.FTLuckDrawView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function FTLuckDrawView:initView( ... )
    --适配背景
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
    self.configModel = self.control:getConfigModel()
    self.poolDatas = {}--奖池数据
    self.poolIdx = 1--选择的奖池下标
    self.control.clickPoolIdx = 1
    --多语言
    self.ui.m_lblDescN:setString(getLang('9711907', DRAW_1))--9711907=演练{0}次
    self.ui.m_lblDescS:setString(getLang('9711907', DRAW_2))--9711907=演练{0}次
    self.ui.m_lblCostN:setString(DRAW_1)
    self.ui.m_lblCostS:setString(DRAW_2)
    self.ui.m_nodeAutoBreak:setVisible(isFunOpenByKey('formation_train_auto'))
    self.ui.m_boxNode:setVisible(isFunOpenByKey('formation_train_score'))
    self:updateScore()
    self:showDrawAction()

    if isFunOpenByKey('formation_train_period') then
    	self.ui.m_nodePool:setVisible(true)
    	self:createTableView()
    else
    	self.bagModel:checkDrawFreeNum()
    	self.ui.m_nodePool:setVisible(false)
    	self.ui.m_lblPositionDesc:setVisible(false)
    	self:updateView()
    end

	return true
end

function FTLuckDrawView:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTLuckDrawView:reloadData(  )
	self.m_tableView:reloadData()
	local cellWidth = 320
	local sumWidth = #self.poolDatas *cellWidth
	if sumWidth<640 then
		self.m_tableView:setTouchEnabled(false)
		self.m_tableView:setPositionX((640-sumWidth)/2)
	else
		self.m_tableView:setTouchEnabled(true)
		self.m_tableView:setPositionX(0)
	end
end

function FTLuckDrawView:getPoolData(  )
	-- 获取奖池数据
	if isFunOpenByKey('formation_train_period') then
		return self.poolDatas[self.poolIdx]
	else
		local drawInfo = self.bagModel:getDrawInfor()
		return {
			activityId = '0',
			drawId = '0',
			goodsId = self.configModel:getDrawCostItemId(),
			score = '1',
			freeTimes = drawInfo.freeTimes,
			updateTime = drawInfo.updateTime,
		}
	end
end

function FTLuckDrawView:showDrawAction(  )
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
				-- 播放完成				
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

function FTLuckDrawView:updateView(  )
	-- 刷新界面
	local poolData = self:getPoolData()
	self.itemId = tonumber(poolData.goodsId)
	--道具
	self.ui.m_nodeIconN:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(self.itemId, self.ui.m_nodeIconN, cc.size(36, 36))
    self.ui.m_nodeIconN:removeChildByTag(GOODS_BG_TAG)
    self.ui.m_nodeIconS:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(self.itemId, self.ui.m_nodeIconS, cc.size(36, 36))
    self.ui.m_nodeIconS:removeChildByTag(GOODS_BG_TAG)
    self.ui.m_nodeIcon2S:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(self.itemId, self.ui.m_nodeIcon2S, cc.size(36, 36))
    self.ui.m_nodeIcon2S:removeChildByTag(GOODS_BG_TAG)

    local score = tonumber(poolData.score) or 0
    self.ui.m_boxNode:setVisible(score>0 and isFunOpenByKey('formation_train_score'))
    local activityConfig = self.configModel:getFormationTrainActivityByDrawID(poolData.drawId)
    local dialog = activityConfig.dialog or ''
    self.ui.m_lblPositionDesc:setString(getLang(dialog))

    self:updateNumber()
    self:freshNormalBtn()
end

function FTLuckDrawView:freshNormalBtn( ... )
	-- 刷新普通抽奖按钮
	local drawInfor = self:getPoolData()
	local sumFreeNum = self.configModel:getDrawFreeNum()
	local freeTimes = tonumber(drawInfor.freeTimes)
	local updateTime = atoi(drawInfor.updateTime or 0)/1000
	local nowTime = getTimeStamp()
	self:unScheduleCutDown()
	if not freeTimes then
		--没有免费次数
		self.ui.m_lblFreeN:setVisible(false)
		self.ui.m_nodeIconN:setVisible(true)
		self.ui.m_lblCostN:setVisible(true)
	elseif freeTimes > 0 then
		--免费
		self.ui.m_lblFreeN:setVisible(true)
		self.ui.m_nodeIconN:setVisible(false)
		self.ui.m_lblCostN:setVisible(false)
	else
		--收费
		self.ui.m_lblFreeN:setVisible(false)
		self.ui.m_nodeIconN:setVisible(true)
		self.ui.m_lblCostN:setVisible(true)
	end

	if not freeTimes then
		--没有免费次数
		self.ui.m_lblLeftN:setString('')
	elseif nowTime < updateTime and freeTimes<=0 then
		--免费倒计时
		self:updateCutDown()
    	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
    else
    	--倒计时结束 或次数完成
		local tabCont = {getLang('9711908'), sumFreeNum, '/', freeTimes}
		self.ui.m_lblLeftN:setString(table.concat(tabCont, ''))--9711908=今日剩余演练次数:
	end
end

function FTLuckDrawView:updateCutDown( dt )
	-- 刷新倒计时
	local drawInfor = self:getPoolData()
	local updateTime = atoi(drawInfor.updateTime)/1000
	local nowTime = getTimeStamp()
	if nowTime >= updateTime then
		--结束
		self:unScheduleCutDown()
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainPool()
	else
		local leftTime = updateTime - nowTime
		local _stamp = format_time(leftTime)
		self.ui.m_lblLeftN:setString(_stamp..getLang('9711906'))--9711906 免费
	end
end

function FTLuckDrawView:unScheduleCutDown( ... )
	-- 停止计时器
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function FTLuckDrawView:updateNumber()
    local count = self:getItemNum()
    self.ui.m_lblLeftS:setString('X' .. count)
end

function FTLuckDrawView:getItemNum(  )
	local itemId = atoi(self.itemId)
	local count = 0
    if itemId > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo == nil then
            return count
        end
        count = tinfo:call("getCNT")
    end
    return count
end

function FTLuckDrawView:updateScore(  )
	-- 刷新分数
	if self.ui.m_boxNode:isVisible() then
		local nowScore = self.bagModel:getDrawScore()
		local maxScore = self.configModel:getDrawMaxScore()
		local canExchangeTimes = self.bagModel:getDrawnExchangeTimes()
		self.ui.m_lblBoxNow:setString(nowScore)
		self.ui.m_lblBoxMeddle:setString('/')
		local strExChange = ''
		local gray = nowScore<maxScore
		if isFunOpenByKey('formation_guarantee') then
			strExChange = '('..canExchangeTimes..')'
			gray = canExchangeTimes<=0	
		end
		self.ui.m_lblBoxSum:setString(maxScore..strExChange)
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBox, gray)
		local color = cc.c3b(255, 255, 255)
		if gray then
			color = cc.c3b(255, 0, 0)
		end
		self.ui.m_lblBoxNow:setColor(color)
	end
end

function FTLuckDrawView:cellSizeForTable(tab, idx)
	return 290, 160
end

function FTLuckDrawView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.formationTrain.luck.FTLuckDrawPoolCell'):create()
	end
	cell:refreshCell(self.poolDatas[idx+1], idx)
	return cell
end

function FTLuckDrawView:numberOfCellsInTableView( tab, idx )
	return #self.poolDatas
end

function FTLuckDrawView:onClickBtnNormal(  )
	if self.bagModel:checkBagMax() then
		LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
		return
	end
	--检查道具
	if self.ui.m_lblCostN:isVisible() then
		local count = self:getItemNum()
		if count<DRAW_1 then
			LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
			return
		end
	end

	local poolData = self:getPoolData()
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDraw(DRAW_1, poolData.activityId, poolData.drawId)
end

function FTLuckDrawView:onClickBtnSenior(  )
	if self.bagModel:checkBagMax() then
		LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
		return
	end

	local count = self:getItemNum()
	if count<DRAW_2 then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
		return
	end

	local poolData = self:getPoolData()
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDraw(DRAW_2, poolData.activityId, poolData.drawId)
end

function FTLuckDrawView:onClickRewardPool(  )
	local FTLuckDrawRewardPoolView = Drequire('game.formationTrain.luck.FTLuckDrawRewardPoolView')
	local view = FTLuckDrawRewardPoolView:create()
	PopupViewController:addPopupView(view)
end

function FTLuckDrawView:onClickFAQ(  )
	FaqHelper:call("showSingleFAQ", "45301")
end

function FTLuckDrawView:onClickMain( ... )
	-- 跳转阵法主页
	PopupViewController:call("removePopupView", self)
	
	local FTMainView = Drequire('game.formationTrain.main.FTMainView')
    local view = FTMainView:create()
    PopupViewController:addPopupInView(view, false)
end

function FTLuckDrawView:onClickAuction()
	-- 阵法拍卖行
	PopupViewController:call("removePopupView", self)
	local FTAuctionView = Drequire('game.formationTrain.auction.FTAuctionView')
	local view = FTAuctionView:create()
	PopupViewController:addPopupInView(view, false)
end

function FTLuckDrawView:onClickGet(  )
	-- 获取来源
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function FTLuckDrawView:onClickAutoBreak(  )
	-- 自动分解
	local nowSelects = self.bagModel:parseAutoBreakToSelects()
	-- dump(nowSelects)
	local view = Drequire('game.formationTrain.bag.FTAutoBreakView'):create(function ( selects )
		-- selects筛选的结果
		-- dump(selects)
		local res = self.bagModel:parseAutoBreakToStr(selects)
		-- Dprint('res--', res)
		if not string.isNilOrEmpty(res) then
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainAutoBreak(res)
		end
	end, nowSelects)
	PopupViewController:addPopupView(view)
end

function FTLuckDrawView:onClickInfo(  )
	-- 概率信息
	local view = Drequire('game.formationTrain.luck.FTLuckDrawProbability'):create()
	PopupViewController:addPopupView(view)
end

function FTLuckDrawView:onClickBox(  )
	-- 次数奖励
	local nowScore = self.bagModel:getDrawScore()
	local maxScore = self.configModel:getDrawMaxScore()
	local canExchangeTimes = self.bagModel:getDrawnExchangeTimes()
	local isReward = nowScore>=maxScore
	local dialog = '9712357'
	if isFunOpenByKey('formation_guarantee') then
		isReward = canExchangeTimes>0
		dialog = '52034859'
	end
	if isReward then
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainExchange()
	else
		--9712356=阵法积分
		--9712357=累计抽取{0}次后，开启宝箱，必定获得一个随机兵种随机部位的橙色品质的阵法
		local maxScore = self.configModel:getDrawMaxScore()
		local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
		local view = YesNoDialog2.create(getLang("9712356"), getLang(dialog, maxScore), function (  )
	 	end, {oneBtnOK = true})
	 	PopupViewController:addPopupView(view)
	end
end

function FTLuckDrawView:onDraw( tbl )
	-- 抽卡成功
	self:freshNormalBtn()
	self:updateScore()
	local balls = tbl.balls
	local FTLuckDrawRewardView = Drequire('game.formationTrain.luck.FTLuckDrawRewardView')
	local view = FTLuckDrawRewardView:create(balls)
	PopupViewController:addPopupView(view)
end

function FTLuckDrawView:onExchange( tbl )
	-- 积分抽卡成功
	self:updateScore()
	local FTLuckDrawRewardView = Drequire('game.formationTrain.luck.FTLuckDrawRewardView')
	local view = FTLuckDrawRewardView:create({tbl.ball}, nil, true)
	PopupViewController:addPopupView(view)
end

function FTLuckDrawView:onGetPool(  )
	-- 收到奖池
	self.poolDatas = self.bagModel:getDrawPool()
	self.poolIdx = 1
    self.control.clickPoolIdx = 1
	self:updateView()
	self:reloadData()
end

function FTLuckDrawView:onSelectPool(  )
	--选中奖池
	if self.poolIdx == self.control.clickPoolIdx then
		return
	end
	self.poolIdx = self.control.clickPoolIdx
	self:updateView()
end

function FTLuckDrawView:onEnter(  )
	registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
	gNotifierCenter:listen(Events.FormationTrainDraw, self.onDraw, self)
	gNotifierCenter:listen(Events.FormationTrainExchange, self.onExchange, self)
	gNotifierCenter:listen(Events.FormationTrainPool, self.onGetPool, self)
	gNotifierCenter:listen(Events.FormationTrainPoolSelect, self.onSelectPool, self)

	if isFunOpenByKey('formation_train_period') then
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainPool()
	end
end

function FTLuckDrawView:onExit(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	gNotifierCenter:ignore(Events.FormationTrainDraw, self.onDraw, self)
	gNotifierCenter:ignore(Events.FormationTrainExchange, self.onExchange, self)
	gNotifierCenter:ignore(Events.FormationTrainPool, self.onGetPool, self)
	gNotifierCenter:ignore(Events.FormationTrainPoolSelect, self.onSelectPool, self)
	self:unScheduleCutDown()
end

return FTLuckDrawView