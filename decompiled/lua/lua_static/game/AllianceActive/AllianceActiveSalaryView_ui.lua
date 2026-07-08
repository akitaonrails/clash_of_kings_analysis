----------------------------
-- Author: Elex
-- Date: 2025-05-27 Tuesday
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
local AllianceActiveSalaryView_ui = class("AllianceActiveSalaryView_ui")

--#ui propertys


--#function
function AllianceActiveSalaryView_ui:create(owner, viewType, paramTable)
	local ret = AllianceActiveSalaryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceActiveSalaryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceActiveSalaryView_ui:initLang()
end

function AllianceActiveSalaryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceActiveSalaryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceActiveSalaryView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function AllianceActiveSalaryView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function AllianceActiveSalaryView_ui:onClickAllianceRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllianceRank", pSender, event)
end

return AllianceActiveSalaryView_ui

