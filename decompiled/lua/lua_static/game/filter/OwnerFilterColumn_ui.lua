----------------------------
-- Author: Elex
-- Date: 2024-08-08 Thursday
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
local OwnerFilterColumn_ui = class("OwnerFilterColumn_ui")

--#ui propertys


--#function
function OwnerFilterColumn_ui:create(owner, viewType, paramTable)
	local ret = OwnerFilterColumn_ui.new()
	CustomUtility:LoadUi("OwnerFilterColumn.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OwnerFilterColumn_ui:initLang()
	MarqueeSmoker:setText(self.m_pMarquee, "52034871")
end

function OwnerFilterColumn_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OwnerFilterColumn_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OwnerFilterColumn_ui

