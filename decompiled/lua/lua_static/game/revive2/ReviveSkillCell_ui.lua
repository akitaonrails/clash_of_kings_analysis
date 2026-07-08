----------------------------
-- Author: Elex
-- Date: 2020-07-28 Tuesday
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
local ReviveSkillCell_ui = class("ReviveSkillCell_ui")

--#ui propertys


--#function
function ReviveSkillCell_ui:create(owner, viewType, paramTable)
	local ret = ReviveSkillCell_ui.new()
	CustomUtility:LoadUi("ReviveSkillCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReviveSkillCell_ui:initLang()
end

function ReviveSkillCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveSkillCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveSkillCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function ReviveSkillCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return ReviveSkillCell_ui

