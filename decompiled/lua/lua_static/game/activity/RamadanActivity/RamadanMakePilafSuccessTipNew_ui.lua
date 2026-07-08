----------------------------
-- Author: Elex
-- Date: 2025-10-21 Tuesday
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
local RamadanMakePilafSuccessTipNew_ui = class("RamadanMakePilafSuccessTipNew_ui")

--#ui propertys


--#function
function RamadanMakePilafSuccessTipNew_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafSuccessTipNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanMakePilafSuccessTipNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafSuccessTipNew_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "169846")
	ButtonSmoker:setText(self.m_getBtn, "110031")
end

function RamadanMakePilafSuccessTipNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafSuccessTipNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafSuccessTipNew_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

function RamadanMakePilafSuccessTipNew_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RamadanMakePilafSuccessTipNew_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

return RamadanMakePilafSuccessTipNew_ui

