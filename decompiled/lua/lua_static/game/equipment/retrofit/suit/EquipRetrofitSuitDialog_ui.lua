----------------------------
-- Author: Elex
-- Date: 2022-06-01 Wednesday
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
local EquipRetrofitSuitDialog_ui = class("EquipRetrofitSuitDialog_ui")

--#ui propertys


--#function
function EquipRetrofitSuitDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitSuitDialog_ui.new()
	CustomUtility:LoadUi("EquipRetrofitSuitDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitSuitDialog_ui:initLang()
end

function EquipRetrofitSuitDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitSuitDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitSuitDialog_ui:onChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeClick", pSender, event)
end

return EquipRetrofitSuitDialog_ui

