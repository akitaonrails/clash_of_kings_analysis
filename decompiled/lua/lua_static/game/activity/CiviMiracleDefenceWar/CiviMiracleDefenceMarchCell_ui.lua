----------------------------
-- Author: Elex
-- Date: 2020-05-27 Wednesday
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
local CiviMiracleDefenceMarchCell_ui = class("CiviMiracleDefenceMarchCell_ui")

--#ui propertys


--#function
function CiviMiracleDefenceMarchCell_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceMarchCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceMarchCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceMarchCell_ui:initLang()
	ButtonSmoker:setText(self.m_armyBtnNew, "115018")
end

function CiviMiracleDefenceMarchCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceMarchCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceMarchCell_ui:onClickArmyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArmyBtn", pSender, event)
end

function CiviMiracleDefenceMarchCell_ui:onClickArmyBtnNew(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArmyBtnNew", pSender, event)
end

function CiviMiracleDefenceMarchCell_ui:onClickPlayerBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayerBtn", pSender, event)
end

return CiviMiracleDefenceMarchCell_ui

