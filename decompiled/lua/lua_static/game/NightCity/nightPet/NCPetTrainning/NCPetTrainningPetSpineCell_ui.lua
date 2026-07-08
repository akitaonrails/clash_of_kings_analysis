----------------------------
-- Author: Elex
-- Date: 2021-07-23 Friday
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
local NCPetTranningPetSpineCell_ui = class("NCPetTranningPetSpineCell_ui")

--#ui propertys


--#function
function NCPetTranningPetSpineCell_ui:create(owner, viewType, paramTable)
	local ret = NCPetTranningPetSpineCell_ui.new()
	CustomUtility:LoadUi("NCPetTranningPetSpineCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetTranningPetSpineCell_ui:initLang()
end

function NCPetTranningPetSpineCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetTranningPetSpineCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NCPetTranningPetSpineCell_ui

