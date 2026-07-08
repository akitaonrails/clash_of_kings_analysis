----------------------------
-- Author: Elex
-- Date: 2020-05-28 Thursday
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
local CiviMiracleArmyDetailView_ui = class("CiviMiracleArmyDetailView_ui")

--#ui propertys


--#function
function CiviMiracleArmyDetailView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleArmyDetailView_ui.new()
	CustomUtility:LoadUi("CiviMiracleArmyDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleArmyDetailView_ui:initLang()
	ButtonSmoker:setText(self.m_pBtnStart, "101274")
end

function CiviMiracleArmyDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleArmyDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleArmyDetailView_ui:onBtnStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStart", pSender, event)
end

return CiviMiracleArmyDetailView_ui

