----------------------------
-- Author: Elex
-- Date: 2022-06-06 Monday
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
local EquipRetrofitAttributeCell_ui = class("EquipRetrofitAttributeCell_ui")

--#ui propertys


--#function
function EquipRetrofitAttributeCell_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitAttributeCell_ui.new()
	CustomUtility:LoadUi("EquipRetrofitAttributeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitAttributeCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnChangeNew, "164823")
end

function EquipRetrofitAttributeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitAttributeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitAttributeCell_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

function EquipRetrofitAttributeCell_ui:onClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChange", pSender, event)
end

return EquipRetrofitAttributeCell_ui

