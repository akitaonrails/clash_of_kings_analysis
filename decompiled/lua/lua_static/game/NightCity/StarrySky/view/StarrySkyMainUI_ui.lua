----------------------------
-- Author: Elex
-- Date: 2026-01-22 Thursday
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
local StarrySkyMainUI_ui = class("StarrySkyMainUI_ui")

--#ui propertys


--#function
function StarrySkyMainUI_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyMainUI_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NightCityStarrySkyMain.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyMainUI_ui:initLang()
	LabelSmoker:setText(self.m_attDesLabel, "52247561")
	ButtonSmoker:setText(self.m_instantBtn, "52247517")
end

function StarrySkyMainUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyMainUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StarrySkyMainUI_ui:onReturnButtonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClicked", pSender, event)
end

function StarrySkyMainUI_ui:onHelpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClicked", pSender, event)
end

function StarrySkyMainUI_ui:onAddItemClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddItemClicked", pSender, event)
end

function StarrySkyMainUI_ui:onAdvanceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAdvanceClicked", pSender, event)
end

function StarrySkyMainUI_ui:onAdvanceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAdvanceClicked", pSender, event)
end

function StarrySkyMainUI_ui:onClickInstant(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInstant", pSender, event)
end

return StarrySkyMainUI_ui

