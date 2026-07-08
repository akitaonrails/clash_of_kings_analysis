local DragonWarCellConfirmView = class("DragonWarCellConfirmView",
	function()
		return PopupBaseView:create()
	end
)

function DragonWarCellConfirmView:create(str, time, callback)
	local view = DragonWarCellConfirmView.new()
	Drequire("game.dragonBattle.S11.DragonWarCellConfirmView_ui"):create(view, 1)
	if view:initView(str, time, callback) then
		return view
	end
end

function DragonWarCellConfirmView:initView(str, array, callback)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end
    self.m_callback = callback
    self.ui.m_lblTitle2:setString(str)
	if #array == 1 then
		self.ui.m_time2:setString(array[1])
	elseif #array == 2 then
		for i,v in ipairs(array) do
			self.ui["m_time" .. i]:setString(v)
			self.ui["m_time" .. i]:setPositionY(self.ui["m_time" .. i]:getPositionY() -15)
		end
	else
		for i,v in ipairs(array) do
			self.ui["m_time" .. i]:setString(v)
		end
	end
    return true
end

function DragonWarCellConfirmView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonWarCellConfirmView:onConfirmClick()
    self.m_callback()
	self:call("closeSelf")
end

return DragonWarCellConfirmView