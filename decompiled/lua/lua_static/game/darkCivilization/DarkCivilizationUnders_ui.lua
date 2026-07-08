----------------------------
-- Author: Elex
-- Date: 2020-01-14 Tuesday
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
local DarkCivilizationUnders_ui = class("DarkCivilizationUnders_ui")

--#ui propertys


--#function
function DarkCivilizationUnders_ui:create(owner, viewType, paramTable)
	local ret = DarkCivilizationUnders_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DarkCivilizationUnders.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DarkCivilizationUnders_ui:initLang()
	LabelSmoker:setText(self.m_lblVieDesc, "9711739")
end

function DarkCivilizationUnders_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivilizationUnders_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DarkCivilizationUnders_ui

