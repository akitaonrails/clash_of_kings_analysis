local auto_default_id = "random"
local auto_cell_count = 3
local random_orange_id = "52620506"
local orange_libtype = 4

local EquipmentRecastViewNew = class("EquipmentRecastViewNew", function() return PopupBaseView:call("create") end)
EquipmentRecastViewNew.__index = EquipmentRecastViewNew
------------------------------------- 重铸消息 START --------------------------
EquipmentRecastNewCmd = class("EquipmentRecastNewCmd", LuaCommandBase)
function EquipmentRecastNewCmd.create(name, uuid)
	MyPrint("EquipmentRecastNewCmd.create ",uuid)
    local ret = EquipmentRecastNewCmd.new()
    ret:initWithName(name)
    ret:putParam("uuid",CCString:create(tostring(uuid)))
    return ret
end

function EquipmentRecastNewCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("EquipmentRecastNewCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("equip_reforge_finish",params)
    return true
end

------------------------------------- 重铸消息 END --------------------------------

------------------------------------- 保存消息 START ------------------------------
EquipMeltSaveCommand = class("EquipMeltSaveCommand", LuaCommandBase)
function EquipMeltSaveCommand.create( name, uuid )
	local ret = EquipMeltSaveCommand.new()
    ret:initWithName(name)
    ret:putParam("uuid",CCString:create(tostring(uuid)))
    return ret
end

function EquipMeltSaveCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("EquipMeltSaveCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("equip_save_finish",params)
    return true
end


------------------------------------- 保存消息 END --------------------------------



------------------------------------- 重铸界面 START ------------------------------

function EquipmentRecastViewNew:create( uuid )
	local ret = EquipmentRecastViewNew.new()
    Drequire("game.equipment.NewEquip.EquipmentRecastViewNew_ui"):create(ret, 0)
    if ret:initView(uuid) == false then
        return nil
    end
    return ret
end

function EquipmentRecastViewNew:initView( uuid )
	if FunOpenController:isUnlock("fun_reforge", true) == false then
		return false
	end
	MyPrint("EquipmentRecastViewNew:initView",uuid)
	local extHeight = self:getExtendHeight()
	-- self.ui.m_extraPropList:setPositionY(self.ui.m_extraPropList:getPositionY()- self:getExtendHeight() / 2)
	-- self.ui.m_progressNode:setPositionY(self.ui.m_progressNode:getPositionY() + self:getExtendHeight()/2 )
	if CCCommonUtilsForLua:isIosAndroidPad() then
		-- self.ui.m_middleNode:setPositionY(self.ui.m_middleNode:getPositionY() - self:getExtendHeight())
	else

		-- self.ui.m_middleNode:setPositionY(self.ui.m_middleNode:getPositionY() - self:getExtendHeight())
	end
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		-- self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end


	if extHeight <= 284 then
		local tt = cc.p(self.ui.m_posBottom:getPosition())
		local pos = self.ui.m_posBottom:getParent():convertToWorldSpace(cc.p(self.ui.m_posBottom:getPosition()))
		pos = self.ui.m_btmMidNode:getParent():convertToNodeSpace(pos)
		local y = pos.y - extHeight - 4
		self.ui.m_btmMidNode:setPositionY(y)
		y = y + 130
		self.ui.m_autoNode:setPositionY(y)
		y = y + 337
		self.ui.m_progressNode:setPositionY(y)
	else
		local tt = cc.p(self.ui.m_posBottom:getPosition())
		local pos = self.ui.m_posBottom:getParent():convertToWorldSpace(cc.p(self.ui.m_posBottom:getPosition()))
		pos = self.ui.m_btmMidNode:getParent():convertToNodeSpace(pos)
		local offest = extHeight - 284
		local y = pos.y - extHeight - 4
		self.ui.m_btmMidNode:setPositionY(y)
		y = y + 130 + offest/4
		self.ui.m_autoNode:setPositionY(y)
		y = y + 337 + offest/4
		self.ui.m_progressNode:setPositionY(y)

		self.ui.m_extraPropList:setPositionY(self.ui.m_extraPropList:getPositionY() - offest/4)
	end

	local y = self.ui.m_progressNode:getPositionY()
	self.ui.m_desNode:setPositionY(y + 50)

	
	self.m_uuid = uuid
	-- self:setData()
	self:setParticle()

    local showProbability = CCCommonUtilsForLua:isFunOpenByKey("equipment_combine_probability")
    self.ui.m_probabilityBtn:setVisible(showProbability)
    self.ui.m_probabilityLabel:setVisible(showProbability)

	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
	return true
end

function EquipmentRecastViewNew:setData(  )
	local mInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_uuid)
	self.m_itemId = mInfo:getProperty("m_strEquipId")
	self.m_color = mInfo:call("getColor")
	local reforgeItemStr = CCCommonUtilsForLua:getPropById(self.m_itemId, "reforgeItem")
	local reforgeItemVec = string.split(reforgeItemStr, ";")
	self.m_reforgeItemId = reforgeItemVec[1]
	self.m_curRecastNumber = 0
	self.m_comboNum = EquipmentController.m_comboMax
	if mInfo:getProperty("recastCount") then
		self.m_curRecastNumber = mInfo:getProperty("recastCount")
	end
	self.ui.m_curNum:setString(getLang("221039")..self.m_curRecastNumber)
	self.ui.m_maxCount:setString(tostring(self.m_comboNum))

	if PowerCtrl:getInstance():isOpenEquipNewPower() then
		self.m_oldPower = EquipmentController:getTotalEquipmentPower(mInfo)
	end

	if not self.m_newEIconNodeIcon then
		local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
		local icon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_EQUIP)
		CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 130, true)
		self.m_newEIconNodeIcon = icon
		self.ui.m_newEIconNode:addChild(icon)
	end

	self:setTitleName(getLang("221037")) --221037=重铸

	local strName = getLang(mInfo:call("getName")) .. " " .. getLang("102203") .. " " .. tostring(mInfo:call("getLevel"))
	self.ui.m_nameLabel:setString(strName)
	self:setLabelColor()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, getLang("221037"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_saveBtn, getLang("115035"))

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_stopAutoBtn, getLang("52620503"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_startAutoBtn, getLang("52620500"))

	local reforgeCostStr = CCCommonUtilsForLua:getPropById(self.m_itemId, "reforgeCost")
	local reforgeCostVec = string.split(reforgeCostStr, ";")
	local resType = tonumber(reforgeCostVec[1])
	self.m_resNeedNum = 0

	if self.m_curRecastNumber < EquipmentController.m_recastSumUpperLimit then
		self.m_resNeedNum = tonumber(reforgeCostVec[2]) * (1 + self.m_curRecastNumber * EquipmentController.m_recastSumPercent / 100)
		
	else
		self.m_resNeedNum = tonumber(reforgeCostVec[2]) * (1 + tonumber(EquipmentController.m_recastSumUpperLimit ) * EquipmentController.m_recastSumPercent / 100)
	end


	self.m_curResNum = CCCommonUtilsForLua:call("getCurResourceByType", resType)

	self.ui.m_resLabel:setString(CC_ITOA_K(self.m_curResNum) .. "/" .. CC_ITOA_K(self.m_resNeedNum))

	self.ui.m_addResNode:setPositionX(self.ui.m_resLabel:getPositionX() + self.ui.m_resLabel:getContentSize().width + self.ui.m_addGoodsBtn:getContentSize().width)


	
	local tool = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_reforgeItemId))
	local iconStr = CCCommonUtilsForLua:call("getIcon", self.m_reforgeItemId)
	self.ui.m_goodsIcon:setSpriteFrame(CCLoadSprite:call("loadResource", iconStr))
	local itemNeedNum = 0
	if self.m_curRecastNumber < EquipmentController.m_recastSumUpperLimit then
		itemNeedNum = tonumber(reforgeItemVec[2]) * (1 + self.m_curRecastNumber * EquipmentController.m_recastSumPercent / 100)
		
	else
		itemNeedNum = tonumber(reforgeItemVec[2]) * (1 + tonumber(EquipmentController.m_recastSumUpperLimit ) * EquipmentController.m_recastSumPercent / 100)
	end
	self.ui.m_costLabel:setString(CC_ITOA_K(tool:call("getCNT")) .. "/" .. CC_ITOA_K(itemNeedNum))
	self.ui.m_addGoodsNode:setPositionX(self.ui.m_costLabel:getPositionX() + self.ui.m_costLabel:getContentSize().width + self.ui.m_addResBtn:getContentSize().width+100)

	if self.m_curResNum < tonumber(reforgeCostVec[2]) or tool:call("getCNT") < itemNeedNum then 
		self.ui.m_equipCrtBtn:setEnabled(false)
		self.ui.m_startAutoBtn:setEnabled(false)
		if self.m_ingAuto then
			self:onClickStopAutoBtn()
		end
	else
		self.ui.m_equipCrtBtn:setEnabled(true)
		self.ui.m_startAutoBtn:setEnabled(true)
	end

	local width_1 = self.ui.m_goodsIcon:getContentSize().width * self.ui.m_goodsIcon:getScale()
	local size_2 = self.ui.m_costLabel:getContentSize()
	local width = width_1 + size_2.width + self.ui.m_addGoodsBtn:getContentSize().width
	local left = self.ui.m_pos1:getPositionX() - width/2
	self.ui.m_goodsIcon:setPositionX(left + width_1/2)
	self.ui.m_costLabel:setPositionX(left + width_1)
	local x = self.ui.m_costLabel:getPositionX()
	self.ui.m_addGoodsNode:setPositionX(x + size_2.width + 10 + self.ui.m_addGoodsBtn:getContentSize().width/2)
	self.ui.m_itemIconBg1:setPositionX(self.ui.m_goodsIcon:getPositionX())
	self.ui.m_itemIconBg1:setContentSize(cc.size(self.ui.m_addGoodsNode:getPositionX() - self.ui.m_goodsIcon:getPositionX(), 34))

	width_1 = self.ui.m_itemIcon2:getContentSize().width * self.ui.m_itemIcon2:getScale()
	size_2 = self.ui.m_resLabel:getContentSize()
	width = width_1 + size_2.width + self.ui.m_addResBtn:getContentSize().width
	left = self.ui.m_pos2:getPositionX() - width/2
	self.ui.m_itemIcon2:setPositionX(left + width_1/2)
	self.ui.m_resLabel:setPositionX(left + width_1)
	x = self.ui.m_resLabel:getPositionX()
	self.ui.m_addResNode:setPositionX(x + size_2.width + 10 + self.ui.m_addResBtn:getContentSize().width/2)
	self.ui.m_itemIconBg2:setPositionX(self.ui.m_itemIcon2:getPositionX())
	self.ui.m_itemIconBg2:setContentSize(cc.size(self.ui.m_addResNode:getPositionX() - self.ui.m_itemIcon2:getPositionX(), 34))

	self.m_reforgeRandomID = CCCommonUtilsForLua:getPropById(self.m_itemId, "reforgeRandomID")

	if self.m_reforgeRandomID then 
		self.m_dialogVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "dialog"), "|")
		local valueKey = "value" .. tostring(self.m_color)
		self.m_valueVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, valueKey), "|")
		self.m_libraryType = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "libraryType"), "|")
		self.m_effectVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "effect"), "|")
		self.m_rateVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "rate"), "|")
	end

	-- dump(self.m_dialogVec, "m_dialogVec")

	-- dump(self.m_valueVec, "m_valueVec")
	-- dump(self.m_libraryType, "m_libraryType")

	-- dump(self.m_effectVec, "m_effectVec")
	local showDiass = mInfo:getProperty("showDias")
	local valuess = mInfo:getProperty("values")

	local extraCount = mInfo:getProperty("extraCount")

	



	self:setProgress()
	
	self:setCurProp()

	self.m_resetData = true
	-- self:setAllPropList()

	self.m_crtLock = true
end

function EquipmentRecastViewNew:setLabelColor(  )
	if self.m_color == 0 then 
        self.ui.m_nameLabel:setColor(cc.c3b(199, 190, 179))
    end
    if self.m_color == 1 then 
        self.ui.m_nameLabel:setColor(cc.c3b(86, 229, 120))
    end
    if self.m_color == 2 then 
        self.ui.m_nameLabel:setColor(cc.c3b(69, 153, 248))
    end
    if self.m_color == 3 then 
        self.ui.m_nameLabel:setColor(cc.c3b(175, 73, 234))
    end
    if self.m_color == 4 then 
        self.ui.m_nameLabel:setColor(cc.c3b(232, 119, 31))
    end
    if self.m_color == 5 then 
        self.ui.m_nameLabel:setColor(cc.c3b(255, 182, 0))
    end
end

function EquipmentRecastViewNew:setProgress(  )
	local percent = (self.m_curRecastNumber % self.m_comboNum ) / (self.m_comboNum - 1)
    tolua.cast(self.ui.m_pProgress, "cc.ProgressTimer")
    self.ui.m_pProgress:setPercentage(percent*100)
    if percent == 1 then 
	    self.ui.m_particleNode:setVisible(true)
	else
		self.ui.m_particleNode:setVisible(false)
	end
end

function EquipmentRecastViewNew:setParticle(  )
	local par1 = ParticleController:call("createParticle", "Alliancebox_gol")
    self.ui.m_particleNode:addChild(par1)
end

function EquipmentRecastViewNew:setCurProp( )
	local mInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	self.m_curProp = {}
	local showDiass = mInfo:getProperty("showDias")
	local valuess = mInfo:getProperty("values")
	local extraCount = mInfo:getProperty("extraCount")
	local refinePropertyVec = string.split(mInfo:call("getRefineProperty"), "|")
	local refineValues = {}
	local refineDias = {}
	-- dump(refinePropertyVec,"refinePropertyVec~~")
	if mInfo:call("getRefineProperty") == "" then 
		self.ui.m_saveBtn:setEnabled(false)
	else
		self.ui.m_saveBtn:setEnabled(true)
	end

	if self:isOnAuto() then
		self.ui.m_saveBtn:setEnabled(false)
	end
	

	for idx = extraCount+1, #showDiass do 
		local libType = 1 
		local effect 
		for j = 1, #self.m_dialogVec do 
			if showDiass[idx] == self.m_dialogVec[j] and (tonumber(valuess[idx]) - tonumber(self.m_valueVec[j]) < 0.0001) and (tonumber(valuess[idx]) - tonumber(self.m_valueVec[j]) > -0.0001) then  -- 处理浮点数精度缺失
				libType = self.m_libraryType[j]
				effect = string.split(self.m_effectVec[j], ";")[1]
				break
			end
		end
		local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(effect))
        local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(effect))
		self.m_curProp[idx - extraCount] = {
			libtype = tonumber(libType),
			dialog1 = showDiass[idx],
			dialog2 = format1 .. string.format("%.2f", tonumber(valuess[idx])) .. format2,
			arrow = false,
		}

	end

	self.m_curProp[#self.m_curProp+1] = {
		arrow = true,
	}


	self.m_goldPropNum = 0
	for idx = 1, #refinePropertyVec do 
		local libType = 1 
		local effect 
		if(#string.split(refinePropertyVec[idx], ",") == 3) then 
			for j = 1, #self.m_dialogVec do 
				if (string.split(refinePropertyVec[idx], ",")[3] == self.m_dialogVec[j]) and (tonumber(string.split(refinePropertyVec[idx], ",")[2]) == tonumber(self.m_valueVec[j]))then 
					libType = self.m_libraryType[j]
					effect = string.split(self.m_effectVec[j], ";")[1]
					break
				end
			end
			local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(effect))
	        local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(effect))
			self.m_curProp[#self.m_curProp+1] = {
				libtype = tonumber(libType),
				dialog1 = string.split(refinePropertyVec[idx], ",")[3],
				dialog2 = format1 .. string.format("%.2f", tonumber(string.split(refinePropertyVec[idx], ",")[2])) .. format2,
				arrow = false,
			}
			if tonumber(libType) == 4 then 
				self.m_goldPropNum = self.m_goldPropNum + 1 
			end
		end

	end
	
	self.ui:setTableViewDataSource("m_extraPropList", self.m_curProp)

	self:initAuto()
end

function EquipmentRecastViewNew:setAllPropList(  )
	self.ui:setTableViewDataSource("m_desListTableView", self:getAllPropList())
end

function EquipmentRecastViewNew:getAllPropList()
	local allProp = {}
	local listIdx = 1
	for idx = 1, #self.m_dialogVec do 
		if tonumber(self.m_rateVec[idx]) ~= 0 then 
			local effect = string.split(self.m_effectVec[idx], ";")[1]
			local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(effect))
	        local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(effect))
	        allProp[listIdx] = {
		        dialog1 = self.m_dialogVec[idx],
		        dialog2 = format1 .. string.format("%.2f", tonumber(self.m_valueVec[idx])) .. format2,
		        libtype = tonumber(self.m_libraryType[idx]),
		    }
	    listIdx = listIdx + 1 
		end
	end
	table.sort( allProp, function(a, b)
            return (tonumber(a.libtype)) > (tonumber(b.libtype))
        end)
	-- dump(allProp, "EquipmentRecastViewNew:setAllPropList")
	return allProp
end

function EquipmentRecastViewNew:onAddGoodsBtnClick(  )
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_reforgeItemId)
	PopupViewController:call("addPopupView", view)
end

function EquipmentRecastViewNew:onAddResBtnClick(  )
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Silver)
	PopupViewController:addPopupInView(view)
end

function EquipmentRecastViewNew:onClickTipBtn()
	if self.m_resetData then
		self.m_resetData = false
		self:setAllPropList()
	end
	self.ui.m_desNode:setVisible(true)
end

-- 增加概率显示
function EquipmentRecastViewNew:initProbability()
    if self.m_probability then
        return
    end

    -- 60;30;10;0|0;0;75;25
    local colorArr = {
        "119044", -- 绿色
        "119045", -- 蓝色
        "119046", -- 紫色
        "119047", -- 橙色
    }

    local titleArr = {
        "10200371",	-- 常规重铸
        "10200370",	-- 幸运重铸
    }

    local tempStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "equipment_combine_probability", "k1")
    local tempArr = string.split(tempStr, "|")
    self.m_probability = {}
    for index, value in ipairs(tempArr) do
        local tempPro = string.split(value, ";")
        local rewardData = {}

        for subIndex, subValue in ipairs(tempPro) do
            if atoi(subValue) > 0 then
                table.insert(rewardData, {
                    value = {
                        id = colorArr[subIndex],
                        rate = subValue,
                        precision = 1, -- 概率显示精度
                    },
                    type = "-1"
                })
            end
        end

        self.m_probability[index] = {
            title = getLang(titleArr[index]),
            rwdData = tableReverse(rewardData),
        }
        self.m_probability = tableReverse(self.m_probability)
    end
end

function EquipmentRecastViewNew:onClickProbabilityBtn()
    self:initProbability()
    local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create(self.m_probability)
    PopupViewController:addPopupView(view)
end

function EquipmentRecastViewNew:onClickSaveCrtBtn(  )
	local function done()
		local cmd = EquipMeltSaveCommand.create("ds.ref.confirm",self.m_uuid)
		cmd:send()
	end
	--111796=您确定要替换原有的随机属性吗？
	YesNoDialog:show(getLang('111796'), done)
end

function EquipmentRecastViewNew:onClickEquipCrtBtn(  )
	if self.m_crtLock == true then  --若前一条请求没有返回则不处理此次点击
		if self.m_goldPropNum == 3 and not self:isOnAuto() then
			local function callback(  )
				self.m_crtLock = false 
				local cmd = EquipmentRecastNewCmd.create("equip.reforge",self.m_uuid)
				cmd:send()
			end
			--169813=您已经刷新到了珍贵的重复属性，确认要继续刷新吗？
			YesNoDialog:call("show", getLang("169813"), cc.CallFunc:create(callback))
		else
			self.m_crtLock = false 
			local cmd = EquipmentRecastNewCmd.create("equip.reforge",self.m_uuid)
			cmd:send()
		end
	end
end

function EquipmentRecastViewNew:getDataBack( data )
	local tbl = dictToLuaTable(data)
	
	-- dump(tbl,"EquipmentRecastViewNew:getDataBack")
	local addInfo = MyEquipmentInfo:call("create", data)
	EquipmentController:call("addMyEquipmentInfoToList", addInfo)


	local reforgeCostStr = CCCommonUtilsForLua:getPropById(self.m_itemId, "reforgeCost")
	local reforgeCostVec = string.split(reforgeCostStr, ";")
	local resType = tonumber(reforgeCostVec[1])




	local afterResNum = self.m_curResNum - self.m_resNeedNum
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(tostring(afterResNum)), "silver")
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", dict)
	self:setData(self.m_uuid)

end

function EquipmentRecastViewNew:getSaveDataBack(data)
	EquipmentController:call("getInstance"):call("retSaveMeltEquip", data)
	local oldPower = self.m_oldPower
	self:setData(self.m_uuid)
	if PowerCtrl:getInstance():isOpenEquipNewPower() then
		local mInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_uuid)
		local curPower = EquipmentController:getTotalEquipmentPower(mInfo)
		local subPower = curPower - oldPower
		PowerCtrl:getInstance():showPowerAni(self, subPower)
	end
end

function EquipmentRecastViewNew:onTouchBegan(x,y)
	return true
end



function EquipmentRecastViewNew:onTouchEnded(x,y)
	if not isTouchInside(self.ui.m_desBg,x,y) then 
		self.ui.m_desNode:setVisible(false)
	end
end

function EquipmentRecastViewNew:onEnter(  )
	self:call("showCloseBtn", true)
	self:setData(self.m_uuid)
	registerScriptObserver(self, self.getDataBack, "equip_reforge_finish")
	registerScriptObserver(self, self.getSaveDataBack, "equip_save_finish")
	registerScriptObserver(self, self.setData, PAYMENT_COMMAND_RETURN)
end

function EquipmentRecastViewNew:onExit(  )
	self:call("showCloseBtn", false)
	unregisterScriptObserver(self, "equip_reforge_finish")
	unregisterScriptObserver(self, "equip_save_finish")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)

	self:stopAutoScheduler()
	self:saveAutoSet()
end

------------------------------------ 自动重铸 ------------------------------------

function EquipmentRecastViewNew:initAuto()

	self.m_allPropList = self:getAllPropList()
    table.insert(self.m_allPropList, 1, {dialog1 = auto_default_id})
	self:checkAddRandomOrangeAttr()

	if self.m_autoItems then
		for i,v in ipairs(self.m_autoItems) do
			v:refreshCellUI()
		end
		self:checkAuto()
		return
	end

	if not self.m_isLoadAuto then
		self.m_isLoadAuto = true
		self:loadAutoSet()
	end

	local count = 0
	for i=1, auto_cell_count do
		local tempData = self.m_curProp[i]
		if tempData and tempData.arrow then
			break
		end
		if tempData and not tempData.arrow then
			count = count + 1
		end
	end
	if self.m_autoIds then
		for i=count + 1, auto_cell_count do
			self.m_autoIds[i] = auto_default_id
		end
	end

	if not self.m_autoIds then
		self.m_autoIds = {auto_default_id, auto_default_id, auto_default_id}
	end

	self.m_autoItems = {}
	local EquipmentRecastAutoCell = Drequire("game.equipment.NewEquip.EquipmentRecastAutoCell")
	local size = self.ui.m_autoList:getContentSize()
	local top = size.height
	for i=1, auto_cell_count do
		local cell = EquipmentRecastAutoCell:create(self, i, i <= count)
		self.ui.m_autoList:addChild(cell)
		local cellSize = cell:getContentSize()
		cell:setPosition(cc.p(size.width/2 - cellSize.width/2, top - cellSize.height))
		top = top - cellSize.height - 5
		self.m_autoItems[i] = cell
	end
end

function EquipmentRecastViewNew:checkAddRandomOrangeAttr()
	local count = 0
	for j=1, #self.m_allPropList do
		local temp = self.m_allPropList[j]
		if temp and temp.libtype == orange_libtype then
			count = count + 1
		end
	end
	if count <= 1 then return end
	table.insert(self.m_allPropList, 2, {dialog1 = random_orange_id, libtype = orange_libtype})
end

function EquipmentRecastViewNew:checkAuto()
	self:stopAutoScheduler()

	if not self.ui.m_equipCrtBtn:isEnabled() then
		return
	end

	if not self:isOnAuto() then
		return
	end

	-- if #self.m_curProp < auto_cell_count + auto_cell_count + 1 then
	-- 	return
	-- end

	local arrowIndex = 0
	for i=1, #self.m_curProp do
		local temp = self.m_curProp[i]
		if temp and temp.arrow then
			arrowIndex = i
			break
		end
	end

	local length = #self.m_curProp - arrowIndex
	local tempProp = {}
	for i=1, length do
		tempProp[i] = self.m_curProp[i+arrowIndex].dialog1
	end
	local tempAutoIds = {}
	for i=1, #self.m_autoIds do
		tempAutoIds[i] = self.m_autoIds[i]
	end
	table.sort(tempAutoIds, function (a, b)
		return atoi(a) < atoi(b)
	end)
	
	local start = length
	for i=1, length do
		local temp = tempAutoIds[i]
		repeat
			if temp == auto_default_id  then
				start = start - 1
			  	break
			end
			for j=1, length do
				if tempProp[j] == temp then
					start = start - 1
					tempProp[j] = "-1"
					break
				end
				if tempProp[j] ~= "-1" and temp == random_orange_id and self.m_curProp[j+arrowIndex].libtype == orange_libtype then 
					start = start - 1
					tempProp[j] = "-1"
					break
				end
			end
		until true
	end
	
	if start == 0 then
		self:onClickStopAutoBtn()
	else
		self.m_schedulerId = self:getScheduler():scheduleScriptFunc(function(dt) 
			if self.ui.m_equipCrtBtn:isEnabled() then
				self:onClickEquipCrtBtn()
			end
		end, 1, false)
	end
end

function EquipmentRecastViewNew:stopAutoScheduler()
	if self.m_schedulerId then
		self:getScheduler():unscheduleScriptEntry(self.m_schedulerId)
	end
end

function EquipmentRecastViewNew:onLButtonClick()
	self.m_isOnAuto = not self.m_isOnAuto
	self:setAutoBtnOn(self.m_isOnAuto)
	self.ui.m_equipCrtBtn:setVisible(not self.m_isOnAuto)
	self.ui.m_startAutoBtn:setVisible(self.m_isOnAuto)
end

function EquipmentRecastViewNew:onClickStopAutoBtn()
	self.m_ingAuto = false
	self:stopAutoScheduler()
	self.ui.m_equipCrtBtn:setVisible(true)
	self.ui.m_saveBtn:setEnabled(true)
	self.ui.m_stopAutoBtn:setVisible(false)
	self.ui.m_startAutoBtn:setVisible(false)
	self.ui.m_lButton1:setEnabled(true)
end

function EquipmentRecastViewNew:isOnAuto()
    return self.m_ingAuto
end

function EquipmentRecastViewNew:isOpenAuto()
    return self.m_isOnAuto
end

function EquipmentRecastViewNew:getAutoSaveKey()
	return "equipment_recast_auto_set_" .. GlobalData:call("getPlayerInfo"):getProperty("uid") .. "_" .. self.m_itemId
end

function EquipmentRecastViewNew:saveAutoSet()
	local key = self:getAutoSaveKey()
	local data = self.m_autoIds[1] .. "|" .. self.m_autoIds[2] .. "|" .. self.m_autoIds[3]
	CCUserDefault:sharedUserDefault():setStringForKey(key, data)
	CCUserDefault:sharedUserDefault():flush()
end

function EquipmentRecastViewNew:setAutoBtnOn(isOn)
	self.m_isOnAuto = isOn
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_lSelectSprite, not isOn)
	self.ui.m_lSelectSprite:setPositionX(-self.ui.m_lSelectSprite:getPositionX())
end

function EquipmentRecastViewNew:onClickStartAuto()
	if self.m_isOnAuto then
		self.ui.m_saveBtn:setEnabled(false)
		self.ui.m_lButton1:setEnabled(false)
		self:setAutoBtnOn(false)
		self.ui.m_startAutoBtn:setVisible(false)
		self.ui.m_stopAutoBtn:setVisible(true)
		self.m_ingAuto = true
		self:onClickEquipCrtBtn()
	end
end

function EquipmentRecastViewNew:loadAutoSet()
	self.m_ingAuto = false
	self.m_isOnAuto = false
	self:setAutoBtnOn(false)

	local key = self:getAutoSaveKey()
	local data = CCUserDefault:sharedUserDefault():getStringForKey(key, "")
	if data ~= "" then self.m_autoIds = splitString(data, "|") end
	if not self.m_autoIds then
		return
	end
	local start = 0
	for i=1, #self.m_autoIds do
		repeat
			if self.m_autoIds[i] == auto_default_id then
				start = start +1
				break
			end
			for j=1, #self.m_allPropList do
				local temp = self.m_allPropList[j]
				if self.m_autoIds[i] == temp.dialog1 then
					start = start +1
					break
				end
			end
		until true
	end
	if start ~= auto_cell_count then
		self.m_autoIds = nil
	end
end

return EquipmentRecastViewNew

------------------------------------ 重铸界面 END ------------------------------------