----------------------------
-- Author: Elex
-- Date: 2024-11-15 Friday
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
local EquipRetrofitDialog_ui = class("EquipRetrofitDialog_ui")

--#ui propertys


--#function
function EquipRetrofitDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitDialog_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipRetrofitDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitDialog_ui:initLang()
	ButtonSmoker:setText(self.m_noBtn, "111906")
	ButtonSmoker:setText(self.m_okBtn, "105260")
end

function EquipRetrofitDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitDialog_ui:onNOClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNOClick", pSender, event)
end

function EquipRetrofitDialog_ui:onOKClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKClick", pSender, event)
end

return EquipRetrofitDialog_ui

