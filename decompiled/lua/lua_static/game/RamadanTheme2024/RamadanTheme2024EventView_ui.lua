----------------------------
-- Author: Elex
-- Date: 2025-03-17 Monday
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
local RamadanTheme2024EventView_ui = class("RamadanTheme2024EventView_ui")

--#ui propertys


--#function
function RamadanTheme2024EventView_ui:create(owner, viewType, paramTable)
	local ret = RamadanTheme2024EventView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanThemeSkyEventView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanTheme2024EventView_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "164838")
end

function RamadanTheme2024EventView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanTheme2024EventView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanTheme2024EventView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RamadanTheme2024EventView_ui:onClickSpecBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpecBtn", pSender, event)
end

function RamadanTheme2024EventView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return RamadanTheme2024EventView_ui

