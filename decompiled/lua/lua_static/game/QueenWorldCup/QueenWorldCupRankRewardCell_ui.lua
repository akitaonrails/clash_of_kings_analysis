----------------------------
-- Author: Elex
-- Date: 2019-10-15 Tuesday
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
local QueenWorldCupRankRewardCell_ui = class("QueenWorldCupRankRewardCell_ui")

--#ui propertys


--#function
function QueenWorldCupRankRewardCell_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupRankRewardCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("QueenWorldCupRankRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupRankRewardCell_ui:initLang()
end

function QueenWorldCupRankRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupRankRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QueenWorldCupRankRewardCell_ui

