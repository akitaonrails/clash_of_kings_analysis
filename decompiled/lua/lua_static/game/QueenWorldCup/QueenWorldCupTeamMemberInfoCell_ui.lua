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
local QueenWorldCupTeamMemberInfoCell_ui = class("QueenWorldCupTeamMemberInfoCell_ui")

--#ui propertys


--#function
function QueenWorldCupTeamMemberInfoCell_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupTeamMemberInfoCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QueenWorldCupTeamMemberInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupTeamMemberInfoCell_ui:initLang()
end

function QueenWorldCupTeamMemberInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupTeamMemberInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupTeamMemberInfoCell_ui:onClickRemove(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRemove", pSender, event)
end

return QueenWorldCupTeamMemberInfoCell_ui

