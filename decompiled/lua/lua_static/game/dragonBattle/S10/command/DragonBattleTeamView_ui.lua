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
local DragonBattleTeamView_ui = class("DragonBattleTeamView_ui")

--#ui propertys


--#function
function DragonBattleTeamView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleTeamView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleTeamView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleTeamView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52525375")
	LabelSmoker:setText(self.m_desLabel, "52525381")
end

function DragonBattleTeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleTeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleTeamView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleTeamView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleTeamView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function DragonBattleTeamView_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

return DragonBattleTeamView_ui

