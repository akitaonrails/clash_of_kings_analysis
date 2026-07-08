----------------------------
-- Author: Elex
-- Date: 2024-08-21 Wednesday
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
local EquipmentGemRefineNewCell_ui = class("EquipmentGemRefineNewCell_ui")

--#ui propertys


--#function
function EquipmentGemRefineNewCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineNewCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentGemRefineNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineNewCell_ui:initLang()
end

function EquipmentGemRefineNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineNewCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

return EquipmentGemRefineNewCell_ui

