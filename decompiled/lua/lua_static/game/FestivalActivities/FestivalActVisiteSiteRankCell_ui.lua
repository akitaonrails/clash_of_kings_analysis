----------------------------
-- Author: Elex
-- Date: 2020-03-13 Friday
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
local FestivalActVisiteSiteRankCell_ui = class("FestivalActVisiteSiteRankCell_ui")

--#ui propertys


--#function
function FestivalActVisiteSiteRankCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActVisiteSiteRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FestivalActVisiteSiteRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActVisiteSiteRankCell_ui:initLang()
end

function FestivalActVisiteSiteRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActVisiteSiteRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActVisiteSiteRankCell_ui

