----------------------------
-- Author: Elex
-- Date: 2020-08-17 Monday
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
local AngelArmyUnlockView_ui = class("AngelArmyUnlockView_ui")

--#ui propertys


--#function
function AngelArmyUnlockView_ui:create(owner, viewType, paramTable)
	local ret = AngelArmyUnlockView_ui.new()
	CustomUtility:LoadUi("AngelArmyUnlockView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AngelArmyUnlockView_ui:initLang()
	ButtonSmoker:setText(self.m_btn, "102113")
end

function AngelArmyUnlockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AngelArmyUnlockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AngelArmyUnlockView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AngelArmyUnlockView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.army.angel.AngelArmyUnlockCell", 1, 3, "AngelArmyUnlockCell")
end

function AngelArmyUnlockView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AngelArmyUnlockView_ui

