----------------------------
-- Author: Elex
-- Date: 2020-12-28 Monday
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
local RoleMilitaryInfoCell_ui = class("RoleMilitaryInfoCell_ui")

--#ui propertys


--#function
function RoleMilitaryInfoCell_ui:create(owner, viewType, paramTable)
	local ret = RoleMilitaryInfoCell_ui.new()
	CustomUtility:LoadUi("RoleMilitaryInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleMilitaryInfoCell_ui:initLang()
end

function RoleMilitaryInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleMilitaryInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoleMilitaryInfoCell_ui

