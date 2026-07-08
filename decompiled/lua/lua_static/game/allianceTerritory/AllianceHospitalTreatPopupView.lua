--[[ 
	联盟医院
 ]]

local AllianceHospitalTreatPopupView = class("AllianceHospitalTreatPopupView", function () return PopupBaseView:call("create") end)
local AllianceHospitalTreatCell = class("AllianceHospitalTreatCell", function () return cc.TableViewCell:create() end)

function AllianceHospitalTreatPopupView.create ()
	local view = AllianceHospitalTreatPopupView.new()
    Drequire("game.allianceTerritory.AllianceHospital_ui"):create(view, 0)
    if view:initView() then
        return view
    end
  	return nil
end

--构造
function AllianceHospitalTreatPopupView:ctor ()
	Drequire('game.allianceTerritory.AllianceHospitalController')
	self.ctl = AllianceHospitalController.getInstance()
	self.worldCtl = WorldController:call("getInstance")
	self.m_tableView = nil
	self.m_selectAllOrNone = true

	self.treatList = self.ctl:retrieveTreatList()
	--dump(self.treatList, 'self.treatList')
	self.m_needHonor = 0
	self.m_needGold = 0

	--联盟医院容量作用号
	self.m_capacityEffect = CCCommonUtilsForLua:call("getEffectValueByNum", 5979)
	--联盟荣誉消耗百分比作用号
	self.m_honorEffect = CCCommonUtilsForLua:call("getEffectValueByNum", 5978) / 100
end

--初始化
function AllianceHospitalTreatPopupView:initView ()
	self:init(true, 0)
	
    self:setIsHDPanel(true)

	local winsize = cc.Director:getInstance():getIFWinSize()
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
	 	winsize = cc.Director:getInstance():getIFWinSize()
	 	self:setScale(winsize.width/640)
	 	self.ui.m_listContainer:setContentSize(CCSize(640,600))
	 	self.ui.m_listContainer:setPositionY(300)
	end

	local function numberOfGridsInCell (tab)
		return 1
	end

    CCLoadSprite:call('doResourceByCommonIndex', 204, true)

    -- self.ctl:requestData()

    self:call('changeBGMaxHeight', self.ui.m_buildBG)
    self:setTitleName(_lang("4501000"))

    local dh = self:getExtendHeight()
	local resCellHeight = 50
    if CCCommonUtilsForLua:call('isIosAndroidPad') then
		resCellHeight = 100
    end
    self.ui.m_yesSprite:setVisible(false)

    self.ui.m_listContainer:setContentSize(CCSize(self.ui.m_listContainer:getContentSize().width, self.ui.m_listContainer:getContentSize().height + dh - resCellHeight))
    self.ui.m_downNode:setPositionY(self.ui.m_downNode:getPositionY() - dh)
    local temp = self.ui.m_renderBG:getContentSize()
    temp.height = temp.height + (dh - resCellHeight)
    self.ui.m_renderBG:setContentSize(temp)
    self.ui.m_buildBG:setPositionY(self.ui.m_buildBG:getPositionY() - dh * 0.5)
    
    self.ui.m_healthLabel:setString(_lang('102147'))
    self.ui.m_healInstantBtnText:setString(_lang('102146'))
    setMaxScaleXByWidth(self.ui.m_healInstantBtnText, 240) -- 防爆框
    self.ui.m_selText:setString(_lang('102145'))
    self.ui.m_selectLabel:setString(_lang('102145'))
    self.ui.m_goldText:setString('0')
	-- 4501035=领主大人，这里没有受伤部队。\n当伤兵总量超过急救帐篷上限后，会自动进入联盟医院。
    self.ui.m_noJnjureTxt:setString(_lang('4501035'))
    self.ui.m_noJnjureTxt:setVisible(self:numberOfCellsInTableView()<=0)
    self.ui.m_tipTxt:setString(_lang('4501005'))
        
    local newBgHeight = self.ui.m_buildBG:getContentSize().height
    local BGcount = (newBgHeight - 80) / 100 + 1
    for i = 0,BGcount do
        local pic = CCLoadSprite:call('createSprite', 'technology_09.png')
        pic:setAnchorPoint(ccp(0, 0))
        self.ui.m_bgNode:addChild(pic)
        pic:setPositionY(-i * 100)
        if CCCommonUtilsForLua:call('isIosAndroidPad') then
            pic:setScaleX(2.4)
        end
    end

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = numberOfGridsInCell
    delegate.gridSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
   
    local list_size = self.ui.m_listContainer:getContentSize()
    -- MyPrint("list_size222 ",list_size.width, " h ",list_size.height)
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

	self:refreshTreatUI()
	self:replaceLabel()

	return true
end

function AllianceHospitalTreatPopupView:replaceLabel()
	-- local parent = self.ui.m_honorText:getParent()
	-- local x, y = self.ui.m_honorText:getPosition()
	-- local horizon = self.ui.m_honorText:getHorizontalAlignment()
	-- local vertical = self.ui.m_honorText:getVerticalAlignment()
	-- local anchor = self.ui.m_honorText:getAnchorPoint()
	local parent = self.ui.m_honorLabel:getParent()
	local x, y = self.ui.m_honorLabel:getPosition()
	local horizon = self.ui.m_honorLabel:getHorizontalAlignment()
	local vertical = self.ui.m_honorLabel:getVerticalAlignment()
	local anchor = self.ui.m_honorLabel:getAnchorPoint()

	local replaceText = cc.Label:createWithSystemFont("", "Helvetica", 25, cc.size(0, 0))
	replaceText:setHorizontalAlignment(horizon)
	replaceText:setVerticalAlignment(vertical)
	replaceText:setAnchorPoint(anchor)
	replaceText:setPosition(x, y)
	
	-- self.ui.m_honorText:removeFromParent()
	-- self.ui.m_honorText = replaceText
	self.ui.m_honorLabel:removeFromParent()
	self.ui.m_honorLabel = replaceText
	parent:addChild(replaceText)
end

function AllianceHospitalTreatPopupView:onCellNumChange (ref)
	local armyId = ref:valueForKey("armyId"):getCString()
	local num = tonumber(ref:valueForKey("num"):getCString())
	MyPrint('AllianceHospitalTreatPopupView:onCellNumChange', armyId, num)
    for k,treat in pairs(self.treatList) do
    	if treat.armyId == armyId then
	        treat.prepareToTreat = num
			MyPrint('treat.prepareToTreat = num', armyId, num)
	        break
	    end
    end
    --dump(self.treatList)
    self:refreshCost()
end

function AllianceHospitalTreatPopupView:onHospitalQueue (ref)
    self:refreshTreatUI()
end

function AllianceHospitalTreatPopupView:onTouchBegan (x, y)
	-- return true
end

function AllianceHospitalTreatPopupView:onTouchEnded (x, y)
	MyPrint("AllianceHospitalTreatPopupView:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
end

--创建下边的任务控件
function AllianceHospitalTreatPopupView:reloadTaskTable()
	self.m_tableView:reloadData()
end

function AllianceHospitalTreatPopupView:onEnter ()
	MyPrint('AllianceHospitalTreatPopupView:onEnter')
	
	self:setTitleName(_lang("4501000"))

	self:refreshCost()

	self:scheduleLogic()
	self.scheduleEntry = self:getScheduler():scheduleScriptFunc(function ()
        self:scheduleLogic()
    end, 1.0, false)
    MyPrint('AllianceHospitalTreatPopupView:onEnter self.scheduleEntry', self.scheduleEntry)

    local function cellNumChangeHandler (ref)
    	self:onCellNumChange(ref)
    end
    local handler = self:registerHandler(cellNumChangeHandler)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "AllianceHospitalTreatCell:refreshNum")

    -- 收到治疗队列消息/可能是个人医院
    local function onCureRet (ref)
		self.treatList = self.ctl:retrieveTreatList()
		--dump(self.treatList, 'self.treatList')

    	self:refreshTreatUI()
    	self.m_tableView:reloadData()
    end
    local handler2 = self:registerHandler(onCureRet)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, 'AllianceHospitalTreatPopupView:onCureRet')

    local function onCureFinishRet (ref)
		self.treatList = self.ctl:retrieveTreatList()
		--dump(self.treatList, 'self.treatList')

    	self:refreshTreatUI()
    	self.m_tableView:reloadData()
    end
    local handler3 = self:registerHandler(onCureFinishRet)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, 'AllianceHospitalTreatPopupView:onCureFinishRet')
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, 'go.to.healthing')


	local function onFireArmy(dict)
		-- body
		self:onFireArmyCallback(dict)
	end

	local handler = self:registerHandler(onFireArmy)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "AllianceHospitalTreatFire")
end

function AllianceHospitalTreatPopupView:onFireArmyCallback(dict)
	--Dprint("@@ onFireArmyCallback")

	local ret = dictToLuaTable(dict)

	--Dprint("@@ onFireArmyCallback",ret.id, ret.num)
    --
	local cmd = Drequire("game/allianceTerritory/AllianceHospitalArmyFireCmd"):create(ret.id, ret.num, function (tbl)
		--Dprint("@@ onFireArmyCallback rev")

		self.treatList = self.ctl:onFireTreatList(tbl)
		self:refreshTreatUI()
		self.m_tableView:reloadData()

	end)
	cmd:sendAndRelease()
end


function AllianceHospitalTreatPopupView:onExit ()
	MyPrint('AllianceHospitalTreatPopupView:onExit')

    CCSafeNotificationCenter:unregisterScriptObserver(self, "AllianceHospitalTreatCell:refreshNum")
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'AllianceHospitalTreatPopupView:onCureRet')
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'AllianceHospitalTreatPopupView:onCureFinishRet')
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'go.to.healthing')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'AllianceHospitalTreatFire')

	self:getScheduler():unscheduleScriptEntry(self.scheduleEntry)
end

function AllianceHospitalTreatPopupView:scheduleLogic ()
	MyPrint('AllianceHospitalTreatPopupView:scheduleLogic')

	self:refreshCd()
end

--tabview  callback {
function AllianceHospitalTreatPopupView:cellSizeForTable (view, idx)
	if idx == nil then
		return 0, 0
	end
	return 640, 150
end

function AllianceHospitalTreatPopupView:tableCellAtIndex (view, idx)
	MyPrint("AllianceHospitalTreatPopupView:tableCellAtIndex", idx)
	idx = idx + 1
	if idx > #self.treatList then
		MyPrint("XYLUA: LenError",idx, #self.treatList)
	 	return nil
	end
	
	local cell = view:dequeueGrid()
	if cell ~= nil then
		cell:setData(self.treatList[idx])
	 else
	 	cell = AllianceHospitalTreatCell.create(self.treatList[idx])
	 end

	return cell
end

function AllianceHospitalTreatPopupView:numberOfCellsInTableView (view)
	if not self.treatList then
		return 0
	end
	-- MyPrint("AllianceHospitalTreatPopupView:numberOfCellsInTableView", #self.treatList)
	return #self.treatList
end

function AllianceHospitalTreatPopupView:onSelectClick ()
	for k,v in pairs(self.treatList) do
		-- if self.m_selectAllOrNone then
			v.prepareToTreat = v.dead
		-- else
		-- 	v.prepareToTreat = 0
		-- end
	end
	self.m_selectAllOrNone = not self.m_selectAllOrNone
	CCSafeNotificationCenter:postNotification('AllianceHospitalTreatPopupView:onSelectAll')
end

function AllianceHospitalTreatPopupView:onInstantClick ()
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
		end
		YesNoDialog:call("showButtonAndGold", getLang("102283"), cc.CallFunc:create(confirm), getLang("101274"), gold)
	elseif self.m_needGold > 0 then
		if not self:checkHonor() then
			return
		end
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
			self.ctl:cureDirectly(self.treatList)
		end
		YesNoDialog:call("showButtonAndGold", getLang("102283"), cc.CallFunc:create(confirm), getLang("101274"), self.m_needGold)
	end
end

function AllianceHospitalTreatPopupView:checkHonor ()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local accPoint = tonumber(allianceInfo:getProperty('accPoint'))
	if accPoint < self.m_needHonor then
		LuaController:flyHint('', '', _lang('4501010'))
		return false
	end
	return true
end

function AllianceHospitalTreatPopupView:onHealthClick ()
	if not self:checkHonor() then
		return
	end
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
	self.ctl:cure(self.treatList)
end

function AllianceHospitalTreatPopupView:getTotalHealNum()
	-- body
	local total = 0
	local treatList = GlobalData:call('shared'):getProperty('allianceTreatList')

	for k,v in pairs(treatList) do
		local heal = v:getProperty('heal')
		total = total + heal
	end
	return total;
end

function AllianceHospitalTreatPopupView:getTotalTreatNum()
	-- body
	local total = 0
	if self.treatList then
		for k,v in pairs(self.treatList) do
			total = total + v.dead
		end
	end
	return total;
end

function AllianceHospitalTreatPopupView:refreshTreatUI ()
	MyPrint('AllianceHospitalTreatPopupView:refreshTreatUI')

	self.cureQueueInfo = self.ctl:getCureQueueInfo()
	dump(self.cureQueueInfo, 'AllianceHospitalTreatPopupView.cureQueueInfo')

	local hasQueue = self.cureQueueInfo and true or false

	self.ui.m_cdTxt:setVisible(hasQueue)
	self.ui.m_selectBtnNode:setVisible(not hasQueue)
	self.ui.m_healthBtnNode:setVisible(not hasQueue)
	self.ui.m_honorNode:setVisible(not hasQueue)

	self.ui.m_tipTxt:setString(_lang('4501005')) -- 使用联盟荣誉值来治疗你的伤兵
    self.ui.m_noJnjureTxt:setVisible(self:numberOfCellsInTableView()<=0)

	if CCCommonUtilsForLua:isFunOpenByKey("alliance_hospital_show") and hasQueue then
		self.ui.m_cdTxt:setVisible(false)

		-- 进度条
		self.ui.m_proNode:setVisible(true)
		local healNum =  self:getTotalHealNum()
		self.ui.m_armyNumTxt:setString(getLang("102114") .. CC_ITOA_K(healNum)) -- 正在治疗
		self.ui.m_proArmyLabel:setString(getLang("102354")) -- 伤兵治疗中

		-- 加速
		self.ui.m_speedBtnNode:setVisible(true)

		if self:canHelp() then
			self.ui.m_allHelpButton:setVisible(true)
		else 
			self.ui.m_allHelpButton:setVisible(false)
		end

		self.ui.m_instantNode:setPositionX(-160)
	else
		self.ui.m_proNode:setVisible(false)
		self.ui.m_speedBtnNode:setVisible(false)
		self.ui.m_instantNode:setPositionX(0)
	end

	self:refreshCd()
end


function AllianceHospitalTreatPopupView:canHelp()

	local qid = QueueController:call("getInstance"):call("getMinTimeQidByType", QueueType.TYPE_ALLIANCE_HOSPITAL)
	if qid == QID_MAX then
		return false
	end

	local qinfo = QueueController:call("getInstance"):call("getQueueInfoByQid", qid)
	local canHelp = qinfo:getProperty("canHelp")

	return canHelp
end


-- 帮助
function AllianceHospitalTreatPopupView:onHelpButtonClick (pSender, event)
	local qid = QueueController:call("getInstance"):call("getMinTimeQidByType", QueueType.TYPE_ALLIANCE_HOSPITAL)
	if qid == QID_MAX then
		return
	end

	local qinfo = QueueController:call("getInstance"):call("getQueueInfoByQid", qid)
	local canHelp = qinfo:getProperty("canHelp")

	--Dprint("@@ onHelpButtonClick ", qid, canHelp)

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
  	if (playerInfo:call("isInAlliance")) and canHelp then
  		AllianceManager:call("getInstance"):call("callHelp", qid)
  		--Dprint("@@ onHelpButtonClick ok")

  		self.ui.m_allHelpButton:setVisible(false)
  	end

end

-- 加速治疗
function AllianceHospitalTreatPopupView:onSpeedClick(pSender, event)
	local qid = QueueController:call("getInstance"):call("getMinTimeQidByType", QueueType.TYPE_ALLIANCE_HOSPITAL)
	if qid == QID_MAX then
		return
	end

	local buildingkey = FunBuildController:call("getMaxLvBuildByType", TYPE_ALLIANCE_HOSPITAL)
	local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_Heal, buildingkey, qid)
	PopupViewController:call("addPopupInView", view)
	local scene = ImperialScene:call("getInstance")
	if scene ~= nil then 
	    scene:call("setNeedRefreshHealIconTips", 0);
	end
	self:call("closeSelf")
end

function AllianceHospitalTreatPopupView:refreshCd ()
	if self.cureQueueInfo then
		local timeLeft = self.cureQueueInfo:getProperty('finishTime') - getWorldTime()
		local totalTime = self.cureQueueInfo:getProperty('totalTime')

		-- Dprint("@@ refreshCd ",timeLeft, totalTime)
		self.ui.m_goldText:setString(CCCommonUtilsForLua:call('getGoldByTime', timeLeft))

		if CCCommonUtilsForLua:isFunOpenByKey("alliance_hospital_show") then
			self.ui.m_tipTxt:setString(CCCommonUtilsForLua:call("timeLeftToCountDown", timeLeft))
			self.ui.m_speedText:setString(CCCommonUtilsForLua:call("timeLeftToCountDown", timeLeft))
			self.ui.m_timeProSprite:setScaleX(1 - timeLeft/totalTime)
		else
			-- 伤兵治疗中
			self.ui.m_cdTxt:setString(_lang('102354') .. ': ' .. CCCommonUtilsForLua:call("timeLeftToCountDown", timeLeft))
		end

	end
end

function AllianceHospitalTreatPopupView:refreshCost ()
	--dump(self.treatList, 'AllianceHospitalTreatPopupView:refreshCost')
	local totalTime = 0 -- time
	local totalNum = 0
	local totalTreat = 0
	-- resource
	local totalFood = 0
	local totalWood = 0
	local totalIron = 0
	local totalStone = 0
	local totalFineIron = 0
    local numHonor = 0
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
            local armyHonor = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "al_hospital"))
            if armyHonor and armyHonor > 0 then
            	numHonor = numHonor + armyHonor * num
            else
	            local healRes = armyInfo:getProperty('healRes')
	            local tmpFood = ArmyController:call('getTrainFood1', num, armyInfo:getProperty('food')) * (healRes * 0.01 * resRate)
	            -- MyPrint('tmpFood', tmpFood)
	            local tmpWood = ArmyController:call('getTrainWood1', num, armyInfo:getProperty('wood')) * (healRes * 0.01 * resRate)
	            -- MyPrint('tmpWood', tmpWood)
	            local tmpIron = ArmyController:call('getTrainIron1', num, armyInfo:getProperty('iron')) * (healRes * 0.01 * resRate)
	            -- MyPrint('tmpIron', tmpIron)
	            local tmpStone = ArmyController:call('getTrainStone1', num, armyInfo:getProperty('stone')) * (healRes * 0.01 * resRate)
	            -- MyPrint('tmpStone', tmpStone)
	            local tmpFineIron = ArmyController:call('getTrainFineIron1', num, armyInfo:getProperty('fine_iron'))
            -- MyPrint('tmpFineIron', tmpFineIron)
            
	            
	            totalFood = totalFood + tmpFood
	            totalWood = totalWood + tmpWood
	            totalIron = totalIron + tmpIron
	            totalStone = totalStone + tmpStone
	            totalFineIron = totalFineIron + tmpFineIron
	        end
            totalTreat = totalTreat + num
        end
    end
    -- MyPrint('totalFood', totalFood)
    -- MyPrint('totalWood', totalWood)
    -- MyPrint('totalIron', totalIron)
    -- MyPrint('totalStone', totalStone)
    -- MyPrint('totalFineIron', totalFineIron)

    totalTime = math.ceil(totalTime)

	local capacity = tostring(GlobalData:call("shared"):getProperty("alliance_hospital_capactiy"))
	if self.m_capacityEffect > 0 then
		capacity = string.join("", "(", capacity, "+", tostring(self.m_capacityEffect), ")")
	end

    self.ui.m_troopText:setString(_lang_2('102144', tostring(totalNum), capacity))
    -- dump("numHonor is: "..tostring(numHonor))
    -- convert resource to Alliance honor
    if totalFood > 0 and totalWood > 0 and totalIron > 0 and totalStone >0 then
	    local g = GlobalData:call("shared")
		numHonor = numHonor + totalFood * tonumber(g:getProperty('alliance_hospital_food_honor'))
	    -- MyPrint('numHonor', g:getProperty('alliance_hospital_food_honor'), numHonor)
		numHonor = numHonor + totalWood * tonumber(g:getProperty('alliance_hospital_wood_honor'))
	    -- MyPrint('numHonor', g:getProperty('alliance_hospital_wood_honor'), numHonor)
		numHonor = numHonor + totalIron * tonumber(g:getProperty('alliance_hospital_iron_honor'))
	    -- MyPrint('numHonor', g:getProperty('alliance_hospital_iron_honor'), numHonor)
		numHonor = numHonor + totalStone * tonumber(g:getProperty('alliance_hospital_stone_honor'))
	    -- MyPrint('numHonor', g:getProperty('alliance_hospital_stone_honor'), numHonor)
		numHonor = numHonor + totalFineIron * tonumber(g:getProperty('alliance_hospital_fineIron_honor'))
	    -- MyPrint('numHonor', g:getProperty('alliance_hospital_fineIron_honor'), numHonor)
	end

	local finalHonor = math.floor(numHonor / (1 + self.m_honorEffect))
	self.m_needHonor = 0 == totalTreat and 0 or math.max(1, math.floor(finalHonor))

	self.ui.m_honorText:setString(CC_ITOA_K(numHonor))
	self.ui.m_timeText:setString(CCCommonUtilsForLua:call("timeLeftToCountDown", totalTime))

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local accPoint = atoi(allianceInfo:getProperty('accPoint'))
	--self.ui.m_honorLabel:setString(string.format(" / %d", accPoint))
	self.ui.m_honorText:setString(CC_ITOA_K(accPoint).."/")
	--self.ui.m_honorLabel:setString("/"..CC_ITOA_K(accPoint))
	self.ui.m_honorLabel:setString(CC_CMDITOA(numHonor))
	
	if finalHonor > 0 then
		--setLabelReduce(self.ui.m_honorText, 2, tostring(finalHonor), finalHonor <= accPoint)
		setLabelReduce(self.ui.m_honorLabel, 2, CC_CMDITOA(finalHonor), finalHonor <= accPoint)
	else
		--setLabelReduce(self.ui.m_honorText, 0)
		setLabelReduce(self.ui.m_honorLabel, 0)
	end
	
	self.ui.m_honorText:setColor(self.m_needHonor <= accPoint and cc.c3b(255, 255, 255) or cc.c3b(255, 0, 0))
	--self.ui.m_honorLabel:setColor(self.m_needHonor <= accPoint and cc.c3b(255, 255, 255) or cc.c3b(255, 0, 0))

	self.m_needGold = CCCommonUtilsForLua:call('getGoldByTime', totalTime) -- 与秒建筑规则相同
	self.ui.m_goldText:setString(self.m_needGold)

	local size = self.ui.m_honorText:getContentSize()
	self.ui.m_honorLabel:setPositionX(self.ui.m_honorText:getPositionX() + size.width)
end

function AllianceHospitalTreatPopupView:onTipBtnClick ()
	LuaController:call('showFAQ', '45286')
end

----------------------------------------------------------------

function AllianceHospitalTreatCell.create (treatInfo)
	local view = AllianceHospitalTreatCell.new()
    Drequire("game.allianceTerritory.AllianceHospitalCellView_ui"):create(view, 0)
    if view:initView(treatInfo) then
        return view
    end
  	return nil
end

function AllianceHospitalTreatCell:ctor ()
	self.ctl = AllianceHospitalController.getInstance()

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

function AllianceHospitalTreatCell:initView (treatInfo)
    self.m_sliderBg = CCLoadSprite:call('createScale9Sprite', 'huadongtiao3.png')
    self.m_sliderBg:setInsetBottom(5)
    self.m_sliderBg:setInsetLeft(5)
    self.m_sliderBg:setInsetRight(5)
    self.m_sliderBg:setInsetTop(5)
    self.m_sliderBg:setAnchorPoint(ccp(0.5, 0.5))
    self.m_sliderBg:setPosition(ccp(354/2, 25))
    self.m_sliderBg:setContentSize(CCSize(354, 18))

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

function AllianceHospitalTreatCell:onAddClick ()
	MyPrint('AllianceHospitalTreatCell:onAddClick', self.m_selectNum)
    self:refreshNum(self.m_selectNum + 1, true)
end

function AllianceHospitalTreatCell:onSubClick ()
	MyPrint('AllianceHospitalTreatCell:onSubClick', self.m_selectNum)
    self:refreshNum(self.m_selectNum - 1, true)
end

function AllianceHospitalTreatCell:editBoxReturn (text)
    local num = tonumber(text)
    MyPrint("AllianceHospitalTreatCell:editBoxReturn", text, num)
    if num then
        self:refreshNum(num, true)
    end
end

function AllianceHospitalTreatCell:refreshNum (num, setSlider)
    if num > self.m_max then
        num = self.m_max
    end
    if num < self.m_min then
        num = self.m_min
    end
    self.m_selectNum = num
    MyPrint('AllianceHospitalTreatCell:refreshNum', self.m_selectNum, setSlider)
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
    CCSafeNotificationCenter:call('postNotification', 'AllianceHospitalTreatCell:refreshNum', dict)
end

function AllianceHospitalTreatCell:onEnter()
	self.touchlayer:setSwallowsTouches(false)
end

function AllianceHospitalTreatCell:onExit ()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'AllianceHospitalTreatPopupView:onSelectAll')
end

function AllianceHospitalTreatCell:setData (treatInfo)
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
		    self:refreshNum(num, false)
		end
    end
    self.m_trainSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)

    self.m_editBox:setText("0")
    self.ui.m_numText:setVisible(false)
    
    local curQueueInfo = self.ctl:getCureQueueInfo()
    local enable = (nil == curQueueInfo)
    -- dump(curQueueInfo, 'AllianceHospitalTreatCell curQueueInfo')
    -- MyPrint('AllianceHospitalTreatCell enable', enable)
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
	    self:refreshNum(self.m_max, true)
    end
    local handler = self:registerHandler(onSelectAll)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'AllianceHospitalTreatPopupView:onSelectAll')
    
    self:refreshNum(self.m_selectNum, true)
end

function AllianceHospitalTreatCell:onTouchBegan(x, y)
	self.startTouchPt = cc.p(x, y)
	return true
end

function AllianceHospitalTreatCell:onTouchMoved(x, y)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = dis * 2.4
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		self.isTouchMoving = true
	end
end

function AllianceHospitalTreatCell:onTouchEnded(x, y)
	self.isTouchMoving = false
end

function AllianceHospitalTreatCell:onFireClick(pSender, event)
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
	params.messagePosted = "AllianceHospitalTreatFire"
	params.ackQuestionTip = getLang("102377", name) -- 102377=确认要解雇这些受伤的{0}吗？
	params.useButtonName = "102135" -- 102135=解雇
	local UseItemSelectView = Drequire("game.CommonPopup.UseItemSelectView")
	local view = UseItemSelectView:create(params)
	PopupViewController:addPopupView(view)
end

return AllianceHospitalTreatPopupView

