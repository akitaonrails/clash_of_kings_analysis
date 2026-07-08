local LongjingInfoView = class("LongjingInfoView", 
    function()
        return PopupBaseView:create()            
    end
)

local colorBgVec = {"BG_jinengkuang_bai", "BG_jinengkuang_lv", "BG_jinengkuang_lan", "BG_jinengkuang_zi", "BG_jinengkuang_cheng", "BG_jinengkuang_jin"}
local textColorVec = {cc.c3b(199, 190, 179), cc.c3b(86, 229, 120), cc.c3b(69, 153, 248), cc.c3b(175, 73, 234), cc.c3b(232, 119, 31), cc.c3b(255, 182, 0)}
local LongJingCtl = require('game.longjing.LongJingCtl')

function LongjingInfoView:create(uuid)
	MyPrint("LongjingInfoView:create" ,uuid)
	local isLongjing2023 = false
	local minfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuid)
	if minfo ~= nil then
		local m_itemId = tonumber(minfo:call("getEquipId"))
		isLongjing2023 = EquipmentController:call("getInstance"):call("isLongjing2023ById", m_itemId)
	end

    local view = LongjingInfoView.new()
	if GlobalDataCtr.checkIsGreenServer() or isLongjing2023 then
		Drequire("game.longjing.LongjingInfoViewGreen_ui"):create(view, 0)
	else
		Drequire("game.longjing.LongjingInfoView_ui"):create(view, 0)
	end

	if view:initView(uuid) == false then
		return nil
	end
  	return view
end

function LongjingInfoView:initView( uuid )
	self.m_uuid = uuid 
	local minfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	if minfo ~= nil then
		self.m_itemId = tonumber(minfo:call("getEquipId"))
		self.isLongjing2023 = EquipmentController:call("getInstance"):call("isLongjing2023ById", self.m_itemId)
	end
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
	self:refreshView()
end

function LongjingInfoView:refreshView()
	self.m_longjingInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	if not self.m_longjingInfo then
        return
    end
    if self.m_longjingInfo:call("getBeOn") then 
	    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_equipBtn, getLang("119003"))
	else
		 CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_equipBtn, getLang("119002"))
	end

	self:setData()
	if self.isLongjing2023 then
		self.ui.m_meltBtn:setVisible(false)
		self.ui.m_equipBtn:setPositionX(0)
		self.ui.m_gongmingNode:setVisible(false) 
		self.ui.m_resonatedLabel:setVisible(false)
		self:setPropData2023()
		return
	end
	self:setResonateData()
	self:setPropData()
end

function LongjingInfoView:setData()
    local minfo_color = self.m_longjingInfo:call("getColor")
    local minfo_name = self.m_longjingInfo:call("getName")
    local minfo_icon = self.m_longjingInfo:call("getIcon")
    local spr = CCLoadSprite:call("createSprite", colorBgVec[tonumber(minfo_color)+1]..".png")
    local icon = CCLoadSprite:call("createSprite", minfo_icon .. ".png" )
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(spr)
    self.ui.m_picNode:addChild(icon)
    local name = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId),"name")
    local level = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId),"level")
    self.ui.m_name1Label:setString(getLang(name).." "..getLang("102272",level))
	if self.isLongjing2023 then
		self.ui.m_name1Label:setString(getLang(name))
	end
    local color = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId),"color")
    if color == "0" then 
        ret = self.ui.m_name1Label:setColor(cc.c3b(180,172,163))
    elseif color == "1" then 
        color = self.ui.m_name1Label:setColor(cc.c3b(107,153,26))
    elseif color == "2" then 
        color = self.ui.m_name1Label:setColor(cc.c3b(33,122,179))
    elseif color == "3" then 
        color = self.ui.m_name1Label:setColor(cc.c3b(137,91,231))
    elseif color == "4" then 
        color = self.ui.m_name1Label:setColor(cc.c3b(179,102,33))
    elseif color == "5" then 
        color = self.ui.m_name1Label:setColor(cc.c3b(219,176,58))
    end
end

-- 共鸣
function LongjingInfoView:setResonateData()
	-- local minfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_uuid)
	self.m_isResonated = true

	if tonumber(self.m_longjingInfo:call("getColor")) == 2 then 
		for i = 0, 1 do 
			local color = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId-i), "color")
			local iconStr = CCCommonUtilsForLua:getPropByIdGroup("equipment", tostring(self.m_itemId-i), "icon")
			local spr = CCLoadSprite:call("createSprite", colorBgVec[tonumber(color)+1]..".png")
		    local icon = CCLoadSprite:call("createSprite", iconStr .. ".png" )
		    self.ui.m_gongmingNode:getChildByTag(i):removeAllChildren()
		    self.ui.m_gongmingNode:getChildByTag(i):addChild(spr)
		    self.ui.m_gongmingNode:getChildByTag(i):addChild(icon)
		    self.ui.m_gongmingNode:getChildByTag(i):setVisible(true)
		    self.ui.m_gongmingNode:setPositionX(-60)
		    local uuid = EquipmentController:call("getInstance"):call("IsHaveEquipById",self.m_itemId-i)
			if uuid == "" then 
				spr:setOpacity(100)
				icon:setOpacity(100)
				self.m_isResonated = false
			else
				local particle = ParticleController:call("createParticle", "longjing_4l")
				self.ui.m_gongmingNode:getChildByTag(i):addChild(particle)
			end
		end
		self.ui.m_gongmingNode:getChildByTag(2):setVisible(false)
		self.ui.m_gongmingNode:setVisible(true)
		local name = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId),"name")
		local rate = GlobalData:call("shared"):getProperty("longjingResonateRate")
		self.ui.m_resonateInfoLabel:setString(getLang("260001",getLang(name),rate.."%"))
	elseif tonumber(self.m_longjingInfo:call("getColor")) >= 3 and tonumber(self.m_longjingInfo:call("getColor")) <= 5 then 
		for i = 0, 2 do 
			local color = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId-i), "color")
			local iconStr = CCCommonUtilsForLua:getPropByIdGroup("equipment", tostring(self.m_itemId-i), "icon")
			local spr = CCLoadSprite:call("createSprite", colorBgVec[tonumber(color)+1]..".png")
		    local icon = CCLoadSprite:call("createSprite", iconStr .. ".png" )
		    self.ui.m_gongmingNode:getChildByTag(i):removeAllChildren()
		    self.ui.m_gongmingNode:getChildByTag(i):addChild(spr)
		    self.ui.m_gongmingNode:getChildByTag(i):addChild(icon)
		    self.ui.m_gongmingNode:getChildByTag(i):setVisible(true)
		    self.ui.m_gongmingNode:setPositionX(0)
			local uuid = EquipmentController:call("getInstance"):call("IsHaveEquipById",self.m_itemId-i)
			if uuid == "" then 
				spr:setOpacity(100)
				icon:setOpacity(100)
				self.m_isResonated = false
			else
				local particle = ParticleController:call("createParticle", "longjing_4l")
				self.ui.m_gongmingNode:getChildByTag(i):addChild(particle)
			end
		end
		self.ui.m_gongmingNode:setVisible(true)
		local name = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId),"name")
		local rate = GlobalData:call("shared"):getProperty("longjingResonateRate")
		self.ui.m_resonateInfoLabel:setString(getLang("260001",getLang(name),rate.."%"))
	else
		self.ui.m_gongmingNode:setVisible(false)
		self.m_isResonated = false
	end
	if self.m_isResonated == true then 
		self.ui.m_resonatedLabel:setVisible(true)
	else
		self.ui.m_resonatedLabel:setVisible(false)
	end
end

function LongjingInfoView:setPropData(  )
	MyPrint("LongjingInfoView:setPropData~~~~~")
	local showDiasVec = self.m_longjingInfo:getProperty("showDias")
	local valuesVec = self.m_longjingInfo:getProperty("values")
	local rate = tonumber(GlobalData:call("shared"):getProperty("longjingResonateRate"))/100
	self.m_propList = {}
	for i = 1, #showDiasVec do
		local listObj = {}
		listObj.desc = showDiasVec[i]
		local pf = self.m_longjingInfo:call("getEffFormatByOrd", i)
		local pm = self.m_longjingInfo:call("getEffPMByOrd", i)
		local chargeValue = self.m_longjingInfo:call("addLongjingChargeEffect",i)

		MyPrint("asdfadfadfaf", chargeValue, i)
		listObj.num = tostring(string.format("%.2f",tonumber(valuesVec[i])))
		if self.m_isResonated == true then
			listObj.addNum = tonumber(string.format("%.2f",((tonumber(valuesVec[i]))+chargeValue)*rate+chargeValue))
		else
			listObj.addNum = tonumber(string.format("%.2f",chargeValue))
		end
		listObj.longjingId = self.m_itemId
		listObj.pf = pf
		listObj.pm = pm
		listObj.extraCount = self.m_longjingInfo:getProperty("extraCount")
		self.m_propList[#self.m_propList+1] = listObj
	end
	self:addFinalProp()
	self.ui:setTableViewDataSource("m_propList", self.m_propList)
	if #self.m_propList < 8 then 
		self.ui.m_propList:setTouchEnabled(false)
	end
end

function LongjingInfoView:addFinalProp(  )
	local rate = tonumber(GlobalData:call("shared"):getProperty("longjingResonateRate"))/100
	if self.m_longjingInfo:call("getbasePropLv") > 99.8 and self.m_longjingInfo:call("getinitateType") == 1 then
		local listObj = {}
		local para4Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "para4"),"|")
		
		listObj.desc = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "show4")
		local pf = CCCommonUtilsForLua:call("getEffFormat",para4Vec[1])
		local pm = CCCommonUtilsForLua:call("getEffPM",para4Vec[1])
		local num4 = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "num4")
		listObj.num = tostring(tonumber(num4))
		listObj.longjingId = self.m_itemId
		listObj.pf = pf
		listObj.pm = pm
		listObj.final = true
		listObj.extraCount = self.m_longjingInfo:getProperty("extraCount")
		if self.m_isResonated == true then
			listObj.addNum = tonumber(string.format("%.2f",(tonumber(num4)*rate)))
		else
			listObj.addNum = 0
		end
		self.m_propList[#self.m_propList+1] = listObj
	elseif self.m_longjingInfo:call("getrandomPropLv") > 99.8 and self.m_longjingInfo:call("getinitateType") == 2 then 
		local listObj = {}
		local para5Vec = string.split(CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "para5"),"|")
		listObj.desc = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "show5")
		local pf = CCCommonUtilsForLua:call("getEffFormat",para5Vec[1])
		local pm = CCCommonUtilsForLua:call("getEffPM",para5Vec[1])
		local num5 = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "num5")
		listObj.num = tostring(tonumber(num5))
		listObj.longjingId = self.m_itemId
		listObj.pf = pf
		listObj.pm = pm
		listObj.extraCount = self.m_longjingInfo:getProperty("extraCount")
		listObj.final = true
		if self.m_isResonated == true then
			listObj.addNum = tonumber(string.format("%.2f",(tonumber(num5)*rate)))
		else
			listObj.addNum = 0
		end
		
		self.m_propList[#self.m_propList+1] = listObj
	end
end

-- 新龙晶2023属性
function LongjingInfoView:setPropData2023()
	self.m_propList =  LongJingCtl:getDgNewAttr(self.m_itemId, 0, self.m_longjingInfo)
	-- dump(self.m_propList, "LongjingInfoView:setPropData2023 self.m_propList")
	self.ui:setTableViewDataSource("m_propList", self.m_propList)
	local listMaxCount = GlobalDataCtr.checkIsGreenServer() and 9 or 8
	if #self.m_propList < listMaxCount then 
		self.ui.m_propList:setTouchEnabled(false)
	end
end


function LongjingInfoView:onClickInitateBtn()
	local view = Drequire("game.longjing.LongjingChargeView"):create(self.m_uuid)
	PopupViewController:addPopupView(view)
end

function LongjingInfoView:onClickMeltBtn(  )
	local ran = CCCommonUtilsForLua:getPropByIdGroup("equipment",tostring(self.m_itemId), "ran")
	if ran == "" then
		LuaController:flyHint("","",getLang("111719"))
		return 
	end
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("EquipMeltView"), "name")
    dict:setObject(CCString:create(self.m_uuid), "equipUUid")
    LuaController:call("openPopViewInLua", dict)
end

function LongjingInfoView:onClickEquipBtn(  )
	if self.m_longjingInfo:call("getBeOn") then 
		EquipmentController:call("startTakeOffEquipment", tostring(self.m_uuid), "")
	else
		local oldUuid = EquipmentController:call("FindOnEquipBySite", 6, "")
		EquipmentController:call("startPutOnEquipment", tostring(self.m_uuid),tostring(oldUuid), "")
	end
	self:call("closeSelf")
end

function LongjingInfoView:onEnter()
	-- self:refreshView()
	registerScriptObserver(self, self.refreshView, "LONGJING_CHARGE_FINISH")
	registerScriptObserver(self, self.refreshView, "LONGJING_INITATE_FINISH")
	registerScriptObserver(self, self.refreshView, "equip.melt.show")
end

function LongjingInfoView:onExit(  )
	unregisterScriptObserver(self, "LONGJING_CHARGE_FINISH")
	unregisterScriptObserver(self, "LONGJING_INITATE_FINISH")
	unregisterScriptObserver(self, "equip.melt.show")
	CCSafeNotificationCenter:postNotification("LONGJING_CLOSE_INFO_VIEW")
end

function LongjingInfoView:onTouchBegan( x,y )
	return true
end
function LongjingInfoView:onTouchMoved( x,y )
	
end

function LongjingInfoView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call('closeSelf')
	end
end

return LongjingInfoView