----------------------------
-- Author: Elex
-- Date: 2020-08-11 Tuesday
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
local TheHeavensFightPowerDetailCell_ui = class("TheHeavensFightPowerDetailCell_ui")

--#ui propertys


--#function
function TheHeavensFightPowerDetailCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensFightPowerDetailCell_ui.new()
	CustomUtility:LoadUi("TheHeavensFightPowerDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensFightPowerDetailCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBtn, "146360")
end

function TheHeavensFightPowerDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensFightPowerDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensFightPowerDetailCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return TheHeavensFightPowerDetailCell_ui

