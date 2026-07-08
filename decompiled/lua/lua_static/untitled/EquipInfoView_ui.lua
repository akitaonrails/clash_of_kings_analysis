----------------------------
-- Author: Elex
-- Date: 2022-12-28 Wednesday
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
local EquipInfoView_ui = class("EquipInfoView_ui")

--#ui propertys


--#function
function EquipInfoView_ui:create(owner, viewType, paramTable)
	local ret = EquipInfoView_ui.new()
	CustomUtility:LoadUi("EquipInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipInfoView_ui:initLang()
end

function EquipInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipInfoView_ui:onClickAccess(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAccess", pSender, event)
end

return EquipInfoView_ui

