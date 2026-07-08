local NewEquipActiveView = class("NewEquipActiveView",
	function()
		return PopupBaseView:create()		
	end
)

local eq_pro_color = cc.c3b(66, 156, 224)
local eq_pro_color1 = cc.c3b(201, 2, 1)
local eq_pro_color2 = cc.c3b(96, 96, 96)


function NewEquipActiveView:create(uuid)
	CCLoadSprite:call("loadDynamicResourceByName", "CommonParticle_face")
	local view = NewEquipActiveView.new()
    Drequire("game.equipment.NewEquip.NewEquipActiveView_ui"):create(view, 1)
    if view:initView(uuid) then
        return view
    end
end

function NewEquipActiveView:initView(uuid)
	if self:init(true, 0) == false then return false end

	self:setHDPanelFlag(true)
	-- self:call("setModelLayerOpacity", 0)

	if CCCommonUtilsForLua:isIosAndroidPad() then self.ui.nodeccb:setScale(2.0) end

    self.m_activeBtnArr = {
        self.ui.m_activeBtn1,
        self.ui.m_activeBtn2,
        self.ui.m_activeBtn3,
        self.ui.m_activeBtn4
    }

	self.uuid = uuid

	local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.uuid)
	if not minfo then return false end

	local itemId = minfo:call("getEquipId")
	local color = minfo:call("getColor")
	local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
	local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)

	local icon = CCLoadSprite:createSprite(iconPath, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 100, true)

	local bg = CCLoadSprite:createSprite(bgPath)
	CCCommonUtilsForLua:setSpriteMaxSize(bg, 100, true)

	self.ui.m_picNode:addChild(bg)
	self.ui.m_picNode:addChild(icon)
	self.ui.m_nameLabel:setString(getLang("119051"))

	local name = minfo:call("getName")
	local level = minfo:call("getLevel")
	local equipName = string.format("%s   %s%d", getLang(name), _lang("102203"), level)     --102203=等级
	self.ui.m_name1Label:setString(equipName)

	local nameColor = EquipmentController:getEquipShowColor(color)
	self.ui.m_name1Label:setColor(nameColor)
	self.ui.m_msg2Label:setString(getLang("119056"))

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_activeBtn1, getLang("9310041"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_activeBtn2, getLang("9310041"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_activeBtn3, getLang("9310041"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_activeBtn4, getLang("9310041"))

	self:refreshView(false)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	
	return true
end

function NewEquipActiveView:refreshView(showPowerAni)
	self:removeWaitInterface()

	local minfo = EquipmentController:call("getMyEquipInfoByUuid", self.uuid)
	if not minfo then return end

	local itemId = minfo:call("getEquipId")
	local showDias = minfo:getProperty("showDias") 
	local values = minfo:getProperty("values")
	local extraShowDias = {}

	local diaNum = sizen(showDias)
	self.extraCount = diaNum - minfo:getProperty("extraCount")

	local begin = diaNum - self.extraCount + 1
	for index = begin, diaNum, 1 do
		table.insert(extraShowDias, showDias[index])
	end

	self.ui.m_propertyNode1:setVisible(false)
	self.ui.m_propertyNode2:setVisible(false)
	self.ui.m_propertyNode3:setVisible(false)
	self.ui.m_propertyNode4:setVisible(false)

	-- Dprint("diaNum, extraCount", diaNum, self.extraCount)
	-- dump(extraShowDias, "extraShowDias")

    self.equipExpand = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "expand")
	local ran_num = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "ran_num"))
	for index = 1, ran_num do
		if index < 5 then 
			self.ui["m_propertyNode" .. index]:setVisible(true)
		end
	end

	--当前正在激活的随机属性索引
	local activeIndex = self.extraCount + 1	

	--强化属性数值提升
	local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "isStrengthen")
	local strengthLevel = 0
	if isCanStrength == "1" and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
		strengthLevel = minfo:call("getStrengthLevel") or 0
	end
	for index = 1, ran_num do
		if index < activeIndex then
			local dialog = extraShowDias[index]
			local buff = minfo:call("getBuffStr", begin + index - 1,strengthLevel)
			self.ui["m_info" .. index .. "Label"]:setString(getLang(dialog))
			self.ui["m_num" .. index .. "Label"]:setString(buff)
			self.ui["m_num" .. index .. "Label"]:setVisible(true)
			self.ui["m_rate" .. index .. "Label"]:setVisible(false)
			self.ui["m_activeBtn" .. index]:setVisible(false)
			self.ui["m_info" .. index .. "Label"]:setColor(eq_pro_color)
			self.ui["m_num" .. index .. "Label"]:setColor(eq_pro_color)
			self.ui["m_info" .. index .. "Label"]:setPositionY(0)
			self.ui["m_extra" .. index .. "Label"]:setVisible(false)
		elseif index == activeIndex then
			local rpActiveRate = minfo:getProperty("rpActiveRate")
			-- Dprint("rpActiveRate", rpActiveRate)
			local rpActiveStr = getLang("9310042") .. " " .. string.format("%.1f", rpActiveRate * 100) .. "%"
			self.ui["m_info" .. index .. "Label"]:setString(getLang("9310043"))
			self.ui["m_num" .. index .. "Label"]:setVisible(false)
			self.ui["m_activeBtn" .. index]:setVisible(true)
			self.ui["m_activeBtn" .. index]:setEnabled(true)
			self.ui["m_rate" .. index .. "Label"]:setVisible(true)
			self.ui["m_rate" .. index .. "Label"]:setString(rpActiveStr)
			self.ui["m_rate" .. index .. "Label"]:setColor(cc.GREEN)
			self.ui["m_info" .. index .. "Label"]:setColor(eq_pro_color1)
			self.ui["m_info" .. index .. "Label"]:setPositionY(20)
			self.ui["m_extra" .. index .. "Label"]:setVisible(true)
			self.ui["m_extra" .. index .. "Label"]:setColor(eq_pro_color2)
			local addRate = minfo:getProperty("addRate")
			-- Dprint("addRate", addRate)
			self.ui["m_extra" .. index .. "Label"]:setString("(" .. getLang("9310142") .. " " .. string.format("%.1f", addRate * 100) .. "%)")

			local x, y = self.ui["m_activeBtn" .. index]:getPosition()
			self.ui.m_costNode:setPosition(x, y - 35)
			self.ui.m_costNode:retain()
			self.ui.m_costNode:removeFromParent()
			self.ui["m_propertyNode" .. index]:addChild(self.ui.m_costNode)
			self.ui.m_costNode:release()
		else
			self.ui["m_info" .. index .. "Label"]:setString(getLang("9310043"))
			self.ui["m_num" .. index .. "Label"]:setVisible(false)
			self.ui["m_activeBtn" .. index]:setVisible(true)
			self.ui["m_activeBtn" .. index]:setEnabled(false)
			self.ui["m_rate" .. index .. "Label"]:setVisible(false)
			self.ui["m_info" .. index .. "Label"]:setColor(eq_pro_color2)
			self.ui["m_info" .. index .. "Label"]:setPositionY(0)
			self.ui["m_extra" .. index .. "Label"]:setVisible(false)
		end
	end

	self.ui.m_costNode:setVisible(false)
	self.ui.m_itemNode:setVisible(false)
	self.ui.m_itemNum:setVisible(false)
	self.ui.m_getNode:setVisible(false)

	if activeIndex <= ran_num then
		local expand_item = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "expand_item")
		-- Dprint("expand_item", expand_item, itemId)
		local solts = splitString(expand_item, "|")
		if solts[activeIndex] then
			local solt = solts[activeIndex]
			local data = splitString(solt, ";")
			if #data == 2 then
				local itemId = atoi(data[1])
				local itemNum = atoi(data[2])

				self.needItemId = itemId

				local tinfo = ToolController:call("getToolInfoForLua", itemId)
				if tinfo then
					local itemCnt = tinfo:call("getCNT")
					self.ui.m_itemNum:setString(CC_CMDITOA(itemCnt))
				end
				self.ui.m_cItemNum:setString(CC_CMDITOA(itemNum))

				CCCommonUtilsForLua:call("createGoodsIcon", itemId, self.ui.m_cItemNode, CCSizeMake(35, 35))
				self.ui.m_cItemNode:getChildByTag(GOODS_BG_TAG):removeFromParent()
				CCCommonUtilsForLua:call("createGoodsIcon", itemId, self.ui.m_itemNode, CCSizeMake(50, 50))
				self.ui.m_itemNode:getChildByTag(GOODS_BG_TAG):removeFromParent()

				self.ui.m_costNode:setVisible(true)
				self.ui.m_itemNode:setVisible(true)
				self.ui.m_itemNum:setVisible(true)
				self.ui.m_getNode:setVisible(true)
			end
		end
	end

	if PowerCtrl:getInstance():isOpenEquipNewPower() then
		local power = EquipmentController:getTotalEquipmentPower(minfo)
		if showPowerAni then
			local subPower = power - self.oldPower
			PowerCtrl:getInstance():showPowerAni(self, subPower)
		end
		self.oldPower = power
	end
end

function NewEquipActiveView:onEnter( ... )
	local function callback1(ref)
		self:refreshView(true)
		-- 精雕成功特效
		self.ui.m_particleIconNode:stopAllActions()
		self.ui.m_particleIconNode:removeAllChildren()
		for i = 1, 4 do
			self.ui["m_particleProp" .. i .. "Node"]:removeAllChildren()
		end
		local tbl = dictToLuaTable(ref)
		local preExtraCount = tonumber(tbl.preExtraCount)
		local curExtraCount = tonumber(tbl.curExtraCount)
		if preExtraCount < curExtraCount then
			-- 播放装备新增属性上的特效
			for i = 1, 4 do
				if preExtraCount < i and i <= curExtraCount then
					local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
					local plistPath = rootPath .. "skinparticle/zb_Extraction_4.plist"
					local particle = ParticleController:call("createParticleForLua", plistPath)
					if particle then
						self.ui["m_particleProp" .. i .. "Node"]:addChild(particle)
					end
				end
			end
			-- 延时播放装备图标上的特效
			local delay = cc.DelayTime:create(1.0)
			local function callback()
				local tblParticle = {
					"zb_Extraction_0",
					"zb_Extraction_1",
					"zb_Extraction_2",
					"zb_Extraction_3"
				}
				for _, v in pairs(tblParticle) do
					local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
					local plistPath = rootPath .. "skinparticle/" .. v .. ".plist"
					local particle = ParticleController:call("createParticleForLua", plistPath)
					if particle then
						self.ui.m_particleIconNode:addChild(particle)
					end
				end
			end
			local callfunc = cc.CallFunc:create(callback)
			local sequence = cc.Sequence:create(delay, callfunc)
			self.ui.m_particleIconNode:runAction(sequence)
		end
	end
	local function callback2() self:removeWaitInterface() end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "equip.rpActive.back")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "equip.rpActive.remove")
end

function NewEquipActiveView:onExit( ... )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.rpActive.back") 
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.rpActive.remove") 
end

function NewEquipActiveView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function NewEquipActiveView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
	CCSafeNotificationCenter:postNotification("equip.close.view")
end

function NewEquipActiveView:removeWaitInterface( )
	if self.m_waitInterface then
    	self.m_waitInterface:call("remove")
    	self.m_waitInterface = nil
	end
end

function NewEquipActiveView:onActiveBtn1Click( ... )
    self:onActiveBtnClickImpl(1)
end

function NewEquipActiveView:onActiveBtn2Click( ... )
    self:onActiveBtnClickImpl(2)
end

function NewEquipActiveView:onActiveBtn3Click( ... )
    self:onActiveBtnClickImpl(3)
end

function NewEquipActiveView:onActiveBtn4Click( ... )
    self:onActiveBtnClickImpl(4)
end

function NewEquipActiveView:onActiveBtnClickImpl(index)
    if self.equipExpand == "1" then
        self.m_waitInterface = GameController:call("showWaitInterface1", self.m_activeBtnArr[index])
        EquipmentController:activeRandomProperty(self.uuid, self.extraCount)
    else
        -- 10200563=此装备无法进行精雕，请直接锻造高品质装备
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200563"))
    end
end

function NewEquipActiveView:onGetBtnClick( ... )
	if self.needItemId then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.needItemId))
		PopupViewController:call("addPopupView", view)
	end
end

return NewEquipActiveView