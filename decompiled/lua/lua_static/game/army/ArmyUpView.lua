--[[
	士兵进阶界面
	2018.5.28	Awen
]]

local ArmyUpController = require("game.army.ArmyController")

local ArmyUpView = class("ArmyUpView", function()
    return PopupBaseView:create()
end)
ArmyUpView.__index = ArmyUpView

local FUN_BUILD_BARRACK1 = 423000	--兵营
local FUN_BUILD_BARRACK2 = 424000	--马厩
local FUN_BUILD_BARRACK3 = 425000	--靶场
local FUN_BUILD_BARRACK4 = 426000	--战车
------------------------------------------ ArmyUpView：主界面 Start --------------------------------------------
function ArmyUpView.create( buildType )
	local view = ArmyUpView.new()
	Drequire("game.army.ArmyUpView_ui"):create(view, 0)

	if view:initView(buildType) == false then
		return nil
	end
  	return view
end

function ArmyUpView:initView(buildType)
	if FunOpenController:isUnlock("fun_armyUp", true) == false then
		return false
	end

	-- 标题
	self.ui.m_titleTxt:setString(getLang("101547"))	--101547=兵种进阶

	CCLoadSprite:call("doResourceByCommonIndex", 3, true)
	CCLoadSprite:call("doResourceByCommonIndex", 200, true)
	CCLoadSprite:call("doResourceByCommonIndex", 202, true)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tButton1, self:getTabTitle(0))	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tButton2, self:getTabTitle(1))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tButton3, self:getTabTitle(2))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tButton4, self:getTabTitle(3))	

	self.t_buildType = {FUN_BUILD_BARRACK1, FUN_BUILD_BARRACK2, FUN_BUILD_BARRACK3, FUN_BUILD_BARRACK4}

	if buildType==FUN_BUILD_BARRACK1 then
		self.v_tabIndex = 0
	elseif buildType==FUN_BUILD_BARRACK2 then
		self.v_tabIndex = 1
	elseif buildType==FUN_BUILD_BARRACK3 then
		self.v_tabIndex = 2
	elseif buildType==FUN_BUILD_BARRACK4 then
		self.v_tabIndex = 3
	end

	ArmyController:reqOpenUiData()
	return true
end

function ArmyUpView:getTabTitle( tabIndex )
	if tabIndex==0 then
		return getLang("151440")	--151440=步兵
	elseif tabIndex==1 then
		return getLang("151441")	--151441=骑兵
	elseif tabIndex==2 then
		return getLang("151442")	--151442=弓兵
	elseif tabIndex==3 then
		return getLang("151443")	--151443=车兵
	end
end

function ArmyUpView:refresh(  )
	Dprint('ArmyUpView:refresh')
	-- 设置按钮
	self.ui.m_tButton1:setEnabled(self.v_tabIndex~=0)
	self.ui.m_tButton2:setEnabled(self.v_tabIndex~=1)
	self.ui.m_tButton3:setEnabled(self.v_tabIndex~=2)
	self.ui.m_tButton4:setEnabled(self.v_tabIndex~=3)

	local _data = {{parent=self}}
	-- dump(_data, 'ArmyUpView:refresh _data')
	self.ui:setTableViewDataSource('m_tableView', _data)
	CCSafeNotificationCenter:call("postNotification", "ArmyUpCell.removeEft")
end

function ArmyUpView:onTButtonClick1(  )
	-- Dprint('ArmyUpView:onTButtonClick1',self.v_tabIndex)
	if self.v_isAnim then
		return
	end
	if self.v_tabIndex~=0 then
		self.v_tabIndex = 0
		self:refresh()
	end
end

function ArmyUpView:onTButtonClick2(  )
	-- Dprint('ArmyUpView:onTButtonClick2',self.v_tabIndex)
	if self.v_isAnim then
		return
	end
	if self.v_tabIndex~=1 then
		self.v_tabIndex = 1
		self:refresh()
	end
end

function ArmyUpView:onTButtonClick3(  )
	-- Dprint('ArmyUpView:onTButtonClick3',self.v_tabIndex)
	if self.v_isAnim then
		return
	end
	if self.v_tabIndex~=2 then
		self.v_tabIndex = 2
		self:refresh()
	end
end
	
function ArmyUpView:onTButtonClick4(  )
	-- Dprint('ArmyUpView:onTButtonClick4',self.v_tabIndex)
	if self.v_isAnim then
		return
	end
	if self.v_tabIndex~=3 then
		self.v_tabIndex = 3
		self:refresh()
	end
end

function ArmyUpView:setIsAnim( data )
	local _data = tolua.cast(data,"CCInteger"):getValue()
	self.v_isAnim = _data>0
	-- Dprint('ArmyUpView:setIsAnim',_data,self.v_isAnim)
end

-- 打开帮助
function ArmyUpView:onHelpBtnClick(  )
	-- 兵种进阶的help_link=45294
	FaqHelper:call("showSingleFAQ", "45294")
end

function ArmyUpView:onEnter(  )
	UIComponent:call("getInstance"):call("showPopupView", 1)
	self:call("setModelLayerPosition", self.ui.m_topLayer:getPosition())
	
	self:refresh()

	registerScriptObserver(self, self.setIsAnim, "ArmyUpView.setIsAnim")
end

function ArmyUpView:onExit(  )
    unregisterScriptObserver(self, "ArmyUpView.setIsAnim")
end



return ArmyUpView
