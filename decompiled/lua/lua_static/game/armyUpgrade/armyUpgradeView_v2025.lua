local armyUpgradeView_v2025 = class("armyUpgradeView_v2025", function()
    return PopupBaseView:create()
end
)
armyUpgradeView_v2025.__index = armyUpgradeView_v2025

local ArmyManager = require("game.army.ArmyController")
local FINE_IRON_ID = 211508
local goldTxtPosXDelta = 10
local redColor = cc.c3b(255, 0, 0)
local goldColor = cc.c3b(137, 137, 137)
local enoughColor = cc.c3b(124, 230, 87)
local iconSize = 320

local  resIcon = {
	["1"] = "ui_wood.png",
	["2"] = "ui_food.png",
	["3"] = "ui_iron.png",
	["4"] = "ui_silver.png",
	["211508"] = "item1133.png",
}
--资源消耗node
local ConsumNode = class("ConsumNode",cc.Node)

local Glory6Manager = require("game.Glory6.Glory6Manager")
local AngelArmyController = require("game.army.angel.AngelArmyController").getInstance()

function armyUpgradeView_v2025:create(sourceArmyId, buildLevel, openArms)
    dump("armyUpgradeView_v2025:create")
	CCLoadSprite:call("loadDynamicResourceByName", "SoldierRecruitment_slow_face")
	local view = armyUpgradeView_v2025.new()
    Drequire("game.armyUpgrade.armyUpgradeView_v2025_ui"):create(view, 0)
	if view:initView(sourceArmyId, buildLevel, openArms) == false then
		return nil
	end
  	return view
end


function armyUpgradeView_v2025:initConsumNode()
	
	self.m_consumNode =  {}
    self.m_consumList  = {1,2,3,4,211508}
	self.m_refreshConsumNode = true 
	--这里不管如何  初始化5个 节点
	for index = 1,#self.m_consumList do 
		local resType = self.m_consumList[index]
		local node = ConsumNode:create(resType)
		self.m_consumNode[tostring(resType)] = node
		self.ui.m_resNode:addChild(node)
	end 	
end 

--目前只针对于 物品道具，只能放到数组最后一个
function armyUpgradeView_v2025:addConsumNode(resType)
     if #self.m_consumList > 5 then --只有一个，删除掉第六个
        local selfRestype = self.m_consumList[6]

		if  selfRestype ~= resType then 
			if  self.m_consumNode[tostring(selfRestype)]  then 
				self.m_consumNode[tostring(selfRestype)]:removeFromParent()
			end 
			table.remove(self.m_consumList,6)
		end 
		
	 end 

	 if #self.m_consumList == 5 then
		local node = ConsumNode:create(resType)
		self.m_consumNode[tostring(resType)] = node
		self.ui.m_resNode:addChild(node)
		table.insert(self.m_consumList,resType)
	 end
	

end 
function armyUpgradeView_v2025:initView(sourceArmyId, buildLevel, openArms)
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
   
	self:initConsumNode()
	self:refreshConsumLayout()
	-- local viewSize = self:getContentSize()
	-- local maxHeight = 1020
	-- if viewSize.height > maxHeight then
	-- 	self.ui.m_moveNode:setPositionY(viewSize.height - maxHeight)
	-- end
    return true
end

function armyUpgradeView_v2025:onEnterFrame()
	local luckyDay = CLuckdayController:call("getInstance")
	if (luckyDay:call("checkLuckyDayType",3))then
		self.ui.m_luckLabel:setVisible(true)
		self.ui.m_luckLabel:setString(luckyDay:call("getLuckyDayEffectDialog"))
	else
		self.ui.m_luckLabel:setVisible(false)
	end
end

function armyUpgradeView_v2025:onEnter()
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

    dump("armyUpgradeView_v2025:onEnter")
end

function armyUpgradeView_v2025:onExit()
	unregisterScriptObserver(self, "ArmyUpgrade_select_back")
	unregisterScriptObserver(self, "ArmyUpgrade_getInfo_back")
	unregisterScriptObserver(self, "ArmyUpgrade_back")
	self:getScheduler():unscheduleScriptEntry(self.entry)
    dump("armyUpgradeView_v2025:onExit")
end

function armyUpgradeView_v2025:onTouchBegan(x, y)
	if touchInside(self.ui.node_touchSelect, x, y) then
		self:onReButtonClick()
	end
    return true
end

function armyUpgradeView_v2025:onTouchMoved(x, y)
end

function armyUpgradeView_v2025:onTouchEnded(x, y)
end

function armyUpgradeView_v2025:onNowButtonClick(  )
	if not self.m_fineIronEough then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5000088"))
	else
		ArmyController:armyUpgrade(self.m_nowArmyId, self.m_targetArmyId, self.m_nowSoldierNum, true)
	end
end

function armyUpgradeView_v2025:onYesButtonClick(  )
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

function armyUpgradeView_v2025:confirm(  )
	ArmyController:armyUpgrade(self.m_nowArmyId, self.m_targetArmyId, self.m_nowSoldierNum, false)
	PopupViewController:call("removeAllPopupView")
end

function armyUpgradeView_v2025:onHelpReturnClick(  )
	LuaController:call("showFAQ","45296")
end

function armyUpgradeView_v2025:onReButtonClick(  )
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
    
	local view = Drequire("game.armyUpgrade.armyUpgradeSelectView_v2025"):create(tempTbl)
	PopupViewController:addPopupView(view)
end
--------------------------------------refresh------------------------------------
function armyUpgradeView_v2025:refreshUpdataData( param )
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
		self.m_targetData = self.m_sourceObj[self.m_targetArmyId]
		self.m_canTrainMaxNum =  self:getCanTrainMaxNum()
		 --number(self.m_targetData.canTrainMaxNum) or 0
		self.m_nowSoldierNum = self.m_canTrainMaxNum
		self:getNowMaxADH()
	    self.m_controlSlider:setMaximumValue(tonumber(self.m_canTrainMaxNum))
	end

	self:refreshNomal()

    self.m_controlSlider:setValue(self.m_nowSoldierNum)
end


function armyUpgradeView_v2025:getCanTrainMaxNum(  )
	
    local  num = 0
	if self.m_targetData and self.m_targetData.canTrainMaxNum and self.m_targetData.canTrainMaxNum ~= "" then 

	  num = tonumber(self.m_targetData.canTrainMaxNum) 
	else 
       if self.m_nowData and self.m_nowData.canTrainMaxNum and self.m_nowData.canTrainMaxNum ~= "" then 

	    num = tonumber(self.m_nowData.canTrainMaxNum)
		end 
	end 


	if num < 0 then
		num = 1
	end 

    return num
end 
function armyUpgradeView_v2025:parseInfoData( param )
	local data = dictToLuaTable(param)
	if nil == data or nil == data.sourceObj or nil == data.sourceObj[self.m_nowArmyId] then
		self:showLimitView()
		return false
	end
	self.m_sourceObj = data.sourceObj
	self.m_targetArmyId = data.targetArmyId
	self.m_nowData = self.m_sourceObj[self.m_nowArmyId]
	self.m_targetData = self.m_sourceObj[self.m_targetArmyId]
	self.m_canTrainMaxNum = self:getCanTrainMaxNum()
	self.m_nowSoldierNum = self.m_canTrainMaxNum

	self:getNowMaxADH()
	self:refreshNomal()

    self:initSliderEditBox()
    self.m_controlSlider:setValue(self.m_nowSoldierNum)
end

function armyUpgradeView_v2025:refreshSelect( params )
	local tbl = dictToLuaTable(params)
	if tbl and tbl.m_nowArmyId then
		self.m_nowArmyId = tbl.m_nowArmyId
		self.m_nowData = self.m_sourceObj[self.m_nowArmyId]
		self.m_targetData = self.m_sourceObj[self.m_targetArmyId]
		self.m_canTrainMaxNum = self:getCanTrainMaxNum()
		self.m_nowSoldierNum = self.m_canTrainMaxNum
		self.m_controlSlider:setMaximumValue( tonumber(self.m_canTrainMaxNum) )
	    -- self.m_controlSlider:setValue(self.m_nowSoldierNum)
	end
end
function armyUpgradeView_v2025:refreshUI( )
	self:refreshMiddleButton()
	self:refreshTop()
end


function armyUpgradeView_v2025:getItemsData( data )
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

function armyUpgradeView_v2025:refreshConsumLayout( )
  
	if not self.m_refreshConsumNode then
		return
	end
	
	local tmp = {}
	for index = 1, #self.m_consumList do
		local resType = self.m_consumList[index]
		local node = self.m_consumNode[tostring(resType)]
		if node then
			node:setVisible(false)
			if node:getNodeView()then
				table.insert(tmp,resType)
			end 
		end 
	end 
	
	local nodeNum =  #tmp
    
	
	
    local  gap = 20 
	local nodeWidth = 80
	local totalWidth = (nodeWidth * nodeNum) + (gap * (nodeNum - 1))
	 local startX = -totalWidth / 2 + nodeWidth / 2  -- 相对于父节点中心的左侧起始位置

	for index = 1, #tmp do
		local resType = tmp[index]
		local node = self.m_consumNode[tostring(resType)]
		if node then
			local xPos = startX + (index - 1) * (nodeWidth + gap)
			node:setPositionX(xPos)
			node:setVisible(true)
		end 
	end 
end  
function armyUpgradeView_v2025:refreshMiddleButton( )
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
	self.itemEough = true
	if itemData then
		showItemCost = math.ceil((itemData.costNum * self.m_nowSoldierNum))
		self:addConsumNode(tonumber(itemData.id) )
		self.m_consumNode[tostring(itemData.id)]:refreshCell(showItemCost,showItemCost,false)
		self.itemEough = (itemData.total >= showItemCost)
	end 
	--时间
	showTimeCost = math.ceil((self.m_targetData.timeCost * targetMulty - self.m_nowData.timeCost * sourceMulty) * self.m_nowSoldierNum * ArmyManager.m_timeUpgradeMulty / 1000)
    
	if showTimeCost <3 then 
		showTimeCost = 3
	end 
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

	self.m_fineIronEough =  (not (showFineIron > total_fine_iron )) 
	
	--luck day 显示资源减少
	local luckyDay = CLuckdayController:call("getInstance")
	local  isLuckyDay = luckyDay:call("checkLuckyDayType",3)
    self.m_consumNode["1"]:refreshCell(oldShowWoodCost, showWoodCost,isLuckyDay) 	
	self.m_consumNode["2"]:refreshCell(oldShowFoodCost, showFoodCost,isLuckyDay)
	self.m_consumNode["3"]:refreshCell(showIronCost, showIronCost,isLuckyDay)
    self.m_consumNode["4"]:refreshCell(oldShowStoneCost, showStoneCost,isLuckyDay)

	--self.m_consumNode["3"]:refreshCell(oldShowStoneCost, showStoneCost,isLuckyDay)
--	self.m_consumNode["4"]:refreshCell(showIronCost, showIronCost,isLuckyDay)
	self.m_consumNode["211508"]:refreshCell(showFineIron, showFineIron,isLuckyDay)

    -- 这里排序 如果已经调整好了就不排序了，只有切换的时候才排序
   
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

	self:refreshConsumLayout()
end


function armyUpgradeView_v2025:refreshTop( )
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
   -- icon = SoldierIconCell:call("create", nowArmyInfo:call("getBodyIcon"), iconSize,self.m_nowArmyId,true,0,false);
	local icon = CCLoadSprite:call("createSprite",nowArmyInfo:call("getBodyIcon"))
	CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize)
    icon:setAnchorPoint(ccp(0.5,0))
   
    if nil ~= icon then
		if self.m_nowArmyId  == "57580818" then 
			icon:setScale(0.8)
		end 
    	self.ui.m_picNode1:removeAllChildren()
	    self.ui.m_picNode1:addChild(icon);
	end

	self.ui.m_pLabelStar1:setString(star)
end

function armyUpgradeView_v2025:refreshNomal(  )
 	-- UI初始化
 	self.ui.m_nowLabel:setString(getLang("4249104"))
 	self.ui.m_yesLabel:setString(getLang("102104"))

	self.ui.m_aLabel1:setString(getLang("103600") .. ": ")
	self.ui.m_dLabel1:setString(getLang("103601") .. ": ")
	self.ui.m_hLabel1:setString(getLang("103605") .. ": ")
	self.ui.m_aLabel2:setString(getLang("103600") .. ": ")
	self.ui.m_dLabel2:setString(getLang("103601") .. ": ")
	self.ui.m_hLabel2:setString(getLang("103605") .. ": ")
   
	self.m_refreshConsumNode = true 
 	-- local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	-- local totalWood = resourceInfo:call("totalWood")
	-- local totalStone = resourceInfo:call("totalStone")
	-- local totalIron = resourceInfo:call("totalIron")
	-- local totalFood = resourceInfo:call("totalFood")

 	-- self.ui.m_woodLabel11:setString(CC_ITOA_K(totalWood))
 	-- self.ui.m_foodLabel11:setString(CC_ITOA_K(totalFood))
 	-- self.ui.m_ironLabel11:setString(CC_ITOA_K(totalIron))
 	-- self.ui.m_stoneLabel11:setString(CC_ITOA_K(totalStone))
	local toolInfo = ToolController:call("getToolInfoByIdForLua", FINE_IRON_ID) --精铁总数量
	local total_fine_iron = toolInfo:call("getCNT")
 	--self.ui.m_fineIronLabel1:setString(CC_ITOA_K(total_fine_iron))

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
 --   icon = SoldierIconCell:call("create", targetArmyInfo:call("getBodyIcon"), iconSize,self.m_targetArmyId,true,0,false);
	local icon = CCLoadSprite:call("createSprite",targetArmyInfo:call("getBodyIcon"))
	CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize)

	
    icon:setAnchorPoint(ccp(0.5,0))
    if nil ~= icon then
		if self.m_targetArmyId  == "57580818" then 
			icon:setScale(0.8)
		end 
    	self.ui.m_picNode2:removeAllChildren()
	    self.ui.m_picNode2:addChild(icon);
	end
	self.ui.m_pLabelStar2:setString(star)
end

function armyUpgradeView_v2025:getNowMaxADH(  )
	self.m_iMaxAttack = 10
	self.m_iMaxDefense = 10
	self.m_iMaxHp = 10
	self.m_cellTbl = {}

	for k,v in pairs(self.m_sourceObj) do
		if nil ~= self.m_armyList[k] and k ~= self.m_targetArmyId then
			self.m_cellTbl[k] = v
		end
		
		local armyId = k
		--local armyInfo = GlobalData:call("getArmyInfoById", armyId)
		local attack =  tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId,"attack"))  or 0
		local defense = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId,"defence"))  or 0
		local health = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId,"health"))  or 0
		

		if (attack > self.m_iMaxAttack) then self.m_iMaxAttack = attack end
		if (defense > self.m_iMaxDefense) then self.m_iMaxDefense = defense end
		if (health > self.m_iMaxHp) then self.m_iMaxHp = health end
	end

	--排序
    -- table.sort( self.m_cellTbl, function(a, b)
    --     return (tonumber(a.armyId) or 0) < (tonumber(b.armyId) or 0)
    -- end)
end

function armyUpgradeView_v2025:initSliderEditBox(  )
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")  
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
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png") 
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

function armyUpgradeView_v2025:moveSlider( num )
	if self.m_nowSoldierNum > 0 then
		self:refreshUI()
	end
end

function armyUpgradeView_v2025:onSubButtonClick(  )
	self:changeValue(-1)
end

function armyUpgradeView_v2025:onAddButtonClick(  )
	self:changeValue(1)
end

function armyUpgradeView_v2025:changeValue( delta )
	local num = self.m_controlSlider:getValue()
	num = num + delta
	if num <= self.m_canTrainMaxNum and num >= 1 then
		self.m_controlSlider:setValue(num)
		self.m_nowSoldierNum = num
	end
end	

function armyUpgradeView_v2025:getSoldierList( buildingLevel, openArms )
	-- 从高到低遍历，找出能升级的最高等级士兵id
    -- 注意的是：p6兵不可以升级，但是这里并不需要特殊处理，因为普通造兵界面不存在p6兵（new_arms=1的兵），只有戒律大厅才可以造p6兵

	 
	
	

    local armyIds = ArmyController:call("getInstance"):call("getCreateSoldierIds",tostring(openArms),false)

	local ji_buildKey = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY)
	local ji_buildInfo = FunBuildController:call("getFunbuildForLua", ji_buildKey)
	if ji_buildInfo then 

		     local ji_open_arms = ji_buildInfo:getProperty("open_arms")
		
	         local angel_army = CCCommonUtilsForLua:call("getPropByIdGroup","building", tostring(FUN_BUILD_NEWARMY) , "angel_army")
	         local night_army = CCCommonUtilsForLua:call("getPropByIdGroup","building", tostring(FUN_BUILD_NEWARMY) , "night_army")
            
			if angel_army and angel_army ~= "" then
				ji_open_arms = string.format("%s|%s", ji_open_arms, angel_army)
			end

			if night_army and night_army ~= "" then
				ji_open_arms = string.format("%s|%s", ji_open_arms, night_army)
			end

			ArmyController:call("getInstance"):call("getCreateSoldierIds",ji_open_arms,false)

	end 


    local upgradeMaxId = "";
    local tempArmyList = {}
    for index = #armyIds,1, -1 do
        local curIds = armyIds[index]
        local armyList = GlobalData:call("shared"):getProperty("armyList")
        local ainfo = armyList[curIds]

		local bLevel = buildingLevel
		
		if self:isGlory6(curIds) then 
			local buildingId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY)
			  local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", curIds, "level")) 
				if level == 13 then
					isLocked =  Glory6Manager.checkIsUnLock(curIds) or (Glory6Manager.isNewArmyBuildUnlock() == false)
				elseif level == 14 then
					isLocked =   (Glory6Manager.checkIsUnLock(curIds) or (not AngelArmyController:isUnlock())) 
				end 

                if not isLocked then
					tempArmyList[curIds] = curIds
					upgradeMaxId = curIds
                end
		else 
          if not ainfo:call("isLocked",tonumber(buildingLevel)) then
        	tempArmyList[curIds] = curIds
            upgradeMaxId = curIds
          end
		end 
       -- if not ainfo:call("isNewArms") and not ainfo:call("isLocked",tonumber(bLevel)) then
	  
    end
    return tempArmyList
end


function armyUpgradeView_v2025:isGlory6(armyId)

	local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "level")) 
    
	if level == 13 or level == 14 then
		return true
	end
	return false

end 


function armyUpgradeView_v2025:getBuildLevel(buildingId)
	--local buildingId = self:getBuildId()
	local buildInfo = FunBuildController:call("getFunbuildForLua", buildingId)
    local buildingStarLv = buildInfo:getProperty("starNum")

	local buildingLevel = buildInfo:getProperty("level") + buildingStarLv
     
	return buildingLevel
end 	
function armyUpgradeView_v2025:minusCntProduction()
	ToolController:call("minusCntProductionForLua","9600")
end

function armyUpgradeView_v2025:getCntProduction(  )
	return ToolController:call("getCntProductionForLua", "9600")
end

function armyUpgradeView_v2025:showLimitView(  )
	-- self.ui.m_luckySprite1:setVisible(false)
	-- self.ui.m_luckySprite2:setVisible(false)
	-- self.ui.m_luckySprite3:setVisible(false)
	-- self.ui.m_luckySprite4:setVisible(false)
	-- self.ui.m_luckySprite:setVisible(false)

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

function ConsumNode:create(resType)
	  
    local view = ConsumNode:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ConsumNode_v2025.ccbi",0,nil,true,{"onClickItem2Add"})
	if view:initView(resType) then
		return  view
	end 
	
	return nil 
end  

function ConsumNode:initView(resType)
	self.resType = resType
	self:initTouchHandle()
    self:setIcon()
	
	if tonumber(resType) > 5 and tonumber(resType) ~= FINE_IRON_ID then
		self.ui.m_btnItem2Add:setVisible(true)
	else 
		self.ui.m_btnItem2Add:setVisible(false)
	end 
	return true 
end 

function ConsumNode:initTouchHandle()

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

end 

function ConsumNode:getNodeView()

	if  not self.costNum then 
		return false 
	end 
	if self.resType <= 5 then
		return true 
	end 

	
	return self.costNum > 0
end 

function ConsumNode:onClickItem2Add()

	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.resType)
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

function ConsumNode:setIcon()
	if  self.resType <= 5 then 
		local frame = CCLoadSprite:call("getSF", resIcon[tostring(self.resType)])
		if frame then
			self.ui.m_icon:setSpriteFrame(frame)
		end
	else 
		local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",tostring(self.resType),"icon")
		if iconName and iconName ~= "" then 
			local frame = CCLoadSprite:call("getSF", iconName..".png")
			self.ui.m_icon:setSpriteFrame(frame)
		end 
	end 
	CCCommonUtilsForLua:call("setSpriteMaxSize",self.ui.m_icon, 51, true)
end 


function ConsumNode:getTotalNum()
	local num = 0
	if self.resType < 5 then
		local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
		if self.resType == 1 then
			num = resourceInfo:call("totalWood")
		elseif self.resType == 2 then
			num =resourceInfo:call("totalFood")
		elseif self.resType == 3 then
			
			num = resourceInfo:call("totalIron")
		elseif self.resType == 4 then
			--num = resourceInfo:call("totalIron")
			num =  resourceInfo:call("totalStone")
		end 
	else
		local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.resType) ) --精铁总数量
		local total = toolInfo:call("getCNT")
		num = total
	end 
	return num
end 
--Common/Common_1.plist|technology_11.png
--木 粮 铁 银 精铁 道具
function ConsumNode:refreshCell(costNum,discountNum,isLuckyDay)
     	
	local totalNum = self:getTotalNum()

	discountNum = math.max(discountNum,0)
    costNum = math.max(costNum,0)

    self.ui.m_lable1:setString(CC_ITOA_K(totalNum)) 
    self.costNum  = costNum or 0
	
	local label2Num = isLuckyDay and discountNum or costNum
	self.ui.m_lable2:setString(CC_ITOA_K(costNum)) 
	self.ui.m_lable3:setString(CC_ITOA_K(discountNum)) 
    

	self.ui.m_lucky:setVisible(isLuckyDay )
	self.ui.m_lable3:setVisible(isLuckyDay)
	
	if self.resType == FINE_IRON_ID then
		self.ui.m_lucky:setVisible(false )
		self.ui.m_lable3:setVisible(false)
	end 
    
	self.isEnough =  label2Num <= totalNum

	if isLuckyDay and self.resType < 5 then 
		self.ui.m_lable2:setColor( goldColor )
		self.ui.m_lable3:setColor(self.isEnough and enoughColor or redColor)
	else 
		self.ui.m_lable2:setColor(self.isEnough and enoughColor or redColor)
	end 

	--self.ui.m_lable2:setColor(self.isEnough and goldColor or redColor)
	
end 
function ConsumNode:setSelectFun(fun)
	self.selectFun = fun
end 


function ConsumNode:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
	if  isTouchInsideVis(self.ui.m_pLayerTouch,x,y) then 
		return true
	end 
    return false  
end

function ConsumNode:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function ConsumNode:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

	if self.selectFun then 
		self.selectFun(self.index)
	end 

end 

return armyUpgradeView_v2025

