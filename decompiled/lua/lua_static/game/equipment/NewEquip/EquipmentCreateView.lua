local EquipmentCreateView = class("EquipmentCreateView", function() return PopupBaseView:call("create") end)
EquipmentCreateView.__index = EquipmentCreateView

local EquipmentSelCell = class("EquipmentSelCell", function (  )
	return cc.TableViewCell:create()
end)
CHANGE_MATE_SEL = "change.mate.sel"
CHANGE_PAPER_SEL = "change.paper.sel"
EQUIP_CREATE_END = "equip.create.end"
Color = {
	WHITE = 1,
	GREEN = 2,
	BLUE = 3,
	PURPLE = 4,
	ORANGE = 5,
	GOLDEN = 6,
}
Rate = {
	RATE1 = 1,
	RATE2 = 2,
	RATE5 = 3,
	-- RATE4 = 4,
}
local equipCellOffset = 200
function EquipmentCreateView:create( itemId )
	-- MyPrint("EquipmentCreateView:create itemId",itemId)
	local ret = EquipmentCreateView.new()
    Drequire("game.equipment.NewEquip.EquipmentCreateView_ui"):create(ret, 0)
    if ret:initView(itemId) == false then
        return nil
    end
    return ret
end

function EquipmentCreateView:initView( itemId )
	-- MyPrint("EquipmentCreateView initview!!!!!!")
	local buildId = FunBuildController:call("getInstance"):call("getMaxLvBuildByType", FUN_BUILD_FORGE)
	if buildId == 0 then 
		 MyPrint("initView over2!!!!!")
		return
	end
	self.ui.m_bellowNode:setPositionY(0)
	local toolInfos = ToolController:call("getInstance"):getProperty("m_toolInfos")
	-- dump(toolInfos, "toolInfos~~~~~~")
	local buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(buildId))
	self.buildInfo = buildInfo
	local bdPara1 = tonumber(buildInfo:getProperty("para")[1])
	local bdPara2 = tonumber(buildInfo:getProperty("para")[2])
	self:setIsHDPanel(true)
	CCLoadSprite:call("doResourceByCommonIndex", 100, true)
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	CCLoadSprite:call("doResourceByCommonIndex", 306, true)
	CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_GOODS)
	CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
	self.m_itemId = tonumber(itemId) - tonumber(itemId) %10 +5
	self.m_subGuideKey = -1
	self.m_selMates = {}
	self.m_tmpEquips = ""
	self._isUUid = true
	self.m_startPt = ccp(0, 0)
	self.m_curNeedNum = 0
	self.m_myEquips = {}
	self.m_myOnEquips = {}
	self.m_flyArrow = CCLoadSprite:createSprite("UI_hand.png")
	self.m_flyArrow:setAnchorPoint(ccp(0, 0))
	self.m_flyArrow:setRotation(90)
	self.m_flyArrow:setVisible(true)
	self.ui.m_handNode:addChild(self.m_flyArrow)
	self.ui.m_handNode:setVisible(false)
	self.m_selNodePosX = self.ui.m_selNode:getPositionX()
	self.ui.m_selNode:setVisible(false)
	self.ui.m_selNode:setPositionX(self.ui.m_selNode:getPositionX() + 10000)
	self.ui.m_desNode:setVisible(false)
	self.m_idx = 0
	self.m_stoneId = 0 -- 黑曜石id
	self.m_rateStatus = Rate.RATE1
	self.m_rateNum = 1
	self.m_paperData = {}
	self.m_selectNum = 0--特殊材料传数量
	self.m_touchLock = false
	self.ui.m_doubleLabel:setString("1x")
	self.ui.m_stoneLabel:setString("X1")
	self.m_stoneLeft = 0
	self.m_ironRate = 1
	self.m_slot = {}
	self.m_slot[1] = {id = "", num = 0}
	self.m_slot[2] = {id = "", num = 0}
	self.m_slot[3] = {id = "", num = 0}
	self.m_slot[4] = {id = "", num = 0}
	self.m_new_equip_list_v1 = CCCommonUtilsForLua:isFunOpenByKey("new_equip_list_v1")

	if tonumber(CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "reform")) == 1 then -- 是否为改装
		self.isReform = true
	else
		self.isReform = false
	end
	
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	local listSize = self.ui.m_infoList:getContentSize()
	listSize = CCSize(listSize.width, listSize.height + equipCellOffset)
	self.ui.m_infoList:setContentSize(listSize)
	self.itemBgSize = self.ui.m_itemBg:getContentSize()
	self.listSize = listSize

	self.m_tabView = require("game.utility.TableViewMultiCol").new(listSize)
    self.m_tabView:setDelegate(delegate)
   	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_infoList:addChild(self.m_tabView)

	self.m_popLayer = cc.Layer:create()
	self.m_smokeLayer = cc.Layer:create()
	self.ui.m_particleNode:addChild(self.m_smokeLayer)

	self.ui.m_getMoreBtn:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getMoreBtn, getLang("119039"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, getLang("119006"))
	if self.isReform then
		self:setTitleName(getLang("221028"))
	else
		self:setTitleName(getLang("119012"))
	end
	self.ui.m_speedMsgLabel:setString(getLang("104903"))
	self.ui.m_speedNode:setVisible(false)
	local buildUUid = buildInfo:getProperty("uuid")
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)

	self.m_matMap = {}
	for i=1, 4 do 
		local tmp = CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "material"..tostring(i))
		local tmpVec = string.split(tmp, ";")
		if #tmpVec == 2 then
			self.m_matMap[i] = {id = tmpVec[1], num = tonumber(tmpVec[2])}
		end
	end
	if nil == eInfo then
		MyPrint("No eInfo!!!", self.m_itemId)
		return
	end
	-- local strName = getLang(eInfo:call("getName")) .. " " .. getLang("102203") .. " " .. tostring(eInfo:call("getLevel"))
	local strName = string.join('', getLang(eInfo:call("getName")), " ", getLang("102203"), " ", tostring(eInfo:call("getLevel")))
	-- MyPrint("EquipmentCreateView:initView strName", strName)
	self.ui.m_nameLabel:setString(strName)
	
	local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
	local icon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_EQUIP)
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 130, true)
	self.ui.m_newEIconNode:addChild(icon)
	local st = CCCommonUtilsForLua:call("isFlip")
	self.m_colorCellMap = {}

	for i = Color.WHITE, Color.GOLDEN do 
		local colorCell = Drequire("game.equipment.NewEquip.NewEquipMentCreateColorCell"):create(i)
		colorCell:setPosition(i * 100 - 100, 0)
		if st then 
			colorCell:setPosition((Color.GOLDEN - i) * 100, 0)
		end
		self.ui.m_colorBarNode:addChild(colorCell)
		self.m_colorCellMap[i] = colorCell
	end

	local tmp_costRes = 0
	self.m_costRes = 0
	self.m_isEnough = true
	
	self.ui.m_costNode:setVisible(false)
	self.ui.m_barNode:setVisible(false)
	self.ui.m_percentNode:setVisible(false)
	self.ui.m_equipCrtBtn:setVisible(false)
	self.ui.m_errorLabel:setString(getLang("119020"))
	self.ui.m_errorLabel:setVisible(true)
	self.ui.m_forgeInnerNode1:setVisible(false)
	self.ui.m_tipBtn:setVisible(false)
	self.ui.m_tipBtn:setEnabled(false)


	if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "suit_id")) == nil or tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "suit_id")) == 0 then
		if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) == 0 or tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) == nil then
			self.ui.m_pNode4:setVisible(false) -- 只有套装散件和精良装备可以放置黑曜石
		end
	end

    -- 怀旧服屏蔽黑曜石
    if GlobalDataCtr.checkIsGreenServer() then
        self.ui.m_pNode4:setVisible(false)
    end

	local resCostVec = {}
	resCostVec = CCCommonUtilsForLua:splitString(eInfo:call("getCost"), ";")
	-- dump(resCostVec,"resCostVec~~~~~~~")
	if #resCostVec == 2 then 
		tmp_costRes = tonumber(resCostVec[2])
		-- bdPara2 + CCCommonUtilsForLua:call("getEffectValueByNum",203)


		-- MyPrint("bdPara2~~~~~",bdPara2)
		-- local tmpCostRes = tmp_costRes * bdPara2 * 1.0 / 100
		local tmpCostRes = tmp_costRes * (  
			(bdPara2 + CCCommonUtilsForLua:call("getEffectValueByNum",203)) /
			(bdPara2 + CCCommonUtilsForLua:call("getEffectValueByNum",203) + 10)
			)
		tmp_costRes = tmp_costRes - tmpCostRes
		tmp_costRes = math.max(tmp_costRes, 0)
		local resType = tonumber(resCostVec[1])
		self.m_costResType = resType
		local resIconPath = CCCommonUtilsForLua:call("getResourceIconByType", resType)
		local resIcon = CCLoadSprite:call("createSprite", tostring(resIconPath))
		CCCommonUtilsForLua:setSpriteMaxSize(resIcon, 48, true)
		self.ui.m_resIconNode:addChild(resIcon)
		local curNum = CCCommonUtilsForLua:call("getCurResourceByType", resType)
		self.ui.m_resNumLabel:setColor(cc.c3b(193, 162, 110))
		self.m_costRes = tmp_costRes
		self.ui.m_equipCrtBtn:setEnabled(true)
		if curNum < tmp_costRes * self.m_ironRate then 
			self.m_isEnough = false
			self.ui.m_resNumLabel:setColor(cc.c3b(255, 0, 0))
			self.ui.m_equipCrtBtn:setEnabled(false)
		end
		-- MyPrint("curNum",curNum)
		-- MyPrint("tmp_costRes",tmp_costRes)
		self.ui.m_resNumLabel:setString(CC_CMDITOA(curNum))
		self.ui.m_costLabel:setString("/" .. CC_CMDITOA(tmp_costRes))
		self.ui.m_costLabel:setPositionX(self.ui.m_resNumLabel:getPositionX() + self.ui.m_resNumLabel:getContentSize().width * self.ui.m_resNumLabel:getScaleX())
		self.ui.m_addResNode:setPositionX(self.ui.m_costLabel:getPositionX() + self.ui.m_costLabel:getContentSize().width * self.ui.m_costLabel:getScaleX() + self.ui.m_addResBtn:getContentSize().width)
	end
	local costTime = (eInfo:call("getTime")) * 100 / (100 + bdPara1 + CCCommonUtilsForLua:call("getEffectValueByNum",219))
	self.ui.m_timeLabel:setString(CC_SECTOA(costTime)) --所需时间
	self.m_costTime = costTime
	self.ui.m_infoNode:setVisible(false)
	self.m_qid = QID_MAX
	local tqid = QueueController:call("getMinTimeQidByType", TYPE_FORGE)
	if tqid ~= QID_MAX then
		local qInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
		local qInfo = qInfos[tqid]
		local TmpItemId = QueueController:call("getInstance"):call("getItemId", qInfo:getProperty("key"))
		if (TmpItemId - TmpItemId%10) == (self.m_itemId - self.m_itemId % 10) then
			self.m_curCreatingItemId = TmpItemId
			self.m_qid = tqid
			self.ui.m_btnMsgLabel:setString(getLang("104903"))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, "")
			self.ui.m_infoNode:setVisible(true)
			self.ui.m_speedNode:setVisible(true)
			self.m_createNode:setPositionX(-150)
			--self:showParticle()
		end
	end
	local curCost = EquipmentController:call("getInstance"):getProperty("m_curCreateCost")

    for i = 1, #self.m_matMap do
    	local key = ""
    	if tonumber(ToolController:call("getToolInfoByIdForLua", tonumber(self.m_matMap[i].id)):getProperty("type2")) == 999 then
			self.m_paperData[i] = tonumber(self.m_matMap[i].num)
    	else
    		self.m_paperData[i] = -1
    	end
	end
	
	if self.m_qid == QID_MAX or curCost == "" then --未在锻造
		self:onGenerateMateData()
		self:onShowMates()
	else -- 正在锻造
		self.ui.m_equipCrtBtn:setVisible(true)
		self.ui.m_errorLabel:setVisible(false)
		self.ui.m_percentNode:setVisible(true)

	end
	self:onEnterFrame(0)

	local guideValue = CCUserDefault:sharedUserDefault():getStringForKey("Equp_Guide", "")
	if guideValue == "1" then 
		self.m_subGuideKey = 1
		self:onShowHand(1)
	end

	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
	return true
end

function EquipmentCreateView:UpdatePaperData(data)-- 刷新图纸（特殊材料）数量
	local paperData = dictToLuaTable(data)
	local paperId = paperData.id
	local num = paperData.num
	self.m_curOptItem = paperId
	self.m_selectNum = num 
	self:refreshData()
	local mateMsg = ""
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then return end
    if self.m_idx and #self.m_matMap >= self.m_idx then 
    	local mateId = self.m_matMap[self.m_idx].id
    	local needNumMax = self.m_matMap[self.m_idx].num * self.m_rateNum
    	local needNumMin = 1
    	mateMsg = mateMsg .. tostring(self.m_selectNum) .. "/" .. tonumber(needNumMax)
    end

	local curLevel = self:getPaperColorLevel(self.m_idx)
	local color = cc.c3b(175, 164, 150)
	local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", curLevel)
	local bg = CCLoadSprite:call("createSprite", tostring(bgPath))
	local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(paperId))
	local icon = CCLoadSprite:call("createSprite", tostring(iconPath))
	CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 60, true)
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 60, true)


    if self.m_idx == 1 then 
    	self.ui.m_mateNode1:removeAllChildren()
		self.ui.m_mateNode1:addChild(bg)
		self.ui.m_mateNode1:addChild(icon)
	elseif self.m_idx == 2 then 
		self.ui.m_mateNode2:removeAllChildren()
		self.ui.m_mateNode2:addChild(bg)
		self.ui.m_mateNode2:addChild(icon)
	elseif self.m_idx == 3 then 
		self.ui.m_mateNode3:removeAllChildren()
		self.ui.m_mateNode3:addChild(bg)
		self.ui.m_mateNode3:addChild(icon)
	elseif self.m_idx == 4 then 
		self.ui.m_mateNode4:removeAllChildren()
		self.ui.m_mateNode4:addChild(bg)
		self.ui.m_mateNode4:addChild(icon)
	end


    if tonumber(self.m_idx) == 1 then
    	self.ui.m_mateLabel1:setString(mateMsg)
    	self.ui.m_mateLabel1:setColor(color)
    elseif tonumber(self.m_idx) == 2 then
    	self.ui.m_mateLabel2:setString(mateMsg)
    	self.ui.m_mateLabel2:setColor(color)
    elseif tonumber(self.m_idx) == 3 then
    	self.ui.m_mateLabel3:setString(mateMsg)
    	self.ui.m_mateLabel3:setColor(color)
    elseif tonumber(self.m_idx) == 4 then
    	self.ui.m_mateLabel4:setString(mateMsg)
    	self.ui.m_mateLabel4:setColor(color)
    end
    
end

function EquipmentCreateView:getPaperColorLevel( idx )
	local k3 = EquipmentController:call("getInstance"):getProperty("m_equipmentCombineK3")
    local tmpVec = {}
    local tmpVec = string.split(k3, "|")
    local curLevel = 0
    local curRate = self.m_selMates[idx] / self.m_paperData[idx]
    local upperLimit = 0
    local lowerLimit = 0
    local level = 0
    for k,v in pairs(tmpVec) do
    	local tmpStr = v
    	local k3Vec = {}
    	k3Vec = string.split(tmpStr, ";")
    	if #k3Vec == 2 then
    		local curUpperLimit = tonumber(k3Vec[2])
    		local curLowerLimit = tonumber(k3Vec[1])
    		if curLowerLimit <= curRate and curUpperLimit >= curRate then
    			upperLimit = curUpperLimit
    			lowerLimit = curLowerLimit
    			curLevel = level
    			break
    		end
    		level = level+1
    	end
    end
    return curLevel

end

function EquipmentCreateView:afterRefreshData( p )
	self.m_touchLock = true
	self.m_curOptItem = ""
	local strItemId = p
	if strItemId then 
		self.m_curOptItem = strItemId:getCString()
	end
	if self.m_curOptItem == "" then 
		return
	else
		self:refreshData()
    end
    local mateMsg = ""
    local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
    if not eInfo then return end

    if 0 < self.m_idx and #self.m_matMap >= self.m_idx then
    	local mateId = self.m_matMap[self.m_idx].id
    	local needNum = self.m_matMap[self.m_idx].num * self.m_rateNum
    	mateMsg = mateMsg .. tostring(needNum) .. "/" .. tonumber(needNum)
    else
    	mateMsg = "1/1"
	end
	
	local idNum = tonumber(self.m_idx)
	if idNum == 0 then
		if self.m_new_equip_list_v1 and self.ui.m_tipsIcon then
			self.ui.m_tipsIcon:setVisible(false)
		end
    elseif idNum == 1 then
    	self.ui.m_mateLabel1:setString(mateMsg)
    	self.ui.m_mateLabel1:setColor(cc.c3b(175, 164, 150))
    elseif idNum == 2 then
    	self.ui.m_mateLabel2:setString(mateMsg)
    	self.ui.m_mateLabel2:setColor(cc.c3b(175, 164, 150))
    elseif idNum == 3 then
    	self.ui.m_mateLabel3:setString(mateMsg)
    	self.ui.m_mateLabel3:setColor(cc.c3b(175, 164, 150))
    elseif idNum == 4 then
    	self.ui.m_mateLabel4:setString(mateMsg)
    	self.ui.m_mateLabel4:setColor(cc.c3b(175, 164, 150))
    end

    local delay = cc.DelayTime:create(0.5)
	local function callback() 
		self.m_touchLock = false
    end
    local call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(delay, call)
    self:runAction(sequence)

   
end

function EquipmentCreateView:refreshData( dt )
	local itemId = self.m_curOptItem
	if itemId == "" then
		return
	end
	local bgPath = ""
	local iconPath = ""
	local loadType = CCLoadSpriteType_GOODS
	if self.m_idx == 0 then 
		local eItemId = 0
		local minfo = EquipmentController:call("getMyEquipInfoByUuid", itemId)
		if minfo then 
			eItemId = minfo:call("getEquipId")
		end
		local resEquip = EquipmentController:call("getInstance"):call("getEquipInfoById", eItemId)
		if not resEquip then 
			return
		end
		bgPath = CCCommonUtilsForLua:call("getToolBgByColor", resEquip:call("getColor"))
		iconPath = CCCommonUtilsForLua:call("getIcon", tostring(eItemId))
		self.m_tmpEquips = itemId
		loadType = CCLoadSpriteType_EQUIP


		local eInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", itemId)
		if eInfo:call("getColor") < 4 and self.m_stoneId ~= 0 then
			local groupId = math.floor(tonumber(self.m_itemId) / 10)
			EquipmentController:call("getInstance"):takeOffStone(groupId)
			CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_take_off")
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("221030"))
		end

		SoundController:call("sharedSound"):call("playEffects", "ui_putonequipment")
		--        this->scheduleOnce(schedule_selector(EquipmentCreateView::playPutOnSound), 0.15f);
		self:playPutOnSound()
		self:refreshEquipData();
	else
		local resTool = ToolController:call("getInstance"):call("getToolInfoByIdForLua",tonumber(itemId))
		bgPath = CCCommonUtilsForLua:call("getToolBgByColor", resTool:getProperty("color"))
		iconPath = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
		local needNum = 1
		local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
		if not eInfo then return end

		if #self.m_matMap >= self.m_idx then 
			local mateId = self.m_matMap[self.m_idx].id
			needNum = self.m_matMap[self.m_idx].num * self.m_rateNum
		end
		local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
		if tonumber(mateToolInfo:getProperty("type2")) == 999 then 			--在这里判断类型
			if self.m_selMates[self.m_idx] > 0 then
				self.m_tmpMates[tonumber(self.m_matMap[tonumber(self.m_idx)].id)] = self.m_tmpMates[tonumber(self.m_matMap[tonumber(self.m_idx)].id)] + self.m_selMates[self.m_idx]
			end
			self.m_selMates[self.m_idx] = self.m_selectNum--特殊材料传数量
			self.m_tmpMates[tonumber(self.m_matMap[tonumber(self.m_idx)].id)] = self.m_tmpMates[tonumber(self.m_matMap[tonumber(self.m_idx)].id)] - self.m_selectNum
			self.m_slot[self.m_idx] = {id = itemId, num = self.m_selectNum}
		else
			if self.m_selMates[tonumber(self.m_idx)] > 0 then
				self.m_tmpMates[tonumber(self.m_selMates[tonumber(self.m_idx)])] = self.m_tmpMates[tonumber(self.m_selMates[tonumber(self.m_idx)])] + needNum
				-- self.m_slot[tonumber(self.m_selMates[tonumber(self.m_idx)])] = self.m_slot[tonumber(self.m_selMates[tonumber(self.m_idx)])] -needNum
			end
			self.m_selMates[self.m_idx] = tonumber(itemId)--普通材料传id
			self.m_tmpMates[self.m_selMates[tonumber(self.m_idx)]] = self.m_tmpMates[self.m_selMates[tonumber(self.m_idx)]] - needNum
			self.m_slot[self.m_idx] = {id = itemId, num = needNum}
		end
		self:playPutOnSound()
		self:refreshMateData()

		for i = 1, #self.m_matMap do
			local tmpMateId = self.m_matMap[i].id
			local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(tmpMateId))
			if tonumber(mateToolInfo:getProperty("type2")) ~= 999 then
				if nil ~= tonumber(CCCommonUtilsForLua:getPropById(tostring(self.m_selMates[i]), "color"))  then
					if (tonumber(CCCommonUtilsForLua:getPropById(tostring(self.m_selMates[i]), "color")) < 4) and (self.m_stoneId ~= 0) then
						local groupId = math.floor(tonumber(self.m_itemId) / 10)
						EquipmentController:call("getInstance"):takeOffStone(groupId)
						CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_take_off")
						CCCommonUtilsForLua:call("flyHint", "", "", getLang("221030"))
					end
				end
			else
				local k3 = EquipmentController:call("getInstance"):getProperty("m_equipmentCombineK3")
			    local tmpVec = {}
			    local tmpVec = string.split(k3, "|")
			    local curLevel = 0
			    local curRate = self.m_selMates[i] / self.m_paperData[i]
			    local upperLimit = 0
			    local lowerLimit = 0
			    local level = 0
			    for k,v in pairs(tmpVec) do
			    	local tmpStr = v
			    	local k3Vec = {}
			    	k3Vec = string.split(tmpStr, ";")
			    	if #k3Vec == 2 then
			    		local curUpperLimit = tonumber(k3Vec[2])
			    		local curLowerLimit = tonumber(k3Vec[1])
			    		if curLowerLimit <= curRate and curUpperLimit >= curRate then
			    			upperLimit = curUpperLimit
			    			lowerLimit = curLowerLimit
			    			curLevel = level
			    			break
			    		end
			    		level = level+1
			    	end
			    end

			    if curLevel < 4 and self.m_stoneId ~= 0 and self.m_stoneId ~= 0 then --如果在橙色以下区间，拿掉黑曜石
			    	local groupId = math.floor(tonumber(self.m_itemId) / 10)
					EquipmentController:call("getInstance"):takeOffStone(groupId)
					CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_take_off")
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("221030"))
				end
			end
		end
	end
	self._tmpBGPath = bgPath
    self._tmpIconPath = iconPath
    --.....1018--飞行效果--
 
    --------忽略了飞行效果------
    local bg = CCLoadSprite:call("createSprite", tostring(bgPath))
    local icon = CCLoadSprite:call("createSprite", tostring(iconPath))

    if self.m_idx ~= 0 then
	    CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 60, true)
	    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 60, true)
	else
		CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 75, true)
	    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 75, true)
	end
    if self.m_idx == 1 then 
    	self.ui.m_mateNode1:removeAllChildren()
		self.ui.m_mateNode1:addChild(bg)
		self.ui.m_mateNode1:addChild(icon)
	elseif self.m_idx == 2 then 
		self.ui.m_mateNode2:removeAllChildren()
		self.ui.m_mateNode2:addChild(bg)
		self.ui.m_mateNode2:addChild(icon)
	elseif self.m_idx == 3 then 
		self.ui.m_mateNode3:removeAllChildren()
		self.ui.m_mateNode3:addChild(bg)
		self.ui.m_mateNode3:addChild(icon)
	elseif self.m_idx == 4 then 
		self.ui.m_mateNode4:removeAllChildren()
		self.ui.m_mateNode4:addChild(bg)
		self.ui.m_mateNode4:addChild(icon)
	elseif self.m_idx == 0 then
		self.ui.m_resEIconNode:removeAllChildren()
		self.ui.m_resEIconNode:addChild(bg)
		self.ui.m_resEIconNode:addChild(icon)
	end
	self:onMakeCrtPro()
end


function EquipmentCreateView:flyEnd()
	local bg = CCLoadSprite:call("createSprite", tostring(self._tmpBGPath))
    local icon = CCLoadSprite:call("createSprite", tostring(self._tmpIconPath))
    if self.m_idx ~= 0 then
	    CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 60, true)
	    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 60, true)
	else
		CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 75, true)
	    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 75, true)
	end
    if self.m_idx == 1 then 
    	self.ui.m_mateNode1:removeAllChildren()
		self.ui.m_mateNode1:addChild(bg)
		self.ui.m_mateNode1:addChild(icon)
	elseif self.m_idx == 2 then 
		self.ui.m_mateNode2:removeAllChildren()
		self.ui.m_mateNode2:addChild(bg)
		self.ui.m_mateNode2:addChild(icon)
	elseif self.m_idx == 3 then 
		self.ui.m_mateNode3:removeAllChildren()
		self.ui.m_mateNode3:addChild(bg)
		self.ui.m_mateNode3:addChild(icon)
	elseif self.m_idx == 4 then 
		self.ui.m_mateNode4:removeAllChildren()
		self.ui.m_mateNode4:addChild(bg)
		self.ui.m_mateNode4:addChild(icon)
	elseif self.m_idx == 0 then
		self.ui.m_resEIconNode:removeAllChildren()
		self.ui.m_resEIconNode:addChild(bg)
		self.ui.m_resEIconNode:addChild(icon)
	end
	self:onMakeCrtPro()
end

function EquipmentCreateView:refreshMateData(  )	
	self.m_data = {}
	self.m_Type = 1
	local mateId = 0
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then 
		return
	end
	if #self.m_matMap >= self.m_idx then
		mateId = self.m_matMap[self.m_idx].id
	end
	if mateId == 0 then
		return
	end
	local curMateId = mateId
	local needNum = self.m_matMap[self.m_idx].num * self.m_rateNum
	needNum = math.max(1, needNum)

	local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(curMateId))
	local mateIdsCnt = 10--普通材料可选择品质
	if tonumber(mateToolInfo:getProperty("type2")) == 999 then --如果是特殊材料只有一个择选
		mateIdsCnt = 1
	else
		curMateId = curMateId - curMateId % 10
	end
	for i = 1, mateIdsCnt do
		local tmpMateId = curMateId + i - 1
		local toolInfos = ToolController:call("getInstance"):getProperty("m_toolInfos")
		
		for k,v in pairs(toolInfos) do 
			if k == tmpMateId then 
				self.m_data[#self.m_data+1] = CC_ITOA(tmpMateId)
			end
		end
	end
	local miny = self.m_tabView:minContainerOffset().y
	local pos = self.m_tabView:getContentOffset()
	self:generateData()
	local mincurry = self.m_tabView:minContainerOffset().y
	pos.y = pos.y + (-miny + mincurry)
	self.m_tabView:setContentOffset(pos)
end

function EquipmentCreateView:refreshEquipData(  )
	self.m_data = {}
	self.m_Type = 0
	for i = 1, #self.m_myEquips do
		if  self.m_myEquips[i] ~= self.m_tmpEquips then
			local curInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_myEquips[i])
			if curInfo and curInfo:call("getBeOn") == false and curInfo:call("getSite") ~= 6 and (not curInfo:call("getSuitId") or self.isReform) then

				if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(curInfo:call("getEquipId")), "superior")) == 1 then
				else
					self.m_data[#self.m_data + 1] = self.m_myEquips[i]
				end
			end
		end
	end
	for i = 1, #self.m_myOnEquips do
		if self.m_myOnEquips[i] ~= self.m_tmpEquips then
			local curInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_myOnEquips[i])
			if curInfo and curInfo:call("getBeOn") and curInfo:call("getSite") ~= 6 and (not curInfo:call("getSuitId") or self.isReform) then
				if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(curInfo:call("getEquipId")), "superior")) == 1 then
				else
					self.m_data[#self.m_data + 1] = self.m_myOnEquips[i]
				end
			end
		end
	end 
	self.ui.m_noMateLabel:setString("")
	if #self.m_data <= 0 then
		if self.m_tmpEquips ~= "" then
			-- self.ui.m_noMateLabel:setString(getLang("119067", getLang("119027")))
		end
	end
	local miny = self.m_tabView:minContainerOffset().y
	local pos = self.m_tabView:getContentOffset()
	self:generateData()
	local mincurry = self.m_tabView:minContainerOffset().y
	self.m_tabView:setContentOffset(pos)
end

function EquipmentCreateView:generateData(  )
	self.m_tabView:reloadData()
	local cSize = self.m_tabView:getContentSize()
	if cSize.height > self.listSize.height then
		self.m_tabView:setTouchEnabled(false)
		self.m_tabView:setTouchEnabled(true)
	else
		self.m_tabView:setTouchEnabled(false)
	end
end

function EquipmentCreateView:onPayFinished()
	self.ui.m_selNode:setVisible(false)
	self:onGenerateMateData()
	self:onShowMates()
	self:generateData()
end

function EquipmentCreateView:onEnter(  )
	if self.isReform then
		self:setTitleName(getLang("221028"))
	else
		self:setTitleName(getLang("119012"))
	end
	UIComponent:call("showEquipOrBagBtn", 1)
	registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
	registerScriptObserver(self, self.UpdateStoneData, "msg_suit_stone_put_on")
	registerScriptObserver(self, self.UpdateStoneData, "msg_suit_stone_take_off")
	registerScriptObserver(self, self.UpdatePaperData, CHANGE_PAPER_SEL)
	registerScriptObserver(self, self.updateCrtRet, EQUIP_CREATE_END)
	registerScriptObserver(self, self.afterRefreshData, CHANGE_MATE_SEL)
	-- local function updatefunc(dt) self:onEnterFrame(dt) end 
	-- self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
	self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)
	self.ui.m_selNode:setVisible(false)
	self.ui.m_selNode:setPositionX(self.ui.m_selNode:getPositionX() + 10000)
	self:onGenerateMateData()
	self:onMakeCrtPro()
	for j = 1, 4 do 
		if self.m_slot[j].id ~= "" and self.m_slot[j].num ~= 0 then 
			local idnumber = tonumber(self.m_slot[j].id)
			if self.m_tmpMates[idnumber] ~= nil then
				local num = self.m_slot[j].num
				local srcMate = self.m_tmpMates[idnumber]
				self.m_tmpMates[idnumber] = srcMate - num
			else
				self.m_tmpMates[idnumber] = 0
			end
		end
	end
	local curNum = CCCommonUtilsForLua:call("getCurResourceByType", self.m_costResType) 
	self.ui.m_resNumLabel:setColor(cc.c3b(193, 162, 110))

	if curNum < self.m_costRes * self.m_ironRate then 
		self.m_isEnough = false
		self.ui.m_resNumLabel:setColor(cc.c3b(255,0,0))
		self.ui.m_equipCrtBtn:setEnabled(false)
	else
		self.ui.m_equipCrtBtn:setEnabled(true)
	end
	self.ui.m_resNumLabel:setString(CC_CMDITOA(curNum))
	self.ui.m_costLabel:setPositionX(self.ui.m_resNumLabel:getPositionX() + self.ui.m_resNumLabel:getContentSize().width )
	self.ui.m_addResNode:setPositionX(self.ui.m_costLabel:getPositionX() + self.ui.m_costLabel:getContentSize().width + self.ui.m_addResBtn:getContentSize().width )
	self.ui.m_tipsIcon:setVisible(self.ui.m_equipAddSpr:isVisible() and self:checkCanCreate())
	if self.m_new_equip_list_v1 and self.ui.m_gotoBtn then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("111681")) --111681=前往锻造
	end
end

function EquipmentCreateView:onExit(  )
	UIComponent:call("showEquipOrBagBtn", 0)
	
	local groupId = math.floor(self.m_itemId / 10)
	EquipmentController:call("getInstance"):takeOffStone(groupId)
	unregisterScriptObserver(self, "msg_suit_stone_put_on")
	unregisterScriptObserver(self, "msg_suit_stone_take_off")
	unregisterScriptObserver(self, CHANGE_PAPER_SEL)
	unregisterScriptObserver(self, CHANGE_MATE_SEL)
	unregisterScriptObserver(self, EQUIP_CREATE_END)
	self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)

	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function EquipmentCreateView:getGuideNode( _key )
	-- if not self.m_initEnd then 
	-- 	return nil
	-- end
	if _key == "FR3_1" then
		self.ui.m_guide1Node:setVisible(true)
		return self.ui.m_guide1Node
	elseif _key == "FR3_2" then 
		self.ui.m_guide2Node:setVisible(true)
		return self.ui.m_guide2Node
	elseif _key == "FR3_3" then
		return self.ui.m_equipCrtBtn
	end
	return nil
end



function EquipmentCreateView:onGenerateMateData(  )
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then return end 
	-- local mateMap = eInfo:getProperty("mateMap")
	self.m_tmpMates = {}
	
	for i = 1, #ToolController:call("getInstance"):getProperty("m_mateTools") do
		local toolId = ToolController:call("getInstance"):getProperty("m_mateTools")[i]
		local tool = ToolController:call("getToolInfoByIdForLua", toolId)
		if tool:call("getCNT") > 0 then
			self.m_tmpMates[toolId] = tool:call("getCNT")
		end
	end
	
	self.m_myEquips = {}
	self.m_myOnEquips = {}
	if not self.isReform then -- 锻造
		if eInfo:call("getCostLv") > 0 then 
			self.m_myEquips = EquipmentController:call("getInstance"):call("FindEquipmentsByLv", eInfo:call("getCostLv"), eInfo:call("getLevel"))
			self.m_myOnEquips = EquipmentController:call("getInstance"):call("FindOnEquipmentsByLv", eInfo:call("getCostLv"), eInfo:call("getLevel"))
		end
	else -- 改装
		if nil ~= CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "cotyledons") and tonumber(CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "reform")) == 1 then
			local str = CCCommonUtilsForLua:call("getPropById", tostring(eInfo:call("getEquipId")), "cotyledons")
			local data = {}
			if str ~= "" then
				data = string.split(str, ";")
				for i,v in ipairs(data) do
					
					if nil ~= EquipmentController:getMyEquipsByEquipIdNotOn(v)  then
						for k, vv in pairs(EquipmentController:getMyEquipsByEquipIdNotOn(v)) do
							self.m_myEquips[#self.m_myEquips+1] = vv
						end
					end
					if nil ~= EquipmentController:getMyEquipsByEquipIdOn(v)  then
						for k, vv in pairs(EquipmentController:getMyEquipsByEquipIdOn(v)) do
							self.m_myOnEquips[#self.m_myOnEquips+1] = vv
						end
					end
				end
			end
		end
	end
	
	for k,v in pairs(self.m_matMap) do
		local mateId = tonumber(v.id)
		local tInfo = ToolController:call("getToolInfoByIdForLua", mateId)
		if tonumber(tInfo:getProperty("type2")) == 999 then 
			self.m_tmpMates[mateId] = tInfo:call("getCNT")
		end 
	end
end


function EquipmentCreateView:onShowMates( type )
	self._isUUid = true
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then return end
	self.m_selMates[1] = 0
	self.m_selMates[2] = 0
	self.m_selMates[3] = 0
	self.m_selMates[4] = 0
	if type == 0 then
		self.ui.m_resEIconNode:removeAllChildren()
		self.m_tmpEquips = ""
	end
	self.ui.m_mateNode1:removeAllChildren()
	self.ui.m_mateNode2:removeAllChildren()
	self.ui.m_mateNode3:removeAllChildren()
	self.ui.m_mateNode4:removeAllChildren()
	self.ui.m_mateLabel1:setString("")
	self.ui.m_mateLabel2:setString("")
	self.ui.m_mateLabel3:setString("")
	self.ui.m_mateLabel4:setString("")
	if eInfo:call("getCostLv") > 0 or self.isReform then 
		self.ui.m_noEquip:setVisible(false)
		self.ui.m_equipAddSpr:setVisible(true)
	else
		self.ui.m_tipsIcon:setVisible(false)
	end
	local isNew = false
	local mLv = EquipmentController:call("getInstance"):getProperty("equipMake_newTips_mLv")
	if FunBuildController:call("getMainCityLv") <= mLv then 
		isNew = true
	end
	--临时修改成翻倍时拆卸黑曜石
	local groupId = math.floor(tonumber(self.m_itemId) / 10)
	EquipmentController:call("getInstance"):takeOffStone(groupId)
	CCSafeNotificationCenter:call("postNotification", "msg_suit_stone_take_off")

	for i = 1, #self.m_matMap do 
		local MaxMate = ""
		local tmpMateId = tonumber(self.m_matMap[i].id)
		local isNormalMate = false
		local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(tmpMateId))
		if tonumber(mateToolInfo:getProperty("type2")) ~= 999 then
			isNormalMate = true
		end
		if not isNew then --不是新手
			for color = Color.GOLDEN, Color.WHITE , -1 do
				local curMateId = tmpMateId + color - 1
				if isNormalMate then 
					curMateId = curMateId - tmpMateId % 10
				else
					curMateId = tmpMateId
				end
				

				local isFind = false
				for k,v in pairs(self.m_tmpMates) do
					if k == curMateId then 
						MyPrint("findID", k)
						isFind = true 
						break
					end
				end
--%%%%%%%%%%%
				--判断最大品质是不是橙色以上
				if isFind and (self.m_tmpMates[curMateId] >= (self.m_matMap[i].num) * self.m_rateNum) and isNormalMate then 
					self.m_selMates[i] = curMateId
					self.m_tmpMates[curMateId] = self.m_tmpMates[curMateId] - (self.m_matMap[i].num * self.m_rateNum)
					MaxMate = CC_ITOA(curMateId)
					self.m_slot[i] = {id = tostring(curMateId), num = (self.m_matMap[i].num * self.m_rateNum)}
					break
				elseif isFind and not isNormalMate and self.m_tmpMates[curMateId] >= self.m_rateNum then
					self.m_selMates[i] = math.min(self.m_tmpMates[curMateId], self.m_matMap[i].num * self.m_rateNum)

					self.m_slot[i] = {id = tostring(curMateId), num = math.min(self.m_tmpMates[curMateId], self.m_matMap[i].num* self.m_rateNum)}
					self.m_tmpMates[curMateId] = self.m_tmpMates[curMateId] - math.min(self.m_tmpMates[curMateId], self.m_matMap[i].num * self.m_rateNum)
					MaxMate = CC_ITOA(curMateId)
					break
				end
			end
		end
		local isHave = true
		if MaxMate == "" then 
			isHave = false
			MaxMate = tostring(tmpMateId)
		end
		local mLv = EquipmentController:call("getInstance"):getProperty("equipMake_newTips_mLv")--??
		local mateMsg = ""
		local strMate = CCCommonUtilsForLua:call("getIcon", tostring(MaxMate))
		local iconMate = CCLoadSprite:call("createSprite", tostring(strMate), CCLoadSpriteType.CCLoadSpriteType_GOODS)
		CCCommonUtilsForLua:setSpriteMaxSize(iconMate, 60, true)
		iconMate:setTag(1)
		if not isHave then 
			CCCommonUtilsForLua:call("setSpriteGray", iconMate, true)
			iconMate:setOpacity(180)
			mateMsg = mateMsg .. "0/" .. CC_ITOA(self.m_matMap[i].num * self.m_rateNum)
		else
			local tool = ToolController:call("getToolInfoByIdForLua", tonumber(MaxMate))
			if isNormalMate then
				
				local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", tool:getProperty("color"))
				local bgIcon = CCLoadSprite:call("createSprite", tostring(bgPath))
				CCCommonUtilsForLua:call("setSpriteMaxSize", bgIcon, 60, true)
				if i == 1 then 
					self.ui.m_mateNode1:addChild(bgIcon)
				elseif i == 2 then 
					self.ui.m_mateNode2:addChild(bgIcon)
				elseif i == 3 then 
					self.ui.m_mateNode3:addChild(bgIcon)
				elseif i == 4 then  
					self.ui.m_mateNode4:addChild(bgIcon)
				end
			
				mateMsg = mateMsg .. CC_ITOA(self.m_matMap[i].num * self.m_rateNum) .. "/" .. CC_ITOA(self.m_matMap[i].num* self.m_rateNum)
			else 
				local curLevel = self:getPaperColorLevel(i)
				local color = cc.c3b(175, 164, 150)
				local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", curLevel)
				local bgIcon = CCLoadSprite:call("createSprite", tostring(bgPath))
				CCCommonUtilsForLua:call("setSpriteMaxSize", bgIcon, 60, true)

			    if i == 1 then 
					self.ui.m_mateNode1:addChild(bgIcon)
				elseif i == 2 then 
					self.ui.m_mateNode2:addChild(bgIcon)
				elseif i == 3 then 
					self.ui.m_mateNode3:addChild(bgIcon)
				elseif i == 4 then  
					self.ui.m_mateNode4:addChild(bgIcon)
				end
				mateMsg = mateMsg .. self.m_selMates[i] .. "/" .. CC_ITOA(self.m_matMap[i].num * self.m_rateNum)
			end
		end
		if i == 1 then 
			self.ui.m_mateSpr1:setVisible(false)
			self.ui.m_mateNode1:addChild(iconMate)
			self.ui.m_mateLabel1:setString(mateMsg)
			if not isHave then 
				self.ui.m_mateLabel1:setColor(cc.c3b(255, 0, 0))
				if isNew then
					local tmpNode self.ui.m_mateNode1:getChildByTag(1)
					if tmpNode then 
						local icon  = tmpNode
						if icon then 
							local addSpr = CCLoadSprite:call("createSprite","icon_hospital.png")
							self.m_mateNode1:addChild(addSpr)
						
                        end
                    end
                end
            else 
        		self.ui.m_mateLabel1:setColor(cc.c3b(175,164,150))
       		end
        elseif i == 2 then
			self.ui.m_mateSpr2:setVisible(false)
			self.ui.m_mateNode2:addChild(iconMate)
			self.ui.m_mateLabel2:setString(mateMsg)
			if not isHave then 
				self.ui.m_mateLabel2:setColor(cc.c3b(255, 0, 0))
				if isNew then
					local tmpNode self.ui.m_mateNode2:getChildByTag(1)
					if tmpNode then 
						local icon  = tmpNode
						if icon then 
							local addSpr = CCLoadSprite:call("createSprite","icon_hospital.png")
							self.m_mateNode2:addChild(addSpr)
					
                        end
                    end
                end
            else 
        		self.ui.m_mateLabel2:setColor(cc.c3b(175,164,150))
       		end
       	elseif i == 3 then 
       		self.ui.m_mateSpr3:setVisible(false)
			self.ui.m_mateNode3:addChild(iconMate)
			self.ui.m_mateLabel3:setString(mateMsg)
			if not isHave then 
				self.ui.m_mateLabel3:setColor(cc.c3b(255, 0, 0))
				if isNew then
					local tmpNode self.ui.m_mateNode3:getChildByTag(1)
					if tmpNode then 
						local icon  = tmpNode
						if icon then 
							local addSpr = CCLoadSprite:call("createSprite","icon_hospital.png")
							self.m_mateNode1:addChild(addSpr)
			
                        end
                    end
                end
            else 
        		self.ui.m_mateLabel3:setColor(cc.c3b(175,164,150))
       		end
       	elseif i == 4 then
			self.ui.m_mateSpr4:setVisible(false)
			self.ui.m_mateNode4:addChild(iconMate)
			self.ui.m_mateLabel4:setString(mateMsg)
			if not isHave then 
				self.ui.m_mateLabel4:setColor(cc.c3b(255, 0, 0))
				if isNew then
					local tmpNode self.ui.m_mateNode4:getChildByTag(1)
					if tmpNode then 
						local icon  = tmpNode
						if icon then 
							local addSpr = CCLoadSprite:call("createSprite","icon_hospital.png")
							self.m_mateNode1:addChild(addSpr)
                        end
                    end
                end
            else 
        		self.ui.m_mateLabel4:setColor(cc.c3b(175,164,150))
       		end
       	end	
	end
	self:onMakeCrtPro()
	-- self:showErrorInfo()
end

function EquipmentCreateView:showErrorInfo( )
	if self.m_qid ~= QID_MAX then
		return 
	end
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	local curMates = {}
	for i = 2, 5 do 
		if self.m_selMates[i] > 0 then 
			curMates[#curMates+1] = self.m_selMates[i]
		end
	end
	if (#self.m_myEquips > 0 or eInfo:call("getCostLv") == 0) and (#self.m_matMap) and (self.m_tmpEquips ~= "" or eInfo:call("getLevel") == 1) then
	else
		self.ui.m_equipCrtBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, getLang("119020"))
		self.ui.m_costNode:setVisible(false)
		self.ui.m_percentNode:setVisible(false)
		self.ui.m_equipCrtBtn:setVisible(false)
		self.ui.errorLabel:setString(getLang("119020"))
		self.ui.m_errorLabel:setVisible(true)
	end
end

function EquipmentCreateView:setCellListSize(idx)
	-- 装备cell拉大
	local curState = idx == 0
	if self.listSizeState ~= curState then
		self.listSizeState = curState
		local offset = equipCellOffset
		if self.listSizeState == false then
			offset = 0
		end
		self.ui.m_itemBg:setContentSize(CCSize(self.itemBgSize.width, self.itemBgSize.height + offset))
	end
	
end


function EquipmentCreateView:changeData( idx )
	-- MyPrint("EquipmentCreateView:changeData", tostring(idx))
	self.m_idx = idx
	if self.m_qid ~= QID_MAX then 
		return
	end
	self:setCellListSize(idx)
	self.ui.m_getMoreBtn:setVisible(false)
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then return end
	self.ui.m_noMateLabel:setString("")
	self.ui.m_selTitleLabel:setString("")
	self.ui.m_selBottomLabel:setString("")
	self.m_data = {}
	if idx == 0 then
		
		self.m_Type = 0
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_getMoreBtn, getLang("111676"))
		if self.isReform then
			
			local str = CCCommonUtilsForLua:call("getPropById", tostring(eInfo:call("getEquipId")), "cotyledons")
			local data = {}
			if str ~= "" then
				str = string.split(str, ";")
				self.ui.m_selTitleLabel:setString(getLang("169614", getLang(CCCommonUtilsForLua:call("getPropById", str[1], "name"))))
			end
		else
			if tonumber(eInfo:call("getCostLv")) == tonumber(eInfo:call("getLevel")) then
				self.ui.m_selTitleLabel:setString(getLang("221032",  tonumber(eInfo:call("getLevel"))))
			else
				self.ui.m_selTitleLabel:setString(getLang("119072", tonumber(eInfo:call("getCostLv")), tonumber(eInfo:call("getLevel"))))
			end
		end
		for i = 1, #self.m_myEquips do
			if self.m_myEquips[i] ~= self.m_tmpEquips then 
				local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_myEquips[i])
				if minfo and (minfo:call("getBeOn") == false) and (minfo:call("getSite") ~= 6) then 
					if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(minfo:call("getEquipId")), "superior")) == 1 then
					else
						self.m_data[#self.m_data+1] = self.m_myEquips[i]
					end
				end
			end
		end
		for i = 1, #self.m_myOnEquips do 
			if self.m_myOnEquips[i] ~= self.m_tmpEquips then 
				local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_myOnEquips[i])
				if minfo and minfo:call("getBeOn") and (minfo:call("getSite") ~= 6) then 
					if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(minfo:call("getEquipId")), "superior")) == 1 then
					else
						self.m_data[#self.m_data+1] = self.m_myOnEquips[i]
					end
				end
			end
		end

		if self.ui.m_gotoBtn then
			self.ui.m_gotoBtn:setVisible(false)
		end
		if #self.m_data <= 0 then 
			if self.m_tmpEquips == "" then 
				self.ui.m_noMateLabel:setString(getLang("119024"))
				if self.m_new_equip_list_v1 and self.ui.m_gotoBtn then
					self.ui.m_gotoBtn:setVisible(true)
				end
			else
				self.ui.m_noMateLabel:setString(getLang("119067", getLang("119027")))
			end
		end
	else
		self.m_Type = 1
		self.m_curNeedNum = 1
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_getMoreBtn, getLang("119039"))
		local mateId = 0
		if #self.m_matMap >= idx then 
			mateId = self.m_matMap[idx].id
		end
		if mateId == 0 then 
			return
		end
		local curMateId = mateId

		local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(curMateId))
		if mateToolInfo:getProperty("type2") ~= 999 then 
			curMateId = curMateId - curMateId % 10
		end
		local mateName = EquipmentController:call("getInstance"):call("GetMateNameById", curMateId)
		if mateName == "" then 
			mateName = CCCommonUtilsForLua:call("getNameById", tostring(curMateId))
		end
		self.ui.m_selTitleLabel:setString(getLang("119038",tostring(mateName)))
		local tmpMateCnt = 0
		
		local needNum = self.m_matMap[idx].num * self.m_rateNum
		needNum = math.max(1, needNum)
		self.m_curNeedNum = needNum
		
		local mateIdsCnt = 10 
		if mateToolInfo:getProperty("type2") == 999 then 
			mateIdsCnt = 1
		end
		local toolInfos = ToolController:call("getInstance"):getProperty("m_toolInfos")
		-- dump(toolInfos, "toolInfos~~~~~~")
		for i = 0, mateIdsCnt - 1 do
			local tmpMateId = curMateId + i
			
			for k, v in pairs(self.m_tmpMates) do
				if k == tmpMateId and self.m_tmpMates[tmpMateId] >= needNum then 
					MyPrint("EquipmentCreateView:changeData tmpMateId", tmpMateId)
					tmpMateCnt = tmpMateCnt + self.m_tmpMates[tmpMateId]
					break
				end	
			end
			
			--[[效率太低，优化一下
			for k, v in pairs(toolInfos) do
				if k == tmpMateId then 
					self.m_data[#self.m_data + 1] = CC_ITOA(tmpMateId)
					break
				end
			end
			]]
			if toolInfos[tmpMateId] then 
				self.m_data[#self.m_data + 1] = CC_ITOA(tmpMateId)
			end
		end
		if tmpMateCnt <= 0 and self.m_selMates[idx] == 0 then 
			--
		elseif tmpMateCnt <= 0 and self.m_selMates[idx] ~= 0 then 
			if self.m_tmpMates[self.m_selMates[idx]] == 0 then 
				-- self.ui.m_selBottomLabel:setString(getLang("119067",tostring(mateName)))
			end
		end
	end
	self:generateData()
	if idx == 0 then 
		if false then 
			self.ui.m_selNode:setPositionY(-250)
			self.ui.m_arrowSpr:setPositionX(695.0)
		else
			self.ui.m_selNode:setPositionY(self.ui.m_resEIconNode:getPositionY() - 250)
			self.ui.m_arrowSpr:setPositionX(self.ui.m_resEIconNode:getPositionX() - self.ui.m_selNode:getPositionX())
		end
	elseif idx == 1 then 
		if false then 
			self.ui.m_selNode:setPositionY(-250.0)
			self.ui.m_arrowSpr:setPositionX(380.0)
		else
			self.ui.m_selNode:setPositionY(self.ui.m_mateNode1:getPositionY() - 250)
			self.ui.m_arrowSpr:setPositionX(self.ui.m_mateNode1:getPositionX() - self.ui.m_selNode:getPositionX())
		end
	elseif idx == 2 then 
		if false then 
			self.ui.m_selNode:setPositionY(-250.0)
			self.ui.m_arrowSpr:setPositionX(1010.0)
		else
			self.ui.m_selNode:setPositionY(self.ui.m_mateNode2:getPositionY() - 250)
			self.ui.m_arrowSpr:setPositionX(self.ui.m_mateNode2:getPositionX() - self.ui.m_selNode:getPositionX())
		end
	elseif idx == 3 then 
		if false then 
			self.ui.m_selNode:setPositionY(-250.0)
			self.ui.m_arrowSpr:setPositionX(94.0)
		else
			self.ui.m_selNode:setPositionY(self.ui.m_mateNode3:getPositionY() - 250)
			self.ui.m_arrowSpr:setPositionX(self.ui.m_mateNode3:getPositionX() - self.ui.m_selNode:getPositionX())
		end
	elseif idx == 4 then 
		if false then 
			self.ui.m_selNode:setPositionY(-250.0)
			self.ui.m_arrowSpr:setPositionX(1300.0)
		else
			self.ui.m_selNode:setPositionY(self.ui.m_mateNode4:getPositionY() - 250)
			self.ui.m_arrowSpr:setPositionX(self.ui.m_mateNode4:getPositionX() - self.ui.m_selNode:getPositionX())
		end
	end
	self.m_idx = idx
	self.ui.m_selNode:setVisible(true)
	self.ui.m_selNode:setPositionX(self.m_selNodePosX)

	if self.m_subGuideKey > 0 and self.m_subGuideKey < 4 then
		self:onShowHand(2)
	end
end

function EquipmentCreateView:onAddResBtnClick(  )
	
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Silver)
	PopupViewController:addPopupInView(view)
end

function EquipmentCreateView:onClickTipBtn(  )
	self.ui.m_subDesName:setString(getLang("221003"))
	local randomId = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "ran")
	local dialogVec = string.split(CCCommonUtilsForLua:call("getPropById", randomId, "dialog"), "|")
	local rateVec = string.split(CCCommonUtilsForLua:call("getPropById", randomId, "rate"), "|")
	self.ui.m_disLabelNode:removeAllChildren()
	self.ui.m_disValueNode:removeAllChildren()
	local curY = 0
	local maxW1 = 0
	local maxW2 = 0
	for i = 1, #dialogVec do
		if tonumber(rateVec[i]) ~= 0 then
			local diaLabel = cc.Label:createWithSystemFont(getLang(dialogVec[i]), "Helvetica", 20, cc.size(0.0,0))

			diaLabel:setAnchorPoint(ccp(0, 0))
			diaLabel:setColor(cc.c3b(255, 255, 255))
			diaLabel:setPosition(0, curY)
			self.ui.m_disLabelNode:addChild(diaLabel)
			diaLabel:setColor(cc.c3b(197, 152, 15))
			local labelH = diaLabel:getContentSize().height --* diaLabel:getOriginScaleY()
			local labelW1 = diaLabel:getContentSize().width --* diaLabel:call("getOriginScaleX")
			if labelW1 > 350 then 
				diaLabel:setDimensions(350, 0)
				labelH = diaLabel:getContentSize().height-- * diaLabel:call("getOriginScaleY")
				labelW1 = diaLabel:getContentSize().width --* diaLabel:call("getOriginScaleX")
			end
			maxW1 = math.max(maxW1, labelW1)
			
			curY = curY + labelH
		end
	end
	local sumW = 40 + maxW1 + 50 + 40 
	local sumH = 40 + curY + 30 + 40
	self.ui.m_subDesNode:setContentSize(sumW, sumH)
	self.ui.m_subDesbg:setPreferredSize(cc.size(sumW, sumH))

	-- if false then
	-- 	self.ui.m_subDesbg:setPosition(300,1000)
	-- 	self.ui.m_disLabelNode:setPosition(40,1040)
	-- else
		self.ui.m_subDesbg:setPosition(sumW, 0)
		
		self.ui.m_disLabelNode:setPosition(40,40)
	-- end
	
	self.ui.m_disValueNode:setPosition(sumW-40,40)
	self.ui.m_subDesTitleNode:setPosition(sumW/2,50+curY)
	local lw  = self.ui.m_subDesLine1:getContentSize().width
	local lpro = sumW*0.8 / lw
	self.ui.m_subDesLine1:setScaleX(lpro)
	self.ui.m_subDesNode:setVisible(true)

end

function EquipmentCreateView:onClickEquipCrtBtn(  )
	-- 装备宝石
	if CCCommonUtilsForLua:isFunOpenByKey("gem") then
		if self.m_curOptItem then
			local eInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_curOptItem)
			if eInfo then
				if eInfo:call("getGems") ~= "" then
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("221343"))	--221343=制造失败，该装备已镶嵌宝石！
					return
				end
			end
		end
	end

	local tools = {}
	for i = 1, #self.m_selMates do 
		tools[i] = tostring(self.m_selMates[i])
	end

	self.m_silverCostGold = 0
	local lackSilver = self.m_costRes - CCCommonUtilsForLua:call("getCurResourceByType",self.m_costResType)
	if lackSilver < 0 then
		local buildState = self.buildInfo:getProperty("state")
    	if buildState == FUN_BUILD_NORMAL then
			local queueId = self:getBuildingQueueId()
			if queueId ~= QID_MAX then -- 有正在工作的队列
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("52803077"))
				return
			end
		else -- 升级 或者 建造中， 显示 秒建筑的 cd按钮
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("52045575"))
			return
		end
		
		local tbl = {}
		tbl.itemId = tostring(self.m_itemId)
		tbl.uuid = tostring(self.m_tmpEquips)
		tbl.tools = tools
		tbl.rate = tonumber(self.m_rateNum)
		tbl.gold = tonumber(0)
		if self.m_stoneId ~= 0 then
			tbl.stoneId = tostring(self.m_stoneId)
		else
			tbl.stoneId = ""
		end
		--打开符文界面
		local view = Drequire("game.equipment.NewEquip.NewEquipDrawView"):create(tbl)
		PopupViewController:addPopupInView(view)
	else
		--钢不够
		local function lafunc(  )
			local tbl = {}
			tbl.itemId = tostring(self.m_itemId)
			tbl.uuid = tostring(self.m_tmpEquips)
			tbl.tools = tools
			tbl.rate = tonumber(self.m_rateNum)
			tbl.gold = tonumber(self.m_silverCostGold)
		end
		self.m_silverCostGold = CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Sliver, lackSilver)

	end
	CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("FR3_3"))

end

function EquipmentCreateView:getBuildingQueueId()
	if not self.buildInfo then
        return QID_MAX
    end
	local queueId = QID_MAX
    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", FUN_BUILD_FORGE)
    if qType > 0 then -- 判断是否是 特殊建筑，并取得是否有正在工作的 队列
        queueId = QueueController:call("getMinTimeQidByType", qType)
    end
    return queueId
end

--锻造结束时
function EquipmentCreateView:updateCrtRet(p)
	self:showParticle()
	self:playCrtSound()
	self.ui.m_equipCrtBtn:setEnabled(true)
	self.m_qid = QID_MAX
	local tqid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_FORGE)
	if tqid ~= QID_MAX then 
		local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
		local qInfo = qInfos[tqid]
		local itemId = QueueController:call("getInstance"):call("getItemId", qInfo:getProperty("key"))
		if ((itemId - itemId % 10) == (self.m_itemId- self.m_itemId % 10)) then 
			self.m_curCreatingItemId = itemId
			self.m_qid = tqid
			self.ui.m_btnMsgLabel:setString(getLang("104903"))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, "")
			self.ui.m_infoNode:setVisible(true)
			self.ui.m_speedNode:setVisible(true)
			self.ui.m_createNode:setPositionX(-150)
		end
	end
	local curNum = CCCommonUtilsForLua:call("getCurResourceByType",self.m_costResType)
	self.ui.m_resNumLabel:setColor(cc.c3b(193,162,110)) 
	--...
	self:onEnterFrame(0)
end

function EquipmentCreateView:addBlackStone()
	local groupId = math.floor(tonumber(self.m_itemId) / 10)
	local pos = self.ui.m_pNode4:convertToWorldSpace(ccp(0, 0))
	local posy  = math.floor(pos.y) + 40
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then return end

	local stoneOk = true
	for i = 1, #self.m_matMap do
		local tmpMateId = self.m_matMap[i].id
		local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(tmpMateId))
		if tonumber(mateToolInfo:getProperty("type2")) ~= 999 then
			if atoi(CCCommonUtilsForLua:getPropById(tostring(self.m_selMates[i]), "color")) < 4 then
				stoneOk = false
			end
		else
			local k3 = EquipmentController:call("getInstance"):getProperty("m_equipmentCombineK3")
		    local tmpVec = {}
		    local tmpVec = string.split(k3, "|")
		    local curLevel = 0
		    local curRate = self.m_selMates[i] / self.m_paperData[i]
		    local upperLimit = 0
		    local lowerLimit = 0
		    local level = 0
		    for k,v in pairs(tmpVec) do
		    	local tmpStr = v
		    	local k3Vec = {}
		    	k3Vec = string.split(tmpStr, ";")
		    	if #k3Vec == 2 then
		    		local curUpperLimit = tonumber(k3Vec[2])
		    		local curLowerLimit = tonumber(k3Vec[1])
		    		if curLowerLimit <= curRate and curUpperLimit >= curRate then
		    			upperLimit = curUpperLimit
		    			lowerLimit = curLowerLimit
		    			curLevel = level
		    			break
		    		end
		    		level = level+1
		    	end
		    end

		    if curLevel < 4 then --如果在橙色以下区间，不能装备黑曜石
		    	stoneOk = false

		    	
			end
		end
	end
	if self.m_tmpEquips ~= "" then
		-- MyPrint("2131233213",self.m_tmpEquips)
		local eInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_tmpEquips)
		if eInfo:call("getColor") < 4 then
			stoneOk = false
		end
	end
	if stoneOk == true then
		require("game.equipment.StoneSelectView")
		local view = StoneSelectView.create(groupId, posy, self.m_rateNum)
		PopupViewController:call("addPopupView", view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("221030"))
	end
end

function EquipmentCreateView:changeRate(  )
	-- MyPrint("EquipmentCreateView:changeRate")
	local lastRate = 1
	if self.m_rateStatus ~= Rate.RATE5 then 
		self.m_rateStatus = self.m_rateStatus + 1
	else
		return 
		--self.m_rateStatus = Rate.RATE1
	end
	if self.m_rateStatus == Rate.RATE1 then 
		lastRate = 5
		self.ui.m_doubleLabel:setString("1x")
		self.ui.m_stoneLabel:setString("X1")
		self.m_rateNum = 1
	elseif self.m_rateStatus == Rate.RATE2 then 
		lastRate = 1
		self.ui.m_doubleLabel:setString("2x")
		self.ui.m_stoneLabel:setString("X2")
		self.m_rateNum = 2
	elseif self.m_rateStatus == Rate.RATE5 then 
		lastRate = 2
		self.ui.m_doubleLabel:setString("5x")
		self.ui.m_stoneLabel:setString("X5")
		self.m_rateNum = 5
	-- elseif self.m_rateStatus == Rate.RATE4 then 
	-- 	lastRate = 3
	-- 	self.ui.m_doubleLabel:setString("4x")
	-- 	self.ui.m_stoneLabel:setString("X4")
	-- 	self.m_rateNum = 4
	end
	for i = 1, #self.m_paperData do
		if tonumber(self.m_paperData[i]) > 0 then 
			self.m_paperData[i] = self.m_paperData[i] / lastRate * self.m_rateNum
		end
	end
	self.ui.m_desNode:setVisible(true)

	local xmlData = CCCommonUtilsForLua:getGroupByKey("powerRandom")
	local tbl = {}
	for k, v in pairs(xmlData) do
		-- MyPrint("v.times self.m_rateNum", v.times, self.m_rateNum)
		if tonumber(v.times) == tonumber(self.m_rateNum) then
			tbl = v
			break
		end
	end

	self.m_ironRate = tbl.iron
	self.ui.m_costLabel:setString("/" .. CC_CMDITOA(math.floor(self.m_costRes * tonumber(tbl.iron))))
	self.ui.m_timeLabel:setString(CC_SECTOA(math.floor(self.m_costTime * tonumber(tbl.time))))

	self:checkStone()
	self:onGenerateMateData()
	self:onShowMates()
	local curNum = CCCommonUtilsForLua:call("getCurResourceByType", self.m_costResType) 
	self.ui.m_resNumLabel:setColor(cc.c3b(193, 162, 110))
	if curNum < self.m_costRes * self.m_ironRate then 
		self.m_isEnough = false
		self.ui.m_resNumLabel:setColor(cc.c3b(255,0,0))
		self.ui.m_equipCrtBtn:setEnabled(false)
	else
		self.ui.m_equipCrtBtn:setEnabled(true)
	end
end

function EquipmentCreateView:checkStone(  )
	local groupId = math.floor(tonumber(self.m_itemId) / 10)
	if self.m_rateNum > tonumber(self.m_stoneLeft) then
		EquipmentController:call("getInstance"):takeOffStone(groupId)
		CCSafeNotificationCenter:postNotification("msg_suit_stone_take_off")
	end

end


function EquipmentCreateView:onTouchBegan(x, y)
	if self.m_touchLock then
		return false
	end
	if self.ui.m_selNode:isVisible() then 
		if not isTouchInside(self.ui.m_infoList, x, y) then 
			self.ui.m_selNode:setVisible(false)
			self.ui.m_selNode:setPositionX(self.ui.m_selNode:getPositionX() + 10000)
			self:onMakeCrtPro(false)
		end
		return false
	elseif self.ui.m_desNode:isVisible() then 
		MyPrint("EquipmentCreateView:onTouchBegan" ,isTouchInside(self.ui.m_multTouchSprite, x, y))
		if not (isTouchInside(self.ui.m_degBg, x, y) or isTouchInside(self.ui.m_multTouchSprite, x, y)) then 
			self.ui.m_desNode:setVisible(true)
		end
	end
	-- self.ui.m_subDesNode:setVisible(true)
	if self.ui.m_subDesNode:isVisible() then 
		if not isTouchInside(self.ui.m_subDesbg, x, y) then 
			self.ui.m_subDesNode:setVisible(false)
		end
	end

	return true
end

function EquipmentCreateView:onTouchMoved( x, y )
	
end

function EquipmentCreateView:onTouchEnded(x, y)
	if self.m_touchLock == false then
		if self.ui.m_subDesNode:isVisible() then
			return
		end
		if isTouchInside(self.ui.m_resEquipBG, x ,y) and (not self.ui.m_noEquip:isVisible()) then 
			SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
			self:changeData(0)
		elseif isTouchInside(self.ui.m_mate1BG, x ,y) and (not self.ui.m_mateSpr1:isVisible()) then 
			SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
			self:changeData(1)
		elseif isTouchInside(self.ui.m_mate2BG, x ,y) and (not self.ui.m_mateSpr1:isVisible()) then 
			SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
			self:changeData(2)
		elseif isTouchInside(self.ui.m_mate3BG, x ,y) and (not self.ui.m_mateSpr1:isVisible()) then 
			SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
			self:changeData(3)
		elseif isTouchInside(self.ui.m_mate4BG, x ,y) and (not self.ui.m_mateSpr1:isVisible()) then 
			SoundController:call("sharedSound"):call("playEffects", "ui_confirm")
			self:changeData(4)
		elseif isTouchInside(self.ui.m_addBlackSprite, x, y) and (not self.ui.m_mateSpr1:isVisible()) and self.ui.m_pNode4:isVisible() then
			
			-- if tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) == 0 or  tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior")) == nil then
			self:addBlackStone()
			-- end
		elseif isTouchInside(self.ui.m_multTouchSprite, x, y) and (not self.ui.m_mateSpr1:isVisible()) then
			local ran_num =  tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "ran_num"))
			if not ran_num then 
				ran_num = 0
			end
			if ran_num > 0 then
				self:changeRate()
			end
		elseif self.m_colorCellMap[Color.WHITE]:isTouchIn(x,y) and self.ui.m_percentNode:isVisible() then
			SoundController:call("sharedSound"):call("playEffects", "ui_jewel")
			self:onRefreshEquipInfo(Color.WHITE, true, true)
		elseif self.m_colorCellMap[Color.GREEN]:isTouchIn(x,y) and self.ui.m_percentNode:isVisible() then
			SoundController:call("sharedSound"):call("playEffects", "ui_jewel")
			self:onRefreshEquipInfo(Color.GREEN, true, true)
		elseif self.m_colorCellMap[Color.BLUE]:isTouchIn(x,y) and self.ui.m_percentNode:isVisible() then
			SoundController:call("sharedSound"):call("playEffects", "ui_jewel")
			self:onRefreshEquipInfo(Color.BLUE, true, true)
		elseif self.m_colorCellMap[Color.PURPLE]:isTouchIn(x,y) and self.ui.m_percentNode:isVisible() then
			SoundController:call("sharedSound"):call("playEffects", "ui_jewel")
			self:onRefreshEquipInfo(Color.PURPLE, true, true)
		elseif self.m_colorCellMap[Color.ORANGE]:isTouchIn(x,y) and self.ui.m_percentNode:isVisible() then
			SoundController:call("sharedSound"):call("playEffects", "ui_jewel")
			self:onRefreshEquipInfo(Color.ORANGE, true, true)
		elseif self.m_colorCellMap[Color.GOLDEN]:isTouchIn(x,y) and self.ui.m_percentNode:isVisible() then
			SoundController:call("sharedSound"):call("playEffects", "ui_jewel")
			self:onRefreshEquipInfo(Color.GOLDEN, true, true)
		end
	end
end

function EquipmentCreateView:onEnterFrame(dt)
	if  self.m_qid == QID_MAX then 
		return
	end
	local qInfos = GlobalData:call("shared"):call("allQueuesInfo")
	local qInfo = qInfos[self.m_qid]
	local tmpCurTime = GlobalData:call("shared"):call("getWorldTime")
	if qInfo:getProperty("startTime") == 0 then
		qInfo:setProperty("startTime",tmpCurTime) 
	end
	self.m_sumTime = qInfo:getProperty("finishTime") - qInfo:getProperty("startTime")
	self.m_curTime = qInfo:getProperty("finishTime") - tmpCurTime
	self.m_curTime = math.max(0, self.m_curTime)
	self.m_sumTime = math.max(1, self.m_sumTime)
	if self.m_curTime > 0 then 
		self.ui.m_barNode:setVisible(true)
		self.ui.m_costNode:setVisible(false)
		if qInfo:getProperty("finishTime") <= 0 then 
			self.m_curTime = 0
			self.m_sumTime = 1
		end
		local pro = self.m_curTime / self.m_sumTime
		if pro > 1 then 
			pro = 1 
		end
		self.ui.m_timeBar:setScaleX(1 - pro)
		self.ui.m_barLabel:setString(CC_SECTOA(self.m_curTime))

		self._tmpGold = CCCommonUtilsForLua:call("getGoldByTime", self.m_curTime)
		self.ui.m_inBtnGoldNum:setString(CC_ITOA(self.m_curTime))
		local _tmpMGold = CCCommonUtilsForLua:call("getGoldByTime", self.m_curTime)
		if CCCommonUtilsForLua:isFunOpenByKey("gold_less") and self._tmpGold < _tmpMGold then 
			if self.ui.m_inBtnGoldNum:getChildByTag(85713) == nil then 
			end
			self.ui.m_inBtnGoldNum:setString(CC_ITOA(_tmpMGold))
			setLabelReduce(self.m_inBtnGoldNum, 3, CC_ITOA(_tmpGold), true)
		else
			self.ui.m_inBtnGoldNum:setString(CC_ITOA(self._tmpGold))
			setLabelReduce(self.m_inBtnGoldNum, 0)
		end
	else
		self.m_qid = QID_MAX
		self.ui.m_barNode:setVisible(false)
		self.ui.m_infoNode:setVisible(false)
		self.ui.m_speedNode:setVisible(false)
		self.ui.m_createNode:setPositionX(0)

		self.ui.m_costNode:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, getLang("119006"))
		self:onGenerateMateData()
		self:onShowMates()
		self:removeParticle()
		self:playCrtEndParticle()
	end
end

function EquipmentCreateView:UpdateStoneData(stoneLef)
	stoneLef = stoneLef or CCInteger:create(0)
	local stoneLeft = stoneLef:getValue()
	if nil == stoneLeft then
		return
	end
	self.m_stoneLeft = stoneLeft
	local groupId = math.floor(tonumber(self.m_itemId) / 10)
	self.m_stoneId = EquipmentController:call("getInstance"):getPutOnStoneByEquipGroupId(groupId)
	if self.m_stoneId ~= 0 then 
		local iconStr = CCCommonUtilsForLua:call("getIcon", tostring(self.m_stoneId))
		local icon = CCLoadSprite:call("createSprite", tostring(iconStr))
	
		CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 75, true)
		self.ui.m_iconBlackNode:addChild(icon)
		
	else 
		self.ui.m_iconBlackNode:removeAllChildren()
	end
	self:playPutOnSound()
	self:onMakeCrtPro()
end


--刷新品质
function EquipmentCreateView:onMakeCrtPro( needRefresh, onEnter )
	needRefresh = needRefresh or true
	onEnter = onEnter or false
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then
		return
	end

	for i = 1,  #self.m_matMap do
		if self.m_selMates[i] == 0 then 
			self.ui.m_costNode:setVisible(false)
			self.ui.m_percentNode:setVisible(false)
			self.ui.m_equipCrtBtn:setVisible(false)
			self.ui.m_errorLabel:setVisible(true)
			self.ui.m_desNode:setVisible(false)
			return
		end
	end

	local curMates = {}
	for i = 1, 4 do
		if self.m_selMates[i] > 0 then
			curMates[#curMates+1] = self.m_selMates[i]
		end
	end
	local maxProIndex = 1
	if ((self.m_tmpEquips ~= "" or eInfo:call("getCostLv") == 0) and (#self.m_matMap == #curMates and not self.isReform ) or (self.isReform and self.m_tmpEquips ~= "" and (#self.m_matMap) == #curMates) ) then 


		-- self.m_proVec = EquipmentController:call("getInstance"):call("NewMakeEquipmentPro", self.m_tmpEquips, self.m_tmpEquips, curMates, self.m_paperData, tostring(self.m_stoneId),self.m_rateNum , self._isUUid)
		self.m_proVec = EquipmentController:NewMakeEquipmentPro(self.m_tmpEquips, curMates, self.m_paperData, tostring(self.m_stoneId),self.m_rateNum)
		local tmp = ""
		self.m_colorCellMap[Color.WHITE]:setData(Color.WHITE, self.m_proVec[1])
		self.m_colorCellMap[Color.GREEN]:setData(Color.GREEN, self.m_proVec[2])
		self.m_colorCellMap[Color.BLUE]:setData(Color.BLUE, self.m_proVec[3])
		self.m_colorCellMap[Color.PURPLE]:setData(Color.PURPLE, self.m_proVec[4])
		self.m_colorCellMap[Color.ORANGE]:setData(Color.ORANGE, self.m_proVec[5])
		self.m_colorCellMap[Color.GOLDEN]:setData(Color.GOLDEN, self.m_proVec[6])
		local maxPro = self.m_proVec[1]
		for i = 2, #self.m_proVec do
			if self.m_proVec[i] > maxPro then 
				maxPro = self.m_proVec[i]
				maxProIndex = i
			end
		end
		self.ui.m_costNode:setVisible(true)
		self.ui.m_percentNode:setVisible(true)
		self.ui.m_equipCrtBtn:setVisible(true)
		self.ui.m_errorLabel:setVisible(false)

		if not self.ui.m_infoNode:isVisible() then 
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, getLang("119006"))
		end
		self.ui.m_selNode:setVisible(false)
		self.ui.m_selNode:setPositionX(self.ui.m_selNode:getPositionX() + 10000)

		local aniName = "p_1ji"
		if self.m_tmpEquips ~= "" then
			if #curMates == 2 then 
				aniName = "tz_1JI"
			elseif #curMates == 3 then 
				aniName = "tz_2ji"
			elseif #curMates == 4 then 
				aniName = "tz_3ji"
			end
		else
			if #curMates == 2 then 
				aniName = "p_1ji"
			elseif #curMates == 3 then 
				aniName = "p_2ji"
			elseif #curMates == 4 then 
				aniName = "p_3ji"
			end
		end
		self.ui.m_forgeInnerNode2:removeAllChildren()

		local utils = cc.FileUtils:getInstance()
		local wpath = utils:getWritablePath()
		local dpath = wpath .. "dresource/"
		local json = dpath .. "duanzao_ye_face.json"
		local atlas = dpath .. "sk_duanzao_face.atlas"

		if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if animationObj then 
				animationObj:setPosition(ccp(-475, -402))
				self.ui.m_forgeInnerNode2:addChild(animationObj)
				if onEnter then 
					local entry = animationObj:setAnimation(0, tostring(aniName), false)
					-- animationObj:setTimeScale(entry)
				else
					animationObj:setAnimation(0, tostring(aniName), false)
				end
			end
		end
		local guideValue = CCUserDefault:sharedUserDefault():getStringForKey("Equp_Guide", "")
		if tonumber(guideValue) == 1 then
			CCUserDefault:sharedUserDefault():setStringForKey("Equp_Guide", "")
			CCUserDefault:sharedUserDefault():flush()
		end

	else
		self.m_colorCellMap[Color.WHITE]:setData(Color.WHITE, 0)
		self.m_colorCellMap[Color.GREEN]:setData(Color.GREEN, 0)
		self.m_colorCellMap[Color.BLUE]:setData(Color.BLUE, 0)
		self.m_colorCellMap[Color.PURPLE]:setData(Color.PURPLE, 0)
		self.m_colorCellMap[Color.ORANGE]:setData(Color.ORANGE, 0)
		self.m_colorCellMap[Color.GOLDEN]:setData(Color.GOLDEN, 0)
	end
	self:onRefreshEquipInfo(maxProIndex, needRefresh, true)
end


function EquipmentCreateView:onRefreshEquipInfo( color, needRefresh, showDes )
	--...1841
	self.m_tableMessages = {}
	local needRefresh = needRefresh or true
	local showDes = showDes or false
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then
		return
	end
	local curMates = {}
	for i = 1, 4 do
		if self.m_selMates[i] > 0 then
			curMates[#curMates+1] = self.m_selMates[i]
		end
	end
	if (self.m_tmpEquips ~= "" or eInfo:call("getCostLv") == 0) and (#self.m_matMap == #curMates) then 
		self.ui.m_desNode:setVisible(showDes)
	else
		self.ui.m_desNode:setVisible(false)
	end
	-- MyPrint("change VVVV1111")
	for i=Color.WHITE, Color.GOLDEN do 
		if i == color then 
			self.m_colorCellMap[i]:setSelected()
			self.ui.m_arrowSprDes:setPositionX(self.m_colorCellMap[i]:getPositionX() + self.ui.m_colorBarNode:getPositionX() + self.m_colorCellMap[i]:getContentSize().width / 2 + 50)
		else
			self.m_colorCellMap[i]:setNotSelected()
		end
	end
	local msgCnt = 0
	local isSuit = false
	if CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "suit_id")  then 
		isSuit = true
	end

	for i = 0, 5 do
		local isFind = false
		local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId - i)

		if nil == eInfo then
			MyPrint("No eInfo!!", self.m_itemId - i)
			break
		end
		local showDiass = eInfo:getProperty("showDias")
		local valuess = eInfo:getProperty("values")
		if eInfo then 
			if eInfo:call("getColor") + 1 == color then 
				for j = 1, 6 do 
					local tmpInfo1 = ""
					local tmpInfo2 = ""
					
					
					local params = string.split(CCCommonUtilsForLua:call("getPropById", tostring (self.m_itemId), "para"..tostring(j)), "|")
					for k = 1, #showDiass do 
						if k == j then 
							tmpInfo1 = getLang(showDiass[j])
							for l = 1, #valuess do
								if l == j then 
									local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(params[1]))
						            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(params[1]))
									tmpInfo2 = format1.. string.format("%.2f", tonumber(valuess[j])) .. format2
									msgCnt = msgCnt + 1
									self.m_tableMessages[j] = {
										dialog1 = tmpInfo1,
										dialog2 = tmpInfo2,
										isRandom = false,
									}
									-- MyPrint("EquipmentCreateView:onRefreshEquipInfo",self.m_itemId,i)
									isFind = true
								end
							end
						end
					end
				end
			end
		end
		--随机属性
		if isFind then

			local ran_num =  tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId - i), "ran_num"))
			if not ran_num then 
				ran_num = 0
			end
			local xmlData = CCCommonUtilsForLua:getGroupByKey("powerRandom")
			local tbl = {}
			for k, v in pairs(xmlData) do
				-- MyPrint("v.times self.m_rateNum", v.times, self.m_rateNum)
				if tonumber(v.times) == tonumber(self.m_rateNum) then
					tbl = v
					break
				end
			end
			-- dump(tbl,"powerRandom tbl")
			local ran_x = 0
			if ran_num > 0 then
				self.ui.m_tipBtn:setVisible(true)
				self.ui.m_tipBtn:setEnabled(true)
				for j = 1, ran_num do		
					if j == 1 then
						ran_x = tbl.ran_1
					elseif j == 2 then
						ran_x = tbl.ran_2
					elseif j == 3 then 
						ran_x = tbl.ran_3
					end
					self.m_tableMessages[#self.m_tableMessages + 1] = {
					dialog1 = getLang("221003") .. "(" .. tonumber(ran_x) / 100 .. "%)",
					dialog2 = "+ ？？",
					isRandom = true,
					}
				end
			end
		end
	end		
	self.ui:setTableViewDataSource("m_desListTableView", self.m_tableMessages)		
end

function EquipmentCreateView:playPutOnSound( dt )
	SoundController:call("sharedSound"):call("playEffects", "ui_putonequipment")
end

function EquipmentCreateView:playCrtSound( dt )
	SoundController:call("sharedSound"):call("playEffects", "ui_blacksmith")
end

function EquipmentCreateView:showParticle(  )
	local tmpStart = "Forge_bg"
	local count = 3
	for i = 1, count do
		local particle = ParticleController:call("createParticle", string.format("Forge_bg_%d", i))
		self:addParticleToBatch(particle)
	end
	self.showParticleCenter()
end

function EquipmentCreateView:onShowHand( posx ) -- 新手引导
	self.ui.m_handNode:setVisible(true)
	local curNum = CCCommonUtilsForLua:call("getCurResourceByType", self.m_costResType)
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.m_itemId)
	if not eInfo then
		return
	end
	if (not eInfo:call("getCanCrt") or (curNum < self.m_costRes)) then
		self.m_flyArrow:setVisible(false)
		return
	end
	if posx == 1 then
		self.ui.m_handNode:getParent():setPosition(self.ui.m_par2Node:getParent():getPosition())
		self.ui.m_handNode:setPosition(self.ui.m_par2Node:getPosition())
	elseif posx == 2 then
		if self.m_Type == 1 then
			local bst = false
			local tmpIdx = 0
			for i = 1, #self.m_data do
				local itemMateId = tonumber(self.m_data[i])
				if self.m_tmpMates[itemMateId] ~= nil then
					if self.m_tmpMates[itemMateId] > 0 then
						bst = true
						break
					end
				end
				tmpIdx = tmpIdx + 1
			end
			if bst then
				local tmpW = 0
				local pt = ccp(0, 0)
					tmpW = 90
					pt = ccp(60, 100)
				pt.x = pt.x + tmpIdx * tmpW
				local ptW = self.ui.m_selNode:convertToWorldSpace(pt)
				local ptH = self.ui.m_handNode:getParent():convertToNodeSpace(ptW)
				self.ui.m_handNode:setPosition(ptH)
				self.m_subGuideKey = self.m_subGuideKey + 1
			else
				self.m_flyArrow:setVisible(false)
				return
			end
		else
			self.m_flyArrow:setVisible(false)
			return
		end
	elseif posx == 3 then
		self.ui.m_handNode:getParent():setPosition(self.ui.m_par3Node:getParent():getPosition())
		self.ui.m_handNode:setPosition(self.ui.m_par3Node:getPosition())
	else
		self.m_flyArrow:setVisible(false)
		return
	end
	self.m_flyArrow:stopAllActions()
	self.m_flyArrow:setPosition(ccp(0, 0))
	self.m_flyArrow:setVisible(true)
	local moveBy = cc.MoveBy:create(0.5, cc.p(20, -30))
	local moveRBy = cc.MoveBy:create(0.5, cc.p(-20, 30))
	local fadeAction = cc.Sequence:create(moveBy, moveRBy,nil)
	local fadeForever = cc.RepeatForever:create(fadeAction)
	self.m_flyArrow:runAction(fadeForever)



end

function EquipmentCreateView:hideFlyArrow(dt)
	self.m_flyArrow:setVisible(false)
	self.m_flyArrow:stopAllActions()
end


function EquipmentCreateView:addParticleToBatch( particle )
	local batchCount = #self.m_parVec
	while batchCount do 
		batchCount = batchCount - 1
		local batch = self.m_parVec[batchCount]
		if batch then 
			local batchBlend = batch:getBlendFunc()
			local particleBlend = particle:getBlendFunc()
			if batchBlend:getProperty("src") == particle:getProperty("src") and batchBlend:getProperty("dst") == particleBlend:getProperty("dst") then
				batch:addChild(particle)
				return
			end
		end
	end
	local newBatch = ParticleController:call("createParticleBatch")
	self.m_smokeLayer:addChild(newBatch)
	newBatch:addChild(particle)
	self.m_parVec[#self.m_parVec + 1] = newBatch
end


function EquipmentCreateView:showParticleCenter(  )
	local tqid = QueueController:call("getMinTimeQidByType", TYPE_FORGE)
	if tqid ~= QID_MAX then 
		local qInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
		local qInfo = qInfos[tqid]
		local TmpItemId = QueueController:call("getInstance"):call("getItemId", qInfo:getProperty("key"))
		local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", TmpItemId)
		if not eInfo then
			return
		end
		self.ui.m_pNodeSL:removeAllChildren()
		self.ui.m_pNodeSR:removeAllChildren()
		self.ui.m_pNodeLL:removeAllChildren()
		self.ui.m_pNodeLR:removeAllChildren()
		self.ui.m_pNodeCenter:removeAllChildren()
		self.ui.m_pNodeEquip:removeAllChildren()
		local particle1 = ParticleController:call("createParticle", "Forge_cent")
		particle1:setScale(2.0)
		self.ui.m_pNodeCenter:addChild(particle1)
		if eInfo:call("getCostLv") > 0 then
			local particle6 = ParticleController:call("createParticle", "Forge_equip")
			particle6:setScale(2.0)
			self.ui.m_pNodeEquip:addChild(particle6)
		else
			self.ui.m_pNodeCenter:setPositionY(self.ui.m_pNodeCenter:getPositionY() + 60)
		end
		local mateCount = #self.m_matMap
		if mateCount >= 1 then 
			local particle2 = ParticleController:call("createParticle", "Forge_SL")
			particle2:setScale(2.0)
			self.ui.m_pNodeSL:addChild(particle2)
		end
		if mateCount >= 2 then 
			local particle3 = ParticleController:call("createParticle", "Forge_SR")
			particle3:setScale(2.0)
			self.ui.m_pNodeSR:addChild(particle3)
		end
		if mateCount >= 3 then 
			local particle4 = ParticleController:call("createParticle", "Forge_LL")
			particle4:setScale(2.0)
			self.ui.m_pNodeLL:addChild(particle4)
		end
		if mateCount >= 4 then 
			local particle5 = ParticleController:call("createParticle", "Forge_LR")
			particle5:setScale(2.0)
			self.ui.m_pNodeLR:addChild(particle5)
		end
	end
end

function EquipmentCreateView:removeParticle(  )
	
end

function EquipmentCreateView:playCrtEndParticle(  )
	self:removePopParticle(0)
	self.ui.m_popNode:addChild(self.m_popLayer)
	local tmpStartT = "CardOut_"
	local count = 8
	for i = 1, count do
		local particle = ParticleController:call("createParticle", string.format("CardOut_%d", i))
		self:addPopParticleToBatch()
	end

end

function EquipmentCreateView:addPopParticleToBatch( particle )
	local batchCount = #self.m_parPopVec
	while batchCount do
		batchCount = batchCount - 1
		local batch = self.m_parPopVec[batchCount]
		if batch then 
			local batchBlend = batch:call("getBlendFunc")
			local particleBlend = particle:call("getBlendFunc")
			if batchBlend:getProperty("src") == particleBlend:getProperty("src") and batchBlend:getProperty("dst") == particle:getProperty("dst") then
				batch:addChild(particle)
				return
			end
		end
	end
	local newBatch = ParticleController:call("createParticleBatch")
	self.ui.m_popLayer:addChild(newBatch)
	newBatch:addChild(particle)
	self.m_parPopVec[#self.m_parPopVec] = newBatch
end

function EquipmentCreateView:gridSizeForTable( tab, idx )
	if false then 
		return 90, 85
	end
	return 90, 85
end

function EquipmentCreateView:gridAtIndex( tab, idx )
	if idx >= #self.m_data then 
		return nil
	end
	-- dump(self.m_data,"EquipmentCreateView:gridAtIndex~~~~ m_data")
	local itemId = self.m_data[idx+1]
	local num = 0
	if self.m_Type == 1 then 
		--dump(self.m_tmpMates, "EquipmentCreateView:gridAtIndex~~~  m_tmpMates")
		local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
		if tonumber(mateToolInfo:getProperty("type2")) == 999 and self.m_selMates[self.m_idx] then
			num = self.m_tmpMates[tonumber(itemId)] --+ self.m_selMates[self.m_idx]
		else
			num = self.m_tmpMates[tonumber(itemId)] 
		end
		if nil == num then
			num = 0
		end
	end
	local equipOn = false
	for i = 1, #self.m_myOnEquips do
		if self.m_myOnEquips[i] == itemId then 
			equipOn = true
			break
		end
	end
	local curSelectNum = 0
	local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
	if tonumber(mateToolInfo:getProperty("type2")) == 999 and self.m_selMates[self.m_idx] ~= nil then
		curSelectNum = self.m_selMates[self.m_idx]
		-- 解决问题的应急处理
		local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
		self.m_tmpMates[tonumber(itemId)] = (mateToolInfo:call("getCNT") or curSelectNum) - curSelectNum
		num = self.m_tmpMates[tonumber(itemId)]
	end

	local cell = EquipmentSelCell:create(itemId, self.m_Type, num, self.m_itemId, equipOn, curSelectNum, self.m_rateNum)
	cell:setNeedNum(self.m_curNeedNum, self.m_Type)
	cell:setTag(666)
	return cell
end

function EquipmentCreateView:numberOfCellsInTableView( tab )
	return math.ceil(#self.m_data / 6)
end

function EquipmentCreateView:numberOfGridsInCell( multiTable )
	return 6
end

function EquipmentCreateView:onClickGoToBtn()
	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(self.m_itemId))
    if not eInfo then
        return
	end 
	
	local costLevel = eInfo:call("getCostLv")
    if costLevel <= 0 then 
        costLevel = nil
    end
	local view = Drequire("game.equipment.NewEquip.NewEquipListView"):create(eInfo:call("getSite"), costLevel)
    PopupViewController:addPopupInView(view)
end

function EquipmentCreateView:checkCanCreate()
	for i = 1, #self.m_matMap do
		local tmpMateId = self.m_matMap[i].id
		if not self:checkIsMaterialEnough(tmpMateId, self.m_matMap[i].num) then
			return false
		end
	end

	return self:checkIsEquipEnough()
end

function EquipmentCreateView:checkIsEquipEnough()
    local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(self.m_itemId))
    if not eInfo then
        return false
    end 

    local costLevel = eInfo:call("getCostLv")
    if costLevel <= 0 then 
        return true
    end

    local myEquips = EquipmentController:call("getInstance"):call("FindEquipmentsByLv", costLevel, eInfo:call("getLevel"))
    local superior = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "superior"))
    local found = false
    for i = 1, #myEquips do
        local minfo = EquipmentController:call("getMyEquipInfoByUuid", myEquips[i])
        if minfo and (minfo:call("getBeOn") == false) and (minfo:call("getSite") ~= 6) then 
            if not (superior ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(minfo:call("getEquipId")), "superior")) == 1) then
                found = true
                break
            end
        end
    end

    if not found then
        local myOnEquips = EquipmentController:call("getInstance"):call("FindOnEquipmentsByLv", costLevel, eInfo:call("getLevel"))
        for i = 1, #myOnEquips do 
            local minfo = EquipmentController:call("getMyEquipInfoByUuid", myOnEquips[i])
            if minfo and minfo:call("getBeOn") and (minfo:call("getSite") ~= 6) then 
                if not (superior ~= 1 and tonumber(CCCommonUtilsForLua:call("getPropById", tostring(minfo:call("getEquipId")), "superior")) == 1) then
                    found = true
                    break
                end
            end
        end
    end

    return found
end

function EquipmentCreateView:checkIsMaterialEnough(materialId, needCount)
    local tmpMateId = tonumber(materialId)
    local tmpNeedCount = tonumber(needCount)
    local mateToolInfo = ToolController:call("getToolInfoByIdForLua", tmpMateId)
    if tonumber(mateToolInfo:getProperty("type2")) == 999 then -- 图纸
        return mateToolInfo:call("getCNT") >= tmpNeedCount
    end

    for color = Color.GOLDEN, Color.WHITE , -1 do
        local curMateId = tmpMateId + color - 1
        curMateId = curMateId - tmpMateId % 10
        
        local toolInfo = ToolController:call("getToolInfoForLua", curMateId)
        if toolInfo then
            if toolInfo:call("getCNT") >= tmpNeedCount then
                return true
            end
        end
    end

    return false
end



function EquipmentSelCell:create(itemId, type, num, equipId, equipOn, curSelectNum, rateNum)
	local ret = EquipmentSelCell.new()
	
    if ret:init(itemId, type, num, equipId, equipOn,  curSelectNum, rateNum) == false then
        return nil
    end
    return ret
end

function EquipmentSelCell:init(itemId, type, num, equipId, equipOn, curSelectNum, rateNum )
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	CCLoadSprite:call("doResourceByCommonIndex", 306, true)
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewEquipmentSelCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)
    if false then 
    	self:setContentSize(cc.size(216, 204))
    else
    	self:setContentSize(cc.size(90, 85))
    end

    self:setData(itemId, type, num, equipId, equipOn, curSelectNum, rateNum)
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    return true
end

function EquipmentSelCell:setNeedNum( needNum ,NotEquip)
	self.m_needNum = needNum
	local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_itemId))
	if NotEquip  == 0 then -- 如果是装备
		self.m_moreButton:setVisible(false)
	else
		if (toolInfo:getProperty("type2") == 999 and self.m_num == 0) or (self.m_num < self.m_needNum) then
			if self.m_num < self.m_needNum then
				self.m_moreButton:setVisible(true)
				self.m_moreButton:setEnabled(true)
				self.m_numLabel:setColor(cc.c3b(255, 0, 0))
			end
		elseif (((toolInfo:getProperty("type2")) == 999) and (self.m_num < self.m_rateNum)) then
			self.m_numLabel:setColor(cc.c3b(255, 0, 0))
		elseif (((toolInfo:getProperty("type2")) == 999) and (self.m_num >= self.m_rateNum)) then 
			self.m_moreButton:setVisible(true)
			self.m_moreButton:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle(self.m_moreButton, getLang("221004"))
			self.m_isChangeButton = true
		else
			self.m_moreButton:setVisible(false)
		end
	end
end

function EquipmentSelCell:setData(itemId, type, num, equipId, equipOn, curSelectNum, rateNum)
	self.m_itemId = itemId
	self.m_type = type
	self.m_num = num
	self.m_equipId = equipId
	self.m_curSelectNum = curSelectNum--当前已选个数（特殊材料）
	self.m_rateNum = rateNum
	self.m_isChangeButton = false
	self.m_picNode:removeAllChildren()
	self.m_numLabel:setString("")
	self.m_onSpr:setVisible(false)
	self.m_moreButton:setVisible(false)
	self.m_equipOn = equipOn
	CCCommonUtilsForLua:setButtonTitle(self.m_moreButton, getLang("164950"))
	local bgStr = ""
	local iconStr = ""
	local loadType = CCLoadSpriteType.CCLoadSpriteType_GOODS
	--装备强化特效
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
	local parNameTbl = {
		[1]={},
		[2]={"zblan_1","zblan_2","zblan_lizi"},
		[3]={"zbzi_1","zbzi_2","zbzi_lizi"},		
		[4]={"zbcheng_1","zbcheng_2","zbcheng_lizi"},
		[5]={"zbjin_1","zbjin_2","zbjin_lizi"}
	}

	local path_plist = ""
	local path_lizi = ""
	local isUpPic = false	
	if self.m_type == 0 then 
		local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_itemId)
		if not minfo then 
			return
		end
		bgStr = CCCommonUtilsForLua:call("getToolBgByColor", minfo:call("getColor"))		
		iconStr = CCCommonUtilsForLua:call("getIcon", CC_ITOA(minfo:call("getEquipId")))
		loadType = CCLoadSpriteType.CCLoadSpriteType_EQUIP
		local lvMsg = "Lv."
		lvMsg = lvMsg .. CC_ITOA(minfo:call("getLevel"))
		self.m_numLabel:setString(lvMsg)
		self.m_onSpr:setVisible(equipOn)
		local quality = minfo:call("getColor")
		local strengthLevel = minfo:call("getStrengthLevel")
		local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(equipId), "isStrengthen")
		if strengthLevel > 0 and isCanStrength and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
			self.m_strengLv:setString("+"..strengthLevel)
			if quality >= 2 then
				if strengthLevel >= 7 then
					path_plist = rootPath..parNameTbl[quality][1]..".plist"					
				end
		
				if strengthLevel >= 10 then
					path_plist = rootPath..parNameTbl[quality][2]..".plist"	
					path_lizi = rootPath..parNameTbl[quality][3]..".plist"	
					isUpPic = true
				end
			end
		end
	else
		local toolId = tonumber(self.m_itemId)
		local toolInfo = ToolController:call("getToolInfoByIdForLua", toolId)
		bgStr = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo:getProperty("color"))
		iconStr = CCCommonUtilsForLua:call("getIcon", self.m_itemId)
		self.m_numLabel:setString(CC_ITOA(self.m_num))
	end
	local bg = CCLoadSprite:call("createSprite", tostring(bgStr))
	CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 75, true)
	self.m_picNode:addChild(bg)
	if path_plist ~= "" then
		local par1 = ParticleController:call("createParticleForLua", path_plist)
		if par1 then
			par1:setScale(0.78)
			self.m_picNode:addChild(par1)
		end
	end
	if path_lizi ~= "" then
		local par2 = ParticleController:call("createParticleForLua", path_lizi)
		if par2 then
			par2:setScale(0.78)
			if isUpPic then
				self.m_picNode:addChild(par2,25)
			else		
				self.m_picNode:addChild(par2)
			end
		end
	end
	local icon = CCLoadSprite:call("createSprite", tostring(iconStr))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 75, true)
	self.m_picNode:addChild(icon)
end

function EquipmentSelCell:onTouchBegan( x, y )
	self.touchX = 0
	self.touchY = 0
	self.touchCell = false
	if isTouchInside(self.m_touchNode, x, y) then
		self.touchX = x
		self.touchY = y
		self.touchCell = true
		return true
	end
end

function EquipmentSelCell:onTouchMoved(x, y)
	if self.touchCell and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 100 then
        self.touchCell = nil
    end
end

function EquipmentSelCell:onTouchEnded(x, y)
	-- dump("EquipmentSelCell touchEnded ~~~~~")
	if self.touchCell and self.m_touchNode:isVisible() then
		local toolId = tonumber(self.m_itemId)
		-- MyPrint("EquipmentSelCell:onTouchEnded toolId", toolId)
		local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua",tonumber(toolId))
		local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
		if toolInfo:getProperty("type2") == 999 then 
	  		local NewToolNumSelectView = Drequire("game.CommonPopup.NewToolNumSelectView")
	  		if (self.m_num + self.m_curSelectNum) >= self.m_rateNum then
	  			local view = NewToolNumSelectView:create(self.m_itemId, self.m_rateNum, math.min(self.m_needNum, self.m_num + self.m_curSelectNum ), nil, 4 , "221006" , "102137" , nil , CHANGE_PAPER_SEL , nil)
	  			PopupViewController:addPopupView(view)
	    	else

	    	end
		else
			if self.m_num < self.m_needNum and self.m_type ~= 0 then

			else

				if self.m_type == 0 then
					local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_itemId)
					if not minfo then 
						return
					end
					local myOnEquips = {}
					
					
					myOnEquips = EquipmentController:call("getInstance"):call("FindOnEquipmentsByLv", minfo:call("getLevel"))
					

					if self.m_equipOn then 
						local function fun(  )
							self:gotoEquipNewUseView()
						end
						YesNoDialog:call("show", getLang("111680"), cc.CallFunc:create(fun))
						return
					end
				end
				CCSafeNotificationCenter:postNotification(CHANGE_MATE_SEL, CCString:create(self.m_itemId))
			end
		end
	end
end

function EquipmentSelCell:gotoEquipNewUseView(  )
	local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_itemId)
    
	if isFunOpenByKey("PlayerEquipmentUI_New") then 
		local dict = {}
        dict.heroId = minfo:call("getHeroId")
        dict.site = minfo:call("getSite")
        dict.fromView = 1

        local view = Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025"):create(dict)
        PopupViewController:addPopupInView(view)
	else  
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("EquipNewUseView"), "name")
		dict:setObject(CCString:create(minfo:call("getSite")), "site")
		dict:setObject(CCString:create(1), "fromView")
		dict:setObject(CCString:create(minfo:call("getHeroId")), "heroId")
		LuaController:call("openPopViewInLua", dict)
	end 
	

end

function EquipmentSelCell:gotoWorkShopView(p)

end

function EquipmentSelCell:onMoreButtonClick()
	if self.m_isChangeButton then
  		local NewToolNumSelectView = Drequire("game.CommonPopup.NewToolNumSelectView")
		local view = NewToolNumSelectView:create(self.m_itemId, self.m_rateNum, math.min(self.m_needNum, self.m_num + self.m_curSelectNum ), nil, 4 , "221006" , "102137" , nil , CHANGE_PAPER_SEL , nil)
		PopupViewController:addPopupView(view)
	else
		LiBaoController.getInstance():setIsNeedRemoveMarkView(true)
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
		PopupViewController:call("addPopupView", view)
	end
end

return EquipmentCreateView