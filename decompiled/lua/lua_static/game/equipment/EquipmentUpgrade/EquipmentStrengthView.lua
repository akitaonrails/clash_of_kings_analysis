--[[
	view：装备强化升级界面
	参数：装备uuid
--]]

local EquipmentStrengthView = class("EquipmentStrengthView",function ()
	return PopupBaseView:create()
end)

EquipmentStrengthView.__index = EquipmentStrengthView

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
-----------------------------EquipmentStrengthCommand end------------------------------


function EquipmentStrengthView:create( uuid )
	-- cclog("EquipmentStrengthView:create %s",debug.traceback())
	local view = EquipmentStrengthView.new()
	Drequire("game.equipment.EquipmentUpgrade.EquipmentStrengthView_ui"):create(view)
	if view:initView(uuid) then
		return view
	end
	return nil
end

function EquipmentStrengthView:initView( uuid )
	if uuid == nil then
		return false
	end
	self.m_uuid = uuid
	self.touchLayer = cc.Layer:create()
	local function touchHandle(eventType,x,y)
		if eventType == 'began' then
			return self:onTouchBegan(x,y)
		elseif eventType == 'ended' then
			self:onTouchEnded(x,y)
		end
	end
	self:addChild(self.touchLayer, -1)
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)

	--TODO dialog号
	self.ui.m_nameLabel:setString(getLang("221204"))	

	self.ui.m_btnLabel:setString(getLang("114049"))

	self.ui.m_nowLevel:setString(getLang("4200012"))

	self.ui.m_nextLevel:setString(getLang("4200013"))
	
	-- self.ui.m_nowAddLabel:setString(getLang("5600027"))
	
	-- self.ui.m_nextAddLabel:setString(getLang("5600028"))

	self.ui.m_rateLabel:setString(getLang("221209"))--成功率
	
	
	self:setViewData(false)
	self:getMaxStrengthLevel()
	self:getXMLData()
	self:showParticle()
	
	return true
end

function EquipmentStrengthView:setViewData(showPowerAni)
	local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	if info == nil then
		return
	end
	self.m_equipId = tostring(info:call("getEquipId"))
	dump(self.m_equipId,"hxq self.m_equipId is")
	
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

	local name = info:call("getName")
	--装备等级
	local level = info:call("getLevel")

	self.ui.m_name2Label:setString(getLang("169628",level))
	--获取当前的强化等级
	self.strength_level = info:call("getStrengthLevel")

	self.ui.m_name1Label:setString(getLang(name).." +"..self.strength_level)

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

	local description = info:call("getDes")
	
	self.ui.m_nowLevelNum:setString(self.strength_level)
	local nowAddbuff = EquipmentController:call("getStrengthValueByLevel", self.strength_level)
	self.ui.m_nowAddNum:setString(tostring(nowAddbuff).."%")
	
	--TODO判断是否达到最大强化等级
	self.ui.m_nextLevelNum:setString(self.strength_level+1)	
end

--获取最大强化等级
function EquipmentStrengthView:getMaxStrengthLevel(  )
	local rateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_rate")
	local RateTbl = string.split(rateStr,"|")
	self.maxLevel = #RateTbl or 0
end

function EquipmentStrengthView:getLabelColorByquality( quality )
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
function EquipmentStrengthView:getXMLData( )

	--_type = 1 返回下一级数据， =2 返回目前等级数据
	local function getValueFromTbl(data_str,_type)
		if _type == nil then
			_type = 1
		end
		--201123:1;201123:3|201123:2;201123:5|201123:5;201123:10 ...maxLevel个
		local dataTbl = string.split(data_str,"|")
		if self.strength_level + 1 <= #dataTbl then
			if _type == 1 then
				return dataTbl[self.strength_level + 1]
			else
				return dataTbl[self.strength_level] or 0
			end
		end 
	end
	local needToolStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_cost")
	-- local nextAddBuff = 
	local rateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_rate")
	local powerAddStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_power")	
	local needIronStr = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", self.m_equipId, "Strengthen_iron")
	
	--创建消耗道具图标和获取途径
	local function createTool(index,id,num)
		local node = cc.Node:create()
		local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(id))
		if toolInfo then
			local itemData = {
			    type = 0,
			    itemId = tostring(id),
		    }
		    LibaoCommonFunc.createItemInfoShow(itemData, node, 64, nil, nil, nil, true)
			local ownNum = toolInfo:call("getCNT")
			--local numStr = tostring(num)..'/'..ownNum
			local numStr = ownNum..'/'..tostring(num)
			self.ui["m_costLabel"..index]:setString(numStr)
			local _wid = self.ui["m_costLabel"..index]:getContentSize().width
			self.ui["m_getToolSpr"..index]:setPositionX(_wid/2+15)
			if ownNum < tonumber(num) then
				self.ui["m_costLabel"..index]:setColor(cc.c3b(245,20,20))
				self.ui.m_levelUpBtn:setEnabled(false)
			else
				self.ui["m_costLabel"..index]:setColor(cc.c3b(255,237,53))
				self.ui.m_levelUpBtn:setEnabled(true)
				self.ui["m_getToolSpr"..index]:setVisible(true)
			end
			self.ui["m_costNode"..index]:addChild(node)
			if self.toolGetMethod == nil then
				self.toolGetMethod = {}
				self.toolGetMethod[index] = tostring(id)
			else
				self.toolGetMethod[index] = tostring(id)
			end
		end
	end

	if self.strength_level < self.maxLevel then
		--创建道具消耗的图标
		local needCostTbl = string.split(getValueFromTbl(needToolStr),";")
		self.ui.m_costNode3:setVisible(false)
		self.ui.m_costNode2:setVisible(false)
		self.ui.m_costNode1:setVisible(false)
		local index = 1
		for k, v in pairs(needCostTbl or {}) do
			if #needCostTbl > 3 then
				break
			end
			local costData = string.split(v,":")
			if costData and #costData == 2 and tonumber(costData[2])>0 then
				createTool(index,costData[1],costData[2])
				self.ui["m_costNode"..index]:setVisible(true)
				index = index + 1
			end
		end

		-- dump(self.toolGetMethod,"hxq toolGetMethod is")

		if index == 3 then
			self.ui.m_costNode1:setPositionX(-100)
			self.ui.m_costNode2:setPositionX(100)
		end


		--属性数值
		local success_rate = getValueFromTbl(rateStr)
		self.ui.m_rateNum:setString(success_rate.."%")		
		local nextAddBuffValue = EquipmentController:call("getStrengthValueByLevel", self.strength_level+1)
		self.ui.m_nextAddNum:setString(nextAddBuffValue.."%")

		--钢材消耗	
		local iron_cost = getValueFromTbl(needIronStr)
		local curNum = CCCommonUtilsForLua:call("getCurResourceByType", 4) --钢材
		if curNum < tonumber(iron_cost) then
			self.ui.m_resNumLabel:setColor(cc.c3b(250,20,0))
			self.ui.m_levelUpBtn:setEnabled(false)
		end
		--self.ui.m_resNumLabel:setString(CC_CMDITOA(iron_cost).."/"..CC_CMDITOA(curNum))
		self.ui.m_resNumLabel:setString(CC_ITOA_K(curNum).."/"..CC_ITOA_K(tonumber(iron_cost)))
		self.ui.m_addResNode:setPositionX(self.ui.m_resNumLabel:getPositionX() + self.ui.m_resNumLabel:getContentSize().width/2 + 20)
		self.ui.m_ironSpr:setPositionX(self.ui.m_resNumLabel:getPositionX() - self.ui.m_resNumLabel:getContentSize().width/2 - 20)

	else
		self.ui.m_maxLevelHideNode:setVisible(false)
		self.ui.m_costNode:setVisible(false)
		self.ui.m_maxLevelShowNode:setPositionX(0)
		self.ui.m_levelUpBtn:setEnabled(false)
		self.ui.m_btnLabel:setString(getLang("169843"))--已达最大等级
		self.ui.m_ironCostNode:setVisible(false)
	end
end

function EquipmentStrengthView:refreshView( dict )
	local paramTbl = dictToLuaTable(dict)
	-- dump(paramTbl,"hxq paramTbl is")	
	self.ui.m_levelUpBtn:setEnabled(true)
	if paramTbl.result then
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

		self:setViewData(true)
		self:getXMLData()
		self:showParticle()
	end

	self.ui.m_picNode:removeChildByTag(25)
	self.ui.m_picNode:stopAllActions()
	if tonumber(paramTbl.result) == 1 then				
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
		local plistPath = rootPath.."skinparticle/"
		for i=0,2 do -- 显示粒子特效
			local particle = ParticleController:call("createParticleForLua", plistPath .. "modianjihuo_" .. i)
			if particle then
				particle:setContentSize(cc.size(1000, 1000))
				particle:setTag(25)
				self.ui.m_picNode:addChild(particle)
			end
		end
		self.ui.m_picNode:setScale(1.0)
		local scale_to = cc.ScaleTo:create(0.3,1.3,1.3)
		local scale_back = cc.ScaleTo:create(0.15,1,1)
		local seq = cc.Sequence:create(scale_to,scale_back)
		self.ui.m_picNode:runAction(seq)

	else
		LuaController:call("flyHint", "", "", getLang("221208"))--失败
	end


end

function EquipmentStrengthView:showParticle()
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

function EquipmentStrengthView:onAddResBtnClick()
	-- body	
	PopupViewController:call("removeAllPopupView")
	local view = require("game.CommonPopup.UseResToolView"):create(WorldResourceType.Silver)
	PopupViewController:addPopupInView(view)
end

function EquipmentStrengthView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.onTouch = true
	end
	return true
end

function EquipmentStrengthView:onTouchEnded(x, y)
	if isTouchInside(self.ui.m_getToolSpr1,x,y) then
		-- dump(self.toolGetMethod[1],"hxq self.toolGetMethod[1] is")
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.toolGetMethod[1])
        PopupViewController:call("addPopupView", view)
    elseif isTouchInside(self.ui.m_getToolSpr2,x,y) then
    	-- dump(self.toolGetMethod[2],"hxq self.toolGetMethod[2] is")
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.toolGetMethod[2])
        PopupViewController:call("addPopupView", view)
    elseif isTouchInside(self.ui.m_getToolSpr3,x,y) then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.toolGetMethod[3])
        PopupViewController:call("addPopupView", view)
	end
	if self.onTouch then
		CCSafeNotificationCenter:postNotification("equip.puton.msg")
		self:call("closeSelf")
	end
end

function EquipmentStrengthView:onEnter( )
	registerScriptObserver(self,self.refreshView,'EquipmentStrengthView.refreshView')
	registerScriptObserver(self,self.getXMLData,PAYMENT_COMMAND_RETURN)
end

function EquipmentStrengthView:onExit( )
	unregisterScriptObserver(self,'EquipmentStrengthView.refreshView')
	unregisterScriptObserver(self,PAYMENT_COMMAND_RETURN)
end

function EquipmentStrengthView:onClickLevelUp( )
	-- cclog("onClickLevelUp %s,%s",self.m_uuid,debug.traceback())
	self.ui.m_levelUpBtn:setEnabled(false)
	local cmd = EquipmentStrengthCommand:create(self.m_uuid)
	cmd:send()

	-- local function fun()
	-- 	local cmd = EquipmentStrengthCommand:create(self.m_uuid)
	-- 	cmd:send()
	-- end
	-- local text = "强化？"
	-- local dia = YesNoDialog:call("show", text, cc.CallFunc:create(fun))
	-- dia:call("showCancelButton")
end

return EquipmentStrengthView