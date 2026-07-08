----------------------------
-- Author: Elex
-- Date: 2024-06-06 Thursday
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
local SBFMDetailView_ui = class("SBFMDetailView_ui")

--#ui propertys


--#function
function SBFMDetailView_ui:create(owner, viewType, paramTable)
	local ret = SBFMDetailView_ui.new()
	CustomUtility:LoadUi("SBFMDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFMDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "41576037")
end

function SBFMDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFMDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFMDetailView_ui

