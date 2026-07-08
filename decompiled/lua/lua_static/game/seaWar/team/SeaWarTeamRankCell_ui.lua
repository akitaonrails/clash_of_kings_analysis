----------------------------
-- Author: Elex
-- Date: 2022-07-29 Friday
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
local SeaWarTeamRankCell_ui = class("SeaWarTeamRankCell_ui")

--#ui propertys


--#function
function SeaWarTeamRankCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarTeamRankCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarTeamRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarTeamRankCell_ui:initLang()
end

function SeaWarTeamRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarTeamRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarTeamRankCell_ui

