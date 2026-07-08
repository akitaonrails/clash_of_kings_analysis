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
local QueenWorldCupTeamDetailCell_ui = class("QueenWorldCupTeamDetailCell_ui")

--#ui propertys


--#function
function QueenWorldCupTeamDetailCell_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupTeamDetailCell_ui.new()
	CustomUtility:LoadUi("QueenWorldCupTeamDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupTeamDetailCell_ui:initLang()
end

function QueenWorldCupTeamDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupTeamDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupTeamDetailCell_ui:onClickRemove(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRemove", pSender, event)
end

function QueenWorldCupTeamDetailCell_ui:onClickTransfer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTransfer", pSender, event)
end

function QueenWorldCupTeamDetailCell_ui:onClickAgree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAgree", pSender, event)
end

return QueenWorldCupTeamDetailCell_ui

