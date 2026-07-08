local NationalWarHospitalView = class("NationalWarHospitalView", function ()
	return PopupBaseView:call("create")
	end)

local NationalWarHospitalCell = class("NationalWarHospitalCell", function ()
	return cc.TableViewCell:create()
	end)


function NationalWarHospitalView:create ()
	local view = NationalWarHospitalView.new()
    Drequire("game.NationalWar.NationalWarHospitalView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
  	return nil
end

local ProductionResCellForLua = Drequire("game.productionSoldier.ProductionResCellForLua")
local allTreatList = {cantreatNum = 0, treatList = {}} 

function NationalWarHospitalView:ctor ()
	self.ctl = require("game.NationalWar.NationalWarHospitalController").getInstance()
	self.resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	self.m_isResEnough = true
	self.m_isGoodsEnough = true
	self.m_tableView = nil
	self.m_selectAllOrNone = true
	self.treatList = self.ctl:retrieveTreatList()
	self.m_needGold = 0
end

function NationalWarHospitalView:initView ()
	if FunOpenController:isUnlock("fun_healingWell", true) == false then
		return false
	end
	CCLoadSprite:call('doResourceByCommonIndex', 204, true)
	-- 请求数据
    self.ctl:requestData(1)
    self.ui.m_healthLabel:setString(_lang('102147'))
    self.ui.m_healInstantBtnText:setString(_lang('102146'))
    setMaxScaleXByWidth(self.ui.m_healInstantBtnText, 240) -- 防爆框
    self.ui.m_selectLabel:setString(_lang('9200931'))
    self.ui.m_goldText:setString('0')
    self.ui.m_noJnjureTxt:setString(_lang('102284'))
    self.ui.m_noJnjureTxt:setVisible(self:numberOfCellsInTableView()<=0)

	local function numberOfGridsInCell (tab)
		return 1
	end
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = numberOfGridsInCell
    delegate.gridSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
   
    local list_size = self.ui.m_listContainer:getContentSize()
	self.m_tableView = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
	self.m_tableView:setSwallowsTouches(true)
	self.ui.m_listContainer:addChild(self.m_tableView)
	self.m_tableView:setPosition(cc.p(0, 0))
	self.m_tableView:setAnchorPoint(cc.p(0,0))
	self.m_tableView:reloadData()

	local tlayer = cc.Layer:create()
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		else
			self:onTouchEnded(x, y)
		end
	end
	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

	return true
end

function NationalWarHospitalView:onEnter ()
	self:setTitleName(_lang("9200927"))
	self:addResCell()
	self:refreshCost()

	self:update(0)
	self.scheduleEntry = self:getScheduler():scheduleScriptFunc(function ()
        self:update()
	end, 1.0, false)
	
	-- 刷新界面
	local function updateUI (ref)
		self.treatList = self.ctl:retrieveTreatList()
    	self:refreshTreatUI()
    	self.m_tableView:reloadData()
    end
    local handler1 = self:registerHandler(updateUI)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'NationalWarHospitalView_updateUi')
	
	--  拖动cell刷新
    local function cellNumChangeHandler (ref)
    	self:onCellNumChange(ref)
    end
    local handler2 = self:registerHandler(cellNumChangeHandler)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "NationalWarHospitalCell_refreshNum")

	-- 解雇
	local function onFireArmy(dict)
		self:onFireArmyCallback(dict)
	end
	local handler3 = self:registerHandler(onFireArmy)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "NationalWarHospitalTreatFire")
end

function NationalWarHospitalView:onFireArmyCallback(dict)
	local ret = dictToLuaTable(dict)
	self.ctl:fireTreatCmd(ret.id, ret.num)
end

function NationalWarHospitalView:onExit ()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarHospitalView_updateUi")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarHospitalCell_refreshNum")
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'NationalWarHospitalTreatFire')
	self:getScheduler():unscheduleScriptEntry(self.scheduleEntry)
end

-- 定时器
function NationalWarHospitalView:update(dt)
	self:refreshCd()
end

-- 治疗中时间和进度条刷新
function NationalWarHospitalView:refreshCd ()
	if self.cureQueueInfo then
		local timeLeft = self.cureQueueInfo:getProperty('finishTime') - getWorldTime()
		local totalTime = self.cureQueueInfo:getProperty('totalTime')
		self.ui.m_goldText:setString(CCCommonUtilsForLua:call('getGoldByTime', timeLeft))
		self.ui.m_tipTxt:setString(CCCommonUtilsForLua:call("timeLeftToCountDown", timeLeft))
		self.ui.m_speedText:setString(CCCommonUtilsForLua:call("timeLeftToCountDown", timeLeft))
		self.ui.m_timeProSprite:setScaleX(1 - timeLeft/totalTime)
	end
end

-- 拖动士兵更新数据
function NationalWarHospitalView:onCellNumChange (ref)
	local armyId = ref:valueForKey("armyId"):getCString()
	local num = tonumber(ref:valueForKey("num"):getCString())
	-- MyPrint('NationalWarHospitalView:onCellNumChange', armyId, num)
    for k,treat in pairs(self.treatList) do
    	if treat.armyId == armyId then
	        treat.prepareToTreat = num
			-- MyPrint('treat.prepareToTreat = num', armyId, num)
	        break
	    end
    end
    allTreatList.treatList = self.treatList
    
    if not self.cureQueueInfo then -- 没有治疗队列的时候刷新
	   self:refreshCost()
    end
end

-- 获取当前治疗士兵数
function NationalWarHospitalView:getTotalHealNum()
	return self.ctl.healNum
end

-- 刷新界面
function NationalWarHospitalView:refreshTreatUI ()
	self.ui.m_troopText:setString(getLang("9200928") .. ":" .. tostring(self.ctl.deadNum) .. "/" .. tostring(self.ctl.capacity))
	self.ui.m_lblCurCure:setString(getLang("9200929") .. ":" .. tostring(0) .. "/" .. tostring(self.ctl.cureMax - self.ctl.haveCure))
	allTreatList.cantreatNum = math.max(0, self.ctl.cureMax - self.ctl.haveCure)
	allTreatList.treatList = self.treatList
	self.ui.m_lblDiscountDes:setString(getLang("9200930") .. ":")
	if self.ctl.disCount < 100 and self.ctl.disCount > 0 then
		self.ui.m_lblOldDiscount:setString("100%")
		self.ui.m_lblNewDiscount:setString(tostring(self.ctl.disCount) .. "%")
		self.ui.m_luckySprite:setVisible(true)
	else
		self.ui.m_lblOldDiscount:setString("100%")
		self.ui.m_lblNewDiscount:setString("")
		self.ui.m_luckySprite:setVisible(false)
	end
	self.cureQueueInfo = self.ctl:getCureQueueInfo()
	local hasQueue = self.cureQueueInfo and true or false
	self.ui.m_selectBtnNode:setVisible(not hasQueue)
	self.ui.m_healthBtnNode:setVisible(not hasQueue)
	self.ui.m_speedBtnNode:setVisible(hasQueue)
	self.ui.m_nodeRes:setVisible(not hasQueue)
	self.ui.m_proNode:setVisible(hasQueue)
    self.ui.m_noJnjureTxt:setVisible(self:numberOfCellsInTableView()<=0)

	if hasQueue then
		local healNum =  self:getTotalHealNum()
		self.ui.m_armyNumTxt:setString(getLang("102114") .. CC_ITOA_K(healNum)) -- 正在治疗
		self.ui.m_proArmyLabel:setString(getLang("102354")) -- 伤兵治疗中
		-- 加速
		self.ui.m_instantNode:setPositionX(115)
	else
		self.ui.m_instantNode:setPositionX(320)
	end

	self:refreshCd()
	self:refreshCost()
end

-- 添加资源cell
function NationalWarHospitalView:addResCell ()
	
	self.m_resCellMap = {}
	self.m_resTotalMap = {}
	self.m_resNeedMap = {}
	self.m_cellTypeVec = {}
	self.m_cellTypeVec[#self.m_cellTypeVec+1] = WorldResourceType.Wood
	self.m_cellTypeVec[#self.m_cellTypeVec+1] = WorldResourceType.Food
	self.m_cellTypeVec[#self.m_cellTypeVec+1] = WorldResourceType.Iron
	self.m_cellTypeVec[#self.m_cellTypeVec+1] = WorldResourceType.Stone
	self.m_cellTypeVec[#self.m_cellTypeVec+1] = WorldResourceType.FineIron
	
	for k,v in pairs(self.m_cellTypeVec or {}) do
		local cell = ProductionResCellForLua.new():create(self.m_cellTypeVec[k])
		if CCCommonUtilsForLua:isIosAndroidPad() then
			cell:setScale(1 / 2)
		end
		cell:setPositionX((k -3) * 120)
		-- cell:setData(0, 0, 1)
		self.m_resCellMap[self.m_cellTypeVec[k]] = cell
		self.ui.m_nodeRes:addChild(cell) 
	end
end

-- 更新时间、资源消耗
function NationalWarHospitalView:refreshCost ()
	--dump(self.treatList, 'NationalWarHospitalView:refreshCost')
	local totalTime = 0 -- time
	local totalNum = 0
	local totalTreat = 0
	-- resource
	local totalFood = 0
	local totalWood = 0
	local totalIron = 0
	local totalStone = 0
	local totalFineIron = 0
    for k,treat in pairs(self.treatList) do
    	totalNum = totalNum + treat.dead
        local num = treat.prepareToTreat
        local armyId = treat.armyId
        if num > 0 then
            local armyInfo = GlobalData:call("shared"):call("getArmyInfoById", armyId)
            -- local resRate = ArmyController:call('getTreatRateRes1', num, armyId)
            -- MyPrint('resRate', resRate)
            local resRate = 1
            local timeEffect = ArmyController:call('getTreatTimeEffect1', armyId, false)
            MyPrint('timeEffect', timeEffect)
            local time = ArmyController:call('getTreatTimeValue', armyId, num, timeEffect)
            MyPrint('totalTime', totalTime)
            totalTime = totalTime + time
            local healRes = armyInfo:getProperty('healRes')
			local tmpFood = ArmyController:call('getTrainFood1', num, armyInfo:getProperty('food')) * (healRes * 0.01 * resRate)
			-- MyPrint('tmpFood', tmpFood)
			local tmpWood = ArmyController:call('getTrainWood1', num, armyInfo:getProperty('wood')) * (healRes * 0.01 * resRate)
			-- MyPrint('tmpWood', tmpWood)
			local tmpIron = ArmyController:call('getTrainIron1', num, armyInfo:getProperty('iron')) * (healRes * 0.01 * resRate)
			-- MyPrint('tmpIron', tmpIron)
			local tmpStone = ArmyController:call('getTrainStone1', num, armyInfo:getProperty('stone')) * (healRes * 0.01 * resRate)
			-- MyPrint('tmpStone', tmpStone)
			local tmpFineIron = ArmyController:call('getTrainFineIron1', num, armyInfo:getProperty('fine_iron')) * (healRes * 0.01 * resRate)
			-- MyPrint('tmpFineIron', tmpFineIron)
		
			totalFood = totalFood + tmpFood
			totalWood = totalWood + tmpWood
			totalIron = totalIron + tmpIron
			totalStone = totalStone + tmpStone
			totalFineIron = totalFineIron + tmpFineIron
            totalTreat = totalTreat + num
        end
	end
	
	self.m_resNeedMap[WorldResourceType.Wood] = totalWood
	self.m_resNeedMap[WorldResourceType.Food] = totalFood
	self.m_resNeedMap[WorldResourceType.Iron] = totalIron
	self.m_resNeedMap[WorldResourceType.Stone] = totalStone
	self.m_resNeedMap[WorldResourceType.FineIron] = totalFineIron

	self.m_isResEnough = true
	self.m_isGoodsEnough = true
	for k,v in pairs(self.m_cellTypeVec or {}) do
		local cell = self.m_resCellMap[self.m_cellTypeVec[k]]
		local need = self.m_resNeedMap[self.m_cellTypeVec[k]]
		local resTotal = 0
		local isRes = true
		if self.m_cellTypeVec[k]==WorldResourceType.Wood then
			resTotal = self.resourceInfo:call("totalWood")
		elseif self.m_cellTypeVec[k]==WorldResourceType.Stone then
			resTotal = self.resourceInfo:call("totalStone")
		elseif self.m_cellTypeVec[k]==WorldResourceType.Iron then
			resTotal = self.resourceInfo:call("totalIron")
		elseif self.m_cellTypeVec[k]==WorldResourceType.Food then
			resTotal = self.resourceInfo:call("totalFood")
		else
			isRes = false
			resTotal = ToolController:call("getToolInfoByIdForLua", self.m_cellTypeVec[k]):call("getCNT")
		end

		if cell then
			cell:setData(need, resTotal, (100 - self.ctl.disCount) / 100, true)
		end	 
		if need * self.ctl.disCount / 100 > resTotal then
			if isRes then 
				self.m_isResEnough = false
			else
				self.m_isGoodsEnough = false
			end
			
		end
	end

    totalTime = math.ceil(totalTime * self.ctl.disCount / 100)

	self.ui.m_troopText:setString(_lang_2('102144', tostring(totalNum - totalTreat), tostring(self.ctl.capacity)))
	self.ui.m_lblCurCure:setString(getLang("9200929") .. ":" .. tostring(totalTreat) .. "/" .. tostring(self.ctl.cureMax - self.ctl.haveCure))
	self.ui.m_timeText:setString(CCCommonUtilsForLua:call("timeLeftToCountDown", totalTime))
	local buyInfo = self:getResBuyInfo()
	self.m_needGold = CCCommonUtilsForLua:call('getGoldByTime', totalTime) + buyInfo.useGold -- 与秒建筑规则相同
	self.ui.m_goldText:setString(self.m_needGold)

	if not self.cureQueueInfo then
		self.ui.m_instantBtn:setEnabled(totalTreat > 0);
		self.ui.m_healthBtn:setEnabled(totalTreat > 0);
	else
		local healNum = self:getTotalHealNum()
		self.ui.m_instantBtn:setEnabled(true);
		self.ui.m_healthBtn:setEnabled(true);
                
		-- self.ui.m_instantBtn:setEnabled(healNum > 0);
		-- self.ui.m_healthBtn:setEnabled(healNum > 0);
	end
end

-- touch
function NationalWarHospitalView:onTouchBegan (x, y)
	-- return true
end

function NationalWarHospitalView:onTouchEnded (x, y)
	MyPrint("NationalWarHospitalView:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
end

--tabview  callback {
function NationalWarHospitalView:cellSizeForTable (view, idx)
	if idx == nil then
		return 0, 0
	end
	return 640, 150
end

function NationalWarHospitalView:tableCellAtIndex (view, idx)
	MyPrint("NationalWarHospitalView:tableCellAtIndex", idx)
	idx = idx + 1
	if idx > #self.treatList then
		MyPrint("XYLUA: LenError",idx, #self.treatList)
	 	return nil
	end
	
	local cell = view:dequeueGrid()
	if cell ~= nil then
		cell:setData(self.treatList[idx])
	 else
	 	cell = NationalWarHospitalCell.create(self.treatList[idx])
	 end

	return cell
end

function NationalWarHospitalView:numberOfCellsInTableView (view)
	if not self.treatList then
		return 0
	end
	return #self.treatList
end

-- 一键选择
function NationalWarHospitalView:onSelectClick ()
	local limitNum = allTreatList.cantreatNum
	for k,v in pairs(self.treatList) do
		-- if self.m_selectAllOrNone then
			v.prepareToTreat = math.min(v.dead, limitNum)
			limitNum = math.max(limitNum - v.prepareToTreat, 0)
		-- else
		-- 	v.prepareToTreat = 0
		-- end
	end
	allTreatList.treatList = self.treatList
	self.m_selectAllOrNone = not self.m_selectAllOrNone

	CCSafeNotificationCenter:postNotification('NationalWarHospitalView:onSelectAll')
end

-- 立即治疗
function NationalWarHospitalView:onInstantClick ()
	if self.cureQueueInfo then
		local timeLeft = self.cureQueueInfo:getProperty('finishTime') - getWorldTime()
		local gold = CCCommonUtilsForLua:call('getGoldByTime', timeLeft)
		local function confirm()
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			if playerInfo:getProperty("gold") < gold then
                YesNoDialog:call('gotoPayTips')
                return
            end
            local scene = ImperialScene:call("getInstance")
		    if scene ~= nil then 
		        scene:call("setNeedRefreshHealIconTips", 0);
		    end
	    QueueController:call("startCCDQueue", self.cureQueueInfo:getProperty('qid'), "", false, gold, "", 1)
	    self:call("closeSelf")
		end
		YesNoDialog:call("showButtonAndGold", getLang("102283"), cc.CallFunc:create(confirm), getLang("101274"), gold)
	elseif self.m_needGold > 0 then
		local total = 0
		for k,v in pairs(self.treatList) do
			total = total + v.prepareToTreat
		end
		if 0 == total then
			return
		end
		local function confirm()
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			if playerInfo:getProperty("gold") < self.m_needGold then
	            YesNoDialog:call('gotoPayTips')
                return
            end
            local scene = ImperialScene:call("getInstance")
		    if scene ~= nil then 
		        scene:call("setNeedRefreshHealIconTips", 0);
		    end
			self.ctl:cureDirectly(1, 0, "", self.treatList)
		end
		YesNoDialog:call("showButtonAndGold", _lang_1("4249164", getLang("102147")), cc.CallFunc:create(confirm), getLang("102146"), self.m_needGold)
	end
end

-- 加速治疗
function NationalWarHospitalView:onSpeedClick(pSender, event)
	local qid = QueueController:call("getInstance"):call("getMinTimeQidByType", QueueType.TYPE_NATIONALWAR_HOSPITAL)
	if qid == QID_MAX then
		return
	end

	local buildingkey = FunBuildController:call("getMaxLvBuildByType", TYPE_NATIONALWAR_HOSPITAL)
	local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_Heal, buildingkey, qid)
	view:call("setMultySpeedNodeShow", false)
	PopupViewController:call("addPopupInView", view)
	local scene = ImperialScene:call("getInstance")
	if scene ~= nil then 
	    scene:call("setNeedRefreshHealIconTips", 0);
	end
	self:call("closeSelf")
end

-- 治疗
function NationalWarHospitalView:onHealthClick ()
	local total = 0
	for k,v in pairs(self.treatList) do
		total = total + v.prepareToTreat
	end
	if 0 == total then
		return
	end
	local scene = ImperialScene:call("getInstance")
    if scene ~= nil then 
        scene:call("setNeedRefreshHealIconTips", 0);
    end
	self:startTreat()
end

function  NationalWarHospitalView:getResBuyInfo()
	local buyInfo = {needWood = 0, needFood = 0, needSilver = 0, needStone = 0, needIron = 0, needFineIron = 0, useGold = 0}
	local needWood = 0
	local needFood = 0
	local needSilver = 0
	local needStone = 0
	local needIron = 0
	local needFineIron = 0
	local useGold = 0

	local totalWood = self.resourceInfo:call("totalWood")
	local totalStone = self.resourceInfo:call("totalStone")
	local totalIron = self.resourceInfo:call("totalIron")
	local totalFood = self.resourceInfo:call("totalFood")
	local totalFineIron = ToolController:call("getToolInfoByIdForLua", WorldResourceType.FineIron):call("getCNT")

	local woodNum = self.m_resNeedMap[WorldResourceType.Wood] * self.ctl.disCount / 100
	local stoneNum = self.m_resNeedMap[WorldResourceType.Stone] * self.ctl.disCount / 100
	local ironNum = self.m_resNeedMap[WorldResourceType.Iron] * self.ctl.disCount / 100
	local foodNum = self.m_resNeedMap[WorldResourceType.Food] * self.ctl.disCount / 100
	local fineIronNum = self.m_resNeedMap[WorldResourceType.FineIron] * self.ctl.disCount / 100

	if (woodNum > totalWood) then
		needWood = (woodNum - totalWood) 
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
	end

	if (stoneNum > totalStone) then
		needStone = (stoneNum - totalStone)
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
	end

	if (ironNum > totalIron) then
		needIron = (ironNum - totalIron)
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
	end

	if (foodNum > totalFood) then
		needFood = (foodNum - totalFood)
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
	end

	if (fineIronNum > totalFineIron) then
		needFineIron = (fineIronNum - totalFineIron)
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.FineIron, needFineIron)
	end
	buyInfo = {
		needWood = needWood, needFood = needFood, needSilver = needSilver, needStone = needStone, needIron = needIron, needFineIron = needFineIron, useGold = useGold
	}
	return buyInfo
end

-- 治疗
function NationalWarHospitalView:startTreat()
	if self.m_isResEnough and self.m_isGoodsEnough then
		self.ctl:cure(1, 0, self.treatList)
	elseif not self.m_isGoodsEnough then
		CCCommonUtilsForLua:call("flyHint","","",getLang("102198"))
	elseif not self.m_isResEnough and self.m_isGoodsEnough then
		local buyInfo = self:getResBuyInfo()

		local function confirm() self:treatBuyRes() end
		local handler = self:registerHandler(confirm) 
		local view = ConfirmDialogView:call("createForLua", buyInfo.needFood, buyInfo.needWood, buyInfo.needIron, buyInfo.needStone, buyInfo.needSilver, buyInfo.useGold, handler, getLang("102315"), getLang("102147"))
		PopupViewController:call("addPopupView", view)
	else

	end
end

function NationalWarHospitalView:treatBuyRes() 
	self.ctl:cure(1, 1, self.treatList)
end

-- faq
function NationalWarHospitalView:onTipBtnClick ()
	LuaController:call('showFAQ', '45306')
end

----------------------------------------------------------------

function NationalWarHospitalCell.create (treatInfo)
	local view = NationalWarHospitalCell.new()
    Drequire("game.NationalWar.NationalWarHospitalCell_ui"):create(view, 0)
    if view:initView(treatInfo) then
        return view
    end
  	return nil
end

function NationalWarHospitalCell:ctor ()
	self.ctl = require("game.NationalWar.NationalWarHospitalController").getInstance()

	local tlayer = cc.Layer:create()
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	self.isTouchMoving = false
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end

	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)
end

function NationalWarHospitalCell:initView (treatInfo)
    self.m_sliderBg = CCLoadSprite:call('createScale9Sprite', 'huadongtiao3.png')
    self.m_sliderBg:setInsetBottom(5)
    self.m_sliderBg:setInsetLeft(5)
    self.m_sliderBg:setInsetRight(5)
    self.m_sliderBg:setInsetTop(5)
    self.m_sliderBg:setAnchorPoint(ccp(0.5, 0.5))
    self.m_sliderBg:setPosition(ccp(354/2, 25))
	self.m_sliderBg:setContentSize(CCSize(354, 18))
	
	-- 暂时屏蔽解雇
	self.ui.m_fireBtn:setEnabled(false)

    local bgSp = CCLoadSprite:call('createSprite', 'huadongtiao4.png')
    bgSp:setVisible(false)
    local proSp = CCLoadSprite:call('createSprite', 'huadongtiao4.png')
    local thuSp = CCLoadSprite:call('createSprite', 'huadongtiao1.png')

    self.autoSetSlider = false

    self.m_trainSlider = CCSliderBar:call('createSlider', self.m_sliderBg, proSp, thuSp)
    self.m_trainSlider:setMinimumValue(0)
    self.m_trainSlider:setMaximumValue(1)
    self.m_trainSlider:call('setProgressScaleX', 350/proSp:getContentSize().width)
    self.m_trainSlider:setTag(1)
    self.m_trainSlider:call('setLimitMoveValueEx', 25)
    -- self.m_trainSlider:setTouchPriority(Touch_Popup)

    self.ui.m_sliderContainer:addChild(self.m_trainSlider, 1)

    local editSize = self.ui.m_editBoxNode:getContentSize()
    local editpic = CCLoadSprite:call('createScale9Sprite', 'frame_3.png')
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(1)
    editpic:setInsetTop(1)
    editpic:setInsetRight(1)
    editpic:setInsetLeft(1)
    self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    -- self.m_editBox:setDelegate(this)
	-- self.m_editBox:setTouchPriority(Touch_Popup)
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(editSize.width * 0.5, editSize.height * 0.5)
    self.ui.m_editBoxNode:addChild(self.m_editBox)

    CCCommonUtilsForLua:call("setButtonSwallowsTouches", self.ui.m_fireBtn, false)

	self:setData(treatInfo)

	return true
end

function NationalWarHospitalCell:onAddClick ()
	MyPrint('NationalWarHospitalCell:onAddClick', self.m_selectNum)
    self:refreshNum(self.m_selectNum + 1, true)
end

function NationalWarHospitalCell:onSubClick ()
	MyPrint('NationalWarHospitalCell:onSubClick', self.m_selectNum)
    self:refreshNum(self.m_selectNum - 1, true)
end

function NationalWarHospitalCell:editBoxReturn (text)
    local num = tonumber(text)
    MyPrint("NationalWarHospitalCell:editBoxReturn", text, num)
    if num then
        self:refreshNum(num, true)
    end
end

function NationalWarHospitalCell:refreshNum (num, setSlider)
	local limitNum = allTreatList.cantreatNum
	if self.m_data and allTreatList.treatList then
		for k, v in pairs(allTreatList.treatList) do
			if v.armyId ~= self.m_data.armyId then
				limitNum =  limitNum - v.prepareToTreat
			end
		end
	end
	if num > math.min(self.m_max, limitNum)  then
		num = math.min(self.m_max, limitNum)
	end
--     if num < self.m_min then
--         num = self.m_min
--     end
    self.m_selectNum = num
    MyPrint('NationalWarHospitalCell:refreshNum', self.m_selectNum, setSlider)
    if setSlider then
	    local value = (self.m_selectNum - self.m_min) / (self.m_max - self.m_min)
	    self.autoSetSlider = true
	    self.m_trainSlider:call("setValueForLua", value)
	    self.autoSetSlider= false
	end

	self.m_editBox:setText(self.m_selectNum)
    self.ui.m_numMaxText:setString('/' .. self.m_max)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_data.armyId), "armyId")
    dict:setObject(CCString:create(tostring(num)), "num")
    -- dict:setObject(CCInteger:create(num), "num")
    CCSafeNotificationCenter:call('postNotification', 'NationalWarHospitalCell_refreshNum', dict)
end

function NationalWarHospitalCell:onEnter()
	self.touchlayer:setSwallowsTouches(false)
end

function NationalWarHospitalCell:onExit ()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'NationalWarHospitalView:onSelectAll')
end

function NationalWarHospitalCell:setData (treatInfo)
	self.m_data = treatInfo

	self.m_selectNum = treatInfo.prepareToTreat

	local armyId = treatInfo.armyId

	local raceType = CCCommonUtilsForLua:call("RACETYPE")
    local name = ArmyController:call("getArmyNameById", armyId)
    MyPrint('Soldier name', name)
    self.ui.m_nameText:setString(name)
    local icon = ArmyController:call("getArmyIconById", armyId)

	self.ui.m_armyIconContainer:removeAllChildren()
    local star = ArmyController:call('getStarlvById', armyId)
    local pic = SoldierIconCell:call("create", icon, 88, armyId, true, star)
    if nil ~= pic then
        self.ui.m_armyIconContainer:addChild(pic)
	end
	if CCCommonUtilsForLua:getPropByIdGroup("arms",armyId,"arms_remould") == "1" then
		self.ui.m_fireSprite:setPositionY(12)
	end
    self.ui.m_levelNode:removeAllChildren()
    local num = CCCommonUtilsForLua:call("getPropById", armyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    self.ui.m_levelNode:addChild(pic1)

	self.m_max = treatInfo.dead
	self.m_min = 0

    local function valueChanged (pSender)
	    local value = self.m_trainSlider:call("getValueForLua")
	    local num = math.floor(value * self.m_max)
	    if not self.autoSetSlider then
		    self:refreshNum(num, true)
		end
    end
    self.m_trainSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)

    self.m_editBox:setText("0")
    self.ui.m_numText:setVisible(false)
    
    local curQueueInfo = self.ctl:getCureQueueInfo()
    local enable = (nil == curQueueInfo)
    -- dump(curQueueInfo, 'NationalWarHospitalCell curQueueInfo')
    -- MyPrint('NationalWarHospitalCell enable', enable)
    self.m_editBox:setEnabled(enable)
    self.m_trainSlider:setEnabled(enable)
    self.ui.m_addBtn:setVisible(enable)
    self.ui.m_subBtn:setVisible(enable)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(self.m_editBox:getText())   
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    local function onSelectAll ()
	    local allNum = 0
	    if self.m_data and allTreatList.treatList then
		for k, v in pairs(allTreatList.treatList) do
			if v.armyId == self.m_data.armyId then
				allNum =  v.prepareToTreat
			end
		end
	    end

	    self:refreshNum(allNum, true)
    end
    local handler = self:registerHandler(onSelectAll)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'NationalWarHospitalView:onSelectAll')
    
    self:refreshNum(self.m_selectNum, true)
end

function NationalWarHospitalCell:onTouchBegan(x, y)
	self.startTouchPt = cc.p(x, y)
	return true
end

function NationalWarHospitalCell:onTouchMoved(x, y)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = dis * 2.4
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		self.isTouchMoving = true
	end
end

function NationalWarHospitalCell:onTouchEnded(x, y)
	self.isTouchMoving = false
end

function NationalWarHospitalCell:onFireClick(pSender, event)
	-- body
	if self.isTouchMoving then
		self.isTouchMoving = false
		return
	end
	local armyId = self.m_data.armyId
	local name = ArmyController:call("getArmyNameById", armyId)

	local params = {}
	params.maxNum = self.m_data.dead
	params.itemId = armyId
	params.messagePosted = "NationalWarHospitalTreatFire"
	params.ackQuestionTip = getLang("102377", name) -- 102377=确认要解雇这些受伤的{0}吗？
	params.useButtonName = "102135" -- 102135=解雇
	local UseItemSelectView = Drequire("game.CommonPopup.UseItemSelectView")
	local view = UseItemSelectView:create(params)
	PopupViewController:addPopupView(view)
end

return NationalWarHospitalView

