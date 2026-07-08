local EquipmentRecastView = class("EquipmentRecastView", function() return PopupBaseView:call("create") end)
EquipmentRecastView.__index = EquipmentRecastView
------------------------------------- 重铸消息 START --------------------------
EquipmentRecastCmd = class("EquipmentRecastCmd", LuaCommandBase)
function EquipmentRecastCmd.create(name, uuid)
	MyPrint("EquipmentRecastCmd.create ",uuid)
    local ret = EquipmentRecastCmd.new()
    ret:initWithName(name)
    ret:putParam("uuid",CCString:create(tostring(uuid)))
    return ret
end

function EquipmentRecastCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("EquipmentRecastCmd:handleReceive | parse flag=", flag)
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

function EquipmentRecastView:create( uuid )
	local ret = EquipmentRecastView.new()
    Drequire("game.equipment.NewEquip.EquipmentRecastView_ui"):create(ret, 0)
    if ret:initView(uuid) == false then
        return nil
    end
    return ret
end

function EquipmentRecastView:initView( uuid )
	if FunOpenController:isUnlock("fun_reforge", true) == false then
		return false
	end
	MyPrint("EquipmentRecastView:initView",uuid)
	local extHeight = self:getExtendHeight()
	-- self.ui.m_extraPropList:setPositionY(self.ui.m_extraPropList:getPositionY()- self:getExtendHeight() / 2)
	self.ui.m_progressNode:setPositionY(self.ui.m_progressNode:getPositionY() + self:getExtendHeight()/2 )
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.m_middleNode:setPositionY(self.ui.m_middleNode:getPositionY() - self:getExtendHeight())
	else

		self.ui.m_middleNode:setPositionY(self.ui.m_middleNode:getPositionY() - self:getExtendHeight())
	end
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end
	
	self.m_uuid = uuid
	self:setData()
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

function EquipmentRecastView:setData(  )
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

	local iconPath = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
	local icon = CCLoadSprite:call("createSprite", iconPath, CCLoadSpriteType_EQUIP)
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 130, true)
	self.ui.m_newEIconNode:addChild(icon)

	self:setTitleName(getLang("221037")) --221037=重铸

	local strName = getLang(mInfo:call("getName")) .. " " .. getLang("102203") .. " " .. tostring(mInfo:call("getLevel"))
	self.ui.m_nameLabel:setString(strName)
	self:setLabelColor()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_equipCrtBtn, getLang("221037"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_saveBtn, getLang("115035"))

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

	self.ui.m_resLabel:setString(CC_CMDITOA(self.m_curResNum) .. "/" .. self.m_resNeedNum)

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
	self.ui.m_costLabel:setString(tool:call("getCNT") .. "/" .. itemNeedNum)
	self.ui.m_addGoodsNode:setPositionX(self.ui.m_costLabel:getPositionX() + self.ui.m_costLabel:getContentSize().width + self.ui.m_addResBtn:getContentSize().width+100)

	if self.m_curResNum < tonumber(reforgeCostVec[2]) or tool:call("getCNT") < itemNeedNum then 
		self.ui.m_equipCrtBtn:setEnabled(false)
	else
		self.ui.m_equipCrtBtn:setEnabled(true)
	end

	self.m_reforgeRandomID = CCCommonUtilsForLua:getPropById(self.m_itemId, "reforgeRandomID")

	if self.m_reforgeRandomID then 
		self.m_dialogVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "dialog"), "|")
		local valueKey = "value" .. tostring(self.m_color)
		self.m_valueVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, valueKey), "|")
		self.m_libraryType = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "libraryType"), "|")
		self.m_effectVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "effect"), "|")
		self.m_rateVec = string.split(CCCommonUtilsForLua:getPropById(self.m_reforgeRandomID, "rate"), "|")
	end

	dump(self.m_dialogVec, "m_dialogVec")

	dump(self.m_valueVec, "m_valueVec")
	dump(self.m_libraryType, "m_libraryType")

	dump(self.m_effectVec, "m_effectVec")
	local showDiass = mInfo:getProperty("showDias")
	local valuess = mInfo:getProperty("values")

	local extraCount = mInfo:getProperty("extraCount")

	



	self:setProgress()
	
	self:setCurProp()
	self:setAllPropList()
	self.m_crtLock = true
end

function EquipmentRecastView:setLabelColor(  )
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

function EquipmentRecastView:setProgress(  )
	local percent = (self.m_curRecastNumber % self.m_comboNum ) / (self.m_comboNum - 1)
    tolua.cast(self.ui.m_pProgress, "cc.ProgressTimer")
    self.ui.m_pProgress:setPercentage(percent*100)
    if percent == 1 then 
	    self.ui.m_particleNode:setVisible(true)
	else
		self.ui.m_particleNode:setVisible(false)
	end
end

function EquipmentRecastView:setParticle(  )
	local par1 = ParticleController:call("createParticle", "Alliancebox_gol")
    self.ui.m_particleNode:addChild(par1)
end

function EquipmentRecastView:setCurProp( )
	local mInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	self.m_curProp = {}
	local showDiass = mInfo:getProperty("showDias")
	local valuess = mInfo:getProperty("values")
	local extraCount = mInfo:getProperty("extraCount")
	local refinePropertyVec = string.split(mInfo:call("getRefineProperty"), "|")
	local refineValues = {}
	local refineDias = {}
	dump(refinePropertyVec,"refinePropertyVec~~")
	if mInfo:call("getRefineProperty") == "" then 
		self.ui.m_saveBtn:setEnabled(false)
	else
		self.ui.m_saveBtn:setEnabled(true)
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
end

function EquipmentRecastView:setAllPropList(  )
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
	dump(allProp, "EquipmentRecastView:setAllPropList")
	self.ui:setTableViewDataSource("m_desListTableView", allProp)

end

function EquipmentRecastView:onAddGoodsBtnClick(  )
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_reforgeItemId)
	PopupViewController:call("addPopupView", view)
end

function EquipmentRecastView:onAddResBtnClick(  )
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Silver)
	PopupViewController:addPopupInView(view)
end

function EquipmentRecastView:onClickTipBtn(  )
	self.ui.m_desNode:setVisible(true)
end

-- 增加概率显示
function EquipmentRecastView:initProbability()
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

function EquipmentRecastView:onClickProbabilityBtn()
    self:initProbability()
    local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create(self.m_probability)
    PopupViewController:addPopupView(view)
end

function EquipmentRecastView:onClickSaveCrtBtn(  )
	local function done()
		local cmd = EquipMeltSaveCommand.create("ds.ref.confirm",self.m_uuid)
		cmd:send()
	end
	--111796=您确定要替换原有的随机属性吗？
	YesNoDialog:show(getLang('111796'), done)
end

function EquipmentRecastView:onClickEquipCrtBtn(  )
	if self.m_crtLock == true then  --若前一条请求没有返回则不处理此次点击
		if self.m_goldPropNum == 3 then
			local function callback(  )
				self.m_crtLock = false 
				local cmd = EquipmentRecastCmd.create("equip.reforge",self.m_uuid)
				cmd:send()
			end
			--169813=您已经刷新到了珍贵的重复属性，确认要继续刷新吗？
			YesNoDialog:call("show", getLang("169813"), cc.CallFunc:create(callback))
		else
			self.m_crtLock = false 
			local cmd = EquipmentRecastCmd.create("equip.reforge",self.m_uuid)
			cmd:send()
		end
	end
end

function EquipmentRecastView:getDataBack( data )
	local tbl = dictToLuaTable(data)
	
	dump(tbl,"EquipmentRecastView:getDataBack")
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

function EquipmentRecastView:getSaveDataBack(data)
	EquipmentController:call("getInstance"):call("retSaveMeltEquip", data)
	self:setData(self.m_uuid)
end

function EquipmentRecastView:onTouchBegan(x,y)
	return true
end



function EquipmentRecastView:onTouchEnded(x,y)
	if not isTouchInside(self.ui.m_desBg,x,y) then 
		self.ui.m_desNode:setVisible(false)
	end
end

function EquipmentRecastView:onEnter(  )
	self:call("showCloseBtn", true)
	self:setData(self.m_uuid)
	registerScriptObserver(self, self.getDataBack, "equip_reforge_finish")
	registerScriptObserver(self, self.getSaveDataBack, "equip_save_finish")
	registerScriptObserver(self, self.setData, PAYMENT_COMMAND_RETURN)
end

function EquipmentRecastView:onExit(  )
	self:call("showCloseBtn", false)
	unregisterScriptObserver(self, "equip_reforge_finish")
	unregisterScriptObserver(self, "equip_save_finish")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

return EquipmentRecastView

------------------------------------ 重铸界面 END ------------------------------------