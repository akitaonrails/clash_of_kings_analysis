----------------------------
-- Author: Elex
-- Date: 2022-02-11 Friday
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
local EquipRetrofitSuitPreview_ui = class("EquipRetrofitSuitPreview_ui")

--#ui propertys


--#function
function EquipRetrofitSuitPreview_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitSuitPreview_ui.new()
	CustomUtility:LoadUi("EquipRetrofitSuitPreview.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitSuitPreview_ui:initLang()
end

function EquipRetrofitSuitPreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitSuitPreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitSuitPreview_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return EquipRetrofitSuitPreview_ui

