----------------------------
-- Author: Elex
-- Date: 2020-07-04 Saturday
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
local FestivalActFireworkRankCell_ui = class("FestivalActFireworkRankCell_ui")

--#ui propertys


--#function
function FestivalActFireworkRankCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActFireworkRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("FestivalActFireworkRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActFireworkRankCell_ui:initLang()
end

function FestivalActFireworkRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActFireworkRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActFireworkRankCell_ui

