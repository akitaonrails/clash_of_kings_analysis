----------------------------
-- Author: Elex
-- Date: 2026-03-24 Tuesday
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
local SBFMTroopInfoView_ui = class("SBFMTroopInfoView_ui")

--#ui propertys


--#function
function SBFMTroopInfoView_ui:create(owner, viewType, paramTable)
	local ret = SBFMTroopInfoView_ui.new()
	CustomUtility:LoadUi("SBFMTroopInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFMTroopInfoView_ui:initLang()
end

function SBFMTroopInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFMTroopInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFMTroopInfoView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return SBFMTroopInfoView_ui

