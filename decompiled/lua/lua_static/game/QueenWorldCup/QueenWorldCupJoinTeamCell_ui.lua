----------------------------
-- Author: Elex
-- Date: 2019-09-26 Thursday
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
local QueenWorldCupJoinTeamCell_ui = class("QueenWorldCupJoinTeamCell_ui")

--#ui propertys


--#function
function QueenWorldCupJoinTeamCell_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupJoinTeamCell_ui.new()
	CustomUtility:LoadUi("QueenWorldCupJoinTeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupJoinTeamCell_ui:initLang()
end

function QueenWorldCupJoinTeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupJoinTeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupJoinTeamCell_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function QueenWorldCupJoinTeamCell_ui:onClickRecall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecall", pSender, event)
end

return QueenWorldCupJoinTeamCell_ui

