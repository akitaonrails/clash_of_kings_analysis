----------------------------
-- Author: Elex
-- Date: 2019-01-02 Wednesday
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
local EquipSolderPopupCell_ui = class("EquipSolderPopupCell_ui")

--#ui propertys


--#function
function EquipSolderPopupCell_ui:create(owner, viewType, paramTable)
	local ret = EquipSolderPopupCell_ui.new()
	CustomUtility:LoadUi("EquipSolderPopupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipSolderPopupCell_ui:initLang()
end

function EquipSolderPopupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipSolderPopupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipSolderPopupCell_ui

