--[[
	YesNo对话框
	2019.7.12	Awen
]]

local YesNoDialog5 = class("YesNoDialog5", function() return PopupBaseView:create() end)
YesNoDialog5.__index = YesNoDialog5

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end


--------------------------------------------------------------------------
function YesNoDialog5.create(title, content, okCallback, params)
	local view = YesNoDialog5.new()
	Drequire("game.CommonPopup.YesNoDialog5_ui"):create(view, 0)

	view:initView(title, content, okCallback, params)
  	return view
end

function YesNoDialog5:initView(title, content, okCallback, params)
	-- dump(params, "YesNoDialog5:initView")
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
	end

	-- 标题
	self.ui.m_labelTitle:setString(title)

	-- 内容
	self.ui.m_labelContent:setString(content)
	self:update()
	adaptLabel(self.ui.m_labelContent1,self.ui.m_labelContent2)
end


function YesNoDialog5:update()

	if self.m_params 
		and self.m_params.contentEndTime
		and self.m_params.beUpdate
		then
		local offTime = self.m_params.contentEndTime - getTimeStamp()
		if offTime < 0 then
			offTime = 0
		end
		
		self.ui.m_labelContent:setString(getLang(self.m_params.contentLinkTime))
		self.ui.m_labelContent1:setString(getLang("684600"))
		self.ui.m_labelContent2:setString(format_time(offTime))
		-- if self.m_params.contentWithTime then
		-- 	content = getLang(self.m_params.contentWithTime, format_time(offTime))
		-- elseif self.m_params.contentLinkTime then
		-- 	content = getLang(self.m_params.contentLinkTime) .. "\n" ..getLang("150889", format_time(offTime))
		-- end
		-- self.ui.m_labelContent:setString(content)
	end
end

-- 点击确定
function YesNoDialog5:onClickBtnOK()
	if self.v_okCallback then
		self.v_okCallback()
	end
	self:closeSelf()
end

-- 点击取消
function YesNoDialog5:onClickBtnCancel(  )
	self:closeSelf()
end
function YesNoDialog5:onCloseButtonClick()
	self:closeSelf()
end 
function YesNoDialog5:closeSelf(  )
	postNotification("MsgCloseYesNoDialog2")
	PopupViewController:call("removePopupView", self)
end


function YesNoDialog5:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function YesNoDialog5:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		self:onClickBtnCancel()
	end
end

function YesNoDialog5:onEnter()
	-- dump("YesNoDialog5:onEnter")
	if self.m_params 
		and self.m_params.beUpdate 
		and self.m_params.contentEndTime
		then
	    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	end
end

function YesNoDialog5:onExit()
	-- dump("YesNoDialog5:onExit")
	if self.m_entryId then
	    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	    self.m_entryId = nil
	end
end

function YesNoDialog5:setColorTxt(txtParams)
    local text = IFHyperlinkText:call("create",txtParams.txt,cc.size(txtParams.lens,0),false,false)
	text:setAnchorPoint(cc.p(0, 1))
	self.ui.m_labelContent:setVisible(false)
	text:setPosition(self.ui.m_labelContent:getPosition())
	self.ui.m_okNode:addChild(text)
end


return YesNoDialog5