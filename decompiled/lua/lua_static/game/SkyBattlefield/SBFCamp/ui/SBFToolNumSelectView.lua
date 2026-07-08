SBFToolNumSelectView = class("SBFToolNumSelectView", function()
        return PopupBaseView:create()
    end
)
SBFToolNumSelectView.__index = SBFToolNumSelectView
------------------------------------------ SBFToolNumSelectView Start --------------------------------------------
local sliderMin = 1

function SBFToolNumSelectView:createByData(data)
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(data.id))
	if nil == tinfo then
		return 
	end

	local view = SBFToolNumSelectView.new()
	if view:initView(data.id, tinfo:call("getCNT")) == false then
		return nil
	end
	return view
end

function SBFToolNumSelectView:create(data, maxNum,okCallback,haveCount)
	local view = SBFToolNumSelectView.new()
	if view:initView(data,maxNum,okCallback,haveCount) == false then
		return nil
	end
  	return view
end

function SBFToolNumSelectView:initView(data, maxNum,okCallback,haveCount)
	if self:init(true, 0) == false then
		-- MyPrint("SBFToolNumSelectView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/SBFToolNumSelectView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- MyPrint("SBFToolNumSelectView loadccb error")
		return false
	end
	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	--data
	self.m_data = data
	self.m_itemId = data.itemId
	self.m_itemNum = data.itemNum
	self.m_maxNum = maxNum
	self.m_cost = tonumber(data.price)
	self.m_curNum = 1
    self.m_okCallback = okCallback
	self.m_haveCount = tonumber(haveCount)
	-- 没有传拥有的数量 就去背包里取一下
	if haveCount == nil then
		local currComp = utils.getExtendClass("currencyComponent"):create(nil,data.currType,data.currId)
		self.m_haveCount = currComp:getNum()
	end
	-- 可购买的最大值
	local canBuyMax = math.floor(self.m_haveCount / tonumber(data.price))
	if maxNum > canBuyMax then
		self.m_maxNum = canBuyMax
	end
	sliderMin = 1
	if self.m_maxNum <= 0 then
		self.m_maxNum = 0
		self.m_curNum = 0
		sliderMin = 0
		self.m_useGoldBtn:setEnabled(false)
		--self.m_btnMax:setEnabled(false)
	end
	
	self:initUI()
	--event
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)
  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        -- MyPrint("SBFToolNumSelectView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    return true
end

function SBFToolNumSelectView:initUI()
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "BG_danse08.png")  
	img:setAnchorPoint(0.55, 0.5)
	self.m_editBox = cc.EditBox:create(self.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.m_editNode:getContentSize().width / 2 + 15 ,self.m_editNode:getContentSize().height / 2 - 20)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.num_dp = {} -- 使用动态规划优化思想，建立一个存解表
	-- self.m_editBox:setText("0")
	self.m_editBox:setPlaceHolder('1')
	if self.m_maxNum <= 0 then
		self.m_editBox:setPlaceHolder("0")
	end
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
			-- sender:selectedAll() --光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用			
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
			-- 输入内容改变时调用		
			if tonumber(self.m_editBox:getText()) ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), sliderMin)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
				self:changeTitle(self.m_curNum)
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editNode:addChild(self.m_editBox)
	-- self.m_editNode:setHACenter() --输入的内容锚点为中心
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
	local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	local size = self.m_barNode:getContentSize()
    m_sliderBg:setContentSize(self.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", 220 / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.m_barNode:getContentSize().width / 2,self.m_barNode:getContentSize().height / 2))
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
		if changedInt > self.m_maxNum then
			changedInt = self.m_maxNum
		end
	    self.m_editBox:setText(tostring(changedInt));
	    self.m_curNum = changedInt
		self:changeTitle(self.m_curNum)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.m_barNode:addChild(self.m_controlSlider)
	local goodUuid = ""
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
	if toolInfo == nil then
		MyPrint("SBFToolNumSelectView getToolInfo fail with itemId "..tostring(self.m_itemId))
	else
		goodUuid = toolInfo:getProperty("uuid")
		local name = toolInfo:call("getName")
		local desc = getLang(toolInfo:getProperty("des"))
		self.m_name:setString(desc)
		self.m_Title:setString(name)
	end
	--local name = CCCommonUtilsForLua:getPropById(tostring(self.m_itemId), "name")

	--self.m_numMaxText:setString("/"..tostring(self.m_maxNum))

	--检查是否需要调整为最大
	local usemax = CCCommonUtilsForLua:call("getPropByIdGroup","goods",tostring(self.m_itemId),"usemax")
	usemax = tonumber(usemax) or 0
	if usemax == 1 then
		self.m_controlSlider:setValue(self.m_maxNum)
	end

	local tinfo = ToolController:call("getToolInfoForLua", atoi(self.m_itemId))
	self.m_itemNode:removeAllChildren()
	local itemData ={type = 0 ,itemId = self.m_itemId}
	LibaoCommonFunc.createItemInfoShow(itemData,self.m_itemNode, 76, nil, nil, nil, true)

	self["m_lbItemNum"]:setString("x"..self.m_itemNum)--商品数量
	self:refreshUseGoldOpen()
	self.m_numCost:setString(getLang("104919"))
	self.m_numCost:setColor(cc.c3b(133,133,133))
	local  currComp = nil
	if self.m_data.currType and self.m_data.currId then
		currComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_data.currType,self.m_data.currId)
	elseif self.m_data.currencyType and self.m_data.currencyId then
		currComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_data.currencyType,self.m_data.currencyId)
	end
	
	if currComp then
		self.m_currIcon:setSpriteFrame(utils.getSafeSpriteFrame(currComp:getIcon()))
	end
	
end

function SBFToolNumSelectView:refreshUseGoldOpen( )
	local needGold = self.m_curNum * self.m_cost
	--102326=花费：
	self.m_goldCost:setString("x"..needGold)
	self.useGoldNum = needGold
	
	if self.m_haveCount > 0 then
		
	else
		local currComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_data.currType,self.m_data.currId)
		if currComp and currComp:getNum() then
			self.m_haveCount = currComp:getNum()
		else 
			self.m_haveCount = 0
		end
	end

	if self.m_haveCount < needGold then
		self.m_goldCost:setColor(cc.c3b(167,39,33))
	else
		self.m_goldCost:setColor(cc.c3b(255,255,255))
	end
end

function SBFToolNumSelectView:onEnter()
	local function onRefresh( ref )
        self:cmdCallBack()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
end

function SBFToolNumSelectView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
end

function SBFToolNumSelectView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function SBFToolNumSelectView:onTouchEnded(x, y)
	if tonumber(x) == nil then 
        return 
    end
	
	if (not isTouchInside(self.m_touchNode, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		self:call("closeSelf")
	end
end

function SBFToolNumSelectView:onTouchMoved(x, y)
end


function SBFToolNumSelectView:onUseClick()
	local currComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_data.currType,self.m_data.currId)
	if self.m_haveCount < tonumber(self.m_data.price) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
		return
	end
	if self.m_okCallback then
		self.m_okCallback(self.m_curNum)
		self:onClickBack()
	end

end

function SBFToolNumSelectView:onClickBack()
	self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")	
end

function SBFToolNumSelectView:onClickBtnMax(  )
	self.m_curNum = self.m_maxNum
	self.m_controlSlider:setValue(self.m_curNum)
	self:changeTitle(self.m_curNum)

	-- 2019-10-15 hyp 选择最大值改为直接使用最大值的资源
	self:onUseClick()
end

function SBFToolNumSelectView:onSubClick()
	--print("SBFToolNumSelectView:onSubClick")
	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(sliderMin,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle(self.m_curNum)
end

function SBFToolNumSelectView:onAddClick()
	--print("SBFToolNumSelectView:onAddClick")
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle(self.m_curNum)
end

function SBFToolNumSelectView:changeTitle( num )
	self:refreshUseGoldOpen()
	
	
end


return SBFToolNumSelectView