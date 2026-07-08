local MonthCardAllPropertyView = class("MonthCardAllPropertyView", PopupBaseView)

function MonthCardAllPropertyView:create(pType, clv)
	local view = MonthCardAllPropertyView.new(pType, clv)
	if CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_v2") then
		Drequire("game.WelfareIntegrate.monthCard.MonthCardAllPropertyView_v2_ui"):create(view)
	else
		Drequire("game.WelfareIntegrate.monthCard.MonthCardAllPropertyView_ui"):create(view)
	end
    view:initView()
    return view
end

function MonthCardAllPropertyView:ctor(pType, clv)
	self.pType = pType
	self.clv = clv
	self.maxLv = 0
end

function MonthCardAllPropertyView:initView()
	
	self.ui.m_titleLabel:setString(getLang("350117"))
	self.ui.m_nextTitle:setString(getLang("350118"))
	self.ui.m_allTitle:setString(getLang("350119"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))

	self.allPorp = {}	

	local xmlData = CCCommonUtilsForLua:getGroupByKey("monthlypack_level")
    for k, v in ipairs4ScatteredT(xmlData) do
		if atoi(v.type) == self.pType then
			if atoi(v.level) > self.maxLv then self.maxLv = atoi(v.level) end
			if atoi(v.level) == self.clv + 1 then self.nextData = v end
			if atoi(v.level) <= self.clv then
				local t = splitString(v.dialog, ";")
				local tn = table.getn(t)
				if tn > 0 then
					local prop = self.allPorp[t[1]]
					if prop then
						if #prop == tn - 1 then
							for i = 1, tn - 1 do
								prop[i] = tostring(atoi(prop[i]) + atoi(t[i + 1]))
							end
						end
					else
						self.allPorp[t[1]] = { t[2], t[3], t[4], t[5], t[6] }
					end
				end
			end
        end
    end

	-- dump(self.allPorp, "self.allPorp")

	if self.maxLv <= self.clv then
		if not CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_v2") then
			self.ui.m_nextNode:setVisible(false)
			self.ui.m_allNode:setPositionY(self.ui.m_nextNode:getPositionY() - 8)
		end

		local extra = self.ui.m_dialogBgNext:getContentSize().height
		local bgSize = self.ui.m_dialogBgAll:getContentSize()
		local dialogSize = self.ui.m_dialogNodeAll:getContentSize()
		self.ui.m_dialogBgAll:setContentSize(cc.size(bgSize.width, bgSize.height + extra))
		self.ui.m_dialogNodeAll:setContentSize(cc.size(dialogSize.width, dialogSize.height + extra))
	end

	--下一级属性
	if self.nextData then
		local dialog = self.nextData.dialog
		local t = splitString(dialog, ";")
		if #t > 0 then
			local dialogDesc = "\n" .. getLang(t[1], t[2], t[3], t[4], t[5], t[6])
			self:addDialog(self.ui.m_dialogNodeNext, dialogDesc)
		end
	end

	--总属性
	local dialogDesc = "\n"
	for dialog, value in ipairs4ScatteredT(self.allPorp) do
		dialogDesc = dialogDesc .. getLang(dialog, value[1], value[2], value[3], value[4], value[5])
		dialogDesc = dialogDesc .. "\n\n"
	end
	
	if self.clv < 1 then dialogDesc = "\n\n" .. getLang("2000446") end
	self:addDialog(self.ui.m_dialogNodeAll, dialogDesc)

	registerTouchHandler(self)
	self:setTouchEnabled(true)
	
	if CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_v2") then
		self:initViewV2()
	end
end

function MonthCardAllPropertyView:addDialog(dialogNode, dialogDesc)
	local scrollView = cc.ScrollView:create()
	local viewSize = dialogNode:getContentSize()
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(cc.p(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(1)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)

	dialogNode:addChild(scrollView)

	local msgLabel = cc.Label:createWithSystemFont(dialogDesc, "Helvetica", 18, cc.size(viewSize.width, 0)) 
	msgLabel:setColor(cc.c3b(184, 172, 132))
	msgLabel:setAnchorPoint(cc.p(0, 0))
	msgLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	msgLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
	scrollView:addChild(msgLabel)
	local msgHeight = msgLabel:getContentSize().height
	if msgHeight <= viewSize.height then scrollView:setTouchEnabled(false) end
	scrollView:setContentSize(CCSize(viewSize.width, msgHeight))
	scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
end

function MonthCardAllPropertyView:initViewV2()
	self.ui.m_descLabel:setString(getLang("572003")) --572003=购买月卡，积攒月卡能量可提高特权等级
	self.ui.m_propLabel:setString(getLang("572004")) --572004=特权加成
    if self.pType == 1 then
        self.ui.m_titleLabel1:setString(getLang("350116"))     --350116=特权等级     
        self.ui.m_titleLabel2:setString(getLang("350117"))     --350117=属性加成     
    else
        self.ui.m_titleLabel1:setString(getLang("350116"))     --350116=特权等级 
        self.ui.m_titleLabel2:setString(getLang("350120"))     --350120=额外领取
    end

	self.sourceData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("monthlypack_level")
    for k, v in ipairs4ScatteredT(xmlData) do
        if atoi(v.type) == self.pType then
            v.curLv = self.clv
            table.insert(self.sourceData, v)
        end
    end

    self.ui:setTableViewDataSource("m_listTableView", self.sourceData)
end

function MonthCardAllPropertyView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function MonthCardAllPropertyView:onTouchMoved(x, y)
    self.touchedInView = false
end

function MonthCardAllPropertyView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:call("closeSelf")
    end
end

function MonthCardAllPropertyView:onClickHelp()
	local view = Drequire("game.WelfareIntegrate.monthCard.MonthCardPropertyView"):create(self.pType, self.clv)
	PopupViewController:addPopupView(view)
	self:call("closeSelf")
end

function MonthCardAllPropertyView:onClickConfirm()
	self:call("closeSelf")
end

return MonthCardAllPropertyView