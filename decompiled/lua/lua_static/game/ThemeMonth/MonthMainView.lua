local MonthMainView = class("MonthMainView", function()
    return PopupBaseView:create()
end)

function MonthMainView:ctor()
end
   

function MonthMainView:create()
    local view = MonthMainView.new()
    Drequire("game.ThemeMonth.MonthMainView_ui"):create(view, 0)
    if view:initView() then return view end
end
function MonthMainView:onEnter()

   	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.m_rootNode:setScale(0.8)
	end
end

function MonthMainView:closeSelf(  )
	ThemeMonthControllerInst:resetUIFlags()
	PopupViewController:call("removePopupView", self)
end

function MonthMainView:onExit()
  
end

function MonthMainView:initView()

	--data
	local monthInfo = ThemeMonthControllerInst:getMonthActConfig()
	self.ui.m_titleTxt:setString(getLang(monthInfo.theme_name))
	self.ui.m_descTxt:setString(getLang(monthInfo.theme_des))
	local icon = monthInfo.theme_icon

	local actsInOneTheme = ThemeMonthControllerInst:getActsInOneTheme()
    
    self.ui.m_monTxt:setString(getLang("2000800",monthInfo.month))
	self.ui:setTableViewDataSource("m_tableView", actsInOneTheme)

	local titleStr = monthInfo.theme_show or ""
	local bannerStr = monthInfo.theme_banner or ""
	self:setViewBG(titleStr,bannerStr)	

	registerTouchHandler(self)
	self:setTouchEnabled(true)

    return true
end

function MonthMainView:onTouchBegan(x, y)
	self.touchType = 0
	if not touchInside(self.ui.m_bg, x, y) then
		dump("MonthMainView onTouchBegan")

		self.touchType = 1
		return true
	end
	return false
end

function MonthMainView:onTouchMoved(x, y)

end

function MonthMainView:onTouchEnded(x, y)
	dump("MonthMainView onTouchEnded ~~~~~~~~")
	if self.touchType == 1 and not touchInside(self.ui.m_bg, x, y) then
		-- PopupViewController:call("removePopupView", self)
		self:closeSelf()
	end
end

function MonthMainView:setViewBG(titleStr,bannerStr)
	if titleStr ~= "" then
		local titleInfo = string.splitNSep(titleStr,";")
		local sf = CCLoadSprite:call("getSF",titleInfo[1]..".png")
		if sf then
			self.ui.m_titleSpr:setSpriteFrame(sf)
			self.ui.m_titleSpr:setPosition(ccp(tonumber(titleInfo[2]) or 270, tonumber(titleInfo[3]) or 70))
			self.ui.m_titleSpr2:setVisible(false)
		end
	end

	if bannerStr ~= "" then
		local sf = CCLoadSprite:call("getSF",bannerStr..".png")
		if sf then
			self.ui.m_bannerSpr:setSpriteFrame(sf)
		end
	end
end

return MonthMainView