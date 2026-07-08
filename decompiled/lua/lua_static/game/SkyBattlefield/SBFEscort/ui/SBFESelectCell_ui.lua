----------------------------
-- Author: Elex
-- Date: 2024-06-11 Tuesday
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
local SBFESelectCell_ui = class("SBFESelectCell_ui")

--#ui propertys


--#function
function SBFESelectCell_ui:create(owner, viewType, paramTable)
	local ret = SBFESelectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFESelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFESelectCell_ui:initLang()
	LabelSmoker:setText(self.m_text3, "105114")
	ButtonSmoker:setText(self.m_recieveBtn, "132112")
end

function SBFESelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFESelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFESelectCell_ui:onClickRecieve(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecieve", pSender, event)
end

return SBFESelectCell_ui

