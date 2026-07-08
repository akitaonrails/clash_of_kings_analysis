----------------------------
-- Author: Elex
-- Date: 2020-09-27 Sunday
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
local AllianceHospital_ui = class("AllianceHospital_ui")

--#ui propertys


--#function
function AllianceHospital_ui:create(owner, viewType, paramTable)
	local ret = AllianceHospital_ui.new()
	CustomUtility:LoadUi("AllianceHospital.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceHospital_ui:initLang()
end

function AllianceHospital_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceHospital_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceHospital_ui:onAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllClick", pSender, event)
end

function AllianceHospital_ui:onClickStoneIcon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStoneIcon", pSender, event)
end

function AllianceHospital_ui:onHealthClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHealthClick", pSender, event)
end

function AllianceHospital_ui:onInstantClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInstantClick", pSender, event)
end

function AllianceHospital_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function AllianceHospital_ui:onSpeedClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSpeedClick", pSender, event)
end

function AllianceHospital_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function AllianceHospital_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return AllianceHospital_ui

