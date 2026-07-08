--[[
	一键切换错误界面
	2018.6.14	Awen
]]


local QuickEquipmentErrorView = class("QuickEquipmentErrorView",
	function()
		return PopupBaseView:create()
	end
)
QuickEquipmentErrorView.__index = QuickEquipmentErrorView

function QuickEquipmentErrorView:create(type, data)
	local view = QuickEquipmentErrorView.new()
	Drequire("game.QuickEquipment.QuickEquipmentErrorView_ui"):create(view, 0)
	view:initView(type, data)
	return view
end

function QuickEquipmentErrorView:initView(type, data)
	dump(data, 'QuickEquipmentErrorView:initView '..type)
	if type=='equip' then
		-- 主标题
		self.ui.m_titleLabel:setString(getLang('173113'))	-- 173113=部分更换失败
		
		-- 标题
		self.ui.m_label1:setString(getLang('173114'))		-- 173114=部件
		self.ui.m_label2:setString(getLang('173115'))		-- 173115=原因
	elseif type=='talent' then
		-- 主标题
		self.ui.m_titleLabel:setString(getLang('173124'))	-- 173124=部分天赋失败
		
		-- 标题
		self.ui.m_label1:setString(getLang('173125'))		-- 173125=使用者
		self.ui.m_label2:setString(getLang('173115'))		-- 173115=原因
	end
	-- 按钮
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("101274"))	--101274=确定

	-- test data
	-- data = {
	-- 	{generalid=SettingListPlayerId,equipId='00a47f29ac77415b8ee841ac842c3163',errorType='1'},
	-- 	{generalid='53500',equipId='2468fcb95588462e8295bd01e367d6ad',errorType='2'},
	-- 	{generalid='53500',equipId='4300001',errorType='2'},
	-- }
	-- data = {
	-- 	{generalid=SettingListPlayerId,errorType='201'},
	-- 	{generalid='53500',errorType='202'}
	-- }
	self.ui:setTableViewDataSource('m_tableView', data)
end

function QuickEquipmentErrorView:onClickOK(  )
	PopupViewController:call("removePopupView", self)
end

return QuickEquipmentErrorView