-- @Author:fenghaibin 
-- @Date: 2021-07-30
-- @Description: 新白金币转盘 主界面

local LuckyPlatinumV2View = class('LuckyPlatinumV2View', cc.Layer)
local ShopMallController = require("game.shop.ShopMallController")

local MAXSHOWNUM = 3
local DRAW_1 = 1
local DRAW_10 = 10
local FIRST_WHEEL_NUM = 10
local SECOND_WHEEL_NUM = 4

function LuckyPlatinumV2View:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyPlatinumV2View.ccbi",0,viewSize,true,
    {'onBtnMoreNotice','onClickGet','onClickBtnInfo','onClickRank','onClickNormal','onClickSenior'
    ,'onClickSetWheel','onClickSecDraw','onClickClose','onBtnRecord'})
	self:initView() 
end

function LuckyPlatinumV2View:initView()
    self.control = require('game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Mgr'):getInstance()

    ShopMallController.getAfterBuyTicketEvent():add(self.refreshLotteryNum,self)
    self.control:getEvent('initViewEvent'):add(self.onDataBack,self)
    self.control:getEvent('refreshView'):add(self.refreshView,self)
    self.control:getEvent('refreshNoticeEvent'):add(self.refreshNoticeList,self)
    self.control:getEvent('lotteryEvent'):add(self.onLotteryResp,self)
    
    self.ui.m_bottom1:setVisible(false)
    self.ui.m_midNode:setVisible(false)
    self.ui.m_bottom2:setVisible(false)
    self.ui.m_centerNode:setVisible(false)

    self.m_mainData = {} --主页面数据
    self.m_wheelData = {} --转盘数据
    self.m_CellArray = {} --转盘Item
    self.m_noticeList = {} --弹幕数据
    self.m_noticeLimitList = {} --首页上显示的弹幕

    self.control:reqData()
    return true
end

function LuckyPlatinumV2View:onCleanup()
    self.control:getEvent('initViewEvent'):remove(self.onDataBack,self)
    self.control:getEvent('refreshView'):remove(self.refreshView,self)
    ShopMallController.getAfterBuyTicketEvent():remove(self.refreshLotteryNum,self)
    self.control:getEvent('refreshNoticeEvent'):remove(self.refreshNoticeList,self)
    self.control:getEvent('lotteryEvent'):remove(self.onLotteryResp,self)
end

function LuckyPlatinumV2View:onDataBack(tbl)
    -- 收到主页面信息
    self.m_mainData = self.control:getCurData()
    self.m_wheelData = self.control:getCurDataMem('firstWheel')
    self.m_curWheelType = 'firstWheel'

    self.ui.m_centerNode:setVisible(true)
    self:refreshBg(true)
    self:refreshWheel()
    self:refreshNoticeList()
    self:onInitBtns()
    self:refreshBtns()
    self:refreshLotteryNum()
end

function LuckyPlatinumV2View:refreshBg(showFirst)
    self.ui.m_recordNode:setVisible(showFirst)
    local nodeTbl = {
        {self.ui.m_bg1,self.ui.m_bg2},
        {self.ui.m_wheelBg1,self.ui.m_wheelBg2},
        {self.ui.m_nodeFrame1,self.ui.m_nodeFrame2},
        {self.ui.m_bottom1,self.ui.m_bottom2},
        {self.ui.m_midNode,self.ui.m_closeNode},
    }
    for _,v in ipairs(nodeTbl) do
        v[1]:setVisible(showFirst)
        v[2]:setVisible(not showFirst)
    end
end

function LuckyPlatinumV2View:refreshView(tbl)
    self.m_mainData = self.control:getCurData()
    self.m_wheelData = self.control:getCurDataMem(self.m_curWheelType)
    local isFirst = self.m_curWheelType == 'firstWheel'
    for idx,cell in ipairs(self.m_CellArray) do
        cell:refreshCell(self.m_wheelData[idx], isFirst)
        cell:resetIconDegree()
    end

    self:refreshBtns()
end

function LuckyPlatinumV2View:refreshLotteryNum()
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

function LuckyPlatinumV2View:refreshWheel( )
    --刷新转盘
    local Cell = Drequire('game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Cell')
    self.m_CellArray = {}
    self.ui.m_RouletteCenter:removeAllChildren()
    self.ui.m_RouletteCenter:setRotation(0)
    self.ui.m_wheelNode:setRotation(0)

    local isFirst = self.m_curWheelType == 'firstWheel'
    local totalNum = isFirst and FIRST_WHEEL_NUM or SECOND_WHEEL_NUM
	for i=1,totalNum do
		local angle = (i-1) * 360 / totalNum
        local ln = Cell:create()
        ln:refreshCell(self.m_wheelData[i], isFirst)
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

function LuckyPlatinumV2View:refreshNoticeList()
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
end

function LuckyPlatinumV2View:refreshBtns()
    -- 刷新抽奖按钮
    local mainData = self.m_mainData
    local lotteryEndTime = tonumber(mainData.lotteryEndTime) or 0
    local freeNum  = tonumber(mainData.freeNum) or 0
    local ticketId = mainData.ticketId
    local nextFreeTime = tonumber(mainData.nextFreeTime) or 0

    self.ui.m_lblFreeN:setVisible(false)
    self.ui.m_lblCostN:setVisible(false)
    self.ui.m_nodeIconN:setVisible(false)
    self:unScheduleCutDown()
    if freeNum >0 then
        --有免费次数
        self.ui.m_lblFreeN:setVisible(true)
        self.ui.m_lblLeftN:setString(getLang('52097707', freeNum ))--52097707=当前免费次数1次
    else
        self.ui.m_lblCostN:setVisible(true)
        self.ui.m_nodeIconN:setVisible(true)
        self:updateCutDown()
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
    end

    local secCanLotteryNum = atoi(mainData.secondCanLotteryNum)
    local secLotteryNum = atoi(mainData.secondLotteryNum)
    local curLotteryNum = secCanLotteryNum-secLotteryNum
    local btnStr = table.concat({getLang('9461434'), ' : ', curLotteryNum}) -- 9461434=抽奖
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_secDrawBtn, btnStr)
    self.ui.m_drawNumtxt:setString(btnStr)
    local canSecDraw = secCanLotteryNum > secLotteryNum
    self.ui.m_secDrawBtn:setEnabled(canSecDraw)

    self.ui.m_particle:setVisible(canSecDraw)
    -- CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_centerFirstSpr, secCanLotteryNum == 0)
    local sprTbl = {
        self.ui.m_pointerBg2,
        self.ui.m_wheelBg2,
        self.ui.m_bgSide1,
        self.ui.m_bgSide2,
        self.ui.m_secCenterSpr,
        self.ui.m_bg2,
        self.ui.m_centerFirstSpr,
    }
    for _,v in ipairs(sprTbl) do
        CCCommonUtilsForLua:call("setSpriteGray", v, not canSecDraw)
    end
end

function LuckyPlatinumV2View:onInitBtns()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_moreBtn, getLang('500119'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_recordBtn, getLang('60000002'))
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_setWheelBtn, getLang('682655'))
    self.ui.m_returnTxt:setString(getLang('682655'))
    self.ui.m_pMarquee27:setString(getLang('160694'))
    self.ui.m_secDesTxt:setString(getLang('60000001'))
    self.ui.m_lblTip1:setString(getLang('60000001'))

    local mainData = self.m_mainData
    local ticketId = mainData.ticketId
    self.control:createIcon(self.ui.m_nodeIconAll, ticketId)
    self.control:createIcon(self.ui.m_nodeIconN, ticketId)
    self.control:createIcon(self.ui.m_nodeIconS, ticketId)
    self.control:createIcon(self.ui.m_nodeIconS2, ticketId)
    self.ui.m_lblDescN:setString(getLang('52097708'))--52097708=抽奖一次
    -- self.ui.m_lblDescS:setString(getLang('52097709'))--52097709=连抽十次
    self.ui.m_lblDescS:setString(getLang('132206'))
    -- self.ui.m_lblCostS:setString(DRAW_10)
    -- self.ui.m_lblLeftS:setString(DRAW_10)
    self.ui.m_lblCostN:setString(DRAW_1)
    self.ui.m_lblFreeN:setString(getLang('9711906'))
end

function LuckyPlatinumV2View:updateCutDown()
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

function LuckyPlatinumV2View:unScheduleCutDown( ... )
	-- 停止计时器
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function LuckyPlatinumV2View:updateEnterFrame(dt)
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

function LuckyPlatinumV2View:unScheduleEnterFrame()
    if self.m_entryIdFrame then
        self:getScheduler():unscheduleScriptEntry(self.m_entryIdFrame)
        self.m_entryIdFrame = nil
    end
end

function LuckyPlatinumV2View:setEffect( isShow,find_idx_arr )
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

function LuckyPlatinumV2View:spinNodes( )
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

function LuckyPlatinumV2View:isAciontRun( )
	return table.find(self.m_nodeNoticeTbl, function ( cur )
		return cur.isRuningAction
	end)
end

function LuckyPlatinumV2View:onBtnMoreNotice()
	if table.isNilOrEmpty(self.m_noticeList) then
		CCCommonUtilsForLua:call("flyHint", "", "",getLang('9461478'))
		return
	end
	local view = Drequire("game.activity.LuckyRoulette.LuckyRouletteAllNoticeView"):create(self.m_noticeList)
	PopupViewController:addPopupView(view)
end

function LuckyPlatinumV2View:onLotteryClick(num, draw_type)
    if not self.m_spinRoulette:isStop() then
        return
    end
    if draw_type == 1 then
        -- 点击开始
        local leftTime = self.control:getLotteryLeftTime()
        if leftTime<=0 then
            --150525=本轮活动已结束，请参与下轮活动。
            LuaController:flyHint("", "", getLang("150525"))
            return
        end
        -- 道具
        local freeNum  = tonumber(self.m_mainData.freeNum ) or 0
        if freeNum < num then
            local count = self:refreshLotteryNum()
            if count<num then
                -- LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
                -- 跳转兑换功能
                self:onClickGet()
                return
            end
        end
    end
    self:setEffect(false)
    self.m_spinRoulette:startSpin()
    self.control:requestLoterry( draw_type, num )
end

function LuckyPlatinumV2View:onClickNormal()
    -- 单抽
    self:onLotteryClick(DRAW_1, 1)
end

function LuckyPlatinumV2View:onClickSenior()
    -- 十连抽
    local maxNum = atoi(self.m_mainData.lotteryNumMax)
    local count = self:refreshLotteryNum()
    local drawNum = count > maxNum and maxNum or count
    drawNum = drawNum < 1 and 1 or drawNum
    self:showMulLotteryView(1, drawNum, 1,function ( tnum )
        self:onLotteryClick(tnum, 1)
    end)
end

function LuckyPlatinumV2View:onClickGet()
    local ticketType = ShopMallController.getTicketType().LuckyPlatinumTicket
    ShopMallController.showBuyTicketView(ticketType)
end

function LuckyPlatinumV2View:onClickRank()
    -- 排行
    local view = Drequire('game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Rank'):create()
    PopupViewController:addPopupInView(view)
end

function LuckyPlatinumV2View:onClickBtnInfo( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) and table.isNilOrEmpty( self.m_wheelData ) then
		return
	end
    local rwdData = self:getRwdData(self.m_curWheelType)
	local view = Drequire("game.CommonPopup.RewardListRateView"):create(rwdData)
    PopupViewController:addPopupView(view)
end

function LuckyPlatinumV2View:onEnter()
    self:unScheduleEnterFrame()
    self:updateEnterFrame()
    self.m_entryIdFrame = self:getScheduler():scheduleScriptFunc(function(dt) self:updateEnterFrame(dt) end, 1, false)
end

function LuckyPlatinumV2View:onExit()
    self:unScheduleCutDown()
    self:unScheduleEnterFrame()
end

function LuckyPlatinumV2View:onLotteryResp( tbl )
	local la = tbl and tbl.lotteryResultArray
	if table.isNilOrEmpty( la ) then
		return
	end

	local find_arr = {}
	local find_idx_arr = {}
	local function findItem(v, itemId, addNum)
        local rwdData = self.m_wheelData
		local findInfo,idx = table.find(rwdData,function ( cur )
			if addNum then
				return cur.goodsId == itemId and cur.goodsNum == addNum
			else
				return cur.goodsId == itemId
			end
		end)
		if findInfo then
			table.insert(find_idx_arr,idx)
			table.insert(find_arr,{v, findInfo})
		end
	end
	for _,v in ipairs(la) do
		local itemId = v.itemId
		if string.isNilOrEmpty(itemId) then
			if v.equip then
				for key,val in ipairs(v.equip) do
					itemId = val.itemId
					findItem(val, itemId)
				end
			elseif v.dragonSkillArray then
				for key,val in ipairs(v.dragonSkillArray) do
					itemId = val.itemId
					findItem(val,itemId)
				end
			end
		else
			local addNum = v.addNum
			findItem(v, itemId, addNum)
		end
	end

	if not table.isNilOrEmpty( find_idx_arr ) then
		local itemArray = {}
		for _,v in ipairs(find_arr) do
			local find_item = table.find(itemArray,function ( cur )
				return cur.value.itemId == v[2].goodsId
			end)
			local addNum = atoi(v[1].addNum)
			if addNum == 0 then
				addNum = v[1].num and atoi(v[1].num) or atoi(v[1].rewardAdd)
			end
			if find_item then
				find_item.value.rewardAdd = tostring( (tonumber( find_item.value.rewardAdd) or 0) + addNum)
			else
				local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,v[2].goodsType,v[2].goodsId)
				table.insert(itemArray,{
					type = item_cp:getRewardType(),
					value = {
						itemId=v[2].goodsId,
						rewardAdd=tostring(addNum),
						itemName=item_cp:getName()
					}}
				)
			end
		end
		self.m_spinRoulette:stopSpinWithRwdIndex(find_idx_arr[1],function()
			utils.flyRewardAfterPushed( itemArray )
			self:setEffect(true, find_idx_arr)
			self:refreshLotteryNum()
            self.control:reqData(true)
		end)
	end
end

function LuckyPlatinumV2View:onClickSetWheel( pSender )
	if utils.delayClickBtn( pSender, 0.5 ) or not self.m_spinRoulette:isStop() then
		return
	end
    local curWheelType = self.m_curWheelType
    curWheelType = curWheelType == 'firstWheel' and 'secondWheel' or 'firstWheel'
    self.m_curWheelType = curWheelType
    self.m_wheelData = self.control:getCurDataMem(curWheelType)
    self:refreshWheel()
    self:refreshBg(self.m_curWheelType == 'firstWheel')
    self:refreshBtns()
end

function LuckyPlatinumV2View:getRwdData( curWheelType )
    local wheelData = self.control:getCurDataMem(curWheelType)
    local rwdData = self.m_rwdData or {}
	if table.isNilOrEmpty(rwdData[curWheelType]) 
    and not table.isNilOrEmpty(wheelData) then
        local total = 0
        for _,v in ipairs(wheelData) do
            total = total + tonumber(v.power)
        end        
        for _,v in ipairs(wheelData) do
            local _cp = utils.getExtendClass( 'itemComponent' ):create(nil,v.goodsType, v.goodsId)
            v.type = _cp:getRewardType()
            v.value = {}
            v.value.rate = string.format("%.2f",tonumber(v.power) / total * 100)
            v.value.itemId = v.goodsId
            v.value.num = v.goodsNum
        end
        rwdData[curWheelType] = wheelData or {}
	end
    self.m_rwdData = rwdData
    return rwdData[curWheelType]
end

function LuckyPlatinumV2View:onClickSecDraw()
    self:onLotteryClick(DRAW_1, 2)
end

function LuckyPlatinumV2View:onClickClose(pSender)
    self:onClickSetWheel(pSender)
end

function LuckyPlatinumV2View:showMulLotteryView( minNum, maxNum, price, func )
	local view = Drequire("game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Confirm"):create(minNum,maxNum,price,func)
	PopupViewController:addPopupView(view)
end

function LuckyPlatinumV2View:onBtnRecord(pSender)
	if utils.delayClickBtn( pSender, 0.5 ) then
		return
	end

    local infoTmp = ''
    local wheelData = self.control:getCurDataMem('firstWheel')
    for _,v in ipairs(wheelData) do
        local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, v.goodsType, v.goodsId)
        infoTmp = table.concat({infoTmp, item_cp:getName(), ' : ', v.lotteryNum, '\n'})
    end

    local params = {}
    params.title = getLang("60000002") --60000002=抽奖记录
    params.info = infoTmp
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return LuckyPlatinumV2View