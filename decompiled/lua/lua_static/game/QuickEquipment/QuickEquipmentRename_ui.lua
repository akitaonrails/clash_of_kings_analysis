----------------------------
-- Author: Elex
-- Date: 2018-06-11 Monday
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
local QuickEquipmentRename_ui = class("QuickEquipmentRename_ui")

--#ui propertys


--#function
function QuickEquipmentRename_ui:create(owner, viewType)
	local ret = QuickEquipmentRename_ui.new()
	CustomUtility:LoadUi("QuickEquipmentRename.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentRename_ui:initLang()
end

function QuickEquipmentRename_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentRename_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentRename_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return QuickEquipmentRename_ui

