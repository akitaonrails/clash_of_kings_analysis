----------------------------
-- Author: Elex
-- Date: 2024-04-08 Monday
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
local FestivalActHappyHitBallCellNew_ui = class("FestivalActHappyHitBallCellNew_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallCellNew_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallCellNew_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHappyHitBallCellNew_ui:initLang()
end

function FestivalActHappyHitBallCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActHappyHitBallCellNew_ui

