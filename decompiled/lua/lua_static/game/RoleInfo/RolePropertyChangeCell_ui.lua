----------------------------
-- Author: Elex
-- Date: 2019-12-18 Wednesday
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
local RolePropertyChangeCell_ui = class("RolePropertyChangeCell_ui")

--#ui propertys


--#function
function RolePropertyChangeCell_ui:create(owner, viewType, paramTable)
	local ret = RolePropertyChangeCell_ui.new()
	CustomUtility:LoadUi("RolePropertyChangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RolePropertyChangeCell_ui:initLang()
end

function RolePropertyChangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RolePropertyChangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RolePropertyChangeCell_ui

