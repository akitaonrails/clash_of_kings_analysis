----------------------------
-- Author: Elex
-- Date: 2025-12-23 Tuesday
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
local SBFSwitchMessageCell_ui = class("SBFSwitchMessageCell_ui")

--#ui propertys


--#function
function SBFSwitchMessageCell_ui:create(owner, viewType, paramTable)
	local ret = SBFSwitchMessageCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSwitchMessageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSwitchMessageCell_ui:initLang()
	ButtonSmoker:setText(self.m_pButtonAgree, "103774")
	ButtonSmoker:setText(self.m_pButtonDenial, "103742")
end

function SBFSwitchMessageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSwitchMessageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFSwitchMessageCell_ui:onButtonAgree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonAgree", pSender, event)
end

function SBFSwitchMessageCell_ui:onButtonDenial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonDenial", pSender, event)
end

return SBFSwitchMessageCell_ui

