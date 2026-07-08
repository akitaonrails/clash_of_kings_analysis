----------------------------
-- Author: Elex
-- Date: 2019-07-09 Tuesday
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
local RacingOpponentCell_ui = class("RacingOpponentCell_ui")

--#ui propertys


--#function
function RacingOpponentCell_ui:create(owner, viewType, paramTable)
	local ret = RacingOpponentCell_ui.new()
	CustomUtility:LoadUi("RacingOpponentCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RacingOpponentCell_ui:initLang()
end

function RacingOpponentCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingOpponentCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingOpponentCell_ui:onChallengeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChallengeClick", pSender, event)
end

return RacingOpponentCell_ui

