----------------------------
-- Author: Elex
-- Date: 2024-05-21 Tuesday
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
local SBFMDartsDetailView_ui = class("SBFMDartsDetailView_ui")

--#ui propertys


--#function
function SBFMDartsDetailView_ui:create(owner, viewType, paramTable)
	local ret = SBFMDartsDetailView_ui.new()
	CustomUtility:LoadUi("SBFMDartsDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFMDartsDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "41576037")
end

function SBFMDartsDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFMDartsDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFMDartsDetailView_ui

