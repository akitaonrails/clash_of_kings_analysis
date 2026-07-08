----------------------------
-- Author: Elex
-- Date: 2024-02-19 Monday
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
local RamadanMakePilafSuccessTip_ui = class("RamadanMakePilafSuccessTip_ui")

--#ui propertys


--#function
function RamadanMakePilafSuccessTip_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafSuccessTip_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanMakePilafSuccessTip.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafSuccessTip_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "169846")
	ButtonSmoker:setText(self.m_getBtn, "110031")
	ButtonSmoker:setText(self.m_shareBtn, "180189")
end

function RamadanMakePilafSuccessTip_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafSuccessTip_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafSuccessTip_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

function RamadanMakePilafSuccessTip_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RamadanMakePilafSuccessTip_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

return RamadanMakePilafSuccessTip_ui

