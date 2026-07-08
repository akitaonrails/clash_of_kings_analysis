----------------------------
-- Author: Elex
-- Date: 2021-08-24 Tuesday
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
local NCPetConTractUseCell_ui = class("NCPetConTractUseCell_ui")

--#ui propertys


--#function
function NCPetConTractUseCell_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractUseCell_ui.new()
	CustomUtility:LoadUi("NCPetConTractUseCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetConTractUseCell_ui:initLang()
end

function NCPetConTractUseCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractUseCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NCPetConTractUseCell_ui

