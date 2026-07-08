----------------------------
-- Author: Elex
-- Date: 2025-10-14 Tuesday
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
local AllianceMassTeamViewLua_ui = class("AllianceMassTeamViewLua_ui")

--#ui propertys


--#function
function AllianceMassTeamViewLua_ui:create(owner, viewType, paramTable)
	local ret = AllianceMassTeamViewLua_ui.new()
	CustomUtility:LoadUi("AllianceMassTeamViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceMassTeamViewLua_ui:initLang()
end

function AllianceMassTeamViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceMassTeamViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceMassTeamViewLua_ui:onClickBtnDiyHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDiyHelp", pSender, event)
end

function AllianceMassTeamViewLua_ui:onAddItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddItem", pSender, event)
end

function AllianceMassTeamViewLua_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AllianceMassTeamViewLua_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AllianceMassTeamViewLua_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function AllianceMassTeamViewLua_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return AllianceMassTeamViewLua_ui

