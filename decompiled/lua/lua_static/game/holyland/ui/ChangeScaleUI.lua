ToolNumSelectView = class("ToolNumSelectView", function()
        return PopupBaseView:create()
    end
)
ToolNumSelectView.__index = ToolNumSelectView
------------------------------------------ ToolNumSelectView Start --------------------------------------------

function ToolNumSelectView:create(callback,max,min,city)

	local view = ToolNumSelectView.new()
	if view:initView(callback,max,min,city) == false then
		return nil
	end
	return view
end


function ToolNumSelectView:initView(callback,max,min,city)
	if self:init(true, 0) == false then
		-- MyPrint("ToolNumSelectView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/ChangeScaleUI.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- MyPrint("ToolNumSelectView loadccb error")
		return false
	end
	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	CCCommonUtilsForLua:setButtonTitle(self.m_useBtn, "确认")
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	self.m_maxLab:setString("地图缩放最大值")
	self.m_minLab:setString("地图缩放最小值")
	self.m_cityLab:setString("城堡缩放")
	self.m_callback = callback
	self:initUI(max)
	self:initUI1(min)
	self:initUI2(city)
    return true
end

function ToolNumSelectView:initUI(value)
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.m_editNodeMax:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.m_editNodeMax:getContentSize().width / 2,self.m_editNodeMax:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.num_dp = {} -- 使用动态规划优化思想，建立一个存解表
	self.m_editBox:setText(tostring(value))
	self.m_editBox:setPlaceHolder(tostring(value))

	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then	
		elseif tostring(pSender) == "return" then		
			
		elseif tostring(pSender) == "changed" then
			
		
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editNodeMax:addChild(self.m_editBox)
	
end

function ToolNumSelectView:initUI1(value)
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBoxMin = cc.EditBox:create(self.m_editNodeMin:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBoxMin:setPosition(self.m_editNodeMin:getContentSize().width / 2,self.m_editNodeMin:getContentSize().height / 2)
	self.m_editBoxMin:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBoxMin:setFontSize(22)
	self.m_editBoxMin:setFontColor(cc.c3b(255,255,255))
	self.m_editBoxMin:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBoxMin:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.num_dp = {} -- 使用动态规划优化思想，建立一个存解表
    self.m_editBoxMin:setText(tostring(value))
	self.m_editBoxMin:setPlaceHolder(tostring(value))
	
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then	
		elseif tostring(pSender) == "return" then		
			
		elseif tostring(pSender) == "changed" then
			
		
		end
	end
	self.m_editBoxMin:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editNodeMin:addChild(self.m_editBoxMin)
	
end
function ToolNumSelectView:initUI2(value)
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBoxCity = cc.EditBox:create(self.m_editNodeCity:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBoxCity:setPosition(self.m_editNodeCity:getContentSize().width / 2,self.m_editNodeCity:getContentSize().height / 2)
	self.m_editBoxCity:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBoxCity:setFontSize(22)
	self.m_editBoxCity:setFontColor(cc.c3b(255,255,255))
	self.m_editBoxCity:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBoxCity:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.num_dp = {} -- 使用动态规划优化思想，建立一个存解表
	self.m_editBoxCity:setText(tostring(value))
	self.m_editBoxCity:setPlaceHolder(tostring(value))
	
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then	
		elseif tostring(pSender) == "return" then		
			
		elseif tostring(pSender) == "changed" then
			
		
		end
	end
	self.m_editBoxCity:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editNodeCity:addChild(self.m_editBoxCity)
	
end
function ToolNumSelectView:onEnter()
	
end

function ToolNumSelectView:onExit()
   
end

function ToolNumSelectView:onUseClick()
	local max = tonumber(self.m_editBox:getText())
	local min = tonumber(self.m_editBoxMin:getText())
	local city = tonumber(self.m_editBoxCity:getText())
	if min < 0.05 then
		min = 0.05
	end
	if self.m_callback then
		self.m_callback(max,min,city)
	end
end

-- 点击关闭
function ToolNumSelectView:onClickBack(  )
	PopupViewController:call("removePopupView", self)
end
return ToolNumSelectView