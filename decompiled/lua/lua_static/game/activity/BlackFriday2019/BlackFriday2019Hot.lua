-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-21 11:53:09
local BlackFriday2019Hot = class("BlackFriday2019Hot", cc.Node)
BlackFriday2019Hot.s_itemPerRow = 3

-- 537,-57

--[[
	{"state":"1","_cok_":"335333000101","addingTime":"1574339209","endTime":"1574524800000","infoDic":{},"showTime":"1574344800000","exchangeArray":[{"allServerBuyTimes":"5000","serverRefresh":"4","remainPlayerBuyTimes":"5","playerUseWheel":"0","playerBuyTimes":"5","remainAllServerBuyTimes":"5000","serverUseWheel":"0","exchangeId":"764051","playerRefresh":"4"},{"allServerBuyTimes":"3000","serverRefresh":"2","remainPlayerBuyTimes":"3","playerUseWheel":"0","playerBuyTimes":"3","remainAllServerBuyTimes":"3000","serverUseWheel":"0","exchangeId":"764052","playerRefresh":"2"}]}
]]

function BlackFriday2019Hot:ctor( data )
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", 'BlackFriday2019_face')
	local ccbNode = utils.loadCCB(self,"ccbi/BlackFriday2019Hot.ccbi",
		CCCommonUtilsForLua:isIosAndroidPad() and utils.getIpadLayerSize1(  ) or nil)

	self.m_ccbNode = ccbNode

	self.m_nextReqActTag = 1
	self.m_dataHead = {}
	self.m_dataList = {}
	self.m_listNum = 0

	self:makeTopItem()

	self:makeTableView()

	self:makeCDLabel()

	self.m_shareLab:setString(getLang("9800110"))

	self:refreshItems()

	-- self:runAction(cc.Sequence:create(utils.getDelayAction( self:getReqRandomIntervel(), handler(self,self.nextReq) )))

	self:getMgrIns():getInfoEvent():add(self.onInfoResp,self)

	self:getMgrIns():requestInfo()

	local function onNodeEvent(event)
        if event == "cleanup" then
        	-- cclog("BlackFriday2019Hot onCleanup....")
        	self:onCleanup()
        end
    end

    self:registerScriptHandler(onNodeEvent)
    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)

    local actId = self:getMgrIns():getActId()
    LogController:postEventLog("LogActivityEntrance", {actId = actId, pos = 1 , TIME = getTimeStamp()})
end

function BlackFriday2019Hot:onPaymentBack(  )
	self:runAction(utils.getDelayAction( 0.5, function (  )
		self:tryCleanNextReqAct()
		self.m_afterBuy = true
		self:getMgrIns():requestInfo()
	end ))
end

function BlackFriday2019Hot:refreshWholeRoundTime( tbl )

	local timeStamp = tonumber(tbl.endTime) / 1000
	local roundTimeCp = self.m_roundTimeCp
	-- local next_can_be_buy = tbl.state ~= self:getRoundState().Opening
	if not roundTimeCp then

		roundTimeCp = utils.attachCDForLabel( self.m_time1, timeStamp, {{func=function (  )
			-- if next_can_be_buy then
				self:tryCleanNextReqAct()
				-- self:getMgrIns():requestInfo()
				self:getMgrIns():getTimeEndEvent():emit()
			-- end
		end}})

		self.m_roundTimeCp = roundTimeCp
	else
		roundTimeCp:reset(timeStamp)
	end
end

function BlackFriday2019Hot:refreshRoundState( state,timeStamp,roundNum )
	self.m_hotCdLabel:setState(state)
	self.m_hotCdLabel:setNextStamp(tonumber(timeStamp)/1000)
	self.m_hotCdLabel:setRoundNum(roundNum)
end

function BlackFriday2019Hot:onInfoResp( tbl )
	if utils.delayClickBtn( self, 5 ) and not self.m_afterBuy then
		return
	end

	if self.m_afterBuy then
		self.m_afterBuy = false
	end
	-- utils.dump( tbl, "onInfoResp,,,," )

	-- 当收到info 就刷新界面
	-- 刷新界面顺序 0,头部场次倒计时 1,头部两节点 2,list内容
	self:refreshWholeRoundTime(tbl)

	self:refreshRoundState(tbl.state,tbl.showTime,tbl.showWheelNum or tbl.wheelNum)

	self:refreshItems(tbl)

	if tbl.state == self:getRoundState().Opening then
		self:tryCleanNextReqAct()
		-- 当刷新完数据 隔一段随机时间 再次请求info 数据
		local tAct = cc.Sequence:create(utils.getDelayAction( self:getReqRandomIntervel(), function (  )
			self:getMgrIns():requestInfo()
		end ))

		tAct:setTag(self.m_nextReqActTag)
		self:runAction(tAct)
	end
end

function BlackFriday2019Hot:tryCleanNextReqAct(  )
	if self:getActionByTag(self.m_nextReqActTag) then
		self:stopActionByTag(self.m_nextReqActTag)
	end
end

function BlackFriday2019Hot:getRoundState(  )
	return self:getMgrIns():getRoundState()
end

function BlackFriday2019Hot:getMgrIns(  )
	local mIns = self.m_mgrIns
	if not mIns then
		mIns = require("game.activity.BlackFriday2019.BlackFriday2019HotMgr").getInstance()
		self.m_mgrIns = mIns
	end
	return mIns
end

function BlackFriday2019Hot:getReqRandomIntervel(  )
	return math.random(10,20)
end

function BlackFriday2019Hot:onCleanup(  )
	-- cclog("BlackFriday2019Hot:onCleanup,,,,")
	self:getMgrIns():getInfoEvent():remove(self.onInfoResp,self)
	-- self:getMgrIns():getInfoEvent():removeAll(self.onInfoResp,self)

	-- utils.dump( self:getMgrIns():getInfoEvent().m_callbackArr, "left event objjjjj" )
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function BlackFriday2019Hot:refreshItems( tbl )
	self:prepareData(tbl)


	-- refresh top item
	if not table.isNilOrEmpty( self.m_dataHead ) then
		for i,v in ipairs(self.m_topItemArr) do
			v:setVisible( true )
			v:refresh(self.m_dataHead[i])
		end
	else
		for i,v in ipairs(self.m_topItemArr) do
			v:setVisible( false )
		end
	end

	-- refresh middle list item
	if not table.isNilOrEmpty( self.m_dataList ) then
		local innerContainer = self.m_tableView:getChildren()[1]
		local prevePosY = innerContainer:getPositionY()

		self.m_tableView:reloadData()
		if not self.m_hadInit then
			self.m_hadInit = true
		else
			innerContainer:setPositionY( prevePosY )
			self.m_tableView:scrollViewDidScroll(self.m_tableView)
		end
	end
end


function BlackFriday2019Hot:makeCDLabel(  )

	local tn = Drequire("game.activity.BlackFriday2019.BlackFriday2019HotLabel"):create(function (  )
		self:tryCleanNextReqAct()
		self:getMgrIns():requestInfo()
	end)
	tn:setPositionX(320)
	self.m_topItemRoot:addChild(tn)
	self.m_hotCdLabel = tn
end

function BlackFriday2019Hot:prepareData( data )
	if table.isNilOrEmpty( data ) or table.isNilOrEmpty( data.exchangeArray ) then
		return
	end

	local libaoCtrlIns = LiBaoController.getInstance()

	local all_libao = LiBaoController.getInstance():getGoldExchangeList()
	local eids = table.sub( table.keys(all_libao), 1, 10 )
	
	for i,v in ipairs(data.exchangeArray) do
		v.index = i

		-- 把state 存入每个item
		v.state = data.state

		-- 通过礼包id 找到礼包信息
		local eInfo = libaoCtrlIns:getGoldExchangeItemById(v.exchangeId)
		v.exchangeInfo = eInfo
		if not eInfo then
			utils.flyHint("can not find libao for " .. v.exchangeId)
		end

		-- utils.dump( v.exchangeInfo, "v.exchangeInfo here,,," )
	end

	self.m_dataHead = table.sub( data.exchangeArray, 1, math.min(2,#data.exchangeArray) )

	local morethan2 = not not data.exchangeArray[3]

	if morethan2 then
		local di3 = 3
		local di_len = #data.exchangeArray

		local sub_arr = table.sub( data.exchangeArray, di3, di_len )
		self.m_dataList = table.mergeToGroup( sub_arr, 3 )
	end

	self.m_listNum = #self.m_dataList
end

function BlackFriday2019Hot:makeTableView(  )
	local tableSize = self.m_content:getContentSize()
	local tableView = cc.TableView:create(tableSize)
	self.m_tableView = tableView
	self.m_content:addChild(tableView)

	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

	tableView:setDelegate()
	tableView:registerScriptHandler(handler(self,self.getCellSize), cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(handler(self,self.tableCellAtIndex), cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(handler(self,self.getCellNum), cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()
end

function BlackFriday2019Hot:makeTopItem(  )

	self.m_topItemArr = {}
	local dx = 320 - self:getCellHorizenMargin()
	for i=1,2 do
		local tn = self:getCellContentNode()
		self.m_topItemRoot:addChild(tn)
		tn:setPosition(cc.p(320 + (i == 1 and -1 or 1) * (dx - tn:getItemSize().width/2) ,0))

		self.m_itemSize = self.m_itemSize or tn:getItemSize()
		self.m_cellSize = self.m_cellSize or cc.size(self.m_content:getContentSize().width,
		self.m_itemSize.height)

		table.insert(self.m_topItemArr,tn)
	end
end

function BlackFriday2019Hot:tableCellAtIndex( tab,idx )
	local cell = tab:dequeueCell()
    if nil == cell then
        cell = cc.TableViewCell:create()

        cell.m_contents = {}

        local itemPerRow = BlackFriday2019Hot.s_itemPerRow
        local hm = self:getCellHorizenMargin()

        local tx = (self.m_content:getContentSize().width - 2 * hm - itemPerRow * self.m_itemSize.width) / (itemPerRow -1)
		tx = tx + self.m_itemSize.width

        for i=1,itemPerRow do
        	local tn = self:getCellContentNode()
        	cell:addChild(tn)
        	tn:setPosition(cc.p( self.m_itemSize.width/2 + hm + (i-1)* tx,self.m_cellSize.height/2 ))
        	table.insert(cell.m_contents,tn)
        end
    end

    local total_len = #self.m_dataList
    local info = self.m_dataList[math.numInRange( idx+1, 1, total_len )]
    self:refreshCell(cell, info, idx)
    return cell
end

function BlackFriday2019Hot:getCellContentNode( data )
	return Drequire("game.activity.BlackFriday2019.BlackFriday2019HotItem"):create(data, self)
end

function BlackFriday2019Hot:refreshCell( cell, info, idx )
	if not info then
		return
	end
	local itemPerRow = BlackFriday2019Hot.s_itemPerRow
	for i,v in ipairs(cell.m_contents) do
		local visible = not not info[i]
		v:setVisible( visible )
		if visible then
			v:refresh(info[i])
		end
	end
end

function BlackFriday2019Hot:getCellSize(  )
	return self.m_cellSize.width,self.m_cellSize.height + self:getCellIntervalY() --640,260
end

function BlackFriday2019Hot:getCellIntervalY(  )
	return 20
end

function BlackFriday2019Hot:getCellHorizenMargin(  )
	return 30
end

function BlackFriday2019Hot:getCellNum(  )
	return self.m_listNum
end


return BlackFriday2019Hot