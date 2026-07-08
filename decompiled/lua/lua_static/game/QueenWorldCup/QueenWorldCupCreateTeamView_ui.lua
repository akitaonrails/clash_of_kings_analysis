----------------------------
-- Author: Elex
-- Date: 2019-09-20 Friday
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
local QueenWorldCupCreateTeamView_ui = class("QueenWorldCupCreateTeamView_ui")

--#ui propertys


--#function
function QueenWorldCupCreateTeamView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupCreateTeamView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupCreateTeamView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupCreateTeamView_ui:initLang()
	ButtonSmoker:setText(self.m_btnCreate, "confirm")
end

function QueenWorldCupCreateTeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupCreateTeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupCreateTeamView_ui:onClickCreate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCreate", pSender, event)
end

function QueenWorldCupCreateTeamView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return QueenWorldCupCreateTeamView_ui

