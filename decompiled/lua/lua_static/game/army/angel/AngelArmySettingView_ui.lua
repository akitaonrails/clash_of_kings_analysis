----------------------------
-- Author: Elex
-- Date: 2020-08-31 Monday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local AngelArmySettingView_ui = class("AngelArmySettingView_ui")

--#ui propertys


--#function
function AngelArmySettingView_ui:create(owner, viewType, paramTable)
	local ret = AngelArmySettingView_ui.new()
	CustomUtility:LoadUi("AngelArmySettingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AngelArmySettingView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9712466")
	LabelSmoker:setText(self.m_labelDesc, "9712463")
end

function AngelArmySettingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AngelArmySettingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AngelArmySettingView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AngelArmySettingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.army.angel.AngelArmySettingCell", 0, 4, "AngelArmySettingCell")
end

function AngelArmySettingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AngelArmySettingView_ui

