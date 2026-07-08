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
local SBFBattleCurRankCell_ui = class("SBFBattleCurRankCell_ui")

--#ui propertys


--#function
function SBFBattleCurRankCell_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleCurRankCell_ui.new()
	CustomUtility:LoadUi("SBFBattleCurRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleCurRankCell_ui:initLang()
end

function SBFBattleCurRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleCurRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleCurRankCell_ui:onPointClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPointClick", pSender, event)
end

function SBFBattleCurRankCell_ui:onAwardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAwardClick", pSender, event)
end

return SBFBattleCurRankCell_ui

