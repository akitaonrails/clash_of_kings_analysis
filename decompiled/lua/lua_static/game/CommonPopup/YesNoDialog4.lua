
local YesNoDialog4 = class("YesNoDialog4", function() return PopupBaseView:create() end)
YesNoDialog4.__index = YesNoDialog4

--------------------------------------------------------------------------
function YesNoDialog4.create(title, content, okCallback, params)
	local view = YesNoDialog4.new()
	Drequire("game.CommonPopup.YesNoDialog4_ui"):create(view, 0)

	view:initView(title, content, okCallback, params)
  	return view
end

function YesNoDialog4:initView(title, content, okCallback, params)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

	self.v_okCallback = okCallback

	if params then
		self.m_params = params
		if params.oneBtnOK then
			self.ui.m_okButton:setPositionX(0)
			self.ui.m_closeButton:setVisible(false)
			--m_closeButton
		end
	end

	-- 标题
	self.ui.m_titleLabel:setString(title)

	-- 内容
	self.ui.m_desLabel:setString(content)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("151774"))
	self:update()
end

function YesNoDialog4:update()
	if self.m_params 
		and self.m_params.contentEndTime
		and self.m_params.beUpdate
		then
		local offTime = self.m_params.contentEndTime - getTimeStamp()
		if offTime < 0 then
			offTime = 0
		end
		local content
		if self.m_params.contentWithTime then
			content = getLang(self.m_params.contentWithTime, format_time(offTime))
		elseif self.m_params.contentLinkTime then
			content = getLang(self.m_params.contentLinkTime) .. "\n" ..getLang("150889", format_time(offTime))
		end
		self.ui.m_desLabel:setString(content)
	end
end

-- 点击确定
function YesNoDialog4:onOkButtonClick()
	if self.v_okCallback then
		self.v_okCallback()
	end
	self:closeSelf()
end

-- 点击取消
function YesNoDialog4:onCloseButtonClick(  )
	self:closeSelf()
end

function YesNoDialog4:closeSelf(  )
	postNotification("MsgCloseYesNoDialog4")
	PopupViewController:call("removePopupView", self)
end


function YesNoDialog4:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function YesNoDialog4:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end

function YesNoDialog4:onEnter()
	-- dump("YesNoDialog4:onEnter")
	if self.m_params 
		and self.m_params.beUpdate 
		and self.m_params.contentEndTime
		then
	    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	end
end

function YesNoDialog4:onExit()
	-- dump("YesNoDialog4:onExit")
	if self.m_entryId then
	    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	    self.m_entryId = nil
	end
end

function YesNoDialog4:setColorTxt(txtParams)
    local text = IFHyperlinkText:call("create",txtParams.txt,cc.size(txtParams.lens,0),false,false)
	text:setAnchorPoint(cc.p(0, 1))
	self.ui.m_desLabel:setVisible(false)
	text:setPosition(self.ui.m_desLabel:getPosition())
	self.ui.m_okNode:addChild(text)
end


return YesNoDialog4