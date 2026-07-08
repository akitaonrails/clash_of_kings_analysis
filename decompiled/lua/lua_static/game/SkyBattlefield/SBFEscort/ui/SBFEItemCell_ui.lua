----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local SBFEItemCell_ui = class("SBFEItemCell_ui")

--#ui propertys


--#function
function SBFEItemCell_ui:create(owner, viewType, paramTable)
	local ret = SBFEItemCell_ui.new()
	CustomUtility:LoadUi("SBFEItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEItemCell_ui:initLang()
	ButtonSmoker:setText(self.m_useBtn, "108590")
end

function SBFEItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEItemCell_ui:onUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseBtnClick", pSender, event)
end

return SBFEItemCell_ui

