----------------------------
-- Author: Elex
-- Date: 2023-10-25 Wednesday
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
local DragonBattleTeamCell_ui = class("DragonBattleTeamCell_ui")

--#ui propertys


--#function
function DragonBattleTeamCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleTeamCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleTeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleTeamCell_ui:initLang()
	LabelSmoker:setText(self.m_tipTxtLink, "52525382")
end

function DragonBattleTeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleTeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleTeamCell_ui:onClickTeam(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTeam", pSender, event)
end

return DragonBattleTeamCell_ui

