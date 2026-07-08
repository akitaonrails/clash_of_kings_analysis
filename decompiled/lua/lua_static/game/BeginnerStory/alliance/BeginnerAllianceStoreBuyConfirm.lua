





------------------------------------------ BeginnerAllianceStoreBuyConfirm Start --------------------------------------------
BeginnerAllianceStoreBuyConfirm = class("BeginnerAllianceStoreBuyConfirm", function() return PopupBaseView:call("create") end)
BeginnerAllianceStoreBuyConfirm.__index = BeginnerAllianceStoreBuyConfirm

local  AllianceStoreCtl  = require("game.NewAllianceStore.NewAllianceStoreCtl").getInstance()

function BeginnerAllianceStoreBuyConfirm:create(params)
    local ret = BeginnerAllianceStoreBuyConfirm.new()
	local _uiPath = params.ccbi or "game.NewAllianceStore.NewAllianceStoreBuyConfirm_ui"
    Drequire(_uiPath):create(ret, 1)
    if ret:initView(params) == false then
        return nil
    end
    return ret
end

function BeginnerAllianceStoreBuyConfirm:initView(params)

	CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NewAStore_face")
	--data
	self.m_itemId = params.itemId
	self.m_maxNum = params.maxNum
	
    self.ui.m_subArea:setVisible(false)
    self.ui.m_addArea:setVisible(false)
    self.ui.m_barNode:setVisible(false)
    self.ui.m_editNode:setVisible(false)
    self.ui.m_numMaxText:setVisible(false)
    self.ui.m_subBtn:setVisible(false)
    self.ui.m_addBtn:setVisible(false)

	self.m_id = params.id
	self.m_isShowSelect = 1

	self.m_iconNum = params.iconNum
	self.moneyTxt = params.moneyTxt
    self.m_moneyIconArr = params.moneyIconArr
     
	self.m_priceArr = params.priceArr
    -- self.m_buyFun = params.buyFun
    self.itemName =  params.itemName

	self.ui.m_pLabelTTF2:setString(getLang("672292"))
	self.ui.m_pLabelbuy:setString(getLang("102148"))


	self.hasNum1 = AllianceStoreCtl:getCurrencyTypePoint(self.m_priceArr.picId[1])
    self.hasNum2 = AllianceStoreCtl:getCurrencyTypePoint(self.m_priceArr.picId[2])
	
	self.ui.m_numMaxText:setString("/"..tostring(self.m_maxNum))
	if params.isShowSelect then
		self.m_isShowSelect = tonumber(params.isShowSelect)
	end

	if self.m_isShowSelect == 0 then
		self.ui.m_numNode:setVisible(false)
		self.ui.m_numNode:setPositionX(-99999)
	else
		self.ui.m_numNode:setVisible(true)
		self.ui.m_numNode:setPositionX(0)
	end
	self.m_isPriceEnough = true
	self.m_curNum = 1
	sliderMin = 1
	if self.m_maxNum <= 0 then
		self.m_maxNum = 0
		self.m_curNum = 0
		sliderMin = 0
		self.ui.m_useBtn:setEnabled(false)
	end
	self:initUI()

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	LuaScriptGuideController:getInstance():addUI("NewGuide_AllianceShopBuy_INF_2", self.ui.m_useBtn)
    return true;
end

function BeginnerAllianceStoreBuyConfirm:initUI()
	self:initEditBox()
	--titl
	if tonumber(self.m_itemId) <= WorldResourceType.Gold and tonumber(self.m_itemId) >= WorldResourceType.Wood then
		local iconName = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(self.m_itemId))
        local pic = CCLoadSprite:call("createSprite", iconName)
        if (pic ~= nil) then
            local sptName = CCCommonUtilsForLua:call("getToolBgByColor", 0) -- 0 == WHITE
            local iconBg = CCLoadSprite:call("createSprite", sptName)
            CCCommonUtilsForLua:call("setSpriteMaxSize", iconBg,  130, true)
            self.ui.m_nodeIcon:addChild(iconBg)
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic,  120, true)
            self.ui.m_nodeIcon:addChild(pic)
        end
        local name = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(self.m_itemId)) 
		if self.m_isShowSelect == 1 then
			self.ui.m_lblTitle:setString(name)
		else
			self.ui.m_lblTitle:setString(name .. "  x" .. CC_CMDITOA(self.m_maxNum))
		end
	else
		local description = CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "description")
		local name = CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "name")

		local color = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_itemId, "color"))
		if not color then
			color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", self.m_itemId, "quality"))
		end
		local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", color)
		local colorSpr = CCLoadSprite:createSprite(colorstr)
		if colorSpr then
			CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 130, true)
			self.ui.m_nodeIcon:addChild(colorSpr)
		end

		local iconName = CCCommonUtilsForLua:call("getIcon", self.m_itemId)
		local icon = CCLoadSprite:call("createSprite", iconName, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
		if icon then
			self.ui.m_nodeIcon:addChild(icon)
			CCCommonUtilsForLua:call("setSpriteMaxSize", icon,  120, true)
		end
		if self.m_isShowSelect == 1 then
			self.ui.m_lblTitle:setString(getLang(name))
		else
			self.ui.m_lblTitle:setString(getLang(name) .. "  x" .. CC_CMDITOA(self.m_maxNum))
		end

			self.ui.m_titleLabel:setString(getLang(description))
	end
	if self.m_moneyIconArr  then
	    local moneySpr = CCLoadSprite:createSprite(self.m_moneyIconArr[1], CCLoadSpriteType.CCLoadSpriteType_GOODS)
	    self.ui.m_costNode:addChild(moneySpr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", moneySpr, 45, true)

		local moneySpr2 = CCLoadSprite:createSprite(self.m_moneyIconArr[2], CCLoadSpriteType.CCLoadSpriteType_GOODS)
	    self.ui.m_costNode1:addChild(moneySpr2)
		CCCommonUtilsForLua:call("setSpriteMaxSize", moneySpr2, 45, true)
	end
	-- if self.ui.m_lbMoney and self.moneyTxt then
	-- 	self.ui.m_lbMoney:setString(self.moneyTxt)
	-- end
	self.ui.m_infoLabel:setString(getLang("104919"))
	self:changeTitle(self.m_curNum)

	if self.ui.m_pNodeNum then
		self.ui.m_pNodeNum:setVisible(false)
		if self.m_iconNum then
			self.ui.m_pNodeNum:setVisible(true)
			self.ui.m_numTxt:setString("X" .. tostring(self.m_iconNum))
		end
	end
end



function BeginnerAllianceStoreBuyConfirm:initEditBox(  )
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite",  "frame_text2.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(113,113,113))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
	self.m_editBox:setPlaceHolder("1")
	if self.m_maxNum <= 0 then
		self.m_editBox:setPlaceHolder("0")
	end
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then
		elseif tostring(pSender) == "return" then
			if self.m_editBox:getText() ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), sliderMin)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle(self.m_curNum)
			end
		elseif tostring(pSender) == "changed" then
			if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
				self.m_editBox:setText(self.m_editLastTime)
			end
			self.m_editLastTime = self.m_editBox:getText()
			if tonumber(self.m_editBox:getText()) ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), sliderMin)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle(self.m_curNum)
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB)
	self.ui.m_editNode:addChild(self.m_editBox)
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
	local progImg = CCLoadSprite:createSprite("huadongtiao2.png") 
	local bgImg =  CCLoadSprite:createSprite("huadongtiao3.png") 
	bgImg:setContentSize(self.ui.m_barNode:getContentSize())
	bgImg:setVisible(false)
	self.m_controlSlider = cc.ControlSlider:create(bgImg,progImg,thunmImg)

	

	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 1 )
	self.m_controlSlider:setMaximumValue( tonumber(self.m_maxNum) )
	--注册
  	local function valueChanged(pSender)
	    if nil == pSender then
	        return
	    end           
	    local pControl = pSender
	    local changedInt = math.ceil(pControl:getValue())
	    self.m_editBox:setText(tostring(changedInt));
	    self.m_curNum = changedInt
		self:changeTitle(self.m_curNum)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.ui.m_barNode:addChild(self.m_controlSlider)
end

function BeginnerAllianceStoreBuyConfirm:onEnter()
end

function BeginnerAllianceStoreBuyConfirm:onExit()
end

function BeginnerAllianceStoreBuyConfirm:onTouchBegan(x, y)
	if x < 1 and y < 1 then
		return false
	end
	return true
end

function BeginnerAllianceStoreBuyConfirm:onTouchMoved(x, y)
end

function BeginnerAllianceStoreBuyConfirm:onTouchEnded(x, y)
	if touchInside(self.ui.m_touchNode, x, y) == false then
		self.m_editBox:unregisterScriptEditBoxHandler()
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")		
	end
end

function BeginnerAllianceStoreBuyConfirm:onUseClick()
    -- CCCommonUtilsForLua:call("flyHint", "", "", "虚假的 购买 成功了  多语言" )
    CCSafeNotificationCenter:postNotification("Msg_NewGuide_AllianceStore_Update_All") 
	self:call("closeSelf")
	-- BeginnerStoryMgr:DoActionComplate()
	-- if self.m_isPriceEnough then
	-- 	local name = getLang(CCCommonUtilsForLua:getPropById(self.m_itemId, "name")).."x"..tostring(self.m_curNum)
	-- 	text = getLang("104954", name)

	--     local name = self.itemName
    --     local  m_id =   self.m_id
	-- 	local  m_curNum =   self.m_curNum 
	-- 	local buyFun =  function() 
	-- 		local  params = {}
	-- 		params.name = name
	--         AllianceStoreCtl:storeBuy(m_id,m_curNum,params)
	-- 	end
	-- 	YesNoDialog:call("show", text, cc.CallFunc:create(buyFun))
	-- else 
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100002"))	--E100002=资源不足
	-- end 	    

	-- self.m_editBox:unregisterScriptEditBoxHandler()
	-- self = tolua.cast(self, "PopupBaseView")
    -- self:call("closeSelf")
end

function BeginnerAllianceStoreBuyConfirm:onSubClick()
	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(sliderMin,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle(self.m_curNum)
end

function BeginnerAllianceStoreBuyConfirm:onAddClick()
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle(self.m_curNum)
end

function BeginnerAllianceStoreBuyConfirm:onClosed()
--	Dprint("关闭")
	self:call("closeSelf")	
end



function BeginnerAllianceStoreBuyConfirm:changeTitle( num )
	-- self.priceArr.picNum =  string.split(data.price,";")
	-- self.priceArr.picType =  string.split(data.currType,";")
	-- self.priceArr.picId =  string.split(data.currId,";")
    local  singlePoint1 =  tonumber(self.m_priceArr.picNum[1]) 
	local  singlePoint2 =  tonumber(self.m_priceArr.picNum[2]) 
     

	local spendAll1 = num * singlePoint1
	local spendAll2 = num * singlePoint2
	self.ui.m_costNum:setString(CC_CMDITOA(spendAll1))
	self.ui.m_costNum1:setString(CC_CMDITOA(spendAll2))
     
     
	local  priceEnough1 = false 
	local  priceEnough2 = false

	if self.hasNum1 <  spendAll1 then 
		self.ui.m_costNum:setColor(cc.c3b(133, 133, 133))
	    priceEnough1 = false
	else
		self.ui.m_costNum:setColor(cc.c3b(133, 133, 133))
	    priceEnough1 = true
	end 

	if self.hasNum2 <  spendAll2 then 
		self.ui.m_costNum1:setColor(cc.c3b(133, 133, 133))
	    priceEnough2 = false
	else
		self.ui.m_costNum1:setColor(cc.c3b(133, 133, 133))
	    priceEnough2 = true
	end 

    self.m_isPriceEnough = priceEnough2 and priceEnough1

end

return BeginnerAllianceStoreBuyConfirm
