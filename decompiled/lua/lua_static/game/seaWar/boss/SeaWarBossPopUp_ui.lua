----------------------------
-- Author: Elex
-- Date: 2022-08-19 Friday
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
local SeaWarBossPopUp_ui = class("SeaWarBossPopUp_ui")

--#ui propertys


--#function
function SeaWarBossPopUp_ui:create(owner, viewType, paramTable)
	local ret = SeaWarBossPopUp_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:LoadUi("SeaWarBossPopUp.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarBossPopUp_ui:initLang()
	LabelSmoker:setText(self.m_itemText4, "102162")
	LabelSmoker:setText(self.m_dropText, "101452")
	LabelSmoker:setText(self.m_pLabelTTF7, "137531")
end

function SeaWarBossPopUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarBossPopUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarBossPopUp_ui:onAttackButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackButton", pSender, event)
end

function SeaWarBossPopUp_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function SeaWarBossPopUp_ui:onAddAttackTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddAttackTime", pSender, event)
end

return SeaWarBossPopUp_ui

