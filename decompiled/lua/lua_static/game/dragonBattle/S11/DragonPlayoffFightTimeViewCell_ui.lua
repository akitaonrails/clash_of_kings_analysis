----------------------------
-- Author: Elex
-- Date: 2023-10-31 Tuesday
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
local DragonPlayoffFightTimeViewCell_ui = class("DragonPlayoffFightTimeViewCell_ui")

--#ui propertys


--#function
function DragonPlayoffFightTimeViewCell_ui:create(owner, viewType, paramTable)
	local ret = DragonPlayoffFightTimeViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonPlayoffFightTimeViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonPlayoffFightTimeViewCell_ui:initLang()
	LabelSmoker:setText(self.m_time, "52525604")
end

function DragonPlayoffFightTimeViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonPlayoffFightTimeViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonPlayoffFightTimeViewCell_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

return DragonPlayoffFightTimeViewCell_ui

