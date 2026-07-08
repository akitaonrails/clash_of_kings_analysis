-- @Author: yanwei
-- @Date:   2020-11-20 12:04:17
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-13 11:02:31
-- 抽卡界面
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local Utils = Drequire('game.formationTrain.utils.Utils')
local LibaoPusherMgrIns = require("game.LiBao.LibaoPusher.LibaoPusherMgr").getInstance()
local FTNewLuckDrawView = class('FTNewView', cc.Node)
local DRAW_1 = 1
local DRAW_2 = 10
local DRAW_100 = 100
local LibaoPushType = 'ft_lucky_draw'
function FTNewLuckDrawView:create( contenSize )
	local view = FTNewLuckDrawView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "HeroRecruit2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeroRecruit3_face")
	Drequire("game.formationTrain.new.luck.FTNewLuckDrawView_ui"):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTNewLuckDrawView:initView(  )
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
	self.ui.m_lblNPCName:setString('Princess')
    self.ui.m_nodeAutoBreak:setVisible(isFunOpenByKey('formation_train_auto'))
    self.ui.m_boxNode:setVisible(isFunOpenByKey('formation_train_score'))

    if isFunOpenByKey('formation_train_period') then
    	self.ui.m_nodePool:setVisible(true)
    	self:createTableView()
	end
	self.m_spine = Utils.createSpine('sk_ftn_chouka', 'animation1','sk_ftn_chouka')
	if self.m_spine then
		self.ui.m_nodeAct:addChild(self.m_spine)
	else
		self.ui.m_sprBg:setVisible(true)
	end
	local particle = Utils.createParticle('chouka_liangdian')
	if particle then
		self.ui.m_nodeParticle:addChild(particle)
	end

	local modelLayer = CCModelLayerColor:call("create")
	modelLayer:setColor(cc.c3b(0, 0, 0))
	modelLayer:setOpacity(0)
    modelLayer:setContentSize(self.ui.m_bTouchNode:getContentSize())
    modelLayer:setAnchorPoint(ccp(0.5, 0.5))
	self.ui.m_bTouchNode:addChild(modelLayer)
	modelLayer:setVisible(false)
	self.modelLayer = modelLayer

	if CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face") then
		self.ui.m_marqJump:setString(getLang("9461466"))--阵法演练狂欢
		if self:timeNotOpen() then 
			self.ui.m_btnJump:setVisible(false)
			self.ui.m_marqJump:setVisible(false)
		else
			self.ui.m_btnJump:setVisible(true)
			self.ui.m_marqJump:setVisible(true)
		end
	end

	--阵法弹窗礼包
	self.ui.m_showLibaoBtn:setEnabled(false)
	self:createLibaoIcon()

	--幸运日
	self:initLuckyDay()

	--百联抽
	self.m_draw100 = isFunOpenByKey('formation_train_100')
	self.ui.m_nodeRecruit100:setVisible(self.m_draw100)

	return true
end

function FTNewLuckDrawView:refreshView(  )
	--切换页签刷新
	self:updateScore()
	self:playArrowAnimation()
	if isFunOpenByKey('formation_train_period') then
    	self.ui.m_nodePool:setVisible(true)
    else
    	self.bagModel:checkDrawFreeNum()
    	self.ui.m_nodePool:setVisible(false)
    	self.ui.m_lblPositionDesc:setVisible(false)
    	self:updateView()
    end
end

function FTNewLuckDrawView:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTNewLuckDrawView:reloadData(  )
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

function FTNewLuckDrawView:getPoolData(  )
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

function FTNewLuckDrawView:playArrowAnimation()
	-- 箭头动画
	self.ui.m_selectArrow:stopAllActions()
	self.ui.m_selectArrow:setPositionY(50)
	self.ui.m_selectArrow:runAction(cc.RepeatForever:create(cc.Sequence:create(
		cc.MoveBy:create(1, cc.p(0, -30)), cc.MoveBy:create(1, cc.p(0, 30))
	)))
end

function FTNewLuckDrawView:showDrawAction( callback )
	-- 抽卡动画
	if not self.m_spine then
		if callback then
			callback()
		end
		return
	end
	local function spineEventHandler( event )
		self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_EVENT)
		self.modelLayer:setVisible(false)
		if callback then
			callback()
		end
	end
	local function spineEventComplete(event)
		self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
		self.m_spine:setAnimation(0, 'animation1', true)
	end
	self.m_spine:setToSetupPose()
	self.m_spine:registerSpineEventHandler(function(event) spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	self.m_spine:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
	self.m_spine:setAnimation(0, 'animation2', false)
	self.modelLayer:setVisible(true)
end
function FTNewLuckDrawView:checkdraw100()
	local count = self:getItemNum()
	return self.m_draw100 and count>=DRAW_100
end

function FTNewLuckDrawView:updateView(  )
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

	self.ui.m_nodeRecruit100:setVisible(false)
	self.ui.m_pSpriteBtn2:setVisible(true)
	local opendraw100 = isFunOpenByKey('formation_train_100')
     
	if self:checkdraw100() and opendraw100 then
		self.ui.m_nodeRecruit100:setVisible(true)
		local itemIcon = CCCommonUtilsForLua:call("getPropByIdGroup","goods",tostring(self.itemId),"icon")
		local itemName = string.format("%s.png", itemIcon)
		local itemSf = CCLoadSprite:call("getSF", itemName)
		if itemSf then
			self.ui.m_sprCost100:setSpriteFrame(itemSf)
		end
		self.ui.m_labelCost100:setString('100')
		if not self.m_spine100 then
			self.m_spine100 = Utils.createSpine('TBeffect', 'animation', 'sk_HeroRecruitBtn')
			if self.m_spine100 then 
                self.m_spine100:setScale(1.3)
                self.ui.m_pNodeSpine:addChild(self.m_spine100)
           end 
		end
	end

    local score = tonumber(poolData.score) or 0
	self.ui.m_boxNode:setVisible(score>0 and isFunOpenByKey('formation_train_score'))
	local score = tonumber(poolData.score) or 0
	self.ui.m_boxNodeF:setVisible(score>0 and isFunOpenByKey('formation_train_score'))
	if not isFunOpenByKey('new_formation_cumulative_reward') then
		-- 阵法系统累计宝箱奖励修改
		self.ui.m_boxNodeF:setVisible(false)
	end
	
    local activityConfig = self.configModel:getFormationTrainActivityByDrawID(poolData.drawId)
    local dialog = activityConfig.dialog or ''
	self.ui.m_lblPositionDesc:setString(getLang(dialog))
	--选中位置
	local posIdx = tonumber(poolData.drawId)
	self.ui.m_nodeSelect:setVisible(false)
	if posIdx>=1 and posIdx<=8 then
		self.ui.m_nodeSelect:setVisible(true)
		for i = 1, 8 do
			self.ui['m_selectPos'..i]:setVisible(true)
		end
		self.ui['m_selectPos'..posIdx]:setVisible(false)
		self.ui.m_selectEffect:setPosition(self.ui['m_selectPos'..posIdx]:getPosition())
	end

    self:updateNumber()
    self:freshNormalBtn()
end

function FTNewLuckDrawView:freshNormalBtn( ... )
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

function FTNewLuckDrawView:updateCutDown( dt )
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

function FTNewLuckDrawView:unScheduleCutDown( ... )
	-- 停止计时器
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function FTNewLuckDrawView:updateNumber()
    local count = self:getItemNum()
    self.ui.m_lblLeftS:setString('X' .. count)
end

function FTNewLuckDrawView:getItemNum(  )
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

function FTNewLuckDrawView:updateScore(  )
	-- 刷新分数
	if self.ui.m_boxNode:isVisible() then
		local nowScore = self.bagModel:getDrawScore()
		local maxScore = self.configModel:getDrawMaxScore()
		local canExchangeTimes = self.bagModel:getDrawnExchangeTimes()
		self.ui.m_lblBoxNow:setString(nowScore)
		self.ui.m_lblBoxMeddle:setString('/')
		local strExChange = ''
		local gray = nowScore<maxScore
		if isFunOpenByKey('formation_guarantee') and false then
			strExChange = '('..canExchangeTimes..')'
			gray = canExchangeTimes<=0	
		end
		self.ui.m_lblBoxSum:setString(maxScore..strExChange)
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBox, gray)
		self.ui.m_boxLight:setVisible(not gray)
		local color = cc.c3b(255, 255, 255)
		if gray then
			color = cc.c3b(255, 0, 0)
		end
		self.ui.m_lblBoxNow:setColor(color)
		local progress = nowScore/maxScore
		progress = math.max(0, math.min(1, progress))
		self.ui.m_progress:setScaleX(progress)
	end
	self:updateScoreFree()
end

function FTNewLuckDrawView:updateScoreFree(  )
	-- 刷新分数
	if self.ui.m_boxNodeF:isVisible() then
		local _, nowScore = self.bagModel:getDrawScore()
		local maxScore = self.configModel:getDrawMaxScoreFree()
		local canExchangeTimes = self.bagModel:getDrawnExchangeTimes()
		self.ui.m_lblBoxNowF:setString(nowScore)
		self.ui.m_lblBoxMeddleF:setString('/')
		local strExChange = ''
		local gray = nowScore<maxScore
		if isFunOpenByKey('formation_guarantee') and false then
			strExChange = '('..canExchangeTimes..')'
			gray = canExchangeTimes<=0	
		end
		self.ui.m_lblBoxSumF:setString(maxScore..strExChange)
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBoxF, gray)
		self.ui.m_boxLightF:setVisible(not gray)
		local color = cc.c3b(255, 255, 255)
		if gray then
			color = cc.c3b(255, 0, 0)
		end
		self.ui.m_lblBoxNowF:setColor(color)
		local progress = nowScore/maxScore
		progress = math.max(0, math.min(1, progress))
		self.ui.m_progressF:setScaleX(progress)
	end
end

function FTNewLuckDrawView:cellSizeForTable(tab, idx)
	return 320, 110
end

function FTNewLuckDrawView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.formationTrain.new.luck.FTNewLuckDrawCell'):create()
	end
	cell:refreshCell(self.poolDatas[idx+1], idx)
	return cell
end

function FTNewLuckDrawView:numberOfCellsInTableView( tab, idx )
	return #self.poolDatas
end

function FTNewLuckDrawView:onClickBtnNormal(  )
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
	self.isShowDrawAnimation = true
	local poolData = self:getPoolData()
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDraw(DRAW_1, poolData.activityId, poolData.drawId)
	Utils.delayBtnEnable(self.ui.m_normalBtn, 1)
end

function FTNewLuckDrawView:onClickBtnSenior(  )
	if self.bagModel:checkBagMax() then
		LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
		return
	end

	local count = self:getItemNum()
	if count<DRAW_2 then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
		return
	end
	self.isShowDrawAnimation = true
	local poolData = self:getPoolData()
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDraw(DRAW_2, poolData.activityId, poolData.drawId)
	Utils.delayBtnEnable(self.ui.m_seniorBtn, 1)
end

function FTNewLuckDrawView:onClickBtnRecruit100(  )
	if self.bagModel:checkBagMax() then
		LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
		return
	end

	if not self:checkdraw100() then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
		return
	end
	self.isShowDrawAnimation = true
	local poolData = self:getPoolData()
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDraw(DRAW_100, poolData.activityId, poolData.drawId)
	Utils.delayBtnEnable(self.ui.m_btnRecruit100, 1)
end

function FTNewLuckDrawView:onClickRewardPool(  )
	local FTNewLuckDrawPool= Drequire('game.formationTrain.new.luck.FTNewLuckDrawPool')
	local view = FTNewLuckDrawPool:create()
	PopupViewController:addPopupView(view)
end

function FTNewLuckDrawView:onClickFAQ(  )
	FaqHelper:call("showSingleFAQ", "45301")
end

function FTNewLuckDrawView:onClickGet(  )
	-- 获取来源
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function FTNewLuckDrawView:onClickAutoBreak(  )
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

function FTNewLuckDrawView:onClickInfo(  )
	-- 概率信息
	local view = Drequire('game.formationTrain.luck.FTLuckDrawProbability'):create()
	PopupViewController:addPopupView(view)
end

function FTNewLuckDrawView:onClickBox(  )
	-- 次数奖励
	local nowScore = self.bagModel:getDrawScore()
	local maxScore = self.configModel:getDrawMaxScore()
	local canExchangeTimes = self.bagModel:getDrawnExchangeTimes()
	local isReward = nowScore>=maxScore
	local dialog = '52034890'
	if isFunOpenByKey('formation_guarantee') and false then
		-- 暂时屏蔽此功能
		isReward = canExchangeTimes>0
		dialog = '52034859'
	end
	if isReward then
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainExchange(0)
	else
		--9712356=阵法积分
		--52034890=付费抽取积分达到100次后，开启宝箱将会获得随机兵种随机位置的橙色品质阵法。\n宝箱开启时，将会根据累次次数获取阵法，每100次可获得1个橙色阵法。
		local maxScore = self.configModel:getDrawMaxScore()
		local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
		local view = YesNoDialog2.create(getLang("9712356"), getLang(dialog, maxScore, maxScore), function (  )
	 	end, {oneBtnOK = true})
	 	PopupViewController:addPopupView(view)
	end
end

function FTNewLuckDrawView:onClickBoxFree(  )
	-- 次数奖励
	local _, nowScore = self.bagModel:getDrawScore()
	local maxScore = self.configModel:getDrawMaxScoreFree()
	local canExchangeTimes = self.bagModel:getDrawnExchangeTimes()
	local isReward = nowScore>=maxScore
	local dialog = '9712357'
	if isFunOpenByKey('formation_guarantee') and false then
		-- 暂时屏蔽此功能
		isReward = canExchangeTimes>0
		dialog = '52034859'
	end
	if isReward then
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainExchange(1)
	else
		--9712356=阵法积分
		--9712357=免费抽取积分达到100次后，开启宝箱将会获得随机兵种随机位置的橙色品质阵法。\n宝箱开启时，将会根据累次次数获取阵法，每100次可获得1个橙色阵法。
		local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
		local view = YesNoDialog2.create(getLang("9712356"), getLang(dialog, maxScore, maxScore), function (  )
	 	end, {oneBtnOK = true})
	 	PopupViewController:addPopupView(view)
	end
end

function FTNewLuckDrawView:onClickAuction()
	-- 阵法拍卖行
	PopupViewController:call("removeLastPopupView")
	local FTAuctionView = Drequire('game.formationTrain.auction.FTAuctionView')
	local view = FTAuctionView:create()
	PopupViewController:addPopupInView(view, false)
end

function FTNewLuckDrawView:onDraw( tbl )
	-- 抽卡成功
	local callback = function()
		self:freshNormalBtn()
		self:updateScore()
		local balls = tbl.balls
		local FTLuckDrawRewardView = Drequire('game.formationTrain.new.luck.FTNewLuckDrawRewardView')
		local view = FTLuckDrawRewardView:create(balls)
		PopupViewController:addPopupView(view)
	end
	if self.isShowDrawAnimation then
		self.isShowDrawAnimation = false
		self:showDrawAction(callback)
	else
		callback()
	end
end

function FTNewLuckDrawView:onExchange( tbl )
	-- 积分抽卡成功
	self:updateScore()
	if not isFunOpenByKey('new_formation_cumulative_reward') then
		local FTLuckDrawRewardView = Drequire('game.formationTrain.new.luck.FTNewLuckDrawRewardView')
		local view = FTLuckDrawRewardView:create({tbl.ball}, nil, true)
		PopupViewController:addPopupView(view)
	else
		-- 新的抽卡
		local FTChestUseView = Drequire('game.formationTrain.common.FTChestUseView')
		local view = FTChestUseView:create(tbl.ballList, 1)
		PopupViewController:addPopupView(view)
	end
end

function FTNewLuckDrawView:onGetPool(  )
	-- 收到奖池
	self.poolDatas = self.bagModel:getDrawPool()
	self.poolIdx = 1
    self.control.clickPoolIdx = 1
	self:updateView()
	self:reloadData()
end

function FTNewLuckDrawView:onSelectPool(  )
	--选中奖池
	if self.poolIdx == self.control.clickPoolIdx then
		return
	end
	self.poolIdx = self.control.clickPoolIdx
	self:updateView()
end

function FTNewLuckDrawView:onCloseReward( sign )
	-- 关闭奖励
	Utils.removeDelayBtn(self.ui.m_normalBtn)
	Utils.removeDelayBtn(self.ui.m_seniorBtn)
	Utils.removeDelayBtn(self.ui.m_btnRecruit100)
	if sign == 1 then
		Utils.delayBtnEnable(self.ui.m_normalBtn, 1)
		Utils.delayBtnEnable(self.ui.m_seniorBtn, 1)
		Utils.delayBtnEnable(self.ui.m_btnRecruit100,1)
	end
end

function FTNewLuckDrawView:onEnter(  )
	registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
	gNotifierCenter:listen(Events.FormationTrainDraw, self.onDraw, self)
	gNotifierCenter:listen(Events.FormationTrainExchange, self.onExchange, self)
	gNotifierCenter:listen(Events.FormationTrainPool, self.onGetPool, self)
	gNotifierCenter:listen(Events.FormationTrainPoolSelect, self.onSelectPool, self)
	gNotifierCenter:listen(Events.FTNewLuckCloseReward, self.onCloseReward, self)
	if isFunOpenByKey('formation_train_period') then
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainPool()
	end

	LibaoPusherMgrIns:getCreateIconEvent():add(self.createLibaoIcon,self)
	LibaoPusherMgrIns:getAfterBuyEvent():add(self.handleToNextIcon,self)
	self.m_updateEntryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function FTNewLuckDrawView:onExit(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	gNotifierCenter:ignore(Events.FormationTrainDraw, self.onDraw, self)
	gNotifierCenter:ignore(Events.FormationTrainExchange, self.onExchange, self)
	gNotifierCenter:ignore(Events.FormationTrainPool, self.onGetPool, self)
	gNotifierCenter:ignore(Events.FormationTrainPoolSelect, self.onSelectPool, self)
	gNotifierCenter:ignore(Events.FTNewLuckCloseReward, self.onCloseReward, self)
	self:unScheduleCutDown()
	self:onCloseReward(0)

	LibaoPusherMgrIns:getCreateIconEvent():remove(self.createLibaoIcon,self)
	LibaoPusherMgrIns:getAfterBuyEvent():remove(self.handleToNextIcon,self)
	if self.m_updateEntryId then
		self:getScheduler():unscheduleScriptEntry(self.m_updateEntryId)
	end
end

function FTNewLuckDrawView:onClickBtnJump()
    local view = Drequire("game.activity.FormationTrainCarnival.FormationTrainCarnivalView"):create()
    PopupViewController:call("addPopupInView", view)
end

function FTNewLuckDrawView:getActId()
    return "57571"--阵法演练狂欢的id
end

function FTNewLuckDrawView:timeNotOpen()
    local actId = self:getActId()
    return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

function FTNewLuckDrawView:createLibaoIcon(tbl)
	if not table.isNilOrEmpty(tbl) and tbl.gName ~= LibaoPushType then
		return
	end
	local libaoEndTime = LibaoPusherMgrIns:getGroupShortestEndTime(LibaoPushType)
	local curTime = getTimeStamp()
	if libaoEndTime and libaoEndTime > curTime then
		self.m_libaoEndTime = libaoEndTime
		self.ui.m_libaoNode:removeAllChildren()
		local libao_data = LibaoPusherMgrIns:getGroupLibao(LibaoPushType) 
		local _iconSpr = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(libao_data, true, libaoEndTime)
		if _iconSpr then
			self.ui.m_libaoNode:addChild(_iconSpr)
		end
		self.ui.m_showLibaoBtn:setEnabled(not not _iconSpr)
	end
end

function FTNewLuckDrawView:onBtnShowLibao()
	LibaoPusherMgrIns:showPushView(LibaoPushType)
end

function FTNewLuckDrawView:update(dt)
	local curTime = getTimeStamp()
	if self.m_libaoEndTime and self.m_libaoEndTime < curTime then
		self:destroyIcon()
		LibaoPusherMgrIns:getCloseViewEvent():emit()
	end
	self:updateLuckyNode()
end

function FTNewLuckDrawView:handleToNextIcon()
	local next_cd = LibaoPusherMgrIns:getGroupShortestEndTime(LibaoPushType)
    if next_cd then
        self:createLibaoIcon()
    else
        self:destroyIcon()
    end
end

function FTNewLuckDrawView:destroyIcon()
	self.ui.m_libaoNode:removeAllChildren()
	self.ui.m_showLibaoBtn:setEnabled(false)
	self.m_libaoEndTime = nil
end


function FTNewLuckDrawView:updateLuckyNode()
	local luckyDay = CLuckdayController:call("getInstance")
	local left = luckyDay:call("getRemainTimes")
	if luckyDay:call("checkLuckyDayType", 11) and left > 0 then
		self:resetLuckyNode(true)
		self.ui.m_luckTime:setString(getLang("9200126", format_time(left)))
		-- self.ui.m_luckTime:setString(getLang("9200126"))
	else
		self:resetLuckyNode(false)
	end
end

function FTNewLuckDrawView:resetLuckyNode( is_show )
	if self.m_luckyNodeShow == is_show then
		return
	end
	self.m_luckyNodeShow = is_show
	self.ui.m_luckyDayNode:setVisible(is_show)
	self.ui.m_luckyInfoPar:setVisible(is_show)
end

function FTNewLuckDrawView:initLuckyDay()
	-- [5] = getLang('139287'),--=橙色品质
	self.ui.m_name5:setString(getLang('139287'))
	self:initParticle( )

	local function findRate(tbl)
		local info = table.find(tbl, function(cur)
			return cur[1] == '5'
		end)
		return info and info[2] or '0'
	end

	local rateStr = luaXmlController:getPropByIdGroup("data_config", "formation_probability", "k1")
	local rateTbl = string.splitNSep(rateStr, '|;')
	local rate = findRate(rateTbl)
	self.ui.m_rate5:setString(rate .. "%")
	local luckyRateStr = luaXmlController:getPropByIdGroup("data_config", "formation_probability", "k2")
	local luckyRateTbl = string.splitNSep(luckyRateStr, '|;')
	local luckyRate = atoi(findRate(luckyRateTbl))
	-- 9461264=-{0}%
	self.ui.m_luckyRate5:setString(getLang('9711234', luckyRate))

	self:updateLuckyNode()
end

function FTNewLuckDrawView:initParticle( )
    self.ui.m_luckyInfoPar:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            self.ui.m_luckyInfoPar:addChild(particle)
        end
    end
end

return FTNewLuckDrawView