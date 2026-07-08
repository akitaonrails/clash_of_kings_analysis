----------------------------
-- Author: Elex
-- Date: 2019-10-10 Thursday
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
local NationalWarBuildingOccupyCell_ui = class("NationalWarBuildingOccupyCell_ui")

--#ui propertys


--#function
function NationalWarBuildingOccupyCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuildingOccupyCell_ui.new()
	CustomUtility:LoadUi("NationalWarBuildingOccupyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarBuildingOccupyCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBtn, "9700322")
end

function NationalWarBuildingOccupyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuildingOccupyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarBuildingOccupyCell_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return NationalWarBuildingOccupyCell_ui

