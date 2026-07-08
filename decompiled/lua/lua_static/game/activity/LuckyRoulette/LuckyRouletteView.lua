-- @Author:fenghaibin 
-- @Date: 2020-03-04
-- @Description: 幸运轮盘主页面
local LuckyRouletteView = class("LuckyRouletteView", PopupBaseView)

local MAXSHOWNUM = 4
local SEC_OF_MIN  = 60
local SEC_OF_HOUR = 3600
local SEC_OF_DAY = 86400
local timeTxtTbl = {'9461479','9461480','9461481','9461482','9461483','9461484','9461485','9461486'}
function LuckyRouletteView:create()
	local view = LuckyRouletteView.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyRouletteView.ccbi",0,viewSize,true,
    	{"onLotteryClick","onGotoClick","onClickBtnTip","onClickBtnInfo","onBtnMoreNotice"})

    view.ctl = require("game.activity.LuckyRoulette.LuckyRouletteController").getInstance()
	if view:initView() then 
    	return view 
    end
end

function LuckyRouletteView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang('9461328'))
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function LuckyRouletteView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function LuckyRouletteView:onCleanup()
	if self.m_spinRoulette then
		self.m_spinRoulette:tryCleanUpdateEntry()
	end
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
	self.ctl.m_lotteryEvent:remove(self.onLotteryResp,self)
	self.ctl.m_refreshSwitchRwdEvent:remove(self.onRefreshSwitchRwd,self)
	self.ctl.m_refreshNoticeEvent:remove(self.refreshNoticeList,self)
end

function LuckyRouletteView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LuckyRouletteView:initView()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang( "102153" ))	-- 102153=获得更多
	self.ui.m_allNumLabel:setString(getLang("9461333"))	--9461333=每日首次抽奖免费，之后每次抽奖需要消耗命运石
	self.ui.m_desTxt:setString(getLang("9461370"))	--9461370=购买任意礼包即可获得命运石
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_moreBtn, getLang( "102162" ))
	self.ui.m_notRefeshTxt:setString(getLang('9461478'))
	
	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl.m_lotteryEvent:add(self.onLotteryResp,self)
	self.ctl.m_refreshSwitchRwdEvent:add(self.onRefreshSwitchRwd,self)
	self.ctl.m_refreshNoticeEvent:add(self.refreshNoticeList,self)
	self.ctl:requestInfo()
	utils.attachBackFrom(self,self.ctl:getActId())
	return true
end

function LuckyRouletteView:onDataBack( data )
	self.m_data = data
	self.m_total_num = #data.lotteryArray + 1

	local cell = Drequire('game.activity.LuckyRoulette.LuckyRouletteCell')
	self.m_CellArray = {}
	self.ui.m_RouletteCenter:removeAllChildren()

	local switchData = self.ctl:getSwitchRwd(data.switchId)
	local firstLeaf = cell:create(switchData, true)
	self.ui.m_RouletteCenter:addChild(firstLeaf,-1)
	table.insert(self.m_CellArray,firstLeaf)

	for i=1,#data.lotteryArray do
		local angle = i * 360 / self.m_total_num
		local ln = cell:create(data.lotteryArray[i])
		self.ui.m_RouletteCenter:addChild(ln,-1)
		table.insert(self.m_CellArray,ln)
		ln:setRotationFunc(angle)
	end

	local spinRoulette = Drequire("utils.spinRoulette").new({
						rouletteCenter = self.ui.m_RouletteCenter,
						touchNode = self.ui.m_RouletteRoot,
						cellArr = self.m_CellArray,
					})
	self.ui.m_RouletteCenter:addChild(spinRoulette)
	self.m_spinRoulette = spinRoulette
	if table.isNilOrEmpty( switchData ) then
		self.m_spinRoulette:setRouletteTouchEnabled( false )
	end

    local particle = ParticleController:call("createParticle", "ShengWangTa_1")
    if particle then
        self.ui.m_particle:removeAllChildren()
        self.ui.m_particle:addChild(particle)
    end

	self:refreshStoneNum()
	if data and data.lotteryInfoArray then
		self:refreshNoticeList(data.lotteryInfoArray)
	else
		self.ui.m_notRefeshTxt:setVisible(true)
	end
end

function LuckyRouletteView:refreshNoticeList(data)
	local showInfoLimit = self.ctl:getShowTVNum()
	local noticeList = self:parseNoticeList(data)
	if table.isNilOrEmpty(noticeList) or atoi(showInfoLimit) == 0 then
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
		local n_cell = Drequire('game.activity.LuckyRoulette.LuckyRouletteNoticeCell'):create(param)
		local height = (MAXSHOWNUM - i) * oneNodeHeight
		n_cell:setPosition(cc.p(0, height))
		node:addChild(n_cell)
		table.insert(heightNoticeTbl, height)
		table.insert(nodeNoticeTbl, n_cell)
	end
	self.m_heightNoticeTbl = heightNoticeTbl
	self.m_nodeNoticeTbl = nodeNoticeTbl
	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(circleNodeSize)
	scrollView:addChild(node)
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

function LuckyRouletteView:parseNoticeList(data)
	local noticeList = {}
	for _,v in ipairs(data) do
		local sid, uid, uname, item_id, item_type, time = unpack(v.para)
		local noticeData = {}
		noticeData.dialog_id = '9461477'
		noticeData.sid = sid
		noticeData.uid = uid
		noticeData.uname = uname
		local time_txt = self:getTimeDes(math.floor(time/1000))
		noticeData.time = time
		noticeData.time_txt = time_txt
		local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, item_type, item_id)
		local item_name = item_cp:getName()
		noticeData.item_name = item_name
		table.insert(noticeList, noticeData)
	end
	table.sort(noticeList, function (a, b)
		return atoi(a.time) > atoi(b.time)
	end)
	return noticeList
end

function LuckyRouletteView:getTimeDes(time)
	local curTime = getTimeStamp()
	if time < 0 or time > curTime then
		return ''
	elseif curTime < time + 5 * SEC_OF_MIN then
		return timeTxtTbl[1]
	elseif curTime < time + 10 * SEC_OF_MIN then
		return timeTxtTbl[2]
	elseif curTime < time + 30 * SEC_OF_MIN then
		return timeTxtTbl[3]
	elseif curTime < time + SEC_OF_HOUR then
		return timeTxtTbl[4]
	elseif curTime < time + 5 * SEC_OF_HOUR then
		return timeTxtTbl[5]
	elseif curTime < time + 10 * SEC_OF_HOUR then
		return timeTxtTbl[6]
	elseif curTime < time + SEC_OF_DAY then
		return timeTxtTbl[7]
	else
		return timeTxtTbl[8]
	end
end

function LuckyRouletteView:spinNodes( )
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

function LuckyRouletteView:isAciontRun( )
	return table.find(self.m_nodeNoticeTbl, function ( cur )
		return cur.isRuningAction
	end)
end

function LuckyRouletteView:onBtnMoreNotice()
	if table.isNilOrEmpty(self.m_noticeList) then
		CCCommonUtilsForLua:call("flyHint", "", "",getLang('9461478'))
		return
	end
	local view = Drequire("game.activity.LuckyRoulette.LuckyRouletteAllNoticeView"):create(self.m_noticeList)
	PopupViewController:addPopupView(view)
end

function LuckyRouletteView:refreshStoneNum(  )
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_data.luckyIconId))
    if toolInfo then
        self.stoneCount = toolInfo:call("getCNT")
        self.ui.m_StoneNum:setString(getLang("9461334", self.stoneCount))	-- 9461334=我的命运石：{0}
    end
	if self.ctl:canFreeeLottery() then
		self.ui.m_costNum:setString(getLang("114213"))
	else
		self.ui.m_costNum:setString(self.m_data.lotteryCost)
	end
end

function LuckyRouletteView:onRefreshSwitchRwd( data )
	if table.isNilOrEmpty( data ) then
		return
	end
	self.m_data = data
	local switchData = self.ctl:getSwitchRwd(data.switchId)
	self.m_CellArray[1]:refreshData(switchData)
	self.m_CellArray[1]:resetIconDegree()
	self.m_spinRoulette:setRouletteTouchEnabled( true )
end

function LuckyRouletteView:onLotteryResp( tbl )
	self.m_data.numLimit = tbl.numLimit
	self.m_data.lotteryCost = tbl.lotteryCost
	local la = tbl and tbl.lotteryResultArray
	if table.isNilOrEmpty( la ) then
		return
	end

	local find_arr = {}
	local find_idx_arr = {}
	local function findItem(v, itemId, addNum)
		local findInfo,idx = table.find(self.m_data.rwdData,function ( cur )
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
			self:refreshStoneNum()
		end)
	end
end

function LuckyRouletteView:setEffect( isShow,find_idx_arr )
	if isShow then
		for i,v in ipairs(find_idx_arr) do
			self.m_CellArray[v]:setAnimShow(isShow)
		end
	else
		for _,cell in ipairs(self.m_CellArray) do
			cell:setAnimShow(isShow)
		end
	end
end

function LuckyRouletteView:onLotteryClick( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) or table.isNilOrEmpty( self.m_data ) then
		return
	end

	if self:isSelectSwitchRwd( ) and self.m_spinRoulette:isStop() then
		local price = tonumber(self.m_data.lotteryCost)
		local times = math.floor(self.stoneCount / price)
		local numLimit = atoi(self.m_data.numLimit)
		times = times > numLimit and numLimit or times
		if self.ctl:canFreeeLottery() or times == 1 then
			self:setEffect(false)
			self.m_spinRoulette:startSpin()
			self.ctl:requestLoterry(1)
		elseif times > 1 then
			self:showMulLotteryView(times,price,function ( tnum )
				self:setEffect(false)
				self.m_spinRoulette:startSpin()
				self.ctl:requestLoterry(math.max(1,tnum))
			end)
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))	--102198=道具不足
		end
	end
end

function LuckyRouletteView:onGotoClick( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end
	self:closeSelf()
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function LuckyRouletteView:onClickBtnTip( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) and table.isNilOrEmpty( self.m_data ) then
		return
	end

	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9461336")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function LuckyRouletteView:onClickBtnInfo( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) and table.isNilOrEmpty( self.m_data ) then
		return
	end
	if self:isSelectSwitchRwd( ) then
		-- utils.dump( self.m_data.rwdData, "onClickBtnInfo~~~~~" )
        local view = Drequire("game.CommonPopup.RewardListRateView"):create(self.m_data.rwdData)
        PopupViewController:addPopupView(view)
	end
end

function LuckyRouletteView:showMulLotteryView( maxNum, price, func )
	local view = Drequire("game.activity.LuckyRoulette.LuckyRouletteConfirm"):create(maxNum,price,func)
	PopupViewController:addPopupView(view)
end

function LuckyRouletteView:isSelectSwitchRwd( )
	if string.isNilOrEmpty( self.m_data.switchId ) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461331"))
		return false
	end
	return true
end

return LuckyRouletteView