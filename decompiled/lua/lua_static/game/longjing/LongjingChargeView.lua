local LongjingChargeView = class("LongjingChargeView", 
    function()
        return PopupBaseView:create()            
    end
)

local colorBgVec = {"BG_jinengkuang_bai", "BG_jinengkuang_lv", "BG_jinengkuang_lan", "BG_jinengkuang_zi", "BG_jinengkuang_cheng", "BG_jinengkuang_jin"}

function LongjingChargeView:create(uuid)
	MyPrint("LongjingChargeView:create" ,uuid)
    local view = LongjingChargeView.new()
    Drequire("game.longjing.LongjingChargeView_ui"):create(view, 0)
	if view:initView(uuid) == false then
		return nil
	end
  	return view
end
local LongJingCtl = require('game.longjing.LongJingCtl')

function LongjingChargeView:initView( uuid )
	self.m_uuid = uuid 
	self.leftParticleNodes = {self.ui.m_leftParNode1,self.ui.m_leftParNode2,self.ui.m_leftParNode3,self.ui.m_leftParNode4,self.ui.m_leftParNode5}
	self.rightParticleNodes = {self.ui.m_rightParNode1,self.ui.m_rightParNode2,self.ui.m_rightParNode3,self.ui.m_rightParNode4,self.ui.m_rightParNode5}
	local minfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	self.m_itemId = tonumber(minfo:call("getEquipId"))
	self.m_longjingInfo = minfo
	self.m_showPowerAni = false
	self.isLongjing2023 = EquipmentController:call("getInstance"):call("isLongjing2023ById", self.m_itemId)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	self.ui.m_propList1:setBounceable(false)
	self.ui.m_propList2:setBounceable(false)

	self:refreshView()
	self:initCResponseHandler()
end

function LongjingChargeView:refreshView()
	self.m_longjingInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	if not self.m_longjingInfo then
        return
    end
	
	self:setData()
	if self.isLongjing2023 then
		self.ui.m_initateNode:setVisible(false)
		self.m_leftPropLv = self.m_longjingInfo:call("getbasePropLv")
		self.m_rightPropLv = self.m_longjingInfo:call("getrandomPropLv")
		self:setPropData2023()
		self:setCostData2023()
		self:setParticle2023()

		if PowerCtrl:isOpenUpgradeFlyPower() then
			local power = EquipmentController:getLongJingPower(self.m_itemId, self.m_uuid)
			if self.m_showPowerAni == true then
				local subPower = power - self.curPower
				PowerCtrl:getInstance():showPowerAni(self, subPower)
			end
			self.curPower = power
		end
		self.m_showPowerAni = false
	else
		self:setPropData()
		self:setCostData()
		self:setParticle()
	end
end

function LongjingChargeView:setData()
	local minfo_name = self.m_longjingInfo:call("getName")
    local minfo_icon = self.m_longjingInfo:call("getIcon")
    local minfo_color = self.m_longjingInfo:call("getColor")
    local spr1 = CCLoadSprite:call("createSprite", colorBgVec[tonumber(minfo_color)+1]..".png")
    local spr2 = CCLoadSprite:call("createSprite", colorBgVec[tonumber(minfo_color)+1]..".png")
    local icon1 = CCLoadSprite:call("createSprite", minfo_icon .. ".png" )
    local icon2 = CCLoadSprite:call("createSprite", minfo_icon .. ".png" )
    self.ui.m_picNode1:removeAllChildren()
    self.ui.m_picNode1:addChild(spr1) 
    self.ui.m_picNode1:addChild(icon1)    
    self.ui.m_picNode2:removeAllChildren()
    self.ui.m_picNode2:addChild(spr2) 
    self.ui.m_picNode2:addChild(icon2)

end

function LongjingChargeView:setPropData(  )
	local leftPropList = {}
	local rightPropList = {}
	local showDiasVec = self.m_longjingInfo:getProperty("showDias")
	local valuesVec = self.m_longjingInfo:getProperty("values")
	local extraCount = self.m_longjingInfo:getProperty("extraCount")
	self.m_leftPropLv = self.m_longjingInfo:call("getbasePropLv")
	self.m_rightPropLv = self.m_longjingInfo:call("getrandomPropLv")
	self.ui.m_proLabel1:setString(tostring(self.m_leftPropLv).."%")
	self.ui.m_proLabel2:setString(tostring(self.m_rightPropLv).."%")
	self.ui.m_leftProR:setRotation(math.min(0,-180 + (360*math.min(self.m_leftPropLv,50)/100)))
	self.ui.m_leftProL:setRotation(math.min(0,-180 + (360*(math.max(self.m_leftPropLv,50)-50)/100)))
	self.ui.m_rightProR:setRotation(math.min(0,-180 + (360*math.min(self.m_rightPropLv,50)/100)))
	self.ui.m_rightProL:setRotation(math.min(0,-180 + (360*(math.max(self.m_rightPropLv,50)-50)/100)))
	self.m_initateType = self.m_longjingInfo:call("getinitateType")
	
	local para3Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "para3"),"|")
	local num3Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "num3"),"|")
	local show3Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "show3"),"|")

	local para4Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "para4"),"|")
	local num4 = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "num4")
	local show4 = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "show4")

	local para5Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "para5"),"|")
	local num5 = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "num5")
	local show5 = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "show5")

	for i=1, #showDiasVec do 
		if i <= extraCount or extraCount == -1 then -- 基础属性
			local listObj = {} 
			listObj.pf = self.m_longjingInfo:call("getEffFormatByOrd", i)
			listObj.pm = self.m_longjingInfo:call("getEffPMByOrd", i)
			listObj.desc = showDiasVec[i]
			listObj.curNum = tonumber(num3Vec[i]) * tonumber(self.m_leftPropLv) / 100
			listObj.maxNum = num3Vec[i]
			listObj.type = 1
			leftPropList[#leftPropList+1] = listObj
		else -- 隐藏属性
			local listObj = {}
			listObj.pf = self.m_longjingInfo:call("getEffFormatByOrd", i)
			listObj.pm = self.m_longjingInfo:call("getEffPMByOrd", i)
			listObj.desc = showDiasVec[i]
			local darkRate = EquipmentController:findDarkRateOfLongjing(self.m_itemId, showDiasVec[i])
			listObj.maxNum =  tostring(string.format("%.2f",valuesVec[i] * darkRate / 100))
			listObj.curNum = tostring(string.format("%.2f",valuesVec[i] * darkRate / 100 * tonumber(self.m_rightPropLv) / 100))
			listObj.type = 2
			rightPropList[#rightPropList+1] = listObj
		end
	end
	if self.m_leftPropLv < 99.8 then 
		local listObj = {}
		listObj.desc = "260007" -- 260007=隐藏属性
		listObj.type = 1
		leftPropList[#leftPropList+1] = listObj
	else
		local listObj = {}
		listObj.desc = show4
		local pf = CCCommonUtilsForLua:call("getEffFormat",para4Vec[1])
		local pm = CCCommonUtilsForLua:call("getEffPM",para4Vec[1])
		listObj.numStr = pm .. tostring(tonumber(num4)) .. pf
		listObj.type = 1
		leftPropList[#leftPropList+1] = listObj
	end
	if self.m_rightPropLv < 99.8 then 
		local listObj = {}
		listObj.desc = "260007"
		listObj.type = 2
		rightPropList[#rightPropList+1] = listObj
	else
		local listObj = {}
		listObj.desc = show5
		local pf = CCCommonUtilsForLua:call("getEffFormat",para5Vec[1])
		local pm = CCCommonUtilsForLua:call("getEffPM",para5Vec[1])
		listObj.numStr = pm .. tostring(tonumber(num5)) .. pf
		listObj.type = 2
		rightPropList[#rightPropList+1] = listObj
	end
	self.ui:setTableViewDataSource("m_propList1", leftPropList)
	self.ui:setTableViewDataSource("m_propList2", rightPropList)
end

function LongjingChargeView:setCostData(  )
	self.m_leftCost = 0
	self.m_rightCost = 0
	local leftChargeCostVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "material1"),";")
	local rightChargeCostVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "material2"),";")
	
	
	if #leftChargeCostVec == 3 then
		local playerInfo = GlobalData:call("shared"):call("getPlayerInfo") 
		self.ui.m_leftResLabel:setString(CC_CMDITOA(playerInfo:getProperty("longJing")))
		self.ui.m_lPlusNode:setPositionX(self.ui.m_leftResLabel:getContentSize().width+10)
		local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",leftChargeCostVec[1], "icon") .. ".png"
        local frame1 = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", frame1, 40, true)
        local frame2 = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", frame2, 40, true)
        self.ui.m_leftCostNode:removeAllChildren()
        self.ui.m_leftResNode:removeAllChildren()
        self.ui.m_leftCostNode:addChild(frame1)
        self.ui.m_leftResNode:addChild(frame2)
		self.m_leftCost = tonumber(leftChargeCostVec[2]) + tonumber(leftChargeCostVec[3] * self.m_leftPropLv)
		self.ui.m_leftCostLabel:setString(CC_CMDITOA(self.m_leftCost))
		if self.m_leftPropLv < 99.8 then
			if playerInfo:getProperty("longJing") < self.m_leftCost then
				self.ui.m_LeftChargeBtn:setEnabled(false)
			end
		else
			self.ui.m_pLabelL:setString(getLang("260015"))
			self.ui.m_pLabelL:setPositionY(-340)
			self.ui.m_leftCostLabel:setVisible(false)
			self.ui.m_leftCostNode:setVisible(false)
			self.ui.m_LeftChargeBtn:setEnabled(false)
		end
	end
	if #rightChargeCostVec == 3 then
		local tool = ToolController:call("getToolInfoByIdForLua", tonumber(rightChargeCostVec[1]))
		local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",rightChargeCostVec[1], "icon") .. ".png"
		local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(rightChargeCostVec[1]))
        local frame1 = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", frame1, 40, true)
        local frame2 = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", frame2, 40, true)
        self.ui.m_rightCostNode:removeAllChildren()
        self.ui.m_rightResNode:removeAllChildren()
        self.ui.m_rightCostNode:addChild(frame1)
        self.ui.m_rightResNode:addChild(frame2)
		self.m_rightCost = tonumber(rightChargeCostVec[2]) + tonumber(rightChargeCostVec[3] * self.m_rightPropLv)
		self.ui.m_rightCostLabel:setString(CC_CMDITOA(self.m_rightCost))
		self.ui.m_rightResLabel:setString(CC_CMDITOA(tinfo:call("getCNT")))
		self.ui.m_rPlusNode:setPositionX(self.ui.m_rightResLabel:getContentSize().width+250)
		if self.m_rightPropLv < 99.8 then
			if tool:call("getCNT") < self.m_rightCost then
				self.ui.m_RightChargeBtn:setEnabled(false)
			end
		else
			self.ui.m_pLabelR:setString(getLang("260015"))
			self.ui.m_pLabelR:setPositionY(-340)
			self.ui.m_rightCostLabel:setVisible(false)
			self.ui.m_rightCostNode:setVisible(false)
			self.ui.m_RightChargeBtn:setEnabled(false)
		end
	end
end

function LongjingChargeView:setParticle(  )
	self.ui.m_leftActiveLabel:setVisible(false)
	self.ui.m_rightActiveLabel:setVisible(false)
	if self.m_initateType == 1 then 
		self.ui.m_leftActiveLabel:setVisible(true)
		self.ui.m_rightActiveLabel:setVisible(false)
		for i=1,5 do
			local resName = "longjing_" .. tostring(i) .. "l"
			local particle = ParticleController:call("createParticle", resName)
			self.leftParticleNodes[i]:removeAllChildren()
			self.leftParticleNodes[i]:addChild(particle)
			self.rightParticleNodes[i]:removeAllChildren()
			
		end
	elseif self.m_initateType == 2 then
		self.ui.m_leftActiveLabel:setVisible(false)
		self.ui.m_rightActiveLabel:setVisible(true)
		for i=1,5 do
			local resName = "longjing_" .. tostring(i) .. "r"
			local particle = ParticleController:call("createParticle", resName)
			self.leftParticleNodes[i]:removeAllChildren()
			self.rightParticleNodes[i]:removeAllChildren()
			self.rightParticleNodes[i]:addChild(particle)
		end
	end
end

-------------------- longjing2023 -----------------------------
-- 新龙晶2023属性 
function LongjingChargeView:setPropData2023()
	self.ui.m_propLabel2:setString(getLang('52620212'))
	self.ui.m_proLabel1:setString(tostring(self.m_leftPropLv).."%")
	self.ui.m_proLabel2:setString(tostring(self.m_rightPropLv).."%")
	self.ui.m_leftProR:setRotation(math.min(0,-180 + (360*math.min(self.m_leftPropLv,50)/100)))
	self.ui.m_leftProL:setRotation(math.min(0,-180 + (360*(math.max(self.m_leftPropLv,50)-50)/100)))
	self.ui.m_rightProR:setRotation(math.min(0,-180 + (360*math.min(self.m_rightPropLv,50)/100)))
	self.ui.m_rightProL:setRotation(math.min(0,-180 + (360*(math.max(self.m_rightPropLv,50)-50)/100)))
	self.m_initateType = self.m_longjingInfo:call("getinitateType") 
	
	local leftPropList =  LongJingCtl:getDgNewAttr(self.m_itemId, 1, self.m_longjingInfo)
	local rightPropList =  LongJingCtl:getDgNewAttr(self.m_itemId, 3, self.m_longjingInfo)
	self.ui:setTableViewDataSource("m_propList1", leftPropList)
	self.ui:setTableViewDataSource("m_propList2", rightPropList)
end

function LongjingChargeView:setCostData2023(  )
	self.m_leftCost = 0
	self.m_rightCost = 0
	local levelCfg = LongJingCtl:getDgNewCfgByParams(self.m_itemId, '0', self.m_leftPropLv )
	local levelCfgAdvanced = LongJingCtl:getDgNewCfgByParams(self.m_itemId, '1', self.m_rightPropLv)
	local baseCost = levelCfg.dg_item 
    local advancedCost = levelCfgAdvanced.dg_item 
    local leftChargeCostVec = {}
	local rightChargeCostVec = {}
	if string.isNilOrEmpty(baseCost) == false then
		leftChargeCostVec = string.len(baseCost) > 0 and string.split(baseCost, "|") or {}
	end
	if string.isNilOrEmpty(advancedCost) == false then
		rightChargeCostVec = string.len(advancedCost) > 0 and string.split(advancedCost, "|") or {}
	end
	
	self.chargeItems = {}
	if #leftChargeCostVec > 0 then
		local lResId = tonumber(leftChargeCostVec[1])
		self.chargeItems["lResId"] = lResId
		local tinfo = ToolController:call("getToolInfoByIdForLua", lResId)
		local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",leftChargeCostVec[1], "icon") .. ".png"
		local frame1 = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame1, 30, true)
		local frame2 = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame2, 30, true)
		self.ui.m_leftCostNode:removeAllChildren()
		self.ui.m_leftResNode:removeAllChildren()
		self.ui.m_leftCostNode:addChild(frame1)
		self.ui.m_leftResNode:addChild(frame2)

		if leftChargeCostVec[2] then
			self.m_leftCost = tonumber(leftChargeCostVec[2])
		end
		self.ui.m_leftCostLabel:setString(CC_CMDITOA(self.m_leftCost))
		self.m_leftLResId = lResId
		self.ui.m_leftResLabel:setString(CC_CMDITOA(tinfo:call("getCNT")))
		self.ui.m_lPlusNode:setPositionX(self.ui.m_leftResLabel:getContentSize().width+10)
		self.ui.m_lPlusNode:setVisible(true)
		if self.m_leftPropLv < LongJingCtl:getDgNewCfgBaseMaxLevel() then
			if tinfo:call("getCNT") < self.m_leftCost then
				self.ui.m_LeftChargeBtn:setEnabled(false)
			else
				self.ui.m_LeftChargeBtn:setEnabled(true)
			end
		end
	end
	if (self.m_leftCost == 0 and self.m_leftPropLv == 0)  or self.m_leftPropLv >= LongJingCtl:getDgNewCfgBaseMaxLevel() then
		self.ui.m_pLabelL:setString(getLang("260015"))
		self.ui.m_pLabelL:setPositionY(-340)
		self.ui.m_leftCostLabel:setVisible(false)
		self.ui.m_leftCostNode:setVisible(false)
		self.ui.m_LeftChargeBtn:setEnabled(false)
		self.ui.m_lPlusNode:setVisible(false)
	end
	
	-- right
	if #rightChargeCostVec > 0 then
		local rResId = tonumber(rightChargeCostVec[1])
		self.chargeItems["rResId"] = rResId
		local tinfo = ToolController:call("getToolInfoByIdForLua", rResId)
		local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",rightChargeCostVec[1], "icon") .. ".png"
		local frame1 = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame1, 30, true)
		local frame2 = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame2, 30, true)
		self.ui.m_rightCostNode:removeAllChildren()
		self.ui.m_rightResNode:removeAllChildren()
		self.ui.m_rightCostNode:addChild(frame1)
		self.ui.m_rightResNode:addChild(frame2)
		
		if rightChargeCostVec[2] then
			self.m_rightCost = tonumber(rightChargeCostVec[2])
		end
		
		self.ui.m_rightCostLabel:setString(CC_CMDITOA(self.m_rightCost))
		self.m_rightLResId = rResId
		self.ui.m_rightResLabel:setString(CC_CMDITOA(tinfo:call("getCNT")))
		self.ui.m_rPlusNode:setPositionX(self.ui.m_rightResLabel:getContentSize().width+250)
		self.ui.m_rPlusNode:setVisible(true)
		if self.m_rightPropLv < LongJingCtl:getDgNewCfgAdvanceMaxLevel() then
			if tinfo:call("getCNT") < self.m_rightCost then
				self.ui.m_RightChargeBtn:setEnabled(false)
			else
				self.ui.m_RightChargeBtn:setEnabled(true)
			end
		end
	end
	if (self.m_rightCost == 0 and self.m_rightPropLv == 0) or self.m_rightPropLv >= LongJingCtl:getDgNewCfgAdvanceMaxLevel() then
		self.ui.m_pLabelR:setString(getLang("260015"))
		self.ui.m_pLabelR:setPositionY(-340)
		self.ui.m_rightCostLabel:setVisible(false)
		self.ui.m_rightCostNode:setVisible(false)
		self.ui.m_RightChargeBtn:setEnabled(false)
		self.ui.m_rPlusNode:setVisible(false)
	end
end 

-- 两个都生效
function LongjingChargeView:setParticle2023(  )
	self.ui.m_leftActiveLabel:setVisible(false)
	if self.m_leftPropLv > 0 then
		for i=1,5 do
			local resName = "longjing_" .. tostring(i) .. "l"
			local particle = ParticleController:call("createParticle", resName)
			self.leftParticleNodes[i]:removeAllChildren()
			self.leftParticleNodes[i]:addChild(particle)
		end
	end

	self.ui.m_rightActiveLabel:setVisible(false)
	if self.m_rightPropLv > 0 then
		for i=1,5 do
			local resName = "longjing_" .. tostring(i) .. "r"
			local particle = ParticleController:call("createParticle", resName)
			self.rightParticleNodes[i]:removeAllChildren()
			self.rightParticleNodes[i]:addChild(particle)
		end
	end
end
-------------------- longjing2023 -----------------------------

function LongjingChargeView:onClickLeftChargeBtn()
	if not self.ui.m_LeftChargeBtn:isEnabled() then
		self.ui.m_LeftChargeBtn:setEnabled(false)
		return
	end
	local cmd = Drequire("game.longjing.commands.LongjingChargeCmd").create(self.m_uuid,self.m_leftCost ,"1")
	cmd:send()
	self.ui.m_LeftChargeBtn:setEnabled(false)
	if self.isLongjing2023 then return end 
	if self.m_initateType == 0 then 
		local cmd = Drequire("game.longjing.commands.LongjingInitateCmd").create(self.m_uuid, 1)
		cmd:send()
	end
end

function LongjingChargeView:onClickRightChargeBtn(  )
	if not self.ui.m_RightChargeBtn:isEnabled() then
		self.ui.m_RightChargeBtn:setEnabled(false)
		return
	end
	local cmd = Drequire("game.longjing.commands.LongjingChargeCmd").create(self.m_uuid,self.m_rightCost ,"2")
	cmd:send()
	if self.isLongjing2023 then return end
	if self.m_initateType == 0 then 
		local cmd = Drequire("game.longjing.commands.LongjingInitateCmd").create(self.m_uuid, 2)
		cmd:send()
	end
end

function LongjingChargeView:onClickInitateBtn(  ) -- 切换
	MyPrint("LongjingChargeView:onClickInitateBtn1111", self.m_initateType)
	if self.m_initateType == 1 then 
		local cmd = Drequire("game.longjing.commands.LongjingInitateCmd").create(self.m_uuid, 2)
		cmd:send()
	elseif self.m_initateType == 2 or self.m_initateType == 0 then 
		local cmd = Drequire("game.longjing.commands.LongjingInitateCmd").create(self.m_uuid, 1)
		cmd:send()
	end	
end

function LongjingChargeView:onClickTipBtn(  )
	if self.isLongjing2023 then 
		YesNoDialog:call("show", getLang("52620200"))
		return
	end
	YesNoDialog:call("show", getLang("260016"))
end

function LongjingChargeView:chargeDataBack( data )
	self.m_showPowerAni = true
	local tbl = dictToLuaTable(data)
	local newLevel = tonumber(tbl.newlevel)
	local opType = tonumber(tbl.opType)
	if opType == 1 then 
		self.ui.m_LeftChargeBtn:setEnabled(true)
		self.m_longjingInfo:call("setbasePropLv", newLevel)
		EquipmentController:call("getInstance"):call("MakeEffectValue")
	elseif opType == 2 then 
		self.ui.m_RightChargeBtn:setEnabled(true)
		self.m_longjingInfo:call("setrandomPropLv", newLevel)
		EquipmentController:call("getInstance"):call("MakeEffectValue")
	end
	local crystal = tonumber(tbl.crystal)
    local playerInfo = GlobalData:call("shared"):call("getPlayerInfo") --it's a table?
    playerInfo:setProperty("longJing", crystal)
	local dark_crystal = tonumber(tbl.dark_crystal)
	local rightChargeCostVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "material2"),";")
    local tool = ToolController:call("getToolInfoByIdForLua", tonumber(rightChargeCostVec[1]))
    if tool then tool:call("setCNT", dark_crystal) end
	self:refreshView()

	if opType == 1 then 
		if self.m_cresponseNode1 then
			self.m_cresponseNode1:onResponse({
				self.ui.m_proLabel1
			}, true)
		end
	else
		if self.m_cresponseNode2 then
			self.m_cresponseNode2:onResponse({
				self.ui.m_proLabel2
			}, true)
		end
	end

end

function LongjingChargeView:initateDataBack( data )
	local tbl = dictToLuaTable(data)
	local initType = tonumber(tbl.initType)
	self.m_longjingInfo:call("setinitateType", initType)
	EquipmentController:call("getInstance"):call("MakeEffectValue")
	CCSafeNotificationCenter:postNotification("LONGJING_INITATE_FINISH", params)
	self:refreshView()
end

function LongjingChargeView:onAddLResBtnClick(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local ItemId = self.isLongjing2023  and self.chargeItems["lResId"] or "crystal"
    PopupViewController:call("addPopupView", ItemGetMethodView:create(ItemId))
end

function LongjingChargeView:onAddRResBtnClick(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local ItemId = self.isLongjing2023  and self.chargeItems["rResId"] or "214055"
    PopupViewController:call("addPopupView", ItemGetMethodView:create(ItemId))
end

function LongjingChargeView:onEnter()
	self:refreshView()
	registerScriptObserver(self, self.chargeDataBack, "LONGJING_CHARGE_FINISH")
	registerScriptObserver(self, self.initateDataBack, "LONGJING_INITATE")
	registerScriptObserver(self, self.setCostData, "RefreshCrystal")

	local function onGetToolChange( ref )
        if self.m_leftLResId or self.m_rightLResId then
			self:refreshView()
		end
	end
    local handler2 = self:registerHandler(onGetToolChange)
    CCSafeNotificationCenter:registerScriptObserver(self,  handler2, PAYMENT_COMMAND_RETURN)
end

function LongjingChargeView:onExit(  )
	unregisterScriptObserver(self, "LONGJING_CHARGE_FINISH")
	unregisterScriptObserver(self, "LONGJING_INITATE")
	unregisterScriptObserver(self, "RefreshCrystal")
	CCSafeNotificationCenter:unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function LongjingChargeView:onTouchBegan( x,y )
	return true
end
function LongjingChargeView:onTouchMoved( x,y )
	
end

function LongjingChargeView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call('closeSelf')
	end
end

function LongjingChargeView:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.ui.m_LeftChargeBtn
    params.requestFun = function()
		self:onClickLeftChargeBtn()
        return true
    end
    params.canRequest = function()
        return self.ui.m_LeftChargeBtn:isEnabled()
    end
	params.tipOffset = ccp(50, 0)
    self.m_cresponseNode1 = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode1)

	local params2 = {}
    params2.moduleType = 2
    params2.clickBtn = self.ui.m_RightChargeBtn
	params.moduleType = 11
    params2.requestFun = function()
		self:onClickRightChargeBtn()
        return true
    end
    params2.canRequest = function()
        return self.ui.m_RightChargeBtn:isEnabled()
    end
    self.m_cresponseNode2 = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params2)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode2)
end


return LongjingChargeView
