-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 升级页面
local ForeignCiviTechUpView = class("ForeignCiviTechUpView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
ForeignCiviTechUpCellType =
{
	GOODS = 1,
	RESOURCE = 2, 
	BUILDING = 3,
	SCIENCE = 4,
	QUEUE = 5, -- 当前是否有正在研究的新科技队列
}
local kuangBgTbl = {
	[0] = {"ForeignCiviTechHolyLand_aidajinengkuang", "ForeignCiviTechHolyLand_technology"},
    [1] = {"ForeignCiviTech_yongyejinengkuang", "ForeignCiviTech_technology"},
    [2] = {"ForeignCiviTech_yongyejinengkuang", "ForeignCiviTech_technology"},
    [3] = {"xinwenming_aidajinengkuang", "aida_technology"},
    [4] = {"ForeignCiviTechHolyLand_aidajinengkuang", "ForeignCiviTechHolyLand_technology"},
}

local progressBgTbl = {
	[0] = {"ForeignCiviTechHolyLand_biaotikuang.png"},
    [1] = {"ForeignCiviTech_technology.png"},
    [2] = {"ForeignCiviTech_technology.png"},
    [3] = {"aida_biaotikuang.png"},
    [4] = {"ForeignCiviTechHolyLand_biaotikuang.png"},
}

function ForeignCiviTechUpView:ctor(scienceId, cityType)
	local ccbi = "ForeignCiviTechUpView.ccbi"
	if cityType == "4" then
		ccbi = "ForeignCiviTechUpView2.ccbi"
	end
    utils.getExtendClass( "Template_ui" ):create(self,ccbi,0,nil,true,
    {'onClickMoreInfo','onClickInstanteResearchBtn','onClickResearchBtn','onClickGoldCDBtn','onClickGoodsCDBtn'})
    self:initView(scienceId, cityType)
    self:registerTouchFuncs()
end

function ForeignCiviTechUpView:initView(scienceId, cityType)
    self.m_scienceId = scienceId
	self.m_cityType = cityType
    local data = ForeignCiviTechController:getScienceDataById(scienceId)
    if table.isNilOrEmpty(data) then
        return
    end
	self:call("setModelLayerOpacity", 90)
    self.m_data = data
    self.conditionData = {}
    self:initTableView()
    self:initStaticTxt()
	self:refreshPage()
    ForeignCiviTechController:getEvent('researchBeganEvent'):add(self.changeCallBack,self)
    ForeignCiviTechController:getEvent('finishSearchEvent'):add(self.refreshView,self)
    ForeignCiviTechController:getEvent('endCDSearchEvent'):add(self.refreshView,self)

    self.m_researchTime = 0
	local timeBarSize = self.ui.m_timeBar:getPreferredSize()
	self.clipNode = CCClipNode:call("create", 426, 23)
	tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0))
    self.ui.m_timeBar:removeFromParent()
    self.clipNode:addChild(self.ui.m_timeBar)
    self.ui.m_timeBarNode:addChild(self.clipNode)
    self.clipNode:setPositionX(self.ui.m_timeBar:getPositionX())
    self.clipNode:setPositionY(self.ui.m_timeBar:getPositionY())
    self.ui.m_timeBar:setPosition(cc.p(0, 0))

	self.ui.m_bigNode:setVisible(true)
	self.ui.m_smallNode:setVisible(false)

    local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("ForeignCiviTech_circleBg2.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(100)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.m_barNode:setRotation(-180)
    self.ui.m_barNode:addChild(bar)
    self.m_bar = bar

    self.ui.m_iconNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", data:getIconName(), CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
    self.ui.m_iconNode:addChild(spr)

	self.ui.m_smallNode:setPositionY(self.ui.m_smallNode:getPositionY() - 150)
	self.m_oriMainPosY = self.ui.m_mainNode:getPositionY()
	
	if cityType then
		self.ui.m_kuangBg:setSpriteFrame(CCLoadSprite:call("getSF", kuangBgTbl[atoi(cityType)][1] .. '.png'))
		self.ui.m_progressBlack:setSpriteFrame(CCLoadSprite:call("getSF", kuangBgTbl[atoi(cityType)][2] .. '.png'))
		self.ui.m_progressBlack:setContentSize(cc.size(580,110))
	end
	
end

function ForeignCiviTechUpView:initStaticTxt()
	local civiType = atoi(self.m_data:getCiviType())
	local color ={
		[0] = cc.c3b(236,220,170),
		[1] = cc.c3b(179,207,254),
		[2] = cc.c3b(179,207,254),
		[3] = cc.c3b(236,220,170),
		[4] = cc.c3b(236,220,170),
	}
	local next_color = {
		[0] = cc.c3b(132,233,170),
		[1] = cc.c3b(132,233,170),
		[2] = cc.c3b(132,233,170),
		[3] = cc.c3b(236,220,170),
		[4] = cc.c3b(132,233,170),
	}
    local staticTextArr = {
        {self.ui.m_maxLabel, getLang('52247194')},
        {self.ui.m_instanteLabel, getLang('146507')},
        {self.ui.m_researchLabel, getLang('146506')},
        {self.ui.m_titleLabel, getLang(self.m_data:getName())},
        {self.ui.m_desCriptionLabel, getLang(self.m_data:getDesCription())},
        {self.ui.m_levelDes, getLang('169605')},
        {self.ui.m_powerDes, getLang('173333')},
		{self.ui.m_paraDes, getLang('560009')},
        {self.ui.m_goldCDLabel, getLang('104903')},
        {self.ui.m_goodsResearchLabel, getLang('104903')},
        {self.ui.m_conditionLabel, getLang('102130')},
		{self.ui.m_curPowerLabel,""},
		{self.ui.m_curLevelLabel,""},
		{self.ui.m_curLevelParaLabel,""}
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
		v[1]:setColor(color[civiType])
	end

	local staticTextArr = {
		{self.ui.m_nextLevelLabel,""},
		{self.ui.m_nextPowerLabel,""},
		{self.ui.m_nextLevelParaLabel,""}
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
		v[1]:setColor(next_color[civiType])
	end
end

function ForeignCiviTechUpView:refreshPage()
    local nodeBgTbl = {
		[0] = {
			{self.ui.m_buildBG, "ForeignCiviTechHolyLand_pop_BG.png"},
			{self.ui.m_buildBG2, "ForeignCiviTechHolyLand_pop_BG.png"},
			{self.ui.m_topBg, "ForeignCiviTechHolyLand_zhubiaotikuang.png"},
		},
		[1] = {
			{self.ui.m_buildBG, "ForeignCiviTech_upBG.png"},
			{self.ui.m_buildBG2, "ForeignCiviTech_upBG.png"},
			{self.ui.m_topBg, "ForeignCiviTech_tittleBg2.png"},
		},
		[2] = {
			{self.ui.m_buildBG, "ForeignCiviTech_ytlds_BG2.png"},
			{self.ui.m_buildBG2, "ForeignCiviTech_ytlds_BG2.png"},
			{self.ui.m_topBg, "ForeignCiviTech_ytlds_zhubiaotikuang.png"},
		},
		[3] = {
			{self.ui.m_buildBG, "aida_BG.png"},
			{self.ui.m_buildBG2, "aida_BG.png"},
			{self.ui.m_topBg, "aida_zhubiaotikuang.png"},
		},
		[4] = {
			{self.ui.m_buildBG, "ForeignCiviTechHolyLand_pop_BG.png"},
			{self.ui.m_buildBG2, "ForeignCiviTechHolyLand_pop_BG.png"},
			{self.ui.m_topBg, "ForeignCiviTechHolyLand_zhubiaotikuang.png"},
		},
	}
    local civiType = atoi(self.m_data:getCiviType())
    local defalutValue = nodeBgTbl[1]
    local curTypeData = nodeBgTbl[civiType]
    if curTypeData then
        for k,v in ipairs(curTypeData) do
            utils.resetSpriteFrame(v[1], v[2], defalutValue[k][2] )
        end
    end
    
    self.ui.m_buildBG:setPreferredSize(cc.size(580, 830))
	self.ui.m_buildBG2:setPreferredSize(cc.size(580, 500))

	local btnSprTbl = 
	{		
		[0] = {
			{self.ui.m_moreInfoBtn, "ForeignCiviTechHolyLand_hint_button.png"},
		},
		[1] = {
			{self.ui.m_moreInfoBtn, "ForeignCiviTech_moreInfo.png"},
		},
		[2] = {
			{self.ui.m_moreInfoBtn, "ForeignCiviTechAtlantis_icon.png"},
		},
		[3] = {
			{self.ui.m_moreInfoBtn, "aidaxiangqing_icon.png"},
		},
		[4] = {
			{self.ui.m_moreInfoBtn, "ForeignCiviTechHolyLand_hint_button.png"},
		},
	}
    local defalutBtnValue = nodeBgTbl[1]
    local curTypeBtnData = btnSprTbl[civiType]
    if curTypeBtnData then
        for k,v in ipairs(curTypeBtnData) do
			CCCommonUtilsForLua:call("setButtonSprite", v[1], v[2])
        end
    end

    self.ui.m_topBg:setPreferredSize(cc.size(571, 53))
	self.ui.m_conditionBg:setSpriteFrame(CCLoadSprite:call("loadResource", progressBgTbl[civiType][1]))
	self.ui.m_conditionBg:setPreferredSize(cc.size(580, 38))
end

function ForeignCiviTechUpView:onEnter(  )
	local function onGetMultySpeedCB( ref )
		self:sendCommandCB(ref)
	end
	local handler6 = self:registerHandler(onGetMultySpeedCB)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler6, "useMultySpeed_ForeignCiviTech")
	self:refreshView()
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))
    registerScriptObserver(self, self.refreshView, MSG_TOOL_CHANGE)
end

function ForeignCiviTechUpView:onExit(  )
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "useMultySpeed_ForeignCiviTech")
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function ForeignCiviTechUpView:onCleanup()
    ForeignCiviTechController:getEvent('researchBeganEvent'):remove(self.changeCallBack,self)
    ForeignCiviTechController:getEvent('finishSearchEvent'):remove(self.refreshView,self)
    ForeignCiviTechController:getEvent('endCDSearchEvent'):remove(self.refreshView,self)
end

function ForeignCiviTechUpView:onEnterFrame()
	self:refreshSmallButtonAndProBar()
end

function ForeignCiviTechUpView:changeCallBack()
	self.showPowerAni = true
	self:refreshView()
end

function ForeignCiviTechUpView:refreshView()
    if table.isNilOrEmpty(self.m_data) then
        return
    end
	self:refreshTop()
	self:refreshBigSmallNode()
	self:refreshSmallButtonAndProBar()
	self:refreshUpConditionData()
	self:refreshTableView()
	self:refreshCostTime()
	self:refreshBigButton()
	self.showPowerAni = false
end

function ForeignCiviTechUpView:refreshTableView(  )
    local cellData = {}
    for _,v in ipairs(self.conditionData) do
        local tmpData = {
            conditionData = v,
            scienceId = self.m_scienceId,
			cityType = self.m_cityType,
            parIns = self,
        }
        table.insert(cellData, tmpData)
    end
    self:setTableViewDataSource("m_contentTable", cellData)
end

function ForeignCiviTechUpView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.ForeignCiviTech.ForeignCiviTechUpCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "ForeignCiviTechUpCell")
end

function ForeignCiviTechUpView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function ForeignCiviTechUpView:onTouchBegan(x, y)
	self.startTouchPt = cc.p(x, y)
	if self.ui.m_bigNode:isVisible() then
		if isTouchInside(self.ui.m_bigTouchNode, x, y) == false then
			return true
		end
	elseif self.ui.m_smallNode:isVisible() then
		if isTouchInside(self.ui.m_smallTouchNode, x, y) == false then
			return true
		end
	end
	return false
end

function ForeignCiviTechUpView:onTouchMoved(x, y)
end

function ForeignCiviTechUpView:onTouchEnded(x, y)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	self:closeSelf()
end

function ForeignCiviTechUpView:refreshSmallButtonAndProBar(  )
	local data = self.m_data
	if table.isNilOrEmpty(data) then
		return
	end
	self.ui.m_smallBtnNode:setVisible(false)
	self.ui.m_cutDownNode:setVisible(false)
	self.ui.m_maxLabel:setVisible(false)
	if data:isStudying() == false then
		if data:isHighestLv() then
			self.ui.m_maxLabel:setVisible(true)
		end
		return
	end
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid == QID_MAX or qinfo == nil then
		return
	end
	self.ui.m_smallBtnNode:setVisible(true)
	self.ui.m_cutDownNode:setVisible(true)
	local now = GlobalData:call("getWorldTime")
	local left = data.finishTime - now
	left = math.max(0, left)
	self.ui.m_smallTimeLabel:setString(format_time(left))
	local totalTime = qinfo:getProperty("totalTime")
	local pro = left * 1.0 / totalTime
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	pro = 1 - pro
	local width = 426 * pro
	self.clipNode:setContentSize(cc.size(width, 23))
	local gold = CCCommonUtilsForLua:call("getGoldByTime", left)
	self.ui.m_goldCDCntLabel:setString(CC_CMDITOA(gold))
end

function ForeignCiviTechUpView:sendCommandCB( ref )
	local tbl = dictToLuaTable(ref)
	if nil ~= tbl and tbl.multySpeedType then
		if tonumber(tbl.multySpeedType) == 1 then
            local tempGoodsStr = "";
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end
			ForeignCiviTechController:startResearchForeignCiviImmediate(self.m_scienceId, tonumber(tbl.multySpeedType), tempGoodsStr)
		else
			ForeignCiviTechController:startResearchForeignCiviByGold(self.m_scienceId)
		end
	end
end

function ForeignCiviTechUpView:refreshBigSmallNode(  )
	local data = ForeignCiviTechController:getScienceDataById(self.m_scienceId)
	if nil == data then
		return
	end
	local civiType = self.m_data:getCiviType()
	local curNodeStatus = 0
	if data:isStudying() or data:isHighestLv() then
		self.ui.m_bigNode:setVisible(false)
		self.ui.m_smallNode:setVisible(true)
		self.ui.m_mainNode:setPositionY(self.m_oriMainPosY - 150)
		curNodeStatus = 1
		if civiType == "4" then
			self.ui.m_nodeUp:setPositionY(-5)
		end
	else
		self.ui.m_bigNode:setVisible(true)
		self.ui.m_smallNode:setVisible(false)
		self.ui.m_mainNode:setPositionY(0)
		self.ui.m_mainNode:setPositionY(self.m_oriMainPosY)
		curNodeStatus = 2
		if civiType == "4" then
			self.ui.m_nodeUp:setPositionY(0)
		end
	end
	if self.m_curNodeStatus and self.m_curNodeStatus ~= curNodeStatus then
		--smallNode and bigNode changed
		self:closeSelf()
		ForeignCiviTechController:openUpView(self.m_scienceId,self.m_cityType)
	end
	self.m_curNodeStatus = curNodeStatus
end

function ForeignCiviTechUpView:refreshTop(  )
	local data = ForeignCiviTechController:getScienceDataById(self.m_scienceId)
	if nil == data then
		return
	end

	self.ui.m_curLevelLabel:setVisible(false)
	self.ui.m_levelSpr:setVisible(false)
	self.ui.m_powerSpr:setVisible(false)
	self.ui.m_curLevelParaLabel:setString("")
	self.ui.m_nextLevelParaLabel:setString("")
	self.ui.m_nextPowerLabel:setString('')
	self.ui.m_nextLevelLabel:setString('')
	self.ui.m_paraSpr:setVisible(false)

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

	local power1 = 0
	if level1 >= 0 then
		self.ui.m_curLevelLabel:setVisible(true)
		self.ui.m_curLevelLabel:setString(level1)
		self.ui.m_curLevelParaLabel:setString(data:getBuffParaStrByLevel(level1))
		power1 = ForeignCiviTechController:getSciencePower(self.m_scienceId, level1)
		self.ui.m_curPowerLabel:setString(CC_CMDITOA(power1))--data:getCurPowerBuff())
	end
	if level2 >= 0 then
		self.ui.m_levelSpr:setVisible(true)
		self.ui.m_powerSpr:setVisible(true)		
		self.ui.m_paraSpr:setVisible(true)
		self.ui.m_nextLevelLabel:setString(level2)
		self.ui.m_nextLevelParaLabel:setString(data:getBuffParaStrByLevel(level2))
		local power = ForeignCiviTechController:getSciencePower(self.m_scienceId, level2)
		self.ui.m_nextPowerLabel:setString(CC_CMDITOA(power))--data:getNextPowerBuff())
	end

	local max = data:getMaxLv()
	local pro = showLevel / max
	local percent = pro * 100
	percent = math.floor(percent + 0.5)
	local levelStr = table.concat({data:getCurLevel(),'/',data:getMaxLv()})
	self.ui.m_levelLabel:setString(levelStr)

	self.m_bar:setPercentage(pro * 100)
	self.ui.m_barSpr:setScaleX(pro)

	if PowerCtrl:isOpenUpgradeFlyPower() then
        if self.showPowerAni == true then
            local subPower = power1 - self.curPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
        end
        self.curPower = power1
	end
end

function ForeignCiviTechUpView:refreshCostTime(  )
	-- 科技研究时间 要考虑作用
	local data = self.m_data
	if table.isNilOrEmpty(data) then
		return
	end
	local researchTime = data:getResearchTime()
	self.m_researchTime = researchTime
	local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 5633)
	local cityType = self.m_cityType
	if  fix > 0 and tonumber(cityType) == 1 then
		local checkValue = math.floor(researchTime/(1+fix/100))
		researchTime = checkValue
		self.m_researchTime = checkValue
	end
	self.ui.m_bigTimeLabel:setString(format_time(researchTime))
end

function ForeignCiviTechUpView:refreshBigButton(  )
	local data = self.m_data
	if table.isNilOrEmpty(data) then
		return
	end
	-- 立即研究的金币数量 ＝ 时间换算成的金币数量 ＋ 却少的资源的数量
	local gold = data:getInstanteGold()
	self.ui.m_goldLabel:setString(CC_CMDITOA(gold))
	if self.ui.node_onePrice then
		self.ui.node_onePrice:setVisible(true);
	    self.ui.node_twoPrice:setVisible(false);
	    if(CCCommonUtilsForLua:isFunOpenByKey("gold_less")) then
	        local origonPrice = data:getOriginGold();
	        if (origonPrice > 0 and origonPrice > gold)then
	            self.ui.txt_twoPriceOrigon:setString(CC_ITOA(origonPrice));
	            if self.ui.txt_twoPriceLine:getContentSize().width > 0 then
	            	self.ui.txt_twoPriceLine:setScaleX(self.ui.txt_twoPriceOrigon:getContentSize().width / self.ui.txt_twoPriceLine:getContentSize().width);
	            end
	            self.ui.txt_twoPriceNow:setString(CC_ITOA(gold));
	            self.ui.node_onePrice:setVisible(false);
	            self.ui.node_twoPrice:setVisible(true);
	        end
	    end
	end
    
	if data:isScienceConditionOK() == false or data:isBuildingConditionOK() == false or data:isGoodsConditionOK() == false then
		self.ui.m_instanteResearchBtn:setEnabled(false)
		self.ui.m_researchBtn:setEnabled(false)
	else
		self.ui.m_instanteResearchBtn:setEnabled(true)
		self.ui.m_researchBtn:setEnabled(true)
	end
end

function ForeignCiviTechUpView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function ForeignCiviTechUpView:onClickMoreInfo(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire("game.ForeignCiviTech.ForeignCiviTechMoreInfo"):create(self.m_scienceId)
    PopupViewController:addPopupView(view)
end

function ForeignCiviTechUpView:refreshUpConditionData(  )
	self.conditionData = {}
	local data = self.m_data
	if data:isStudying() or data:isHighestLv() then
		return
	end

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid < QID_MAX then
		local qdata = {}
		qdata.type = ForeignCiviTechUpCellType.QUEUE
		qdata.qid = qid
		self.conditionData[#self.conditionData + 1] = qdata
	end

	local buildingCondition,starCond = data:getUpBuildingCondition()
	for k,v in pairs(buildingCondition) do
		local tdata = {}
		tdata.type = ForeignCiviTechUpCellType.BUILDING
		tdata.buildingType = k
		tdata.buildingLevel = v
		tdata.buildingStarpro = starCond[k] or 0
		self.conditionData[#self.conditionData + 1] = tdata
	end

	local scienceCondition = data:getUpScienceCondition()
	for k,v in pairs(scienceCondition) do
		local tdata = {}
		tdata.type = ForeignCiviTechUpCellType.SCIENCE
		tdata.scienceId = k
		tdata.level = v
		self.conditionData[#self.conditionData + 1] = tdata
	end

	local goodsCondition = data:getUpGoodsCondition()
	for k,v in pairs(goodsCondition) do
		local tdata = {}
		tdata.type = ForeignCiviTechUpCellType.GOODS
		tdata.goodsId = k
		tdata.goodsCnt = v
		self.conditionData[#self.conditionData + 1] = tdata
	end

	local resourceCondition = data:getUpResourceCondition()
	for k,v in pairs(resourceCondition) do
		local tdata = {}
		tdata.type = ForeignCiviTechUpCellType.RESOURCE
		tdata.resourceType = k
		tdata.resourceCnt = v
        tdata.resourceCntWithoutLuckyDay = v
		self.conditionData[#self.conditionData + 1] = tdata
	end
end

function ForeignCiviTechUpView:onClickInstanteResearchBtn(  )
	-- 科技研究时间 要考虑作用
    local data = self.m_data
	if table.isNilOrEmpty(data) then
		return
	end
	local gold = data:getInstanteGold()
	local playerInfo = GlobalData:call("getPlayerInfo")
	local curGold = playerInfo:getProperty("gold")
	if gold > curGold then
		YesNoDialog:call("gotoPayTips")
		self:closeSelf()
		return
	end
	local fun = function(  )
		local bst = ForeignCiviTechController:startResearchForeignCiviImmediate(self.m_scienceId, 0)
		if bst then
			self.ui.m_instanteResearchBtn:setEnabled(false)
		end
	end
	-- 52247193=领主大人，只需花费一定金币就可以立即完成研究！
	YesNoDialog:call("showButtonAndGold", getLang("52247193"), cc.CallFunc:create(fun), getLang("102326"), gold)	
end

function ForeignCiviTechUpView:onClickResearchBtn(  )
	local data = self.m_data

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
	local queueinfo = QueueController:call("getQueueInfoByQid", qid)

	-- 如果正在研究别的科技
	if qid < QID_MAX then
		local function cdOther()
			local qqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
			local qqueueinfo = QueueController:call("getQueueInfoByQid", qqid)
			if qqid < QID_MAX and qqueueinfo then
				local ttmpTime = qqueueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
				local gold = CCCommonUtilsForLua:call("getGoldByTime", ttmpTime)
				if gold <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
					QueueController:call("startCCDQueue", qqid, "", false, 1, "", 1)
				else
					YesNoDialog:call("gotoPayTips")
					self:closeSelf()
				end
			end
		end
		local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
		-- 52247195=领主大人，当前没有可使用的队列！花费一定金币即可加速正在研究的队列！
		-- 104903=加速
		YesNoDialog:call("showTime", getLang("52247195"), cc.CallFunc:create(cdOther), tmpTime, getLang("104903"), false)
		return
	end

	-- 如果资源不足
	local resgold = data:getCDResourceGold(self.m_cityType)

	if resgold > 0 then
		local function buyResAndResearch(  )
			if isUseMultySpeedOpen(14, self.m_researchTime) then 
				LogController:sendBiEvent("ForeignCiviTechUpView", {researchTime = self.m_researchTime,scienceId = self.m_scienceId})
			    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create("14", tostring(self.m_researchTime))
				PopupViewController:addPopupView(view)
				return 
			end
			ForeignCiviTechController:startResearchForeignCiviByGold(self.m_scienceId)
			self.ui.m_researchBtn:setEnabled(false)
		end
		-- 102197=资源不足
		YesNoDialog:call("showButtonAndGold", getLang("102197"), cc.CallFunc:create(buyResAndResearch), getLang("102326"), resgold)
		return
	end
	if isUseMultySpeedOpen(14, self.m_researchTime) then 
		LogController:sendBiEvent("ForeignCiviTechUpView", {researchTime = self.m_researchTime,scienceId = self.m_scienceId})
	    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create("14", tostring(self.m_researchTime))
		PopupViewController:addPopupView(view)
		return 
	end
	ForeignCiviTechController:startResearchForeignCivi(self.m_scienceId)
end

function ForeignCiviTechUpView:onClickGoldCDBtn(  )
	local data = self.m_data
	if nil == data then
		return
	end

	if data:isStudying() == false then
		return
	end

	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
	local queueinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid == QID_MAX then
		return
	end

	local function cdQueueSelf(  )
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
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
			self.ui.m_goldCDBtn:setEnabled(false)
		else
			YesNoDialog:call("gotoPayTips")
			self:closeSelf()
		end
	end

	local tmpTime = queueinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
	-- 52247193=领主大人，只需花费一定金币就可以立即完成研究！
	YesNoDialog:call("showTime", getLang("52247193"), cc.CallFunc:create(cdQueueSelf), tmpTime, getLang("104903"), false)
end

function ForeignCiviTechUpView:onClickGoodsCDBtn(  )
	local data = self.m_data
	if nil == data then
		return
	end
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FOREIGN_CIVI_TECH)
	local qinfo = QueueController:call("getQueueInfoByQid", qid)
	if qid == QID_MAX then
		return
	end

	local buildingkey = SPE_BUILD_PRESTIGE
	if CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then
		local view = Drequire("game.speedup.UseSpeedUpView").create(ItemSpdMenu.ItemSpdMenu_ForeignCiviTech, buildingkey, qid)
		PopupViewController:call("addPopupInView", view)
		self:call("closeSelf")
		return
	elseif CCCommonUtilsForLua:call("isFunOpenByKey", "speedup_new") then
		local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_ForeignCiviTech, buildingkey, qid)
		PopupViewController:call("addPopupInView", view)
		self:call("closeSelf")
		return
	else
		PropSpeedupView:call("show", ItemSpdMenu.ItemSpdMenu_ForeignCiviTech, buildingkey, qid)
	end
end

return ForeignCiviTechUpView