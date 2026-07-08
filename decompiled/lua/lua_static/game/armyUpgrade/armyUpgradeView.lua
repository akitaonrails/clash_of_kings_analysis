local armyUpgradeView = class("armyUpgradeView", function()
    return PopupBaseView:create()
end
)
armyUpgradeView.__index = armyUpgradeView

local ArmyManager = require("game.army.ArmyController")
local FINE_IRON_ID = 211508
local goldTxtPosXDelta = 10
local redColor = cc.c3b(255, 0, 0)
local goldColor = cc.c3b(246, 233, 143)
local iconSize = 320

function armyUpgradeView:create(sourceArmyId, buildLevel, openArms)
    dump("armyUpgradeView:create")
	local view = armyUpgradeView.new()
    Drequire("game.armyUpgrade.armyUpgradeView_ui"):create(view, 0)
	if view:initView(sourceArmyId, buildLevel, openArms) == false then
		return nil
	end
  	return view
end

function armyUpgradeView:initView(sourceArmyId, buildLevel, openArms)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_nowArmyId = sourceArmyId


	if (tonumber(sourceArmyId) >= 107300 and tonumber(sourceArmyId)~=107408 ) then
		iconSize = 310
	end
	
	self.m_fineIronEough = false -- 精铁是否不足
    self.m_needResTbl = {}-- 资源
	self.m_needGold = 0 -- 金币
	self.m_armyList = self:getSoldierList(buildLevel, openArms)
	ArmyManager:getUpgradeInfo(self.m_nowArmyId)

	local viewSize = self:getContentSize()
	local maxHeight = 1020
	if viewSize.height > maxHeight then
		self.ui.m_moveNode:setPositionY(viewSize.height - maxHeight)
	end
    return true
end

function armyUpgradeView:onEnterFrame()
	local luckyDay = CLuckdayController:call("getInstance")
	if (luckyDay:call("checkLuckyDayType",3))then
		self.ui.m_luckLabel:setVisible(true)
		self.ui.m_luckLabel:setString(luckyDay:call("getLuckyDayEffectDialog"))
	else
		self.ui.m_luckLabel:setVisible(false)
	end
end

function armyUpgradeView:onEnter()
	registerScriptObserver(self, self.refreshSelect, "ArmyUpgrade_select_back")
	registerScriptObserver(self, self.parseInfoData, "ArmyUpgrade_getInfo_back")
	registerScriptObserver(self, self.refreshUpdataData, "ArmyUpgrade_back")
	UIComponent:call("getInstance"):call("showPopupView", 1)
	self.ui.m_popupTitleName:setString(getLang("160036"))

	--luckday 标签
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
		self:onEnterFrame()
	end, 0.1, false))

    dump("armyUpgradeView:onEnter")
end

function armyUpgradeView:onExit()
	unregisterScriptObserver(self, "ArmyUpgrade_select_back")
	unregisterScriptObserver(self, "ArmyUpgrade_getInfo_back")
	unregisterScriptObserver(self, "ArmyUpgrade_back")
	self:getScheduler():unscheduleScriptEntry(self.entry)
    dump("armyUpgradeView:onExit")
end

function armyUpgradeView:onTouchBegan(x, y)
	if touchInside(self.ui.node_touchSelect, x, y) then
		self:onReButtonClick()
	end
    return true
end

function armyUpgradeView:onTouchMoved(x, y)
end

function armyUpgradeView:onTouchEnded(x, y)
end

function armyUpgradeView:onNowButtonClick(  )
	if not self.m_fineIronEough then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5000088"))
	else
		ArmyController:armyUpgrade(self.m_nowArmyId, self.m_targetArmyId, self.m_nowSoldierNum, true)
	end
end

function armyUpgradeView:onYesButtonClick(  )
	if not self.m_fineIronEough then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5000088"))
	elseif self.m_needGold > 0 then
		local function confirm() self:confirm() end
        local handler = self:registerHandler(confirm) 
	  	local view = ConfirmDialogView:call("createForLua", self.m_needResTbl[2], self.m_needResTbl[1], self.m_needResTbl[4], self.m_needResTbl[3], 0, self.m_needGold, handler)
        PopupViewController:call("addPopupView", view)
	else
		ArmyController:armyUpgrade(self.m_nowArmyId, self.m_targetArmyId, self.m_nowSoldierNum, false)
	    PopupViewController:call("removeAllPopupView")
	end
end

function armyUpgradeView:confirm(  )
	ArmyController:armyUpgrade(self.m_nowArmyId, self.m_targetArmyId, self.m_nowSoldierNum, false)
	PopupViewController:call("removeAllPopupView")
end

function armyUpgradeView:onHelpReturnClick(  )
	LuaController:call("showFAQ","45296")
end

function armyUpgradeView:onReButtonClick(  )
	-- if self.canTrainMaxNum <= 0 then
	-- 	return 
	-- end
	local tempTbl = {}
    for k,v in pairs(self.m_cellTbl) do
    	if v.armyId ~= self.m_nowArmyId then
	        table.insert(tempTbl, v)  
	    end
    end

	--排序
    table.sort( tempTbl, function(a, b)
        return (tonumber(a.armyId) or 0) < (tonumber(b.armyId) or 0)
    end)
    
	local view = Drequire("game.armyUpgrade.armyUpgradeSelectView"):create(tempTbl)
	PopupViewController:addPopupView(view)
end
--------------------------------------refresh------------------------------------
function armyUpgradeView:refreshUpdataData( param )
	--刷新造兵上线状态
    if self.m_cnt > 0 then
    	self:minusCntProduction()
    end
	local data = dictToLuaTable(param)
	if nil == data or nil == data.sourceObj or 1 == table.getn(data.sourceObj) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("132371"))
		return false
	end

	--当前没有其余可升级士兵
	local canGetNext = false
	if nil == data.sourceObj[self.m_nowArmyId] then
		for k,v in pairs(data.sourceObj) do
			if k ~= self.m_targetArmyId and nil ~= self.m_cellTbl[k] then
				self.m_nowArmyId = k
				self.m_sourceObj = data.sourceObj
				self.m_nowData = self.m_sourceObj[self.m_nowArmyId]
				canGetNext = true
				break
			end
		end
	else
		canGetNext = true
		self.m_sourceObj = data.sourceObj
		self.m_nowData = self.m_sourceObj[self.m_nowArmyId]
	end

	--初始化
	if not canGetNext then
		self.m_canTrainMaxNum = 0
		self.m_nowSoldierNum = 1
		self.ui.m_nowButton:setEnabled(false)
		self.ui.m_yesButton:setEnabled(false)
	else
		self.m_canTrainMaxNum = tonumber(self.m_nowData.canTrainMaxNum)
		self.m_nowSoldierNum = self.m_canTrainMaxNum
		self:getNowMaxADH()
	    self.m_controlSlider:setMaximumValue(tonumber(self.m_canTrainMaxNum))
	end

	self:refreshNomal()

    self.m_controlSlider:setValue(self.m_nowSoldierNum)
end

function armyUpgradeView:parseInfoData( param )
	local data = dictToLuaTable(param)
	if nil == data or nil == data.sourceObj or nil == data.sourceObj[self.m_nowArmyId] then
		self:showLimitView()
		return false
	end
	self.m_sourceObj = data.sourceObj
	self.m_targetArmyId = data.targetArmyId
	self.m_nowData = self.m_sourceObj[self.m_nowArmyId]
	self.m_targetData = self.m_sourceObj[self.m_targetArmyId]
	self.m_canTrainMaxNum = tonumber(self.m_nowData.canTrainMaxNum)
	self.m_nowSoldierNum = self.m_canTrainMaxNum

	self:getNowMaxADH()
	self:refreshNomal()

    self:initSliderEditBox()
    self.m_controlSlider:setValue(self.m_nowSoldierNum)
end

function armyUpgradeView:refreshSelect( params )
	local tbl = dictToLuaTable(params)
	if tbl and tbl.m_nowArmyId then
		self.m_nowArmyId = tbl.m_nowArmyId
		self.m_nowData = self.m_sourceObj[self.m_nowArmyId]
		self.m_canTrainMaxNum = tonumber(self.m_nowData.canTrainMaxNum)
		self.m_nowSoldierNum = self.m_canTrainMaxNum
		self.m_controlSlider:setMaximumValue( tonumber(self.m_canTrainMaxNum) )
	    -- self.m_controlSlider:setValue(self.m_nowSoldierNum)
	end
end
function armyUpgradeView:refreshUI( )
	self:refreshMiddleButton()
	self:refreshTop()
end


function armyUpgradeView:getItemsData( data )
	local tmpItem = nil 
	
	--这里暂时只支持一个道具，如果道具多余一个只显示第一个
	if data.items  and data.items ~= "" then 
       
		local arr = string.split(data.items, "|")
		
		if arr then
			local items = string.split(arr[1], ";")
			tmpItem = {} 
			tmpItem.id = tonumber(items[1])
			tmpItem.costNum = tonumber(items[2])
			local toolInfo = ToolController:call("getToolInfoByIdForLua", tmpItem.id) --精铁总数量
			tmpItem.total = toolInfo:call("getCNT")
			tmpItem.icon = toolInfo:getProperty("icon")
		end 
		
	end 

	return tmpItem
	
end 
function armyUpgradeView:refreshMiddleButton( )
	local armyCtl = ArmyController:call("getInstance")

	-- 低等兵 造兵优惠
	local armyInfo = GlobalData:call("getArmyInfoById",self.m_nowArmyId)
	local mix_numType = armyInfo:getProperty("mix_numtype")
	local sourceMulty = armyCtl:call("getSalesNum",tonumber(mix_numType),self.m_nowSoldierNum) / self.m_nowSoldierNum
	-- 特殊处理，低种兵造价系数为1，不打折
	sourceMulty = 1

	-- 高等兵 造兵优惠
	local targetArmyInfo = GlobalData:call("getArmyInfoById",self.m_targetArmyId)
	local target_mix_numType = targetArmyInfo:getProperty("mix_numtype")
	local targetMulty = armyCtl:call("getSalesNum",tonumber(target_mix_numType), self.m_nowSoldierNum) / self.m_nowSoldierNum

	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_BATTLE_FIELD then
		local armyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(target_mix_numType))
		targetMulty = armyCtl:call("getSalesNum4Ancient", tonumber(target_mix_numType), armyNum, self.m_nowSoldierNum) / self.m_nowSoldierNum
	end

 	if targetArmyInfo:getProperty("mix_numtype") > 0 then
 		local salesInfo = math.round(ArmyController:call("getInstance"):call("getMaxSalsValue")*10)
		self.ui.m_dTitleLabel:setString(getLang("175834") .. salesInfo.."%")
	else
	 	self.ui.m_dTitleLabel:setString(getLang("139076"))
 	end
 	
	-- 幸运日作用号
	self.luckyReduce = 1 - CCCommonUtilsForLua:call("getEffectValueByNum",453)/100

	-- 资源木粮铁银
	local oldShowFoodCost = (self.m_targetData.foodCost * targetMulty - self.m_nowData.foodCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_resourceUpgradeMulty
	local oldShowWoodCost = (self.m_targetData.woodCost * targetMulty - self.m_nowData.woodCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_resourceUpgradeMulty
	local oldShowIronCost = (self.m_targetData.ironCost * targetMulty - self.m_nowData.ironCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_resourceUpgradeMulty
	local oldShowStoneCost = (self.m_targetData.stoneCost * targetMulty - self.m_nowData.stoneCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_resourceUpgradeMulty

	local showFoodCost = math.ceil(oldShowFoodCost * self.luckyReduce)
	local showWoodCost = math.ceil(oldShowWoodCost * self.luckyReduce)
	local showIronCost = math.ceil(oldShowIronCost * self.luckyReduce)
	local showStoneCost = math.ceil(oldShowStoneCost * self.luckyReduce)

	if showFoodCost < 0 then 
		showFoodCost = 0
	end
	if showWoodCost < 0 then 
		showWoodCost = 0
	end
	if showIronCost < 0 then 
		showIronCost = 0
	end
	if showStoneCost < 0 then 
		showStoneCost = 0
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")

	local toolInfo = ToolController:call("getToolInfoByIdForLua", FINE_IRON_ID) --精铁总数量
	local total_fine_iron = toolInfo:call("getCNT")
	-- 精铁
	showFineIron = math.ceil((self.m_targetData.finIronCost * targetMulty - self.m_nowData.finIronCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_fineIronUpgradeMulty)
    
	--道具 
	local itemData = self:getItemsData(self.m_targetData)
	if itemData then
		showItemCost = math.ceil((itemData.costNum * self.m_nowSoldierNum))
	end 
	--时间
	showTimeCost = math.ceil((self.m_targetData.timeCost * targetMulty - self.m_nowData.timeCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_timeUpgradeMulty / 1000)

	-- 金币
	local useGold = 0
	self.m_needResTbl = {}
	for i=1,4 do
		local tmpResNum = 0
		local curResNum = 0
		local resType = 0
		if i == 1 then
			tmpResNum = showWoodCost
			curResNum = totalWood
			resType = WorldResourceType.Wood
		elseif i == 2 then
			tmpResNum = showFoodCost
			curResNum = totalFood
			resType = WorldResourceType.Food
		elseif i == 3 then
			tmpResNum = showStoneCost
			curResNum = totalStone
			resType = WorldResourceType.Stone
		elseif i == 4 then
			tmpResNum = showIronCost
			curResNum = totalIron
			resType = WorldResourceType.Iron
		end
		if tmpResNum > curResNum then
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", resType, tmpResNum - curResNum)
			self.m_needResTbl[i] = tmpResNum - curResNum
		end
	end
	self.m_needGold = useGold

	local showGold = CCCommonUtilsForLua:call("getGoldByTime", showTimeCost, 1) + useGold
	local showMGold = CCCommonUtilsForLua:call("getMGoldByTime",showTimeCost)

 	self.ui.m_fineIronLabel2:setString(CC_ITOA_K(showFineIron))
	 self.ui.m_itemNode1:setVisible(false)
	if itemData  and showFineIron>0 then
		self.ui.m_itemLabel12:setString(CC_ITOA_K(showItemCost))
		self.ui.m_fineIronNode:setVisible(true)
		self.ui.m_itemNode1:setVisible(true)
		
		self.ui.m_foodNode1:setPosition(cc.p(self.ui.tempPosition1:getPositionX(), self.ui.tempPosition1:getPositionY()))
		self.ui.m_ironNode1:setPosition(cc.p(self.ui.tempPosition2:getPositionX(), self.ui.tempPosition2:getPositionY()))
		self.ui.m_silverNode1:setPosition(cc.p(self.ui.tempPosition3:getPositionX(), self.ui.tempPosition3:getPositionY()))
		self.ui.m_woodNode1:setPosition(cc.p(self.ui.tempPosition5:getPositionX(), self.ui.tempPosition5:getPositionY()))
		self.ui.m_fineIronNode:setPosition(cc.p(self.ui.tempPosition6:getPositionX(), self.ui.tempPosition6:getPositionY()))
		self.ui.m_itemNode1:setPosition(cc.p(self.ui.tempPosition7:getPositionX(), self.ui.tempPosition7:getPositionY()))
		 
		local tIcon = CCLoadSprite:call("getSF", string.format("%s.png",itemData.icon ))
			if tIcon then
				self.ui.itemIconSprite:setSpriteFrame(tIcon)
				CCCommonUtilsForLua:call('setSpriteMaxSize',self.ui.itemIconSprite, 38) 
			end

	elseif showFineIron > 0 then
 		self.ui.m_fineIronNode:setVisible(true)
 		self.ui.m_foodNode1:setPosition(cc.p(self.ui.tempPosition1:getPositionX(), self.ui.tempPosition1:getPositionY()))
		self.ui.m_ironNode1:setPosition(cc.p(self.ui.tempPosition2:getPositionX(), self.ui.tempPosition2:getPositionY()))
		self.ui.m_silverNode1:setPosition(cc.p(self.ui.tempPosition3:getPositionX(), self.ui.tempPosition3:getPositionY()))
		self.ui.m_woodNode1:setPosition(cc.p(self.ui.tempPosition4:getPositionX(), self.ui.tempPosition4:getPositionY()))
		self.ui.m_woodNode1:setPosition(cc.p(self.ui.tempPosition4:getPositionX(), self.ui.tempPosition4:getPositionY()))
	else
 		self.ui.m_fineIronNode:setVisible(false)
	end
	if showFineIron > total_fine_iron then
		self.m_fineIronEough = false
		self.ui.m_fineIronLabel1:setColor(redColor)
	else
		self.m_fineIronEough = true
		self.ui.m_fineIronLabel1:setColor(goldColor)
	end

	--luck day 显示资源减少
	local luckyDay = CLuckdayController:call("getInstance")
	if (luckyDay:call("checkLuckyDayType",3))then
	 	self.ui.m_woodLabel13:setVisible(true)
	 	self.ui.m_foodLabel13:setVisible(true)
	 	self.ui.m_ironLabel13:setVisible(true)
	 	self.ui.m_stoneLabel13:setVisible(true)

	 	self.ui.m_woodLabel13:setString(CC_ITOA_K(showWoodCost))
	 	self.ui.m_foodLabel13:setString(CC_ITOA_K(showFoodCost))
	 	self.ui.m_ironLabel13:setString(CC_ITOA_K(showIronCost))
	 	self.ui.m_stoneLabel13:setString(CC_ITOA_K(showStoneCost))

		self.ui.m_woodLabel12:setString(CC_ITOA_K(oldShowWoodCost))
	 	self.ui.m_foodLabel12:setString(CC_ITOA_K(oldShowFoodCost))
	 	self.ui.m_ironLabel12:setString(CC_ITOA_K(oldShowIronCost))
	 	self.ui.m_stoneLabel12:setString(CC_ITOA_K(oldShowStoneCost))

		if oldShowWoodCost > totalWood then
			self.ui.m_woodLabel12:setColor(redColor)
		else
			self.ui.m_woodLabel12:setColor(goldColor)
		end
		if oldShowFoodCost > totalFood then
			self.ui.m_foodLabel12:setColor(redColor)
		else
			self.ui.m_foodLabel12:setColor(goldColor)
		end
		if oldShowIronCost > totalIron then
			self.ui.m_ironLabel12:setColor(redColor)
		else
			self.ui.m_ironLabel12:setColor(goldColor)
		end
		if oldShowStoneCost > totalStone then
			self.ui.m_stoneLabel12:setColor(redColor)
		else
			self.ui.m_stoneLabel12:setColor(goldColor)
		end

		self.ui.m_luckySprite1:setVisible(true)
		self.ui.m_luckySprite2:setVisible(true)
		self.ui.m_luckySprite3:setVisible(true)
		self.ui.m_luckySprite4:setVisible(true)

		self.ui.m_luckySprite1:setScaleX(self.ui.m_woodLabel12:getContentSize().width / self.ui.m_luckySprite1:getContentSize().width)
		self.ui.m_luckySprite2:setScaleX(self.ui.m_foodLabel12:getContentSize().width / self.ui.m_luckySprite2:getContentSize().width)
		self.ui.m_luckySprite3:setScaleX(self.ui.m_ironLabel12:getContentSize().width / self.ui.m_luckySprite3:getContentSize().width)
		self.ui.m_luckySprite4:setScaleX(self.ui.m_stoneLabel12:getContentSize().width / self.ui.m_luckySprite4:getContentSize().width)
	 else
	 	self.ui.m_luckySprite1:setVisible(false)
		self.ui.m_luckySprite2:setVisible(false)
		self.ui.m_luckySprite3:setVisible(false)
		self.ui.m_luckySprite4:setVisible(false)

	 	self.ui.m_woodLabel13:setVisible(false)
	 	self.ui.m_foodLabel13:setVisible(false)
	 	self.ui.m_ironLabel13:setVisible(false)
	 	self.ui.m_stoneLabel13:setVisible(false)

	 	self.ui.m_woodLabel12:setString(CC_ITOA_K(showWoodCost))
	 	self.ui.m_foodLabel12:setString(CC_ITOA_K(showFoodCost))
	 	self.ui.m_ironLabel12:setString(CC_ITOA_K(showIronCost))
	 	self.ui.m_stoneLabel12:setString(CC_ITOA_K(showStoneCost))

		if showWoodCost > totalWood then
			self.ui.m_woodLabel12:setColor(redColor)
		else
			self.ui.m_woodLabel12:setColor(goldColor)
		end
		if showFoodCost > totalFood then
			self.ui.m_foodLabel12:setColor(redColor)
		else
			self.ui.m_foodLabel12:setColor(goldColor)
		end
		if showIronCost > totalIron then
			self.ui.m_ironLabel12:setColor(redColor)
		else
			self.ui.m_ironLabel12:setColor(goldColor)
		end
		if showStoneCost > totalStone then
			self.ui.m_stoneLabel12:setColor(redColor)
		else
			self.ui.m_woodLabel12:setColor(goldColor)
		end
	end

	--金币减少显示
	if CCCommonUtilsForLua:isFunOpenByKey("gold_less") and showGold < showMGold then
	 	
	 	self.ui.m_goldLabel:setString(CC_ITOA(showMGold))
	 	self.ui.m_goldLabel1:setString(CC_ITOA(showGold))
	 	self.ui.m_goldLabel1:setVisible(true)
	 	self.ui.m_goldLabel1:setPositionX(self.ui.m_goldLabel:getContentSize().width + self.ui.m_goldLabel:getPositionX() + goldTxtPosXDelta)

		self.ui.m_luckySprite:setVisible(true)
		self.ui.m_luckySprite:setScaleX(self.ui.m_goldLabel:getContentSize().width / self.ui.m_luckySprite:getContentSize().width)
	else
		self.ui.m_luckySprite:setVisible(false)
	 	self.ui.m_goldLabel1:setVisible(false)
	 	self.ui.m_goldLabel:setString(CC_ITOA(showGold))
	end
	
 	self.ui.m_timeLabel:setString(format_time(showTimeCost))

 	--作用号刷新
 	self.m_cnt = self:getCntProduction()
	if self.m_cnt>0 then
		self.ui.m_addNumLabel:setString(getLang("123511",CC_ITOA(self.m_cnt)))
	else
		self.ui.m_addNumLabel:setString("")
	end
end


function armyUpgradeView:refreshTop( )
 	-- 数量
 	self.ui.m_numLabel1:setString(CC_CMDITOAL(self.m_canTrainMaxNum))

 	local targetArmyInfo = GlobalData:call("getArmyInfoById", self.m_targetArmyId)
	self.ui.m_numLabel2:setString(CC_CMDITOAL(targetArmyInfo:getProperty("free") + targetArmyInfo:getProperty("march")))

 	--战力
 	local nowArmyInfo = GlobalData:call("getArmyInfoById", self.m_nowArmyId)
 	self.ui.m_aSprite1:setScaleX(nowArmyInfo:getProperty("attack") / self.m_iMaxAttack)
 	self.ui.m_dSprite1:setScaleX(nowArmyInfo:getProperty("defence") / self.m_iMaxDefense)
 	self.ui.m_hSprite1:setScaleX(nowArmyInfo:getProperty("health") / self.m_iMaxHp)

 	local fightTxt = getLang("105034")..": " .. string.format("%.1f",tonumber(nowArmyInfo:getProperty("power")))
 	self.ui.m_titleLabel1:setString(fightTxt)
 	self.ui.m_nameLabel1:setString(nowArmyInfo:call("getName"))

 	local num = CCCommonUtilsForLua:call("getPropById", self.m_nowArmyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    self.ui.m_levelNode1:removeAllChildren()
    self.ui.m_levelNode1:addChild(pic1)

    local icon = nil;
    local star = ArmyController:call("getInstance"):call("getStarlvById",self.m_nowArmyId);
    icon = SoldierIconCell:call("create", nowArmyInfo:call("getBodyIcon"), iconSize,self.m_nowArmyId,true,star,false);
    if nil ~= icon then
    	self.ui.m_picNode1:removeAllChildren()
	    self.ui.m_picNode1:addChild(icon);
	end
end

function armyUpgradeView:refreshNomal(  )
 	-- UI初始化
 	self.ui.m_nowLabel:setString(getLang("4249104"))
 	self.ui.m_yesLabel:setString(getLang("102104"))

	self.ui.m_aLabel1:setString(getLang("103600") .. ": ")
	self.ui.m_dLabel1:setString(getLang("103601") .. ": ")
	self.ui.m_hLabel1:setString(getLang("103605") .. ": ")
	self.ui.m_aLabel2:setString(getLang("103600") .. ": ")
	self.ui.m_dLabel2:setString(getLang("103601") .. ": ")
	self.ui.m_hLabel2:setString(getLang("103605") .. ": ")

 	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")

 	self.ui.m_woodLabel11:setString(CC_ITOA_K(totalWood))
 	self.ui.m_foodLabel11:setString(CC_ITOA_K(totalFood))
 	self.ui.m_ironLabel11:setString(CC_ITOA_K(totalIron))
 	self.ui.m_stoneLabel11:setString(CC_ITOA_K(totalStone))
	local toolInfo = ToolController:call("getToolInfoByIdForLua", FINE_IRON_ID) --精铁总数量
	local total_fine_iron = toolInfo:call("getCNT")
 	self.ui.m_fineIronLabel1:setString(CC_ITOA_K(total_fine_iron))

 	local targetArmyInfo = GlobalData:call("getArmyInfoById", self.m_targetArmyId)
 	self.ui.m_aSprite2:setScaleX(targetArmyInfo:getProperty("attack") / self.m_iMaxAttack)
 	self.ui.m_dSprite2:setScaleX(targetArmyInfo:getProperty("defence") / self.m_iMaxDefense)
 	self.ui.m_hSprite2:setScaleX(targetArmyInfo:getProperty("health") / self.m_iMaxHp)

 	local fightTxt = getLang("105034")..": " .. string.format("%.1f",tonumber(targetArmyInfo:getProperty("power")))
 	self.ui.m_titleLabel2:setString(fightTxt)
 	self.ui.m_nameLabel2:setString(targetArmyInfo:call("getName"))

 	local num = CCCommonUtilsForLua:call("getPropById", self.m_targetArmyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    self.ui.m_levelNode2:removeAllChildren()
    self.ui.m_levelNode2:addChild(pic1)

    local icon = nil;
    local star = ArmyController:call("getInstance"):call("getStarlvById",self.m_targetArmyId);
    icon = SoldierIconCell:call("create", targetArmyInfo:call("getBodyIcon"), iconSize,self.m_targetArmyId,true,star,false);
    if nil ~= icon then
    	self.ui.m_picNode2:removeAllChildren()
	    self.ui.m_picNode2:addChild(icon);
	end
end

function armyUpgradeView:getNowMaxADH(  )
	self.m_iMaxAttack = 10
	self.m_iMaxDefense = 10
	self.m_iMaxHp = 10
	self.m_cellTbl = {}

	for k,v in pairs(self.m_sourceObj) do
		if nil ~= self.m_armyList[k] and k ~= self.m_targetArmyId then
			self.m_cellTbl[k] = v
		end
		local armyId = k
		local armyInfo = GlobalData:call("getArmyInfoById", armyId)
		
		local attack = armyInfo:getProperty("attack")
		local defense = armyInfo:getProperty("defence")
		local health = armyInfo:getProperty("health")

		if (attack > self.m_iMaxAttack) then self.m_iMaxAttack = attack end
		if (defense > self.m_iMaxDefense) then self.m_iMaxDefense = defense end
		if (health > self.m_iMaxHp) then self.m_iMaxHp = health end
	end

	--排序
    -- table.sort( self.m_cellTbl, function(a, b)
    --     return (tonumber(a.armyId) or 0) < (tonumber(b.armyId) or 0)
    -- end)
end

function armyUpgradeView:initSliderEditBox(  )
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
	self.m_editBox:setPlaceHolder("1")
	if self.m_canTrainMaxNum <= 0 then
		self.m_editBox:setPlaceHolder("1")
	end
	self.m_editLastTime = "0"--控制数字输出
	sliderMin = 1
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then
		elseif tostring(pSender) == "return" then
			if self.m_editBox:getText() ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_canTrainMaxNum), sliderMin)
				self.m_nowSoldierNum = num
				self.m_controlSlider:setValue(self.m_nowSoldierNum)
				self:moveSlider(self.m_nowSoldierNum)
			end
		elseif tostring(pSender) == "changed" then
			if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
				self.m_editBox:setText(self.m_editLastTime)
			end
			self.m_editLastTime = self.m_editBox:getText()
			if tonumber(self.m_editBox:getText()) ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_canTrainMaxNum), sliderMin)
				self.m_nowSoldierNum = num
				self.m_controlSlider:setValue(self.m_nowSoldierNum)
				self:moveSlider(self.m_nowSoldierNum)
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB)
	self.ui.m_editNode:addChild(self.m_editBox)

	--滑动条
	local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
	local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setContentSize(self.ui.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 1 )
	self.m_controlSlider:setMaximumValue( tonumber(self.m_canTrainMaxNum) )
	self.m_controlSlider:call("setProgressScaleX", 280 / progImg:getContentSize().width)
	--注册
  	local function valueChanged(pSender)
	    if nil == pSender then
	        return
	    end           
	    local pControl = pSender
	    local changedInt = math.ceil(pControl:getValue())
	    self.m_editBox:setText(tostring(changedInt));
	    self.m_nowSoldierNum = changedInt
		self:moveSlider(self.m_nowSoldierNum)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.ui.m_barNode:addChild(self.m_controlSlider)
end

function armyUpgradeView:moveSlider( num )
	if self.m_nowSoldierNum > 0 then
		self:refreshUI()
	end
end

function armyUpgradeView:onSubButtonClick(  )
	self:changeValue(-1)
end

function armyUpgradeView:onAddButtonClick(  )
	self:changeValue(1)
end

function armyUpgradeView:changeValue( delta )
	local num = self.m_controlSlider:getValue()
	num = num + delta
	if num <= self.m_canTrainMaxNum and num >= 1 then
		self.m_controlSlider:setValue(num)
		self.m_nowSoldierNum = num
	end
end	

function armyUpgradeView:getSoldierList( buildingLevel, openArms )
	-- 从高到低遍历，找出能升级的最高等级士兵id
    -- 注意的是：p6兵不可以升级，但是这里并不需要特殊处理，因为普通造兵界面不存在p6兵（new_arms=1的兵），只有戒律大厅才可以造p6兵
    local armyIds = ArmyController:call("getInstance"):call("getCreateSoldierIds",tostring(openArms),false)
    local upgradeMaxId = "";
    local tempArmyList = {}
    for index = #armyIds,1, -1 do
        local curIds = armyIds[index]
        local armyList = GlobalData:call("shared"):getProperty("armyList")
        local ainfo = armyList[curIds]
        if not ainfo:call("isNewArms") and not ainfo:call("isLocked",tonumber(buildingLevel)) then
        	tempArmyList[curIds] = curIds
            upgradeMaxId = curIds
        end
    end
    return tempArmyList
end

function armyUpgradeView:minusCntProduction()
	ToolController:call("minusCntProductionForLua","9600")
end

function armyUpgradeView:getCntProduction(  )
	return ToolController:call("getCntProductionForLua", "9600")
end

function armyUpgradeView:showLimitView(  )
	self.ui.m_luckySprite1:setVisible(false)
	self.ui.m_luckySprite2:setVisible(false)
	self.ui.m_luckySprite3:setVisible(false)
	self.ui.m_luckySprite4:setVisible(false)
	self.ui.m_luckySprite:setVisible(false)

	self.ui.m_nowButton:setEnabled(false)
	self.ui.m_yesButton:setEnabled(false)
	self.ui.m_reButton:setEnabled(false)

	self.m_iMaxAttack = 0
	self.m_iMaxDefense = 0
	self.m_iMaxHp = 0
	self.m_canTrainMaxNum = 0
	self.m_nowSoldierNum = self.m_canTrainMaxNum

	self.m_targetArmyId = self.m_nowArmyId
	self:refreshNomal()

    self:initSliderEditBox()
    self.m_controlSlider:setEnabled(false)
    self:refreshTop()
end

return armyUpgradeView

