
local HighTechUpView = class("HighTechUpView", function (  )
	return PopupBaseView:call("create")
end)


local HighTechUpCell = Drequire("game.HighTech.HighTechUpCell")
--------------------------------HighTechUpView--------------------------------
function HighTechUpView.create( scienceId )
	local ret = HighTechUpView.new(scienceId)
	if ret:initView() == false then
		ret = nil
	end
	return ret
end

function HighTechUpView:ctor( scienceId )
	self.scienceId = scienceId
end

function HighTechUpView:initView(  )
	MyPrint("HighTechUpView:initView")

	if self:init(true, 0) == false then
		MyPrint("HighTechUpView init error")
    	return false	
	end

	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return false
	end

	self.conditionData = {}

	self:setHDPanelFlag(true)

	local winsize = getWinSize()
	self:setContentSize(winsize)

	local winsize = cc.Director:getInstance():getIFWinSize()
	local isPad = CCCommonUtilsForLua:call("isIosAndroidPad")

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechUpView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
    	self.m_bbNode:setScale(2)
    end

    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)


	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.m_showPowerAni = false
	self.m_researchTime = 0
	local timeBarSize = self.m_timeBar:getPreferredSize()
	self.clipNode = CCClipNode:call("create", 426, 23)
	tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0))
    self.m_timeBar:removeFromParent()
    self.clipNode:addChild(self.m_timeBar)
    self.m_timeBarNode:addChild(self.clipNode)
    self.clipNode:setPositionX(self.m_timeBar:getPositionX())
    self.clipNode:setPositionY(self.m_timeBar:getPositionY())
    self.m_timeBar:setPosition(cc.p(0, 0))


    self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	local function scrollViewDidScroll( view )
		return self:scrollViewDidScroll(view)
	end

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:setAnchorPoint(cc.p(0, 0))


	-- 146501=这个秘术已经研习至100%，无法继续研习
    self.m_maxLabel:setString(getLang("146501"))
    -- 146507=立即研习
    self.m_instanteLabel:setString(getLang("146507"))
    -- 146506=研习
    self.m_researchLabel:setString(getLang("146506"))
    self.m_researchBtn:setEnabled(true)
    self.m_instanteResearchBtn:setEnabled(true)
    self.m_titleLabel:setString(getLang(data:getName()))

    self.m_iconNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", data:getIconName(), CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
    self.m_iconNode:addChild(spr)

    self.m_desCriptionLabel:setString(getLang(data:getDesCription()))
 --    146532=当前效果：
	-- 146533=下一进度效果：
	self.m_curLevelLabel:setString(getLang("146532"))
	self.m_nextLevelLabel:setString(getLang("146533"))
	-- 104903=加速
	self.m_goldCDLabel:setString(getLang("104903"))
	self.m_goodsResearchLabel:setString(getLang("104903"))
	-- 102130=要求
	self.m_conditionLabel:setString(getLang("102130"))

	local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("hightech_jindutiao_quan.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(56)
    -- bar:setPercentage(0)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_barNode:setRotation(-100)
    self.m_barNode:addChild(bar)
    self.m_bar = bar

    -- 幸运日
    self.m_bigBgSize = self.m_bigBg:getContentSize()
    self.m_listNodeSize = self.m_listNode:getContentSize()
    self.m_conditionBgPosY = self.m_conditionBg:getPositionY()
    self.m_conditionLabelPosY = self.m_conditionLabel:getPositionY()

	return true
end

function HighTechUpView:scrollViewDidScroll( view )
	
end

function HighTechUpView:cellSizeForTable( view, idx )
	return 515, 50
end

function HighTechUpView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.conditionData then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.conditionData[idx])
    else
        cell = HighTechUpCell.create(self.conditionData[idx], self.scienceId,self)
    end
    return cell
end

function HighTechUpView:numberOfCellsInTableView( view )
	return #self.conditionData
end

function HighTechUpView:onEnter(  )
	local function onGetMsgHighTechResearchBegan( ref )
		MyPrint("onGetMsgHighTechResearchBegan")
		self:refreshView()
	end
	local handler1 = self:registerHandler(onGetMsgHighTechResearchBegan)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_hightech_researchBegan")

	local function onGetMsgHighTechResearchCD( ref )
		MyPrint("onGetMsgHighTechResearchCD", ref:getCString())
		self:refreshView()
	end
	local handler2 = self:registerHandler(onGetMsgHighTechResearchCD)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_hightech_endCDSearch")

	local function onGetMsgHighTechResearchImmediate( ref )
		MyPrint("onGetMsgHighTechResearchImmediate", ref:getCString())
		self:refreshView()
	end
	local handler3 = self:registerHandler(onGetMsgHighTechResearchImmediate)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "msg_hightech_immediate")

	local function onGetMsgFinishSearch(ref)
		MyPrint("onGetMsgFinishSearch", ref:getCString())
		self.m_showPowerAni = true
		self:refreshView()
	end
	local handler4 = self:registerHandler(onGetMsgFinishSearch)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "msg_hightech_finishSearch")

	local function onGetMsgCancelSearch( ref )
		MyPrint("onGetMsgCancelSearch")
		self:refreshView()
	end
	local handler5 = self:registerHandler(onGetMsgCancelSearch)
	CCSafeNotificationCenter:registerScriptObserver(self, handler5, "msg_hightech_cancelSearch")

	local function onGetMultySpeedCB( ref )
		self:sendCommandCB(ref)
	end
	local handler6 = self:registerHandler(onGetMultySpeedCB)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler6, "useMultySpeed_HighTech")

	self.touchLayer:setTouchEnabled(true)
	self:refreshView()
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))
end

function HighTechUpView:onExit(  )
	self.touchLayer:setTouchEnabled(false)
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)

	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_researchBegan")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_endCDSearch")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_immediate")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_finishSearch")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_cancelSearch")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "useMultySpeed_HighTech")
end

function HighTechUpView:onTouchBegan(x, y)
	self.startTouchPt = cc.p(x, y)
	if self.m_bigNode:isVisible() then
		if isTouchInside(self.m_bigTouchNode, x, y) == false then
			return true
		end
	elseif self.m_smallNode:isVisible() then
		if isTouchInside(self.m_smallTouchNode, x, y) == false then
			return true
		end
	end
	return false
end

function HighTechUpView:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	self:call("closeSelf")
end

function HighTechUpView:onSaveClick(ref)
		self:call("closeSelf")
	    local dict = CCDictionary:create()
        dict:setObject(CCString:create("MoreInfoView"), "name")
        dict:setObject(CCString:create(self.scienceId), "scienceId")
        LuaController:call("openPopViewInLua", dict)
end

function HighTechUpView:sendCommandCB( ref )
	local tbl = dictToLuaTable(ref)
	if nil ~= tbl and tbl.multySpeedType then
		self.m_researchBtn:setEnabled(false)
		self.m_instanteResearchBtn:setEnabled(false)
		if tonumber(tbl.multySpeedType) == 1 then
            local tempGoodsStr = "";
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end
			HighTechController.getInstance():startResearchHightechImmediate(self.scienceId, tonumber(tbl.multySpeedType), tempGoodsStr)
		else
			HighTechController.getInstance():startResearchHightechByGold(self.scienceId)
		end
	end
end

function HighTechUpView:refreshBigSmallNode(  )
	self.m_bigNode:setVisible(true)
	self.m_smallNode:setVisible(false)
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	if data:isStudying() then
		self.m_bigNode:setVisible(false)
		self.m_smallNode:setVisible(true)
	else
		if data:isHighestLv() then
			self.m_bigNode:setVisible(false)
			self.m_smallNode:setVisible(true)
		else
			self.m_bigNode:setVisible(true)
			self.m_smallNode:setVisible(false)
		end
	end
end

function HighTechUpView:refreshView(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	self:fixLuckyComponentsPos()
	self:refreshLuckyDayLabel()
	self:refreshTop()
	self:refreshBigSmallNode()
	self:refreshSmallButtonAndProBar()
	self:refreshUpConditionData()
	self:refreshTableView()
	self:refreshCostTime()
	self:refreshBigButton()
end

function HighTechUpView:fixLuckyComponentsPos(  )
	local dh = 40
	if CLuckdayController.getInstance():isInHighTechLuckyDay() and CLuckdayController:call("getRemainTimes") > 0 then
		self.m_bigBg:setContentSize(cc.size(self.m_bigBgSize.width, self.m_bigBgSize.height - dh))
		self.m_bigBg:setPreferredSize(cc.size(self.m_bigBgSize.width, self.m_bigBgSize.height - dh))
		self.m_listNode:setContentSize(cc.size(self.m_listNodeSize.width, self.m_listNodeSize.height - dh))
		self.m_conditionBg:setPositionY(self.m_conditionBgPosY - dh)
		self.m_conditionLabel:setPositionY(self.m_conditionLabelPosY - dh)
	else
		self.m_bigBg:setContentSize(cc.size(self.m_bigBgSize.width, self.m_bigBgSize.height))
		self.m_bigBg:setPreferredSize(cc.size(self.m_bigBgSize.width, self.m_bigBgSize.height))
		self.m_listNode:setContentSize(cc.size(self.m_listNodeSize.width, self.m_listNodeSize.height))
		self.m_conditionBg:setPositionY(self.m_conditionBgPosY)
		self.m_conditionLabel:setPositionY(self.m_conditionLabelPosY)
	end
	self.m_tableView:setViewSize(self.m_listNode:getContentSize())
end

function HighTechUpView:refreshLuckyDayLabel(  )
	-- 9200126=幸运日效果消失还有{0}
	self.m_luckyLabel:setString("")
	if CLuckdayController.getInstance():isInHighTechLuckyDay() then
		local left = CLuckdayController:call("getRemainTimes")
		if left > 0 then
			self.m_luckyLabel:setString(getLang("9200126", format_time(left)))
		end
	end
end

function HighTechUpView:refreshTop(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	self.m_curLevelLabel:setVisible(false)
	self.m_nextLevelLabel:setVisible(false)
	self.m_curLevelParaLabel:setString("")
	self.m_nextLevelParaLabel:setString("")


	local level1 = -1
	local level2 = -1
	local showLevel = data:getCurLevel()
	if data:isStudying() then
		level1 = data:getCurLevel()
		level2 = data:getCurLevel() + 1
		showLevel = level1
	else
		if data:isHighestLv() then
			level1 = data:getCurLevel()
		else
			level1 = data:getCurLevel()
			level2 = data:getCurLevel() + 1
		end
	end

	if level1 >= 0 then
		self.m_curLevelLabel:setVisible(true)
		self.m_curLevelParaLabel:setString(data:getBuffParaStrByLevel(level1))
		self.m_curLevelParaLabel:setPositionX(self.m_curLevelLabel:getPositionX() + self.m_curLevelLabel:getContentSize().width + 10)
	end
	if level2 >= 0 then
		self.m_nextLevelLabel:setVisible(true)
		self.m_nextLevelParaLabel:setString(data:getBuffParaStrByLevel(level2))
		self.m_nextLevelParaLabel:setPositionX(self.m_nextLevelLabel:getPositionX() + self.m_nextLevelLabel:getContentSize().width + 10)
	end

	local max = data:getMaxLv()
	local pro = showLevel / max
	local percent = pro * 100
	percent = math.floor(percent + 0.5)
	self.m_levelLabel:setString(tostring(percent) .. "%")

	self.m_bar:setPercentage(pro * 56)
	-- self.m_bar:setPercentage(0)

	if PowerCtrl:isOpenUpgradeFlyPower() then
		local power = HighTechController.getInstance():getSingleSagaPower(self.scienceId, level1)
        if self.m_showPowerAni == true then
            local subPower = power - self.curPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
        end
        self.curPower = power
	end
	self.m_showPowerAni = false
end

function HighTechUpView:refreshCostTime(  )
	-- 科技研究时间 要考虑作用
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if data == nil then
		return
	end

	local researchTime = data:getResearchTime()
	self.m_researchTime = researchTime
	self.m_bigTimeLabel:setString(format_time(researchTime))
end

function HighTechUpView:refreshSmallButtonAndProBar(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if data == nil then
		return
	end

	self.m_smallBtnNode:setVisible(false)
	self.m_cutDownNode:setVisible(false)
	self.m_maxLabel:setVisible(false)
	if data:isStudying() == false then
		if data:isHighestLv() then
			self.m_maxLabel:setVisible(true)
		end
		return
	end
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid == QID_MAX or qinfo == nil then
		return
	end

	self.m_smallBtnNode:setVisible(true)
	self.m_cutDownNode:setVisible(true)

	local now = GlobalData:call("getWorldTime")
	-- MyPrint("now", now)
	local left = data.finishTime - now
	-- MyPrint("data.finishTime", data.finishTime)
	left = math.max(0, left)
	-- MyPrint("left", left)
	self.m_smallTimeLabel:setString(format_time(left))
	local totalTime = qinfo:getProperty("totalTime")
	-- MyPrint("totalTime", totalTime)
	local pro = left * 1.0 / totalTime
	-- MyPrint("pro", pro)
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	-- MyPrint("pro end", pro)
	pro = 1 - pro
	local width = 426 * pro
	-- MyPrint("width", width)
	self.clipNode:setContentSize(cc.size(width, 23))
	local gold = CCCommonUtilsForLua:call("getGoldByTime", left)
	self.m_goldCDCntLabel:setString(CC_CMDITOA(gold))
end

function HighTechUpView:refreshBigButton(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if data == nil then
		return
	end

	-- 立即研究的金币数量 ＝ 时间换算成的金币数量 ＋ 却少的资源的数量
	local gold = data:getInstanteGold()
	self.m_goldLabel:setString(CC_CMDITOA(gold))
	if self.node_onePrice then
		self.node_onePrice:setVisible(true);
	    self.node_twoPrice:setVisible(false);
	    if(CCCommonUtilsForLua:isFunOpenByKey("gold_less")) then
	        local origonPrice = data:getOriginGold();
	        MyPrint("cjy origonPrice: ",origonPrice)
	        MyPrint("cjy gold: ",gold)
	        if (origonPrice > 0 and origonPrice > gold)then
	            self.txt_twoPriceOrigon:setString(CC_ITOA(origonPrice));
	            if self.txt_twoPriceLine:getContentSize().width > 0 then
	            	self.txt_twoPriceLine:setScaleX(self.txt_twoPriceOrigon:getContentSize().width / self.txt_twoPriceLine:getContentSize().width);
	            end
	            self.txt_twoPriceNow:setString(CC_ITOA(gold));
	            self.node_onePrice:setVisible(false);
	            self.node_twoPrice:setVisible(true);
	        end
	    end
	end
    

	if data:isScienceConditionOK() == false or data:isBuildingConditionOK() == false or data:isGoodsConditionOK() == false then
		self.m_instanteResearchBtn:setEnabled(false)
		self.m_researchBtn:setEnabled(false)
	else
		self.m_instanteResearchBtn:setEnabled(true)
		self.m_researchBtn:setEnabled(true)
	end
end

function HighTechUpView:refreshUpConditionData(  )
	self.conditionData = {}
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if data:isStudying() or data:isHighestLv() then
		return
	end

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid < QID_MAX then
		local qdata = {}
		qdata.type = HighTechUpCellType.QUEUE
		qdata.qid = qid
		self.conditionData[#self.conditionData + 1] = qdata
	end

	local buildingCondition,starCond = data:getUpBuildingCondition()
	for k,v in pairs(buildingCondition) do
		local tdata = {}
		tdata.type = HighTechUpCellType.BUILDING
		tdata.buildingType = k
		tdata.buildingLevel = v
		tdata.buildingStarpro = starCond[k] or 0
		self.conditionData[#self.conditionData + 1] = tdata
	end

	local scienceCondition = data:getUpScienceCondition()
	for k,v in pairs(scienceCondition) do
		local tdata = {}
		tdata.type = HighTechUpCellType.SCIENCE
		tdata.scienceId = k
		tdata.level = v
		self.conditionData[#self.conditionData + 1] = tdata
	end

	local goodsCondition = data:getUpGoodsCondition()
	for k,v in pairs(goodsCondition) do
		local tdata = {}
		tdata.type = HighTechUpCellType.GOODS
		tdata.goodsId = k
		tdata.goodsCnt = v
		self.conditionData[#self.conditionData + 1] = tdata
	end

	local resourceCondition = data:getUpResourceCondition()
	local resourceConditionWithoutLuckyDay = data:getUpResourceConditionWithoutLuckyDayEffect()
	for k,v in pairs(resourceCondition) do
		local tdata = {}
		tdata.type = HighTechUpCellType.RESOURCE
		tdata.resourceType = k
		tdata.resourceCnt = v
		if resourceConditionWithoutLuckyDay[k] ~= nil then
			tdata.resourceCntWithoutLuckyDay = resourceConditionWithoutLuckyDay[k]
		else
			tdata.resourceCntWithoutLuckyDay = v
		end
		self.conditionData[#self.conditionData + 1] = tdata
	end
end

function HighTechUpView:refreshTableView(  )
	self.m_tableView:reloadData()
end

function HighTechUpView:onEnterFrame()
	self:refreshSmallButtonAndProBar()
	self:refreshLuckyDayLabel()
end

function HighTechUpView:onClickInstanteResearchBtn(  )
	-- 科技研究时间 要考虑作用
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if data == nil then
		return
	end

	local gold = data:getInstanteGold()
	local playerInfo = GlobalData:call("getPlayerInfo")
	local curGold = playerInfo:getProperty("gold")
	if gold > curGold then
		YesNoDialog:call("gotoPayTips")
		return
	end

	local fun = function(  )
		local bst = HighTechController.getInstance():startResearchHightechImmediate(self.scienceId, 0)
		if bst then
			self.m_instanteResearchBtn:setEnabled(false)
		end
	end

	-- 146510=花费少量金币，即可立即完成此秘术的研习！
	YesNoDialog:call("showButtonAndGold", getLang("146510"), cc.CallFunc:create(fun), getLang("102326"), gold)	
end

function HighTechUpView:onClickResearchBtn(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local queueinfo = QueueController:call("getQueueInfoByQid", qid)

	-- 如果正在研究别的科技
	if qid < QID_MAX then
		local function cdOther()
			local qqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
			local qqueueinfo = QueueController:call("getQueueInfoByQid", qqid)
			if qqid < QID_MAX and qqueueinfo then
				local ttmpTime = qqueueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
				local gold = CCCommonUtilsForLua:call("getGoldByTime", ttmpTime)
				if gold <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
					QueueController:call("startCCDQueue", qqid, "", false, 1, "", 1)
				else
					YesNoDialog:call("gotoPayTips")
				end
			end
		end
		local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		-- 146508=您一次只能研习一种秘术，花费一定的金币可以使正在研习的秘术立即完成研习！
		-- 104903=加速
		YesNoDialog:call("showTime", getLang("146508"), cc.CallFunc:create(cdOther), tmpTime, getLang("104903"), false)
		return
	end

	-- 如果资源不足
	local resgold = data:getCDResourceGold()
	if resgold > 0 then
		local function buyResAndResearch(  )
			if isUseMultySpeedOpen(2, self.m_researchTime) then 
			    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create("2", tostring(self.m_researchTime))
				PopupViewController:addPopupView(view)
				return 
			end
			HighTechController.getInstance():startResearchHightechByGold(self.scienceId)
			self.m_researchBtn:setEnabled(false)
		end
		-- 102197=资源不足
		YesNoDialog:call("showButtonAndGold", getLang("102197"), cc.CallFunc:create(buyResAndResearch), getLang("102326"), resgold)
		return
	end
	if isUseMultySpeedOpen(2, self.m_researchTime) then 
	    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create("2", tostring(self.m_researchTime))
		PopupViewController:addPopupView(view)
		return 
	end
	HighTechController.getInstance():startResearchHightech(self.scienceId)
end

function HighTechUpView:onClickGoldCDBtn(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	if data:isStudying() == false then
		return
	end

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local queueinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid == QID_MAX then
		return
	end

	local function cdQueueSelf(  )
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
		local queueinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid == QID_MAX then
			return
		end
		local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		if tmpTime < 0 then
			return
		end
		local gold = CCCommonUtilsForLua:call("getGoldByTime", tmpTime)
		if gold <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
			QueueController:call("startCCDQueue", qid, "", false, 1, "", 1)
			self.m_goldCDBtn:setEnabled(false)
		else
			YesNoDialog:call("gotoPayTips")
		end
	end

	local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
	-- 146510=花费少量金币，即可立即完成此秘术的研习！
	YesNoDialog:call("showTime", getLang("146510"), cc.CallFunc:create(cdQueueSelf), tmpTime, getLang("104903"), false)
end

function HighTechUpView:onClickGoodsCDBtn(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid == QID_MAX then
		return
	end

	local buildingkey = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HIGHTECH)
	local buildInfo = FunBuildController:call("getFunbuildForLua", buildingkey)
    if not buildInfo then
        return
    end
    local buildState = buildInfo:getProperty("state")
	if buildState ~= FUN_BUILD_NORMAL then
		YesNoDialog:call("show", getLang("672015"))
		return
	end

	if CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then--【Awen】新加速
		local view = Drequire("game.speedup.UseSpeedUpView").create(ItemSpdMenu.ItemSpdMenu_HighTech, buildingkey, qid)
		PopupViewController:call("addPopupInView", view)
		self:call("closeSelf")
		return
	elseif CCCommonUtilsForLua:call("isFunOpenByKey", "speedup_new") then
		local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_HighTech, buildingkey, qid)
		PopupViewController:call("addPopupInView", view)
		self:call("closeSelf")
		return
	else
		PropSpeedupView:call("show", ItemSpdMenu.ItemSpdMenu_HighTech, buildingkey, qid)
	end
end

function HighTechUpView:onClickCloseBtn(  )
	self:call("closeSelf")
end

return HighTechUpView