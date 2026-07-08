----------------------------
-- Author: Elex
-- Date: 2020-12-03 Thursday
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
local FestivalActHappyHitBallCell_ui = class("FestivalActHappyHitBallCell_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallCell_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHappyHitBallCell_ui:initLang()
end

function FestivalActHappyHitBallCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActHappyHitBallCell_ui

