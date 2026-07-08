----------------------------
-- Author: Elex
-- Date: 2022-02-08 Tuesday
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
local RoleMilitaryCapabilityView_ui = class("RoleMilitaryCapabilityView_ui")

--#ui propertys


--#function
function RoleMilitaryCapabilityView_ui:create(owner, viewType, paramTable)
	local ret = RoleMilitaryCapabilityView_ui.new()
	CustomUtility:LoadUi("RoleMilitaryCapabilityView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RoleMilitaryCapabilityView_ui:initLang()
end

function RoleMilitaryCapabilityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleMilitaryCapabilityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleMilitaryCapabilityView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView23", "game.role.RoleMilitaryCapabilityCell", 1, 5, "RoleMilitaryCapabilityCell")
end

function RoleMilitaryCapabilityView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoleMilitaryCapabilityView_ui

