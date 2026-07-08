--[[
	view：装备强化升级界面
	参数：装备uuid
--]]

-----------------------------EquipmentStrengthCommand------------------------------
--装备强化协议
local EquipmentStrengthCommand = class("EquipmentStrengthCommand", LuaCommandBase)
function EquipmentStrengthCommand:create(uuid)
	--TODO
	local ret = EquipmentStrengthCommand.new()
	ret:initWithName("equipment.strength")	
	ret:putParam("uuid", CCString:create(uuid))
	return ret
end

function EquipmentStrengthCommand:handleReceive(dict)
	local flag, params = self:parseMsg(dict, true)
	if type(flag) == "boolean" then
		dump("hxq EquipmentStrengthCommand:handleReceive....boolean")
		return flag
	end
	--扣除资源
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", params)
	CCSafeNotificationCenter:postNotification("EquipmentStrengthView.refreshView",params)
end

local EquipmentStrengthInfoCommand = class("EquipmentStrengthInfoCommand", LuaCommandBase)
function EquipmentStrengthInfoCommand:create(uuid)
	--TODO
	local ret = EquipmentStrengthInfoCommand.new()
	ret:initWithName("equipment.strengthInfo")	
	ret:putParam("uuid", CCString:create(uuid))
	return ret
end

function EquipmentStrengthInfoCommand:handleReceive(dict)
	local flag, params = self:parseMsg(dict, true)
	if type(flag) == "boolean" then
		dump("hxq EquipmentStrengthInfoCommand:handleReceive....boolean")
		return flag
	end
	CCSafeNotificationCenter:postNotification("EquipmentStrengthView.strengthInfo",params)
end
-----------------------------EquipmentStrengthCommand end------------------------------

local Cell_Size = cc.size(130, 120)

local EquipmentStrength2026View = class("EquipmentStrength2026View",function ()
	return PopupBaseView:create()
end)

EquipmentStrength2026View.__index = EquipmentStrength2026View


function EquipmentStrength2026View:create( uuid )
	local view = EquipmentStrength2026View.new()
	Drequire("game.equipment.EquipmentUpgrade.EquipmentStrength2026View_ui"):create(view, 0)
	if view:initView(uuid) then
		return view
	end
	return nil
end

function EquipmentStrength2026View:initView( uuid )
	registerTouchHandler(self)
	if uuid == nil then
		return false
	end
	self.m_uuid = uuid
	self.m_strengthFailTimes = 0

	self.ui.m_titleLabel:setString(getLang("221204"))	
	self.ui.m_btnLabel:setString(getLang("114049"))
	self.ui.m_nowLevel:setString(getLang("53142931"))
	self.ui.m_nowAddLabel:setString(getLang("53142932"))
	self:setHint1(0)
	self:setHint2(0)
	
	
	self:setViewData(false)
	self:getMaxStrengthLevel()
	self:getXMLData()
	self:showParticle()

	local cmdInfo = EquipmentStrengthInfoCommand:create(self.m_uuid)
	cmdInfo:send()
	
	return true
end

function EquipmentStrength2026View:setHint1(success_rate, showAnimation)
	self.ui.m_lbSuccessRate:setString(success_rate.."%")
	if showAnimation then
		self.ui.m_lbSuccessRate:stopAllActions()
		self.ui.m_lbSuccessRate:setScale(1)
		local scale1 = cc.ScaleTo:create(0.45, 1.5)
        local scale2 = cc.ScaleTo:create(0.35, 1)
        self.ui.m_lbSuccessRate:runAction(cc.Sequence:create(scale1,scale2))
	end
end

function EquipmentStrength2026View:setHint2(success_rate)
	self.ui.m_nodeHint2:removeAllChildren()
	local strRate = success_rate.."%"
	local str = getLang("53142935", strRate)
	local tempLb = cc.Label:createWithSystemFont(str, "Helvetica", 18)
    local width = tempLb:getContentSize().width+10
	-- str = "<s 18><c bcbcbcff>强化失败后增加<c 12c326ff>"..strRate.."<c bcbcbcff>的成功率"
	str = getLang("53142939", strRate, "<s 18><c bcbcbcff>", "<c 12c326ff>", "<c bcbcbcff>")
	local richLabel = IFHyperlinkText:call("create", str, cc.size(width, 40))
	self.ui.m_nodeHint2:addChild(richLabel)
end

function EquipmentStrength2026View:setViewData(showPowerAni, result)
	local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	if info == nil then
		return
	end
	self.m_equipId = tostring(info:call("getEquipId"))
	
    if PowerCtrl:getInstance():isOpenEquipNewPower() then
		local power = EquipmentController:getTotalEquipmentPower(info)
		self.ui.m_lblPower:setString(CC_CMDITOA(power))
        self.ui.m_nodePower:setVisible(true)
        self.ui.m_nodePower_old:setVisible(false)
        self.ui.m_sprPower:setPositionX(self.ui.m_lblPower:getPositionX() - self.ui.m_lblPower:getContentSize().width/2 - 10)
		if showPowerAni then
			local subPower = power - self.oldPower
			PowerCtrl:getInstance():showPowerAni(self, subPower)
		end
		self.oldPower = power
	else
		local power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", self.m_uuid)
        self.ui.m_nodePower:setVisible(false)
        self.ui.m_nodePower_old:setVisible(true)
		self.ui.m_equipPowerLabel:setString(CC_CMDITOA(power))
	end

	if showPowerAni then
		if tonumber(result) == 1 then
			CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect, self.ui.m_nowLevelNum,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_nowLevelNum))
		end
		CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect, self.ui.m_nowAddNum,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_nowAddNum))
	end

	self.strength_level = info:call("getStrengthLevel")
	for i=1,5 do
		local node = self.ui.m_nodeLevel:getChildByTag(i)
		if node then
			node:setVisible(false)
		else
			break
		end
	end
	local numWidth = 22
	local numHeight = 4
	local strLevel = tostring(self.strength_level)
	for i=1,#strLevel do
		local char = strLevel:sub(i, i)
		local sprite = self.ui.m_nodeLevel:getChildByTag(i)
		if sprite then
			sprite:setVisible(true)
			sprite:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_icon_"..char..".png"))
			sprite:setPosition(cc.p(i*numWidth, numHeight))
		else
			sprite = CCLoadSprite:createSprite("Common666_icon_"..char..".png")
			sprite:setPosition(cc.p(i*numWidth, numHeight))
			sprite:setTag(i)
			self.ui.m_nodeLevel:addChild(sprite)
		end
	end

	local name = info:call("getName")
	self.ui.m_name1Label:setString(getLang(name))
	self.color = info:call("getColor") --白色 0 金色5
	local labelColor = self:getLabelColorByquality(self.color)
	self.ui.m_name1Label:setColor(labelColor)

	local iconName = info:call("getIcon")..".png"	
	local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", self.color)
	local bgSpr = CCLoadSprite:createSprite(bgPicName)
	if bgSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(bgSpr, 100, true)
		self.ui.m_picBGNode:addChild(bgSpr)
	end
	local spr = CCLoadSprite:createSprite(iconName)	
	if spr then
		CCCommonUtilsForLua:setSpriteMaxSize(spr, 94, true)
		self.ui.m_picNode:addChild(spr)
	end
	
	self.ui.m_nowLevelNum:setString("+"..self.strength_level)
	self:refreshAddValue(self.strength_level, self.m_strengthFailTimes)
	
	--TODO判断是否达到最大强化等级
	self.ui.m_nextLevelNum:setString("+"..(self.strength_level+1))	
end

--获取最大强化等级
function EquipmentStrength2026View:getMaxStrengthLevel(  )
	local rateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_rate_new")
	self:setConfig("rate", rateStr)
	if self.m_rateArray then
		self.maxLevel = self.m_rateArray[#self.m_rateArray].max or 0
	else
		self.maxLevel = 0
	end
end

function EquipmentStrength2026View:refreshAddValue(level, failTimes)
	local nowAddbuff = self:getEffectValue(level)
	local addValue = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equipment_strengthen", "k1"))
	nowAddbuff = nowAddbuff + failTimes * addValue
	self.ui.m_nowAddNum:setString(tostring(nowAddbuff).."%")
end

function EquipmentStrength2026View:getLabelColorByquality( quality )
	quality = tonumber(quality)
	local color = cc.c3b(199,190,179)
	if quality == 1 then
		color = cc.c3b(86,229,120)
	elseif quality == 2 then
		color = cc.c3b(69,153,248)
	elseif quality == 3 then
		color = cc.c3b(175,73,234)
	elseif quality == 4 then
		color = cc.c3b(232,119,31)
	elseif quality == 5 then
		color = cc.c3b(237,213,56)
	end

	return color	
end

--读取前台表数据,并填充界面数据
function EquipmentStrength2026View:getXMLData(showAnimation)
	self.ui.m_levelUpBtn:setEnabled(true)

	if self.strength_level < self.maxLevel then
		--创建道具消耗的图标
		self.m_curCostArray = {}
		local costArray = self:getCostArray(self.strength_level + 1)
		local index = 0
		for k, v in pairs(costArray or {}) do
			index = index + 1
			local temp = {
				index = index,
				id = v.id,
				num = v.num,
			}
			table.insert(self.m_curCostArray,temp)
			local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(temp.id))
			if toolInfo then
				local ownNum = toolInfo:call("getCNT")
				if ownNum < tonumber(temp.num) then
					self.ui.m_levelUpBtn:setEnabled(false)
				end
			end
		end
		local width = Cell_Size.width * index
		local size = self.ui.m_tableView:getViewSize()
		if width < size.width then
			self.ui.m_tableView:setViewSize(cc.size(width, size.height))
			self.ui.m_tableView:setPositionX(-width/2 + 15)
		end
		self.ui:setTableViewDataSource("m_tableView", self.m_curCostArray)

		--属性数值
		self:refreshHint(self.strength_level+1, self.m_strengthFailTimes, showAnimation)
		local nextAddBuffValue = self:getEffectValue(self.strength_level+1)
		self.ui.m_nextAddNum:setString(nextAddBuffValue.."%")

		--钢材消耗	
		local iron_cost = self:getIronCost(self.strength_level + 1)
		local curNum = CCCommonUtilsForLua:call("getCurResourceByType", 4) --钢材
		if curNum < tonumber(iron_cost) then
			self.ui.m_resNumLabel:setColor(cc.c3b(250,20,0))
			self.ui.m_levelUpBtn:setEnabled(false)
		else
			self.ui.m_resNumLabel:setColor(cc.c3b(182,158,119))
		end
		self.ui.m_resNumLabel:setString(CC_ITOA_K(curNum).."/"..CC_ITOA_K(tonumber(iron_cost)))
		self.ui.m_addResNode:setPositionX(self.ui.m_resNumLabel:getPositionX() + self.ui.m_resNumLabel:getContentSize().width/2 + 20)
		self.ui.m_ironSpr:setPositionX(self.ui.m_resNumLabel:getPositionX() - self.ui.m_resNumLabel:getContentSize().width/2 - 20)

	else
		self.ui.m_spBg1:setPreferredSize(cc.size(298, 390))
		self.ui.m_spBg2:setPreferredSize(cc.size(298, 390))
		self.ui.m_spBg1:setPositionY(156)
		self.ui.m_spBg2:setPositionY(156)
		self.ui.m_lbHint:setString("")
		self.ui.m_nodeBtn:setPositionY(180)
		self.ui.m_touchNode:setContentSize(cc.size(584, 520))
		self.ui.m_touchNode:setPositionY(162)

		self.ui.m_nowLevelNum:setPositionX(self.ui.m_nowLevelNum:getPositionX() + 100)
		self.ui.m_nowAddNum:setPositionX(self.ui.m_nowAddNum:getPositionX() + 100)
		self.ui.m_nextLevelNum:setString("")
		self.ui.m_nextAddNum:setString("")
		self.ui.m_ironCostNode:setVisible(false)
		self.ui.m_spNext1:setVisible(false)
		self.ui.m_spNext2:setVisible(false)
		self.ui.m_nodeHint:setVisible(false)
		self.ui.m_levelUpBtn:setEnabled(false)
		self.ui.m_btnLabel:setString(getLang("169843"))--已达最大等级
		self.ui.m_costNode:setVisible(false)
	end
end

function EquipmentStrength2026View:refreshHint(level, failTimes, showAnimation)
	local success_rateAdd = self:getRateAdd(level)
	self:setHint2(success_rateAdd)
	local success_rate = self:getSuccessRate(level)
	success_rate = success_rate + failTimes * success_rateAdd
	self.ui.m_nodeHint2:setVisible(success_rate < 100)
	self.ui.m_nodeHint1:setPositionY(success_rate < 100 and 0 or -20)
	success_rate = math.min(success_rate, 100)
	self:setHint1(success_rate, showAnimation)
end

function EquipmentStrength2026View:setConfig(type, str)
	local key = "m_"..type.."Array"
	if self[key] then
		return
	end
	local RateTbl = string.split(str,"|")
	self[key] = {}
	for i,v in ipairs(RateTbl) do
		local data = string.split(v, ",")
		local temp = {
			min = atoi(data[1]),
			max = atoi(data[2]),
		}
		if temp.min == 1 then
			temp.min = 0
		end
		if type == "cost" then
			temp.value = data[3]
			temp.costArray = {}
			local costArray = string.split(temp.value,";")
			for index, value in ipairs(costArray) do
				local costDataConfig = string.split(value,":")
				local costData = {
					id = costDataConfig[1],
					num = costDataConfig[2],
				}
				table.insert(temp.costArray, costData)
			end
		else
			temp.value = atoi(data[3])
		end
		self[key][i] = temp
	end
end

function EquipmentStrength2026View:getSuccessRate(level)
	local rateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_rate_new")
	if not rateStr then
		return 0
	end
	self:setConfig("rate", rateStr)
	for _,v in ipairs(self.m_rateArray) do
		if level >= v.min and level <= v.max then
			return v.value
		end
	end
	return 0
end

function EquipmentStrength2026View:getRateAdd(level)
	local str = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_rate_add")
	if not str then
		return 0
	end
	self:setConfig("rateAdd", str)
	for _,v in ipairs(self.m_rateAddArray) do
		if level >= v.min and level <= v.max then
			return v.value
		end
	end
	return 0
end

function EquipmentStrength2026View:getIronCost(level)
	local ironStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_iron_new")
	if not ironStr then
		return 0
	end
	self:setConfig("iron", ironStr)
	for _,v in ipairs(self.m_ironArray) do
		if level >= v.min and level <= v.max then
			return v.value
		end
	end
	return 0
end

function EquipmentStrength2026View:getCostArray(level)
	local costStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_cost_new")
	if not costStr then
		return 0
	end
	self:setConfig("cost", costStr)
	for _,v in ipairs(self.m_costArray) do
		if level >= v.min and level <= v.max then
			return v.costArray
		end
	end
	return 0
end

function EquipmentStrength2026View:getEffectValue(level)
	if self.m_effectValueArray then
		local temp = self.m_effectValueArray[level]
		return temp and temp.value or 0
	end
	local xmlData = CCCommonUtilsForLua:getGroupByKey("equipment_strengthen_effect")
	if xmlData then
		self.m_effectValueArray = {}
		for index, value in pairs(xmlData) do
			local temp = {
				level = atoi(value.level),
				value = atoi(value.strengthen_effect),
			}
			table.insert(self.m_effectValueArray, temp)
		end
		table.sort(self.m_effectValueArray, function(a, b) return a.level < b.level end)
	end
	local temp = self.m_effectValueArray[level]
	return temp and temp.value or 0
end

function EquipmentStrength2026View:refreshView( dict )
	local paramTbl = dictToLuaTable(dict)
	-- dump(paramTbl,"hxq paramTbl is")	
	self.ui.m_levelUpBtn:setEnabled(true)
	if paramTbl.result then
		if paramTbl.strengthFailTimes then
			self.m_strengthFailTimes = tonumber(paramTbl.strengthFailTimes)
		end
		local level = paramTbl.strengthLevel
		local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
		info:call("setStrengthLevel",tonumber(level))
		if paramTbl.result == "1" then			
			EquipmentController:call("getInstance"):call("reSetEquipSci",0,true)	
			EquipmentController:call("getInstance"):call("MakeEffectValue")		
		end
		CCSafeNotificationCenter:postNotification("equipInfoView.refresh")
		CCSafeNotificationCenter:postNotification("equip.close.view")
		CCSafeNotificationCenter:postNotification("equip.strength.done")

		self:setViewData(true, paramTbl.result)
		self:getXMLData(true)
		self:showParticle()
	end

	self.ui.m_picNode:removeChildByTag(25)
	self.ui.m_picNode:stopAllActions()
	if tonumber(paramTbl.result) == 1 then				
		-- local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
		-- local plistPath = rootPath.."skinparticle/"
		-- for i=0,2 do -- 显示粒子特效
		-- 	local particle = ParticleController:call("createParticleForLua", plistPath .. "modianjihuo_" .. i)
		-- 	if particle then
		-- 		particle:setContentSize(cc.size(1000, 1000))
		-- 		particle:setTag(25)
		-- 		self.ui.m_picNode:addChild(particle)
		-- 	end
		-- end
		-- self.ui.m_picNode:setScale(1.0)
		-- local scale_to = cc.ScaleTo:create(0.3,1.3,1.3)
		-- local scale_back = cc.ScaleTo:create(0.15,1,1)
		-- local seq = cc.Sequence:create(scale_to,scale_back)
		-- self.ui.m_picNode:runAction(seq)
		self:showSpine()
	else
		LuaController:call("flyHint", "", "", getLang("53142936"))--失败
	end
end

function EquipmentStrength2026View:showSpine()
	if not self.m_animationObj then
		self.m_animationObj = self:createAnimation("sk_equipmentStrength.atlas", "equipmentStrength_shuzhisj.json")
		if not self.m_animationObj then
			return
		end
		self.ui.m_nodeSpine:addChild(self.m_animationObj)
	end
	self.m_animationObj:setAnimation(0, "animation", false)
end

function EquipmentStrength2026View:strengthInfoView(dict)
	local paramTbl = dictToLuaTable(dict)
	if paramTbl.strengthFailTimes then
		self.m_strengthFailTimes = atoi(paramTbl.strengthFailTimes)
	end
	self:refreshHint(self.strength_level+1, self.m_strengthFailTimes)
	self:refreshAddValue(self.strength_level, self.m_strengthFailTimes)
end

function EquipmentStrength2026View:showParticle()
	self.ui.m_particleNode:removeAllChildren()
	self.ui.m_picNode:removeChildByTag(26)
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
	if self.color >= 2 then
		if self.strength_level >= 7 then
			path_plist = rootPath..parNameTbl[self.color][1]..".plist"					
		end

		if self.strength_level >= 10 then
			path_plist = rootPath..parNameTbl[self.color][2]..".plist"	
			path_lizi = rootPath..parNameTbl[self.color][3]..".plist"	
			isUpPic = true
		end
	end
		
	local particle1 = ParticleController:call("createParticleForLua", path_plist)
	local particle2 = ParticleController:call("createParticleForLua", path_lizi)
	if particle1 then
		self.ui.m_particleNode:addChild(particle1)
	end
	if particle2 then
		if isUpPic then
			self.ui.m_picNode:addChild(particle2)
			particle2:setTag(26)
		else
			self.ui.m_particleNode:addChild(particle2)
		end
	end

end

function EquipmentStrength2026View:onAddResBtnClick()
	-- body	
	PopupViewController:call("removeAllPopupView")
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Silver)
	PopupViewController:addPopupInView(view)
end

function EquipmentStrength2026View:onEnter( )
	registerScriptObserver(self,self.refreshView,'EquipmentStrengthView.refreshView')
	registerScriptObserver(self,self.strengthInfoView,'EquipmentStrengthView.strengthInfo')
	registerScriptObserver(self,self.getXMLData,PAYMENT_COMMAND_RETURN)
end

function EquipmentStrength2026View:onExit( )
	unregisterScriptObserver(self,'EquipmentStrengthView.refreshView')
	unregisterScriptObserver(self,'EquipmentStrengthView.strengthInfo')
	unregisterScriptObserver(self,PAYMENT_COMMAND_RETURN)
end

function EquipmentStrength2026View:onClickLevelUp( )
	self.ui.m_levelUpBtn:setEnabled(false)
	local cmd = EquipmentStrengthCommand:create(self.m_uuid)
	cmd:send()
end

function EquipmentStrength2026View:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function EquipmentStrength2026View:onTouchMoved(x, y)
end

function EquipmentStrength2026View:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function EquipmentStrength2026View:onClickClose()
	self:call("closeSelf")
end

function EquipmentStrength2026View:cellSizeForTable(tab, idx)
    return Cell_Size.width, Cell_Size.height
end

function EquipmentStrength2026View:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

return EquipmentStrength2026View