--[[
	YesNo对话框
	2019.7.12	Awen
]]

local YesNoDialog3 = class("YesNoDialog3", function() return PopupBaseView:create() end)
YesNoDialog3.__index = YesNoDialog3

--------------------------------------------------------------------------
function YesNoDialog3.create(title, content, okCallback, params)
	local view = YesNoDialog3.new()
	Drequire("game.CommonPopup.YesNoDialog3_ui"):create(view, 0)

	view:initView(title, content, okCallback, params)
  	return view
end

function YesNoDialog3:initView(title, content, okCallback, params)
	-- dump(params, "YesNoDialog3:initView")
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
			self.ui.m_btnOK:setPositionX(0)
			self.ui.m_btnCancel:setVisible(false)
		end
	end

	-- 标题
	self.ui.m_labelTitle:setString(title)

	-- 内容
	self.ui.m_labelContent:setString(content)
	self:update()
end

function YesNoDialog3:update()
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
		self.ui.m_labelContent:setString(content)
	end
end

-- 点击确定
function YesNoDialog3:onClickBtnOK()
	if self.v_okCallback then
		self.v_okCallback()
	end
	self:closeSelf()
end

-- 点击取消
function YesNoDialog3:onClickBtnCancel(  )
	self:closeSelf()
end

function YesNoDialog3:closeSelf(  )
	postNotification("MsgCloseYesNoDialog3")
	PopupViewController:call("removePopupView", self)
end


function YesNoDialog3:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function YesNoDialog3:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_pS11, self.touchBeganX, self.touchBeganY)) and (not isTouchInside(self.ui.m_pS10, self.touchBeganX, self.touchBeganY)) then
		self:onClickBtnCancel()
	end
end

function YesNoDialog3:onEnter()
	-- dump("YesNoDialog3:onEnter")
	if self.m_params 
		and self.m_params.beUpdate 
		and self.m_params.contentEndTime
		then
	    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	end
end

function YesNoDialog3:onExit()
	-- dump("YesNoDialog3:onExit")
	if self.m_entryId then
	    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	    self.m_entryId = nil
	end
end

function YesNoDialog3:setColorTxt(txtParams)
    local text = IFHyperlinkText:call("create",txtParams.txt,cc.size(txtParams.lens,0),false,false)
	text:setAnchorPoint(cc.p(0, 1))
	self.ui.m_labelContent:setVisible(false)
	text:setPosition(self.ui.m_labelContent:getPosition())
	self.ui.m_okNode:addChild(text)
end

function YesNoDialog3:freshTxtFunc(txtParams)
	self.ui.m_labelContent:setColor(txtParams.color)
	self.ui.m_labelContent:setSystemFontSize(txtParams.fontSize)
end

return YesNoDialog3