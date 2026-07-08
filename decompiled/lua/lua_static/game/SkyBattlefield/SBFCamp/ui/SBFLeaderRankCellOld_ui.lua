----------------------------
-- Author: Elex
-- Date: 2024-02-29 Thursday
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
local SBFLeaderRankCellOld_ui = class("SBFLeaderRankCellOld_ui")

--#ui propertys


--#function
function SBFLeaderRankCellOld_ui:create(owner, viewType, paramTable)
	local ret = SBFLeaderRankCellOld_ui.new()
	CustomUtility:LoadUi("SBFCampRankItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFLeaderRankCellOld_ui:initLang()
end

function SBFLeaderRankCellOld_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFLeaderRankCellOld_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFLeaderRankCellOld_ui

