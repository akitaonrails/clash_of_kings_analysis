-- @Author: yanwei
-- @Date: 2021-01-14 15:03:49
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-10 11:02:05
-- 白金币幸运抽奖 主界面
local LuckyPlatinumView = class('LuckyPlatinumView', cc.Layer)
local ShopMallController = require("game.shop.ShopMallController")
local MAXSHOWNUM = 3
local DRAW_1 = 1
local DRAW_10 = 10

function LuckyPlatinumView:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "LuckyPlatinum_face")
    CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face")
    local view = LuckyPlatinumView.new()
    Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumView_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function LuckyPlatinumView:initView()
    self.control = require('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController'):getInstance()
    self.m_mainData = {} --主页面数据
    self.m_wheelData = {} --转盘数据
    self.m_CellArray = {} --转盘Item
    self.m_noticeList = {} --弹幕数据
    self.m_noticeLimitList = {} --首页上显示的弹幕

    local icon = self.control:getBigLuckIcon()
    self.ui.m_bigLuckIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    
    self.m_newFinalCell = Drequire('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumNoticeCell'):create({})
    self.ui.m_finialNode:addChild(self.m_newFinalCell)

    local txtId = self.control.isGreenServer and '6200048' or '52095560'
    self.ui.m_lblTip3:setString(getLang(txtId))
    return true
end

function LuckyPlatinumView:refreshView()
    -- 收到主页面信息
    self.m_mainData = self.control:getLuckyWheelData()
    self.m_wheelData = self.control:getWheelConfigArray()

    self:refreshWheel();
    self:refreshNoticeList()
    self:refreshBtns()
    self:refreshSuper()
    self:refreshLotteryNum()
    --52097711=每使用一张抽奖券，将有{0}-{1}白金币存入超级大奖中！
    local txtId = self.control.isGreenServer and '6200049' or '52097711'
    self.ui.m_lblTip1:setString(getLang(txtId, self.m_mainData.addCoinMin, self.m_mainData.addCoinMax))
end

function LuckyPlatinumView:refreshSuper()
    -- 刷新超级大奖
    local totalCoin = self.m_mainData.totalCoin or 0
    self.ui.m_numSuper:setString(CC_CMDITOA(totalCoin))
end

function LuckyPlatinumView:refreshLotteryNum()
    -- 抽奖券数量
    local ticketId = self.m_mainData.ticketId
    local count = 0
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(ticketId))
    if tinfo then
        count = tinfo:call("getCNT")
    end
    self.ui.m_itemLotteryNum:setString('X'..count)
    return count
end

function LuckyPlatinumView:refreshWheel()
    --刷新转盘
    local Cell = Drequire('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumCell')
    self.m_CellArray = {}
    self.ui.m_RouletteCenter:removeAllChildren()
    self.ui.m_RouletteCenter:setRotation(0)
    self.ui.m_wheelNode:setRotation(0)

    local totalNum = 10
	for i=1,totalNum do
		local angle = (i-1) * 360 / totalNum
        local ln = Cell:create()
        ln:refreshCell(self.m_wheelData[i], i)
		self.ui.m_RouletteCenter:addChild(ln,-1)
		table.insert(self.m_CellArray,ln)
		ln:setRotationFunc(angle)
	end

	local spinRoulette = Drequire("utils.spinRoulette").new({
						rouletteCenter = self.ui.m_wheelNode,
						touchNode = self.ui.m_RouletteRoot,
						cellArr = self.m_CellArray,
					})
	self.ui.m_RouletteCenter:addChild(spinRoulette)
	self.m_spinRoulette = spinRoulette
	if table.isNilOrEmpty(self.m_wheelData) then
		self.m_spinRoulette:setRouletteTouchEnabled( false )
    end
    
    local particle = ParticleController:call("createParticle", "ShengWangTa_1")
    if particle then
        self.ui.m_particle:removeAllChildren()
        self.ui.m_particle:addChild(particle)
    end
end

function LuckyPlatinumView:refreshNoticeList()
    --刷新弹幕
	local showInfoLimit = self.control:getShowTVNum()
	local noticeList = self.control:getNoticeList()
	if table.isNilOrEmpty(noticeList) or tonumber(showInfoLimit) == 0 then
		self.ui.m_notRefeshTxt:setVisible(true)
		return
	end
	self.m_noticeList = noticeList
	local noticeLimitList = {}
	if tonumber(showInfoLimit) < #noticeList then
		noticeLimitList = table.sub(noticeList, 1, showInfoLimit)
	else
		noticeLimitList = noticeList
	end
	self.m_noticeLimitList = noticeLimitList
	self.ui.m_notRefeshTxt:setVisible(false)
	local circleNodeSize = self.ui.m_circleNode:getContentSize( )
	local oneNodeHeight = circleNodeSize.height / MAXSHOWNUM
	self.m_noticeNodeHeight = oneNodeHeight

	local node = cc.Node:create()
	local showNum = #noticeLimitList > MAXSHOWNUM and MAXSHOWNUM + 1 or #noticeLimitList
	local heightNoticeTbl = {}
	local nodeNoticeTbl = {}
	for i = 1, showNum do
		local param = noticeLimitList[i]
		local n_cell = Drequire('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumNoticeCell'):create(param)
		local height = (MAXSHOWNUM - i) * oneNodeHeight
		n_cell:setPosition(cc.p(0, height))
		node:addChild(n_cell)
		table.insert(heightNoticeTbl, height)
		table.insert(nodeNoticeTbl, n_cell)
	end
	self.m_nodeNoticeTbl = nodeNoticeTbl
	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(circleNodeSize)
	scrollView:addChild(node)
    scrollView:setTouchEnabled(false)
	self.ui.m_circleNode:removeAllChildren()
	self.ui.m_circleNode:addChild(scrollView)

	self.m_maxShowNoticeIdx = MAXSHOWNUM + 1
	if not table.isNilOrEmpty(heightNoticeTbl) and #noticeLimitList > MAXSHOWNUM then
		local sequence = cc.Sequence:create(utils.getDelayAction( 1, function (  )
			if not self:isAciontRun() then
				self:spinNodes()
			end
		end ))
		local action = cc.RepeatForever:create(sequence)
		node:runAction(action)
    end
    
    --大奖
    self:onFinalLog()
end

function LuckyPlatinumView:refreshBtns()
    -- 刷新抽奖按钮
    local mainData = self.m_mainData
    local lotteryEndTime = tonumber(mainData.lotteryEndTime) or 0
    local remainFree = tonumber(mainData.remainFree) or 0
    local ticketId = mainData.ticketId
    local nextFreeTime = tonumber(mainData.nextFreeTime) or 0
    self.control:createIcon(self.ui.m_nodeIconAll, ticketId)
    self.control:createIcon(self.ui.m_nodeIconN, ticketId)
    self.control:createIcon(self.ui.m_nodeIconS, ticketId)
    self.control:createIcon(self.ui.m_nodeIconS2, ticketId)
    self.ui.m_lblDescN:setString(getLang('52097708'))--52097708=抽奖一次
    self.ui.m_lblDescS:setString(getLang('52097709'))--52097709=连抽十次
    self.ui.m_lblCostN:setString(DRAW_1)
    self.ui.m_lblCostS:setString(DRAW_10)
    self.ui.m_lblLeftS:setString(DRAW_10)
    self.ui.m_lblFreeN:setVisible(false)
    self.ui.m_lblCostN:setVisible(false)
    self.ui.m_nodeIconN:setVisible(false)
    self.ui.m_lblLeftN:setVisible(true)
    self:unScheduleCutDown()
    if remainFree>0 then
        --有免费次数
        self.ui.m_lblFreeN:setVisible(true)
        self.ui.m_lblLeftN:setString(getLang('52097707', remainFree))--52097707=当前免费次数1次
    else
        self.ui.m_lblCostN:setVisible(true)
        self.ui.m_nodeIconN:setVisible(true)
        if nextFreeTime < lotteryEndTime and nextFreeTime ~= 0 then
            self:updateCutDown()
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
        else
            self.ui.m_lblLeftN:setVisible(false)
        end
    end
end

function LuckyPlatinumView:updateCutDown()
    local mainData = self.m_mainData
    local nextFreeTime = tonumber(mainData.nextFreeTime) or 0
    nextFreeTime = nextFreeTime/1000
    local nowTime = getTimeStamp()
    if nextFreeTime>=nowTime then
        local leftTime = nextFreeTime - nowTime
		local _stamp = format_time(leftTime)
        self.ui.m_lblLeftN:setString(_stamp..getLang('9711906')) ----9711906 免费
    else
        self:unScheduleCutDown()
        self.ui.m_lblFreeN:setVisible(true)
        self.ui.m_lblCostN:setVisible(false)
    end
end

function LuckyPlatinumView:unScheduleCutDown( ... )
	-- 停止计时器
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function LuckyPlatinumView:updateEnterFrame(dt)
    -- 超级大奖
    self.control:reqTotal()

    --倒计时
    local lotteryEndTime = self.m_mainData.lotteryEndTime or 0
    if string.isNilOrEmpty(self.m_mainData.lotteryEndTime) then
        self.ui.m_lblTip2:setString(getLang('114110', _stamp)) --114110=加载中...
        return
    end
    lotteryEndTime = tonumber(lotteryEndTime)/1000
    local nowTime = getTimeStamp()
    --105805={0}后结束
    local leftTime = lotteryEndTime - nowTime
    if leftTime>0 then
        local _stamp = format_time(leftTime)
        self.ui.m_lblTip2:setString(getLang('105805', _stamp))
    else
        self.ui.m_lblTip2:setString(getLang('150525'))--150525=本轮活动已结束，请参与下轮活动。
    end
end

function LuckyPlatinumView:unScheduleEnterFrame()
    if self.m_entryIdFrame then
        self:getScheduler():unscheduleScriptEntry(self.m_entryIdFrame)
        self.m_entryIdFrame = nil
    end
end

function LuckyPlatinumView:setEffect( isShow,find_idx_arr )
	if isShow then
        for i,v in ipairs(find_idx_arr) do
            if self.m_CellArray[v] then
                self.m_CellArray[v]:setAnimShow(isShow)
            end
		end
	else
		for _,cell in ipairs(self.m_CellArray) do
			cell:setAnimShow(isShow)
		end
	end
end

function LuckyPlatinumView:spinNodes( )
	if table.isNilOrEmpty(self.m_nodeNoticeTbl) then
		return
	end
	for k,v in ipairs(self.m_nodeNoticeTbl) do
		v.isRuningAction = true
		local cur_y = v:getPositionY()
		local after_y = cur_y + self.m_noticeNodeHeight
		local actionTime = 0.4
		local function callback()
			v.isRuningAction = false
			v:setPositionY(after_y)
			local top_y = MAXSHOWNUM * self.m_noticeNodeHeight
			local maxShowDataNum = #self.m_noticeLimitList
			local maxShowIdx = self.m_maxShowNoticeIdx + 1 > maxShowDataNum and 1 or self.m_maxShowNoticeIdx + 1
			if after_y == top_y then
				v:setPositionY(-self.m_noticeNodeHeight)
				local param = self.m_noticeLimitList[maxShowIdx]
				v:refreshCell(param)
			end
			if not self:isAciontRun() then
				self.m_maxShowNoticeIdx = maxShowIdx
			end
		end
		local moveto = cc.MoveTo:create(actionTime, cc.p(0, after_y))
		local func = cc.CallFunc:create(callback)
		local sequence = cc.Sequence:create(moveto, func)
		v:runAction(sequence)
	end
end

function LuckyPlatinumView:isAciontRun( )
	return table.find(self.m_nodeNoticeTbl, function ( cur )
		return cur.isRuningAction
	end)
end

function LuckyPlatinumView:onBtnMoreNotice()
    -- more
	if table.isNilOrEmpty(self.m_noticeList) then
		CCCommonUtilsForLua:call("flyHint", "", "",getLang('9461478'))
		return
	end
	local view = Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumAllNoticeView"):create()
	PopupViewController:addPopupView(view)
end

function LuckyPlatinumView:onLotteryClick(num)

    if not self.m_spinRoulette then
        return
    end
    if not self.m_spinRoulette:isStop() then
        return
    end
    -- 点击开始
    local leftTime = self.control:getLotteryLeftTime()
    if leftTime<=0 then
        --150525=本轮活动已结束，请参与下轮活动。
        LuaController:flyHint("", "", getLang("150525"))
        return
    end
    -- 道具
    local remainFree = tonumber(self.m_mainData.remainFree) or 0
    if remainFree<num then
		local count = self:refreshLotteryNum()
		if count<num then
            -- LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
            -- 跳转兑换功能
            self:onClickGet()
			return
		end
	end
    self:setEffect(false)
    self.m_spinRoulette:startSpin()
    self.control:requestLoterry(num)
end

function LuckyPlatinumView:onClickNormal()
    -- 单抽
    self:onLotteryClick(DRAW_1)
end

function LuckyPlatinumView:onClickSenior()
    -- 十连抽
    self:onLotteryClick(DRAW_10)
end

function LuckyPlatinumView:onClickGet()
    -- 获取
    local leftTime = self.control:getLotteryLeftTime()
    if leftTime<=0 then
        --150525=本轮活动已结束，请参与下轮活动。
        LuaController:flyHint("", "", getLang("150525"))
        return
    end

    local ticketType = ShopMallController.getTicketType().LuckyPlatinumTicketNostalgia
    ShopMallController.showBuyTicketView(ticketType)
end

function LuckyPlatinumView:onClickChange(dict)
    -- 兑换
    local tbl = dictToLuaTable(dict)
    local curCount = tbl.count
    self.control:reqExchange(curCount)
end

function LuckyPlatinumView:onClickRank()
    -- 排行
    local view = Drequire('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumRank'):create()
    PopupViewController:addPopupInView(view)
end

function LuckyPlatinumView:prepareData()
    if table.isNilOrEmpty(self.rwdDataTbl) then
        self.rwdDataTbl = {}
        local params = {}
        local rwdData = clone(self.m_wheelData)
        rwdData[1].type = -1
        rwdData[1].value.id = '52097705' --52097705=超级大奖
        params.title = getLang('101553')
        params.rwdData = rwdData
        table.insert(self.rwdDataTbl, params)
    end
end

function LuckyPlatinumView:onClickBtnInfo( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) and table.isNilOrEmpty( self.m_wheelData ) then
		return
	end
    self:prepareData()
    local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create(self.rwdDataTbl)
    PopupViewController:addPopupView(view)
end

function LuckyPlatinumView:onData(tbl)
    self:refreshView()
end

function LuckyPlatinumView:onLottery(tbl)
    -- 收到抽卡
    local drawNum = tbl.drawNum --抽卡数量
    drawNum = tonumber(drawNum)
    self:refreshBtns()
    self:refreshSuper()
    local itemArray, idxs = self.control:getLotteryResult()
    local idx = idxs[1] or 1
    local info = table.find(tbl.lotteryResultArray, function(cur)
        return cur.isGold == '1'
    end)
    if not table.isNilOrEmpty(info) then
        idx = 1
    end
    self.m_spinRoulette:stopSpinWithRwdIndex(idx,function()
        --刷新奖励
        if not table.isNilOrEmpty(itemArray) then
            utils.flyRewardAfterPushed( itemArray, false )
        end
        if not table.isNilOrEmpty(info) then
            LuaController:flyHint("","",getLang("6200047"))
        end
        self:setEffect(true, idxs)
    end, drawNum == DRAW_10)
end

function LuckyPlatinumView:onLotteryInfoArray(tbl)
    --刷新弹幕
    self:refreshNoticeList()
end

function LuckyPlatinumView:onTotal(num)
    -- 奖池数量
    self:refreshSuper()
end

function LuckyPlatinumView:onFinalLog()
    -- 大奖
    local info = self.control:getNewFinalInfo()
    self.m_newFinalCell:refreshCell(info)
end

function LuckyPlatinumView:onEnter()
    registerScriptObserver(self, self.onClickChange, Events.LuckyPlatinumChange)
    registerScriptObserver(self,self.refreshLotteryNum, MSG_TOOL_CHANGE)
    gNotifierCenter:listen(Events.LuckyPlatinumData, self.onData, self)
    gNotifierCenter:listen(Events.LuckyPlatinumLottery, self.onLottery, self)
    gNotifierCenter:listen(Events.LuckyPlatinumLotteryInfoArray, self.onLotteryInfoArray, self)
    gNotifierCenter:listen(Events.LuckyPlatinumTotal, self.onTotal, self)
    gNotifierCenter:listen(Events.LuckyPlatinumFinalLog, self.onFinalLog, self)

    self.control:reqLuckyWheel()
    self.control:reqFinalLog()
    self:unScheduleEnterFrame()
    self:updateEnterFrame()
    self.m_entryIdFrame = self:getScheduler():scheduleScriptFunc(function(dt) self:updateEnterFrame(dt) end, 1, false)
end

function LuckyPlatinumView:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, Events.LuckyPlatinumChange)
    self:unScheduleCutDown()
    self:unScheduleEnterFrame()
end

return LuckyPlatinumView