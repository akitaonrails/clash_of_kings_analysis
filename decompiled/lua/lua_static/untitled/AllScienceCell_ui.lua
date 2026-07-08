----------------------------
-- Author: Elex
-- Date: 2026-03-09 Monday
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
local AllScienceCell_ui = class("AllScienceCell_ui")

--#ui propertys


--#function
function AllScienceCell_ui:create(owner, viewType, paramTable)
	local ret = AllScienceCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AllScienceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllScienceCell_ui:initLang()
	ButtonSmoker:setText(self.m_helpBtn, "5504345")
end

function AllScienceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllScienceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllScienceCell_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return AllScienceCell_ui

