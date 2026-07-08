MergeServerView = class("MergeServerView", function()
        return PopupBaseView:create()
    end
)
MergeServerView.__index = MergeServerView
local max_name_char = 300
local serverInput = false
local reasonInput = false
------------------------------------------ MergeServerView Start --------------------------------------------

function MergeServerView:create()
	local view = MergeServerView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function MergeServerView:initView()
	if self:init(true, 0) == false then
		MyPrint("MergeServerView init error")
    	return false
	end

	self:setHDPanelFlag(true)
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
    self.m_baseScale = 1.0
	ccbiURL = "ccbi/MergeServerView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/MergeServerView.ccbi"
        self.m_baseScale = 2.4
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("MergeServerView loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)

  	local addHeight = self:call("getExtendHeight")
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_bgNode:setPositionY(self.m_bgNode:getPositionY() - addHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
    self.m_bg:setContentSize(CCSize(self.m_bg:getContentSize().width, self.m_bg:getContentSize().height + addHeight))
    CCCommonUtilsForLua:call("makeBatchBG", self.m_bgNode, cc.Director:sharedDirector():getIFWinSize(), cc.p(0, 0), 1)

    self.scrollView = cc.ScrollView:create()
    self.scrollView:setViewSize(self.m_infoList:getContentSize())
    self.scrollView:setPosition(cc.p(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_mainNode:removeFromParent()
    self.scrollView:addChild(self.m_mainNode);
    self.m_infoList:addChild(self.scrollView);
    self.scrollView:setTouchEnabled(false)

    self.m_tipBtn:setVisible(false)
    self.m_titleTxt:setString(getLang("167051"))
    self.m_reasonTip:setString(getLang("167063"))
    self.m_serverText:setString(getLang("167054"))
    self.m_reasonText:setString(getLang("167073"))

	self.ccbNode = nodeccb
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
	self:registerScriptTouchHandler(onTouch)
    self:call("setTouchEnabled", true)

    -- 服务器输入框
    local editSize = self.m_serverNode:getContentSize();
    local editpic = CCLoadSprite:call("createScale9Sprite","inputBg_grey.png");
    editpic:setContentSize(editSize);
    editpic:setInsetBottom(1);
    editpic:setInsetTop(1);
    editpic:setInsetRight(1);
    editpic:setInsetLeft(1);
    self.m_serverEditBox = CCEditBox:create(editSize,editpic);
    self.m_serverEditBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC);
    self.m_serverEditBox:setText(getLang(""));
    self.m_serverEditBox:setMaxLength(5);
    self.m_serverEditBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE);
    self.m_serverEditBox:setPosition(ccp(editSize.width/2, editSize.height/2));
    self.m_serverEditBox:setFontColor(cc.c3b(34, 23, 7))
    local fontSize = 26
    if self.m_bIsPad then
        fontSize = 63
    end
    self.m_serverEditBox:setFontSize(fontSize)
    self.m_serverNode:addChild(self.m_serverEditBox);

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(self.m_serverEditBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged(self.m_serverEditBox:getText())     
        end
    end
    self.m_serverEditBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    -- 合服理由输入框
    local size = self.m_reasonNode:getContentSize()
	self.m_reasonEditBox = InputFieldMultiLine:call("create", size, "inputBg_grey.png", fontSize)
	self.m_reasonEditBox:call("setAddH", 5)
	self.m_reasonEditBox:call("setMaxChars", max_name_char)
	self.m_reasonEditBox:call("setLineNumber", 8)
	self.m_reasonEditBox:call("setFontColor", cc.c3b(34, 23, 7))
	self.m_reasonEditBox:call("setSwallowsTouches", true)
	self.m_reasonEditBox:call("setMoveFlag", true)
	self.m_reasonEditBox:call("setcalCharLen", true)
    self.m_reasonEditBox:call("setPlaceHolder", getLang("167072"))
    self.m_reasonEditBox:call("setEmojiCheckFlag", true)
	tolua.cast(self.m_reasonEditBox, "cc.Layer"):setPosition(ccp(0, 0))
	tolua.cast(self.m_reasonEditBox, "cc.Layer"):setAnchorPoint(ccp(0, 0))
	self.m_reasonNode:addChild(tolua.cast(self.m_reasonEditBox, "cc.Layer"))

    MergeServerManager.getData()
    -- self:refreshView()

    return true
end

function MergeServerView:editBoxTextChanged(text)
	self.m_serverEditBox:setFontColor(cc.c3b(34, 23, 7))
    local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    self.m_serverEditBox:setText(temp)
end

function MergeServerView:editBoxReturn()
    local numStr = self.m_serverEditBox:getText()
    local num = tonumber(numStr)
    -- if num == 0 or num > MergeServerManager.m_serverLimit or numStr == "" then
    -- 	self.m_serverEditBox:setFontColor(cc.c3b(255, 0, 0))
    -- 	serverInput = false
    -- else
    --     self.m_serverEditBox:setFontColor(cc.c3b(34, 23, 7))
    -- 	serverInput = true
    -- end
    -- self:refreshButton()
end

function MergeServerView:onInputFieldCloseEvent()
    self.m_reasonEditBox = tolua.cast(self.m_reasonEditBox, "InputFieldMultiLine")

	local str = self.m_reasonEditBox:call("getText")
    MyPrint("MergeServerView:onInputFieldCloseEvent str is "..str)
    local length = string.len(str)
    
    -- if length == 0 then
    -- 	-- self.m_reasonTip:setString(getLang(""))
    -- 	-- self.m_reasonTip:setColor(cc.c3b(255,0,0))
    -- 	-- reasonInput = false
    -- elseif length > max_name_char then
    -- 	-- self.m_reasonTip:setString(getLang(""))
    -- 	-- self.m_reasonTip:setColor(cc.c3b(255,0,0))
    -- 	-- reasonInput = false
    -- else
    -- 	-- self.m_reasonTip:setString(getLang(""))
    -- 	-- self.m_reasonTip:setColor(cc.c3b(172,141,97))
    -- 	reasonInput = true
    -- end
    -- self:refreshButton()
end

function MergeServerView:checkReason()
    self.m_reasonEditBox = tolua.cast(self.m_reasonEditBox, "InputFieldMultiLine")

	local str = self.m_reasonEditBox:call("getText")
    local length= string.len(str)
    
    local lastNum = max_name_char - length;
    if lastNum < 0 then
    	lastNum = 0
    end

    if length == 0 then
    	self.m_reasonTip:setString(getLang(""))
    	self.m_reasonTip:setColor(cc.c3b(255,0,0))
    	reasonInput = false
    elseif length > max_name_char then
    	self.m_reasonTip:setString(getLang(""))
    	self.m_reasonTip:setColor(cc.c3b(255,0,0))
    	reasonInput = false
    else
    	self.m_reasonTip:setString(getLang(""))
    	self.m_reasonTip:setColor(cc.c3b(172,141,97))
    	reasonInput = true
    end
    self:refreshButton()
end

function MergeServerView:refreshButton()
    MyPrint("MergeServerView:refreshButton serverInput is "..tostring(serverInput))
    MyPrint("MergeServerView:refreshButton reasonInput is "..tostring(reasonInput))
	if serverInput and reasonInput then
		self.m_requestBtn:setEnabled(true)
	else
        self.m_requestBtn:setEnabled(false)
    end
end

function MergeServerView:refreshView(ref)
    if self.scrollView then
        self.scrollView:setTouchEnabled(true)
    end
	local str = ""
	str = str.."<s 28><c eeb15bff>"..getLang("167064").."<n>"
	str = str.."<s 26><c ac8d61ff>"..getLang("167052", "<c dd1616ff>"..tostring(MergeServerManager.m_serverLimit).."<c ac8d61ff>",
											 "<c dd1616ff>"..tostring(MergeServerManager.m_matchTime).."<c ac8d61ff>",
											 "<c dd1616ff>"..getLang("167065").."<c ac8d61ff>").."<n>"
	str = str.."<c efcd58ff>"..getLang("167053").."<n> "
	local dateLabel = IFHyperlinkText:call("create",str,cc.size(600,0))
    dateLabel:setAnchorPoint(cc.p(0,1))
    self.m_textNode:removeAllChildren()
    self.m_textNode:addChild(dateLabel)

    self.m_reasonEditBox = tolua.cast(self.m_reasonEditBox, "InputFieldMultiLine")

    if MergeServerManager.m_state == MergeRequestState.NotRequest then
    	CCCommonUtilsForLua:call("setButtonTitle", self.m_requestBtn, getLang("115019"))
    elseif MergeServerManager.m_state == MergeRequestState.Requesting then
    	self.m_serverEditBox:setText(tostring(MergeServerManager.m_dstServer))
    	self.m_reasonEditBox:call("setText", MergeServerManager.m_mergeRease)
    	self.m_serverEditBox:setTouchEnabled(false)
    	self.m_reasonEditBox:call("setEnabled", false)
    	CCCommonUtilsForLua:call("setButtonTitle", self.m_requestBtn, getLang("167059"))
    	serverInput = true
    	reasonInput = true
    elseif MergeServerManager.m_state == MergeRequestState.RequestMatched then
    	self.m_serverEditBox:setText(tostring(MergeServerManager.m_dstServer))
    	self.m_reasonEditBox:call("setText", MergeServerManager.m_mergeRease)
    	self.m_serverEditBox:setTouchEnabled(false)
    	self.m_reasonEditBox:call("setEnabled", false)
    	CCCommonUtilsForLua:call("setButtonTitle", self.m_requestBtn, getLang("167061"))
    	serverInput = true
    	reasonInput = true
    end
    -- self:refreshButton()

    self.m_inputNode:setPositionY(0 - dateLabel:getContentSize().height * self.m_baseScale)
    local height = 0
    height = height + dateLabel:getContentSize().height * self.m_baseScale
    MyPrint("MergeServerView:refreshView height is "..tostring(height))
    height = height + self.m_inputNode:getContentSize().height
    MyPrint("MergeServerView:refreshView height is "..tostring(height))
	self.m_mainNode:setPosition(cc.p(0, height))
    self.scrollView:setContentSize(CCSize(self.scrollView:getContentSize().width,height))
    self.scrollView:setContentOffset(CCPoint(0, self.m_infoList:getContentSize().height - height))
end

function MergeServerView:onEnter()
	MyPrint("MergeServerView:onEnter")
    UIComponent:call("showPopupView", 1)
	local function onRefresh( ref )
		self:refreshView()
	end
	local function onHandleClose( ref )
        MyPrint("CommonChangeNameView:onHandleClose")
		self:onInputFieldCloseEvent()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	local handler1 = t:registerHandler(onHandleClose)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "mergeserver_refresh_view")
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "InputFieldMultiLine.close")

	-- local function onEnterFrame()
 --        self:checkReason()
 --    end
 --    local scheduler = cc.Director:getInstance():getScheduler()
 --    if self.entry ~= nil then
 --        scheduler:unscheduleScriptEntry(self.entry)
 --    end
 --    self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
end

function MergeServerView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "mergeserver_refresh_view")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "InputFieldMultiLine.close")
	-- local scheduler = cc.Director:getInstance():getScheduler()
 --    if self.entry ~= nil then
 --        scheduler:unscheduleScriptEntry(self.entry)
 --    end
end

function MergeServerView:onClickRequest()
    self.m_reasonEditBox = tolua.cast(self.m_reasonEditBox, "InputFieldMultiLine")
    
	if MergeServerManager.m_state == MergeRequestState.NotRequest then
    	local strServer = self.m_serverEditBox:getText()
		local strReason = self.m_reasonEditBox:call("getText")
		local num = string.len(strReason)
		if strReason == "" then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("167057"))
			return
		end

		if num > max_name_char then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("167058"))
		end

		if strServer == "" or tonumber(strServer) > MergeServerManager.m_serverLimit or tonumber(strServer) <= 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("167056", tostring(MergeServerManager.m_serverLimit)))
			return
		end

		MergeServerManager.requestMerge(tonumber(strServer), strReason)
    elseif MergeServerManager.m_state == MergeRequestState.Requesting then
    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("167060"))
    elseif MergeServerManager.m_state == MergeRequestState.RequestMatched then
    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("167062"))
    end
end

function MergeServerView:onTipBtnClick()
    LuaController:call("showFAQ","")
end

function MergeServerView:onTouchBegan(x, y)
end

function MergeServerView:onTouchMoved(x, y)
end

function MergeServerView:onTouchEnded(x, y)
end

return MergeServerView







