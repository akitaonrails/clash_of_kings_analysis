----------------------------
-- Author: Elex
-- Date: 2020-05-29 Friday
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
local CiviMiracleDefenceChapterCell_ui = class("CiviMiracleDefenceChapterCell_ui")

--#ui propertys


--#function
function CiviMiracleDefenceChapterCell_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceChapterCell_ui.new()
	CustomUtility:DoRes(503, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("CiviMiracleDefenceChapterCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceChapterCell_ui:initLang()
end

function CiviMiracleDefenceChapterCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceChapterCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleDefenceChapterCell_ui

