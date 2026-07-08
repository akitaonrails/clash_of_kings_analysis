----------------------------
-- Author: Elex
-- Date: 2020-12-04 Friday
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
local FestivalActHappyHitBallEndCell_ui = class("FestivalActHappyHitBallEndCell_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallEndCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallEndCell_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallEndCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHappyHitBallEndCell_ui:initLang()
end

function FestivalActHappyHitBallEndCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallEndCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActHappyHitBallEndCell_ui

