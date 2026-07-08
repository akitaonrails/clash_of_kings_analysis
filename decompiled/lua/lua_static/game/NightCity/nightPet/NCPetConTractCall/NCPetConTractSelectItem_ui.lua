----------------------------
-- Author: Elex
-- Date: 2021-12-16 Thursday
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
local NCPetConTractSelectItem_ui = class("NCPetConTractSelectItem_ui")

--#ui propertys


--#function
function NCPetConTractSelectItem_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractSelectItem_ui.new()
	CustomUtility:LoadUi("NCPetConTractSelectItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetConTractSelectItem_ui:initLang()
end

function NCPetConTractSelectItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractSelectItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NCPetConTractSelectItem_ui

