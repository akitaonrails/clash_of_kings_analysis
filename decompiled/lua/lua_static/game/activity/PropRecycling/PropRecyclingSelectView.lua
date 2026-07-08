PropRecyclingSelectView = class("PropRecyclingSelectView", function()
        return PopupBaseView:create()
    end
)
PropRecyclingSelectView.__index = PropRecyclingSelectView
------------------------------------------ ToolNumSelectView Start --------------------------------------------
local sliderMin = 1

 local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

function PropRecyclingSelectView:create(itemId, minNum, maxNum, callback)
	local view = PropRecyclingSelectView.new()
	if view:initView(itemId, minNum, maxNum,callback) == false then
		return nil
	end
  	return view
end

function PropRecyclingSelectView:initView(itemId, minNum, maxNum, callback )
	MyPrint("PropRecyclingSelectView:initView minNum maxNum",minNum, maxNum)
	if self:init(true, 0) == false then
		-- MyPrint("PropRecyclingSelectView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/PropRecyclingSelectView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- MyPrint("PropRecyclingSelectView loadccb error")
		return false
	end
	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	--data
	self.m_itemId = itemId
	self.m_minNum = minNum
	self.m_maxNum = maxNum
	self.m_callback = callback
	self.m_curNum = minNum
	self.m_uiType = uiType
	sliderMin = self.m_minNum
	if self.m_maxNum <= 0 then
		self.m_maxNum = 0
		self.m_curNum = 0
		sliderMin = 0
	end
	if self.m_minNum <= 0 then
		self.m_minNum = 0
	end
	local goodUuid = ""
	if self.m_itemId ~= nil then
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
		if toolInfo == nil then
			MyPrint("PropRecyclingSelectView getToolInfo fail with itemId "..tostring(self.m_itemId))
		else
			goodUuid = toolInfo:getProperty("uuid")
		end
	end
	self.m_goodUuid = goodUuid


	 CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId) , self.m_pNodeItem, CCSizeMake(100, 100))
	 
	 		
	local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
    self.m_pLabelTittle:setString(name)
   
	CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("190015"))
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
        -- MyPrint("PropRecyclingSelectView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    return true
end

function PropRecyclingSelectView:initUI()
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.m_editNode:getContentSize().width / 2,self.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	-- self.m_editBox:setText("0")
	self.m_editBox:setPlaceHolder(tostring(self.m_minNum))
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
				num = math.min(num, self.m_maxNum)
				if num >= sliderMin then
					-- num = math.max(math.min(num, self.m_maxNum), sliderMin)
					self.m_curNum = num
					self.m_controlSlider:setValue(self.m_curNum)
					self:changeTitle(self.m_curNum)
				end
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editNode:addChild(self.m_editBox)
	-- self.m_editBox:setHACenter() --输入的内容锚点为中心
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png")
	local progressSize = self.m_progressBg:getContentSize()
	local progressWidth = progressSize.width
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,26))
    m_sliderBg:setContentSize(CCSize(progressWidth,26))
	m_sliderBg:setVisible(false)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", progressWidth/progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 1 )
	self.m_controlSlider:setMaximumValue( tonumber(self.m_maxNum) )
	--注册
  	local function valueChanged(pSender)
	    if nil == pSender then
	        return
	    end           
	    local pControl = pSender
	    -- print("XXXXXXX:"..pControl:getValue())
	    local changedInt = math.ceil(pControl:getValue())
		if changedInt > self.m_maxNum then
			changedInt = self.m_maxNum
		end
	    self.m_editBox:setText(tostring(changedInt))
	    self.m_curNum = changedInt
		self:changeTitle(self.m_curNum)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.m_barNode:addChild(self.m_controlSlider)
	--title

	self.m_numMaxText:setString("/"..tostring(self.m_maxNum))
	

	self.m_useBtn:setPositionX(0)
	self.m_btnMax:setVisible(false)

	self:changeTitle(self.m_curNum)
end



function PropRecyclingSelectView:onEnter()
	
end

function PropRecyclingSelectView:onExit()
   
end

function PropRecyclingSelectView:onTouchBegan(x, y)
	return true
end

function PropRecyclingSelectView:onTouchMoved(x, y)
end

function PropRecyclingSelectView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self.m_editBox:unregisterScriptEditBoxHandler()
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")						
	elseif touchInside(self.m_subArea, x, y) then
		self:opeSub()
	elseif touchInside(self.m_addArea, x, y) then
		self:opeAdd()
	end
end

function PropRecyclingSelectView:opeSub()
	local num = self.m_curNum - 1
	num = math.max(num, 1)
	self.m_curNum = num
	self.m_editBox:setString(tostring(self.m_curNum))
end

function PropRecyclingSelectView:opeAdd()
	local num = self.m_curNum + 1
	num = math.min(num, self.m_maxNum)
	self.m_curNum = num
	self.m_editBox:setString(tostring(self.m_curNum))
end

function PropRecyclingSelectView:onSubClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(sliderMin,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle(self.m_curNum)
end

function PropRecyclingSelectView:onAddClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
	self:changeTitle(self.m_curNum)
end


function PropRecyclingSelectView:onUseClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.m_callback then
		self.m_callback(self.m_itemId,self.m_curNum)
	end 

	self.m_editBox:unregisterScriptEditBoxHandler()
	self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")		

end 
function PropRecyclingSelectView:changeTitle( num )
	local time =  format_time(PropRecycCtl:getAllConstTime(num)) 
	self.m_numCost:setString(getLang("52802821", time ))
end
return PropRecyclingSelectView