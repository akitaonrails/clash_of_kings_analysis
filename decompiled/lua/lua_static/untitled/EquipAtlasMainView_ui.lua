----------------------------
-- Author: Elex
-- Date: 2022-12-26 Monday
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
local EquipAtlasMainView_ui = class("EquipAtlasMainView_ui")

--#ui propertys


--#function
function EquipAtlasMainView_ui:create(owner, viewType, paramTable)
	local ret = EquipAtlasMainView_ui.new()
	CustomUtility:LoadUi("EquipInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipAtlasMainView_ui:initLang()
end

function EquipAtlasMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipAtlasMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipAtlasMainView_ui

