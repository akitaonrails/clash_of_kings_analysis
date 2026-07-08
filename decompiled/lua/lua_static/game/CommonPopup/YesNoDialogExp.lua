--YesNo对话框
local YesNoDialogExp = class("YesNoDialogExp", function() return PopupBaseView:create() end)
YesNoDialogExp.__index = YesNoDialogExp

--------------------------------------------------------------------------
function YesNoDialogExp.create(title, content, okCallback, params)
	local view = YesNoDialogExp.new()
	if view:initView(title, content, okCallback, params) then
        return view
    end
end

function YesNoDialogExp:initView(title, content, okCallback, params)
	if self:init(true, 0) == false then
		print("YesNoDialogExp init error")
    	return false
	end
    self:setHDPanelFlag(true)
    local proxy = cc.CCBProxy:create()
    local ccbUri = (params and params.ccbi) or "YesNoDialogExp.ccbi"
	if params and params.itemCostStr then
		ccbUri = "YesNoDialogItem.ccbi"
	end
    local node = CCBReaderLoad(ccbUri, proxy, self)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    node:registerScriptHandler(onNodeEvent)
    self:addChild(node)
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(winSize)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            -- return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
	-- self:setSwallowsTouches(true)

	CCCommonUtilsForLua:setButtonTitle(self.m_btnOK, getLang("confirm"))
	CCCommonUtilsForLua:setButtonTitle(self.m_btnCancel, getLang("cancel_btn_label"))
	self.v_okCallback = okCallback
	local showOkItem = params and (not string.isNilOrEmpty(params.okItemId) or not string.isNilOrEmpty(params.okItemPic))
	if self.m_lbOk then self.m_lbOk:setVisible(showOkItem) end
	if self.m_item then self.m_item:setVisible(showOkItem) end
	if params then
		self.m_params = params
		if params.oneBtnOK then
			self.m_btnOK:setPositionX(0)
			self.m_btnCancel:setVisible(false)
		end
		if params.okBtnName then
			CCCommonUtilsForLua:setButtonTitle(self.m_btnOK, params.okBtnName)
		end
		if params.cancleBtnName then
			CCCommonUtilsForLua:setButtonTitle(self.m_btnCancel, params.cancleBtnName)
		end
		if params.okItemId or params.okItemPic then
			CCCommonUtilsForLua:setButtonTitle(self.m_btnOK, "")
			self.m_lbOk:setString(CC_CMDITOA(atoi(params.okItemNum)))
			local iconSizeW = 45
			self.m_item:removeAllChildren()
			if params.okItemId then
				CCCommonUtilsForLua:createGoodsIcon(params.okItemId, self.m_item, cc.size(iconSizeW, iconSizeW))	
				self.m_item:removeChildByTag(GOODS_BG_TAG)
			end
			if params.okItemPic then
				local icon = CCLoadSprite:createSprite(params.okItemPic)
				if icon then
					icon:setPosition(ccp(10, 20))
					CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 50, true)
					self.m_item:addChild(icon)
				end 
			end
			
			local lbWidth = self.m_lbOk and self.m_lbOk:getContentSize().width or 0
			local totalWidth = iconSizeW + 5 + lbWidth
			local okBtnWidth = self.m_btnOK:getContentSize().width
			self.m_lbOk:setPositionX(totalWidth*0.5+okBtnWidth*0.5)
			self.m_item:setPositionX(-totalWidth*0.5+okBtnWidth*0.5)

			if params.curCnt ~= nil then
				self.m_btnOK:setEnabled(atoi(params.curCnt) >= atoi(params.okItemNum))
			end
		end
		self:initItemCostNode(params)
	end

	-- 标题
	if title then
		self.m_labelTitle:setString(title)
	end
	if self.m_titleNode then
		self.m_titleNode:setVisible(title ~= nil)
	end
	if self.m_bgNoTitle then
		self.m_bgNoTitle:setVisible(title == nil)
	end
	if self.m_bgTitle then
		self.m_bgTitle:setVisible(title ~= nil)
	end
	
	-- 内容
	local subSize = self.m_subLayer:getContentSize()
	local subWidth = subSize.width
	local m_contentLabel = cc.LabelTTF:create()
	m_contentLabel:setDimensions(CCSize(subWidth, 0))
	m_contentLabel:setString(content)
	m_contentLabel:setColor(cc.c3b(147, 147, 147))
	m_contentLabel:setFontSize(20)
	m_contentLabel:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
	m_contentLabel:setHorizontalAlignment(kCCTextAlignmentLeft)
	if (CCCommonUtilsForLua:call("isFlip")) then
	   m_contentLabel:setHorizontalAlignment(kCCTextAlignmentRight)
	end
	m_contentLabel:setPosition(ccp(0, 0))
	local totalHeight = m_contentLabel:getContentSize().height
	if totalHeight > self.m_subLayer:getContentSize().height + 5 then
		local scroll = cc.ScrollView:create(CCSize(subWidth, subSize.height))
		scroll:setContentSize(CCSize(subWidth, m_contentLabel:getContentSize().height))
		m_contentLabel:setAnchorPoint(ccp(0,0))
		scroll:addChild(m_contentLabel)
		self.m_subLayer:addChild(scroll)
		local gapWidth = subSize.width-m_contentLabel:getContentSize().width
		scroll:setPosition(ccp(gapWidth/2, 5))
		scroll:setDirection(kCCScrollViewDirectionVertical)
		scroll:setAnchorPoint(ccp(0, 0))
		scroll:setContentOffset(ccp(0, subSize.height-m_contentLabel:getContentSize().height))
	else
		m_contentLabel:setAnchorPoint(ccp(0, 0.5))
		if totalHeight < 46 then
			m_contentLabel:setHorizontalAlignment(kCCTextAlignmentCenter)
			m_contentLabel:setAnchorPoint(ccp(0.5, 0.5))
			m_contentLabel:setPositionX(subWidth*0.5);
		end
		self.m_subNode:addChild(m_contentLabel)
	end
	self.m_contentLabel = m_contentLabel

	self:update()
	return true
end

function YesNoDialogExp:initItemCostNode(params)
	if not self.m_nodeItem then return end
	self.m_nodeItem:setVisible(params.itemCostStr ~= nil)
	if params.itemCostStr then
		local iconSizeW = 50
		local items = string.split(params.itemCostStr, ";" )
		local itemId = items[1]
		self.itemId = itemId
		self.m_nodeIcon:removeAllChildren()
		CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_nodeIcon, cc.size(iconSizeW, iconSizeW))
		self.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
		local userCount = getToolCount(itemId)
		self.m_itemSum:setString(CC_ITOA_2K(userCount)..'/')
		self.m_itemNum:setString(CC_CMDITOA(items[2]))
		local color = tonumber(items[2]) > userCount and  cc.c3b(255,0,0) or cc.c3b(255,255,255)
		self.m_itemSum:setColor(color)
	end
end

function YesNoDialogExp:update()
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
		self.m_contentLabel:setString(content)
	end
end

-- 点击确定
function YesNoDialogExp:onClickBtnOK()
	if self.v_okCallback then
		self.v_okCallback()
	end
	self:closeSelf()
end

-- 点击取消
function YesNoDialogExp:onClickBtnCancel(  )
	self:closeSelf()
end

function YesNoDialogExp:onClickGet(  )
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.itemId)
    PopupViewController:addPopupView(view)
end

function YesNoDialogExp:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function YesNoDialogExp:onCloseButtonClick()
    self:closeSelf()
end

function YesNoDialogExp:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function YesNoDialogExp:onTouchEnded(x, y)
	if (not isTouchInside(self.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		self:onClickBtnCancel()
	end
end

function YesNoDialogExp:onEnter()
	-- dump("YesNoDialogExp:onEnter")
	if self.m_params 
		and self.m_params.beUpdate 
		and self.m_params.contentEndTime
		then
	    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	end
end

function YesNoDialogExp:onExit()
	-- dump("YesNoDialogExp:onExit")
	if self.m_entryId then
	    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	    self.m_entryId = nil
	end
end

-- function YesNoDialogExp:setColorTxt(txtParams)
--     local text = IFHyperlinkText:call("create",txtParams.txt,cc.size(txtParams.lens,0),false,false)
-- 	text:setAnchorPoint(cc.p(0, 1))
-- 	self.m_labelContent:setVisible(false)
-- 	text:setPosition(self.m_labelContent:getPosition())
-- 	self.m_okNode:addChild(text)
-- end

return YesNoDialogExp